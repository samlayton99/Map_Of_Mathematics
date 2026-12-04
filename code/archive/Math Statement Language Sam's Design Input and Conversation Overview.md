# Math Statement Language: Sam's Design Input and Conversation Overview

Nov 30, 2026 · @Sam

## Goal and vision

Sam is designing a higher-level language for writing a theorem as a premises block and a conclusion block. It compiles to Lean, and LLMs reason over it and return the proof terms. In his words, it is “a way to think about and organize math at a higher level, where we organize it based on our conditions and conclusions, and the statements that make them up,” so that we “can see what happens when we add or remove things.”

Sam set five purposes for the syntax, and later applied them to the conclusion as well as the premises:

1. Clearly identify individual clauses of the hypothesis on their own lines.
2. Clearly specify the order of the things that matter, meaning quantifiers.
3. Force statements to be written out clearly, without ambiguity.
4. Be simple to read, and easy to translate into LaTeX-style math statements and back.
5. Not be overly complicated or have burdensome syntax.

Two principles run through the rest of his input. The source should read in the same order as a math theorem: a list of conditions is given, and the indentation shows which order dependencies matter and which don’t. And the premises and the conclusion are designed together as two separate boxes, so one set of premises can carry several targets, such as existence, uniqueness and sufficiency.

The language sits inside Sam’s larger “tree of mathematics” project: a structure for theorems and proofs that is checked twice, once for correctness and once for being easy to understand, where the structure itself enforces readability. Section 8 links the earlier chats on this.

## Sam’s design input

Every item here is a design choice or idea Sam stated in this conversation. Questions he asked while learning are left out, and Claude’s proposals appear only in section 6. Items he called final are marked.

### Overall structure

- A theorem is two blocks, premises and conclusion, designed together in separate boxes.
- One set of premises can carry several targets, for example existence, uniqueness and sufficiency.
- The language compiles to Lean, and LLMs supply the proof terms.
- There are two dialects: one in ZFC + FOL style, and one in Lean-style type notation.

### Keywords

- `let` introduces variables.
- `suppose` introduces a property condition, as in “suppose U is compact” or “suppose U is complete.”
- `is` and `are` are optional connecting words that mean nothing to the checker. Sam: “is/are being meaningless is great.”
- Quantifiers are written as words, not symbols. Refined later: `forall` is a single keyword, and there are no arbitrary “for …” phrases such as “for μ-almost every.”
- `exists` has the shorthand `st` (“such that”).
- A `forall` or `exists` line does not need `suppose` in front of it.

### Punctuation

- The colon means only “instance of.” A measure space (X, 𝓜, μ) is an instance of a measure space, not an element of one, so it is written `(X, 𝓜, μ) : MeasureSpace`. A function is written `f : A → B`.
- The semicolon is replaced by `where`, which does the same job as `suppose`.
- Commas list things: several variables on one line, or one property applied to several subjects, as in “U, V, W are compact.”
- Commas, colons and the other separators each need explicit rules.

### `where` and `suppose` (final)

- `where` is inline only, and it may state only conditions from the native library.
- `suppose` must be on its own line, and it may state any condition, native or from an imported package.
- Sam called this “a final resolving.” Before it, he had allowed either an indented `suppose` or an inline `where` for the same condition.

### Order and scope

- Within an indentation level, nothing is used before it is defined, unless the definition is on the same line. Within a single line, order doesn’t matter, so `forall x in U subset R^n:` is valid.
- The source reads like a theorem. Saying x is in U and then, as the last hypothesis, that U is a subset of ℝⁿ is weird: U is introduced first, or on the same line where it is first mentioned.
- Lines at the same level are a set, and Sam likes being able to reorder things at whatever indentation you are at.
- Variable introductions and definitions appear in the right order.

### Indentation

