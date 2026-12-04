"""Typeset Lean's already elaborated, pretty-printed terms, without a TeX runtime.

This is a notation layer: mathematical operators retain their printed order.
Unrecognized notation and escaped identifiers are rendered literally.
"""

import re
from dataclasses import dataclass
from html import escape


_SETS = {
    spelling: (glyph, r"\mathbb{" + letter + "}")
    for spelling, glyph, letter in (
        ("Nat", "ℕ", "N"), ("Int", "ℤ", "Z"), ("Rat", "ℚ", "Q"),
        ("Real", "ℝ", "R"), ("Complex", "ℂ", "C"),
        ("ℕ", "ℕ", "N"), ("ℤ", "ℤ", "Z"), ("ℚ", "ℚ", "Q"),
        ("ℝ", "ℝ", "R"), ("ℂ", "ℂ", "C"),
    )
}
# Pretty printers and authored statements may use either spelling.
_SYMBOLS = {
    "∀": ("∀", r"\forall"), "∃": ("∃", r"\exists"), "∃!": ("∃!", r"\exists!"),
    "¬": ("¬", r"\neg"), "∧": ("∧", r"\land"), "∨": ("∨", r"\lor"),
    "↔": ("↔", r"\leftrightarrow"), "→": ("→", r"\to"), "↦": ("↦", r"\mapsto"),
    "⇒": ("⇒", r"\Rightarrow"), "⟹": ("⟹", r"\Longrightarrow"),
    "=>": ("=>", r"\mathrel{=>}"), "->": ("→", r"\to"), "<->": ("↔", r"\leftrightarrow"),
    "≤": ("≤", r"\leq"), "≥": ("≥", r"\geq"), "≠": ("≠", r"\neq"),
    "<=": ("≤", r"\leq"), ">=": ("≥", r"\geq"), "!=": ("!=", r"\mathrel{!=}"),
    "∈": ("∈", r"\in"), "∉": ("∉", r"\notin"), "⊆": ("⊆", r"\subseteq"),
    "⊂": ("⊂", r"\subset"), "∩": ("∩", r"\cap"), "∪": ("∪", r"\cup"),
    "∅": ("∅", r"\emptyset"), "∣": ("∣", r"\mid"), "∥": ("∥", r"\parallel"),
    "⊥": ("⊥", r"\bot"), "⊤": ("⊤", r"\top"), "⊢": ("⊢", r"\vdash"),
    "*": ("·", r"\cdot"), "×": ("×", r"\times"), "·": ("·", r"\cdot"),
    "-": ("−", "-"), "−": ("−", "-"), "∘": ("∘", r"\circ"),
    "…": ("…", r"\ldots"), "...": ("…", r"\ldots"),
    "⟨": ("⟨", r"\langle"), "⟩": ("⟩", r"\rangle"),
    "{": ("{", r"\{"), "}": ("}", r"\}"), "%": ("%", r"\%"),
    ":=": (":=", r"\mathrel{:=}"),
    **{s: (s, s) for s in ("+", "/", "=", "<", ">", "(", ")", ",", ":", ";", "[", "]", "|", "!", ".")},
}
_GREEK = dict(zip("αβγδεζηθικλμνξπρστυφχψωΓΔΘΛΞΠΣΥΦΨΩ",
                  "alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi pi rho sigma tau upsilon phi chi psi omega Gamma Delta Theta Lambda Xi Pi Sigma Upsilon Phi Psi Omega".split()))
_SUB = dict(zip("₀₁₂₃₄₅₆₇₈₉₊₋₌₍₎", "0123456789+-=()"))
_SUP = dict(zip("⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁼⁽⁾", "0123456789+-=()"))
_TEX_ESCAPE = {
    "\\": r"\textbackslash{}", "{": r"\{", "}": r"\}", "#": r"\#",
    "$": r"\$", "%": r"\%", "&": r"\&", "_": r"\_", "^": r"\textasciicircum{}",
    "~": r"\textasciitilde{}",
}
_TOKEN = re.compile(
    r'\s+|«[^»]*»|"(?:\\.|[^"\\])*"|'
    + "|".join(re.escape(op) for op in sorted(_SYMBOLS, key=len, reverse=True) if len(op) > 1)
    + r"|[0-9]+(?:\.[0-9]+)?|[^\W\d][\w'′]*(?:\.[^\W\d][\w'′]*)*|.",
    re.DOTALL,
)


