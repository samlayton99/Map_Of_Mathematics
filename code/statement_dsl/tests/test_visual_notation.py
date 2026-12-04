import sys
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "visualizer"))
from notation import render_math


class RenderMathTests(unittest.TestCase):
    def test_euclidean_division(self):
        self.assertEqual(render_math("a = b * q + r")[0], r"a = b \cdot q + r")
        self.assertEqual(render_math("∀ a : Nat")[0], r"\forall a : \mathbb{N}")
        self.assertEqual(render_math("∃ q : Int")[0], r"\exists q : \mathbb{Z}")
        self.assertEqual(render_math("0 < b")[0], "0 < b")

    def test_scripts_and_functions(self):
        tex, ml = render_math("f x₂ ≤ ε ^ 2")
        self.assertIn(r"f \, {x}_{2}", tex)
        self.assertIn(r"{\epsilon}^{2}", tex)
        self.assertIn("<msub>", ml)
        self.assertIn("<msup>", ml)
        self.assertIn("Nat.succ", render_math("Nat.succ n")[0])

    def test_unknown_syntax_and_unsafe_names(self):
        source = '«</annotation><img src=x onerror="oops">_{2}» < "\\input{x}"'
        tex, ml = render_math(source)
        self.assertNotIn("\\input", tex)
        root = ET.fromstring(ml)
        self.assertEqual(root.attrib["aria-label"], source)
        self.assertFalse(any(el.tag.endswith("img") for el in root.iter()))
        self.assertIn("&lt;img", ml)

    def test_all_fragments_are_well_formed(self):
        for source in ("∀ α : Type u", "m := n / 2", "∧", "True", "⟨x, h⟩", "a × b",
                       "Set.image f U", "0 ≤ n ∧ n ≠ 4", "ℝ", "δ₁", "?", "<=>", ""):
            tex, ml = render_math(source)
            root = ET.fromstring(ml)
            self.assertEqual(root[-1][-1].text or "", tex)


if __name__ == "__main__":
    unittest.main()