- Nesting expresses the order that matters, and things at one level can be written in any order.
- At one stage, Sam proposed indenting only for quantifiers and for things tied to a variable declaration, with every `suppose` indented under the variable it applies to.
- A quantifier line should not itself be indented; only the statements underneath it are.
- Indentation must not become excessive.
- Python-style indentation draws a tree, but dependencies form a DAG. A statement that depends on several variable declarations has no single place to sit. Double-indenting in some order doesn’t satisfy him, and the answer may be a different form altogether.
- A single-column layout, with quantifier lines kept at the left edge: undecided (“maybe”).
- An open question he raised: should a condition like ‖x‖ < k sit inside the scope of `let k`, and should k > 0 be forced onto its own `suppose` line?

### Lines and clauses

- Every hypothesis gets its own line: “U is compact” on one line, “U is connected” on another.
- One line may introduce several variables, and one line may apply a single property to several variables.
- Single-line forms suit some things, but where to allow them needs more thought.

### Typing and checking

- Everything is typed.
- A variable can’t be used before it is introduced: `x in U` is an error unless something like `U subset R^n` came first.
- The checker rejects anything nested more deeply than it needs to be, and anything nested too shallowly.
- The language should not be tedious, for example by forcing every small definition onto its own line.

### Modules, names and definitions

- Modules and definition imports, where you can import a whole module or only specific definitions.
- Every module, name and definition carries an English name and a paired LaTeX form.
- A tool fills these in as you type, for example replacing `forall` with ∀, so the LaTeX is always current. Sam first called it a linter, then said that was the wrong word.
- For some notions, such as “continuously differentiable,” the English is its own LaTeX.
- How imports, names and definitions are set up is still open.

### Readability

- As close to written mathematics as possible: “I want to be able to clearly see it.”
- Not too much English: simple, reliable and code-like, not relying on arbitrary English, and still able to encode all of mathematics.
- Not too code-like either: the symbol-heavy version was harder to read.
- The target is to maximize readability, preserve the quantifier order that matters, isolate each clause, and minimize syntactic strain.

### Normalizing statements

- Move implications and similar structure into the premises, so each statement has as few logical connectives as possible.
- Equivalent premise/conclusion setups should divide in a standard way, into the barest statements.
- How quantifiers are partitioned between premises and conclusion is, in Sam’s words, the most important thing to fix.

### How to work on it

- Don’t build anything yet; walk through the theory together first.
- Design the premises first, then bring in conclusions as their own block.
- Test on about ten famous theorems of increasing complexity, including edge cases. The language must be able to express every kind of hypothesis.
- Think hard, try several versions, and compare them against the five purposes.

## Settled decisions and open problems

Sam has settled the keywords, the meaning of the colon and the `where`/`suppose` rule. The layout of quantifiers and the split between premises and conclusion are still open.

| Decision | Status |
| --- | --- |
| `where` inline with native-library conditions only; `suppose` on its own line for any condition | Final |
| `let` introduces variables, `suppose` introduces conditions | Settled |
| `is` / `are` optional and ignored | Settled |
| Quantifiers as words; `forall` one keyword; no free-form “for …” phrases | Settled |
| `exists` has the shorthand `st` | Settled |
| No `suppose` needed before `forall` or `exists` | Settled |
| The colon means “instance of” only | Settled |
| Commas list variables, and list subjects sharing a property | Settled |
| Everything typed; nothing used before it is introduced | Settled |
| Order free within a line; define before use across lines | Settled |
| Premises and conclusion as two boxes | Settled |
| A ZFC dialect and a Lean dialect | Settled |
| Every name carries an English name and a LaTeX form | Settled in principle; setup open |
| Lines at one indentation level freely reorderable | Preferred |
| Single-column layout for quantifier lines | Undecided |

Sam’s list of open problems, from Nov 28:

1. Imports, naming and definitions still need to be set up correctly.
2. Quantifiers in the conclusion versus quantifiers in the hypothesis.
3. Quantifier lines should not be indented themselves, only the statements underneath them.
4. `for all` becomes `forall`, with no arbitrary “for” statements. (Since settled.)
5. Indentation must not become excessive.
6. Statements that depend on several variable definitions: Python indentation represents trees, but we need DAGs, so the answer may be a different form.
7. Move implications and similar structure into the premises, so statements carry the fewest logical connectives and equivalent setups divide into the barest statements.