def _tex_text(s):
    return "".join(_TEX_ESCAPE.get(c, c) for c in s)


@dataclass(frozen=True)
class Glyph:
    tex: str
    ml: str
    operand: bool = False


def _glyph(text):
    if text in _SETS:
        glyph, tex = _SETS[text]
        return Glyph(tex, f'<mi mathvariant="normal">{glyph}</mi>', True)
    if text in _SYMBOLS:
        glyph, tex = _SYMBOLS[text]
        return Glyph(tex, f"<mo>{escape(glyph)}</mo>")
    if re.fullmatch(r"[0-9]+(?:\.[0-9]+)?", text):
        return Glyph(text, f"<mn>{text}</mn>", True)
    if text in _GREEK:
        return Glyph("\\" + _GREEK[text], f"<mi>{text}</mi>", True)
    if text and (text[0].isalpha() or text[0] == "_"):
        # Decoration is local to the printed identifier; x₁ and x₂ remain distinct.
        for chars, script, tex_op in ((_SUB, "msub", "_"), (_SUP, "msup", "^")):
            n = len(text)
            while n and text[n-1] in chars:
                n -= 1
            if 0 < n < len(text):
                base = _glyph(text[:n])
                indices = "".join(chars[c] for c in text[n:])
                return Glyph(f"{{{base.tex}}}{tex_op}{{{indices}}}",
                             f"<{script}>{base.ml}<mrow>{_script_ml(indices)}</mrow></{script}>", True)
        tex = text if text.isascii() and len(text) == 1 and text.isalpha() else r"\mathit{" + _tex_text(text) + "}"
        return Glyph(tex, f"<mi>{escape(text)}</mi>", True)
    # Arbitrary Lean notation, strings, and quoted names must survive verbatim.
    return Glyph(r"\text{" + _tex_text(text) + "}", f"<mtext>{escape(text)}</mtext>", True)


def _script_ml(text):
    return "".join(f"<mn>{s}</mn>" if s.isdigit() else f"<mo>{escape(s)}</mo>"
                   for s in re.findall(r"[0-9]+|.", text))


def render_math(text):
    """Return safe LaTeX source and a self-contained MathML element."""
    tokens = [t for t in _TOKEN.findall(text) if not t.isspace()]
    rendered = []
    i = 0
    while i < len(tokens):
        current = _glyph(tokens[i])
        # A plain power with a single atomic exponent can use a true superscript.
        # More elaborate exponents keep Lean's written grouping and caret.
        if (current.operand and i + 2 < len(tokens) and tokens[i+1] == "^"
                and (i + 3 == len(tokens) or tokens[i+3] != "^")
                and re.fullmatch(r"(?:[0-9]+|[^\W\d][\w'′]*)", tokens[i+2])):
            exponent = _glyph(tokens[i+2])
            current = Glyph(f"{{{current.tex}}}^{{{exponent.tex}}}",
                            f"<msup>{current.ml}{exponent.ml}</msup>", True)
            i += 2
        # Separate adjacent terms of application even after TeX removes whitespace.
        if rendered and current.operand and rendered[-1].operand:
            rendered.append(Glyph(r"\,", '<mspace width="0.16em"/>'))
        rendered.append(current)
        i += 1
    latex = " ".join(e.tex for e in rendered)
    ml = "".join(e.ml for e in rendered)
    return latex, (
        f'<math xmlns="http://www.w3.org/1998/Math/MathML" aria-label="{escape(text, quote=True)}">'
        f'<semantics><mrow>{ml}</mrow><annotation encoding="application/x-tex">'
        f'{escape(latex)}</annotation></semantics></math>'
    )