What he added on Nov 29, after the next attempt:

1. Premises with many variable introductions are still not handled.
2. The barrier between premises and conclusion is bad.
3. Partitioning quantifiers between premises and conclusion is the most important problem, and it is not solved.

Sam then paused the design to understand quantifiers themselves, which is where the conversation stands.

## Conceptual ideas Sam contributed

In the foundations discussion that opened the conversation, Sam proposed a model of mathematics that became the basis for the language. Most of it held up. The right-hand column records how the discussion sharpened each idea.

| Sam’s idea | How it was refined |
| --- | --- |
| A formalization has four necessary elements: primitive symbols, a grammar, rules of inference and axioms | Confirmed. In FOL + ZFC, logic supplies the rules and nearly all the symbols, and ZFC adds only ∈ plus its axioms. In Lean, much of the work moves into the grammar’s typing rules |
| Definitions are like library packages that unfold, forming a dependency graph down to the primitive symbols and grammar | Confirmed. There are two kinds: one names a statement shape, the other names an object. In ZFC an object definition needs a proof that exactly one such object exists. Lean’s inductive types, such as ℕ, are new types, not shorthands |
| Statements are the fundamental unit, and a statement unfolds into primitives ordered together | Refined: mathematics has objects and statements about them. In ZFC everything written is a statement, because objects can never be written directly |
| A theorem maps a context of hypotheses to a set of conclusions, and each mapping comes with code: its proof | Confirmed and sharpened: the theorem is the type of the map and the proof is the map itself. Later inputs can depend on earlier ones, so the inputs form an ordered list, not a set |
| There are two fundamental kinds of object: definitions, and hypothesis-to-conclusion mappings paired with proofs | Confirmed. Lean’s environment has four kinds of entry: axioms, definitions, inductive types and theorems |
| A proof has its own graph structure, with some parts parallel and some sequential | Confirmed: a proof term is a tree |
| There are three dependency graphs: definitions, the inside of each proof, and theorems relying on earlier theorems | Confirmed, with the definition graph and the theorem graph merging into one |
| The hypothesis list depends on its order, so it is a DAG as well | Confirmed: the written list is one valid ordering of that DAG |
| Continuity and uniform continuity show where order matters, and this applies to definitions and theorems alike | Confirmed: moving a ∀ past an ∃ changes what the witness may depend on |
| Hypotheses, conclusions, proofs and definitions can all be seen as DAGs | Confirmed, with the arrows meaning something different in each |
| Once ℤ, +, = and 0 are defined, a statement built from them is simply true or false, and arguing about interpretations is pedantic | Accepted. The answer was redone inside one fixed foundation, keeping only the point that some statements can be neither proved nor disproved |

## Corrections Sam made to Claude’s proposals

The design moved forward mostly through Sam’s corrections. They are listed in the order they happened.

| Claude’s proposal | Sam’s correction |
| --- | --- |
| Graded “statements are true or false” against an example read once over ℤ and once over ℕ | The example is incomplete, because the symbols are already defined; stop looking for reasons he is wrong and evaluate inside one foundation |
| Answered whether any DAG can be indented by showing the limits of plain nesting | “You don’t get it”: nest where it is useful, stay flat where it isn’t, treat a level as unordered, and have a checker reject over-nesting |
| Started to build the checker | Don’t build it yet; walk through the theory together first |
| A version written in near-English (“let p be prime,” “there is … such that”) | Too much English; make it simpler, reliable and code-like |
| A code-like version with a vertical bar for “such that,” dense symbols and a “linter” | Too far the other way and hard to read; “linter” was the wrong word for the tool that turns typed `forall` into ∀ |
| Premises together with conclusions | Premises only for now |
| An arrow for “then,” a colon starting a body and a semicolon for conditions | The colon is only for instances, and `where` replaces the semicolon |
| Heine–Cantor written with ε used for two variables, `let ε` placed after the hypothesis, hypotheses flush among the `let` lines and `where` on its own line | “What on earth are you doing here?” Premises with many variables were not fixed, the premise/conclusion barrier was bad and the quantifier split was unsolved. He then fixed the rule: `where` inline only, `suppose` on its own line |
| Explanations that ended in one-line summaries | Stop giving one-liners |
| Ideas traded back and forth faster than he could follow | Walk through the whole anatomy of a theorem from the start |

## Conversation overview

The conversation ran in three phases. It began as a teach-back on the foundations of mathematics, became an iterative design of the premise/conclusion language, and then paused to rebuild how quantifiers split a theorem into premises and targets.

### Phase 1: foundations (Nov 28)

1. **Statements and formal systems.** Claude first argued that a formal system delivers “provable,” not “true.” After Sam’s pushback, the answer was redone inside FOL + ZFC and Lean, keeping one point: a foundation can leave a statement undecided, as ZFC does with the continuum hypothesis.
2. **Where the four ingredients sit.** ZFC adds only ∈ and its axioms to first-order logic. Lean moves much of the work into typing rules, so ℕ comes from the grammar, and it has only three axioms.
3. **Objects versus statements.** 1, π and ℝ are names of objects, and 1 ∈ ℝ is a statement. x ∈ ℝ with x open has no truth value until x is filled in or bound. In Lean, x : ℝ is a type declaration, not a statement.
4. **1 ∈ ℝ fully unfolded.** Built through ω, ℤ, ℚ and Dedekind cuts, the statement runs to 17,195 primitive symbols and 1,781 variables (delivered as a file plus the script). The unfolding showed that the real number 1 and the natural number 1 are different sets.
5. **Quantifiers among the four ingredients.** A quantifier is a symbol, a grammar rule that closes an open variable, and four inference rules: let x be arbitrary, apply it to t, take x = t, and pick such an x. Quantifiers range over all sets, so “x ∈ R” is attached with → under ∀ and with ∧ under ∃.
6. **Lean’s view.** Statements are terms of type `Prop`. A goal is a context of variables and hypotheses plus one target after ⊢, and tactics are inference rules applied to goals.
7. **Theorems as maps.** The statement is the type, the proof is the function, and later inputs depend on earlier ones. Every theorem has the form ∀(inputs), conclusion.
8. **DAGs everywhere.** A context is a DAG whose written order is one valid ordering. A conclusion is a DAG through its ∃ witnesses. Continuity and uniform continuity differ by a single edge, from x to δ, which was drawn as a diagram. The graphs inside a statement, inside a proof and between declarations are different graphs. Recursion is not a cycle, because Lean’s kernel only ever sees `Nat.rec`.

### Phase 2: designing the language (Nov 28–29)

The syntax went through fourteen versions. Each row records what changed and what Sam said next.

| Version | What changed | Sam’s response |
| --- | --- | --- |
| 1. Python indentation | Quantifiers nest as blocks; showed where plain nesting can’t express a dependency pattern | Nest only where order matters; levels unordered; reject over-nesting; test on about ten theorems |
| 2. Levels as sets | Nesting only at a switch between ∀ and ∃; five rules for rejecting over-nesting | Don’t build yet; add typing, two dialects, define-before-use, less tedium; borrow from programming languages |
| 3. Borrowed ideas | Chained binders like x ∈ U ⊆ ℝⁿ, `with` clauses, a Lean dialect in brackets | Must read like math; same-line exception to define-before-use; ten famous theorems |
| 4. English-heavy | let, be, with, suppose, for all, there is, define | Too much English; code-like; modules and imports; English + LaTeX for every name |
| 5. Code-heavy | Small symbol core, a vertical bar for “such that,” modules with English and LaTeX fields, automatic rendering | Too far the other way; each hypothesis on its own line; “U, V, W are compact” as one line |
| 6. Four kinds of line | Declaration, property, quantifier header, definition; properties placed under the latest variable they mention | Premises only, no conclusions yet |
| 7. Keywords | let, suppose, then, for all, there exists, define, not, or, is/are | Rules for commas and colons; every `suppose` indented under its declaration |
| 8. Punctuation | Commas only list; colon gives a type or starts a body; `if … then` added | Use semicolons; colon is messy; no `suppose` before quantifiers; `st`; where does ‖x‖ < k go? |
| 9. Semicolons | `;` narrows a variable’s range, `:` starts a body, ∈ for all typing, `suppose` dropped | Colon only for instances; `where` replaces `;`; is/are meaningless |
| 10. `where` | Inline `where` means the same as an indented `suppose`; `then` and `st` join one-line forms | Step back: are we meeting the five purposes? |
| 11. One spelling | Every condition a `suppose` line; bounds moved into sets, as in ε ∈ (0, ∞) | Asked how a variable introduction differs from a quantifier |
| 12. Two boxes | Premises plus named claims; roles flip between the boxes; `define … iff`; each claim compiles to its own Lean theorem | The seven open problems |
| 13. Four layouts compared | Nested, flat, single column and quantifiers-first; single column chosen; a table of rewriting moves | Unfixed problems; the final `where`/`suppose` rule |
| 14. Split by who picks | `where` inline, `suppose` on its own line, nesting restored, objects before hypotheses | Pause to understand quantifiers |

Two results from this phase carry forward. A `let` at the top of the premises is a ∀ moved into the context, so many statements can share the variable without repeating the quantifier. And writing each claim separately showed that Banach’s uniqueness claim needs neither completeness nor nonemptiness.

### Phase 3: rebuilding quantifiers (Nov 29)

1. **Who picks the value.** A quantifier fills a blank in a statement, and ∀ and ∃ differ in who picks the value. When you have a statement, you pick for ∀ and are handed a value for ∃. When you owe one, the roles reverse.
2. **Quantifiers as connectives.** ∀ behaves like → with an object as input, and ∃ like ∧ with an object as its first part. In Lean these are literally functions and pairs.
3. **The anatomy of a theorem.** There are four building blocks: terms, atomic statements, connectives and quantifiers. ZFC is particular in that everything is a set, the only atomic statements are ∈ and =, named objects are definitions, typing is a hypothesis, too-large collections are conditions, and negations can always be pushed inward.
4. **A standard split.** Start with the whole sentence as the target, then unpack every outermost piece that needs no choice. Afterwards, every premise begins with ∀, → or ¬ or is atomic, and every target begins with ∃ or ∨, or is atomic or a contradiction.
5. **Kinds of clause.** Premises are variables, atomic or negated hypotheses, universal hypotheses, implications, abbreviations or cases. Targets are atomic claims, existence, existence with a uniform part, disjunctions, contradictions or several claims. Uniqueness is a separate claim with premises of its own.

## Current state of the syntax

The latest version applies Sam’s final `where`/`suppose` rule and splits quantifiers by who picks each value. It is Claude’s most recent proposal. Sam paused before accepting it, to understand quantifiers first.

Its rules:

1. **Premises list objects first, then hypotheses.** `let` and `define` lines come first, then `suppose` lines and quantified hypotheses, all at the same indentation. Which variables a hypothesis depends on is read from the names in it.
2. **`where` and `suppose`.** `where` goes inline at the end of a `let`, `forall` or `exists` line, with native relations only (= ≠ < ≤ > ≥ ∈ ∉ ⊆), several separated by commas. `suppose` takes its own line and can state anything.
3. **Under an `exists`, own-line conditions take no keyword,** because every line there is claimed about the witness.
4. **Nesting means scope.** The lines under a `forall` or `exists` are in its scope, so depth equals the number of switches between ∀ and ∃. Lines at one level can be reordered as long as nothing is used before it is declared.
5. **Quantifiers are split by who picks the value.** A value handed over once for the whole theorem is a `let`. A value you pick each time you use a hypothesis stays a `forall` inside that hypothesis. A value you must produce, and everything after it, stays in the conclusion.
6. **Several conclusions are separate claims,** each with its own premises box added to the shared one.

Heine–Cantor in this version. The premise has x above δ, and the conclusion has x below δ; that one move is the content of the theorem.

```
theorem heine_cantor

premises
    let a, b ∈ ℝ where a < b
    let f : [a, b] → ℝ
    let ε ∈ ℝ where ε > 0
    forall x ∈ [a, b], η ∈ ℝ where η > 0
        exists δ ∈ ℝ where δ > 0
            forall y ∈ [a, b] where |x − y| < δ
                |f(x) − f(y)| < η

conclusion
    exists δ ∈ ℝ where δ > 0
        forall x, y ∈ [a, b] where |x − y| < δ
            |f(x) − f(y)| < ε
```

Banach’s fixed-point theorem, with existence and uniqueness as two claims:

```
theorem banach_fixed_point

premises
    let (X, d) : MetricSpace
    let T : X → X
    let q ∈ ℝ where 0 ≤ q, q < 1
    suppose (X, d) is complete
    suppose X is nonempty
    forall x, y ∈ X
        d(T(x), T(y)) ≤ q · d(x, y)

claim existence
    conclusion
        exists x ∈ X
            T(x) = x

claim uniqueness
    premises
        let x, y ∈ X
        suppose T(x) = x
        suppose T(y) = y
    conclusion
        x = y
```

Three things are unresolved in this version. Imports, names and definitions have no settled form yet. Sam has not decided between nesting and a single-column layout for quantifier lines, which is tied to the DAG problem. And the standard split from Phase 3 gives an exact rule for which quantifiers go where, but it has not yet been turned back into syntax.

## Related ideas from past chats

Four earlier chats contain ideas of Sam’s that bear directly on this language, and one more gives background.

- **[Data structure for understandable math](https://claude.ai/chat/c3e8f03e-f0f9-47f6-9c09-54feb7401ef2)** (Nov 21). Sam asked how to build “a higher level programming language for math” whose data structure typechecks two ways: it must be correct, and it must be easily understood. He wants the structure itself to guarantee readability, and an MCP so that AI doing math writes in the standard, accepted vocabulary and new math “typechecks into” a shared organization. He floated learned or weakly supervised quality measures, a public ledger as a possible tool but not the full answer, and the dependency hierarchy as one candidate organizing structure he was unsure of. This language is a concrete attempt at the statement half of that idea.
- **[Fundamental categories of mathematics](https://claude.ai/chat/99799d59-5d68-41ae-b721-99f2d30525e1)** (Nov 25). Sam pushed for a top-level partition of all mathematics that is mutually exclusive and collectively exhaustive, settled before any finer breakdown. He proposed objects, operations and relations as math’s nouns, verbs and adjectives. The result was a three-layer vocabulary: symbols, expressions (terms and formulas) and uses (definitions, statements and proofs).
- **[Organizing mathematics as a navigable knowledge graph](https://claude.ai/chat/f111f3b7-a778-443d-8c03-fb2eccea8d27)** (Aug 2026). Sam’s thesis is that mathematics is a dependency web built up from axioms, and proving is graph search over the part you can hold in your head. Today’s math is a “hoarder’s house,” Lean’s library is “a warehouse labelled by serial numbers,” and what is needed is a “grocery store” that people and agents can navigate. He worried AI proofs would pile up into a junkyard, insisted that a proof is a collection of edges rather than a node, and argued that storing the graph well and training on it are the same problem.
- **[Quantitative vs qualitative properties in harmonic analysis](https://claude.ai/chat/43ddc7e3-5e14-4221-bc4b-d252683a77ee)** (Jun 2026). An earlier pass at the same primitives, through a physics analogy. Theorems are atoms built from definitions, and definitions are trees that reference more primitive definitions. He asked whether a definition can reference a theorem, and where axioms fit.
- **[Foundations of mathematics through history to Lean](https://claude.ai/chat/3a2b287d-eb4d-4ba4-b18d-118a5b65127e)** (Aug 2026). Background: the course Sam is building, “The Rules of the Game,” which runs from the language and inference rules of mathematics through ZFC to how Lean works. Its governing rule, to structure material by the content’s own dependency order, is the same discipline this language enforces on statements.
