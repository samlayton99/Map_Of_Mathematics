# The theorem statement DSL

**Status: tested statement prototype.** The [current direction](../design/best-so-far.md) is the project-level reference. This implementation does not yet canonicalize mathematical equivalence classes, preserve abstract-versus-explicit characterization intent as a separate data field, or support reusable top-level definitions authored in the DSL. It uses Lean expressions for term payloads.

Write a theorem as an explicitly chosen context and target, or import the type of an existing Lean theorem. The compiler reconstructs a closed Lean proposition from the scoped clauses and checks it with the kernel. The implementation uses Lean 4.33 and Lean expressions for mathematical terms, types and library references.

```lean
import Inspect

math_statement division
  requires { bind a : Nat; bind b : Nat; assume hb : 0 < b; }
  results {
    exists q : Nat, exists r : Nat,
      all { assert a = b*q + r; assert r < b }
  }

#statement_shape division
#statement_graph division
```

The named declaration defines a `Prop`. A proof of `division` is a separate declaration. `#statement_graph` shows the actual context frames, target operands, binder IDs and term references as JSON. IDs identify occurrences within one graph. They can change after reimporting a separately edited source. The diagnostic JSON is a projection of the in-memory graph.

## Print a theorem graph

[Intermediate value theorem: geometric picture and scoped clauses](gallery/ivt/intermediate-value.svg) · [Euclidean division as a DAG](gallery/euclidean-division.svg) · [printable PDF](gallery/euclidean-division.pdf) · [Graphviz source](gallery/euclidean-division.dot) · [Raw mathlib IVT](gallery/intermediate-value.svg)

The IVT example has a human-oriented view and a [full clause graph](gallery/ivt/expanded-clauses.svg). The first groups endpoint declarations, shows the two bounds on the height together, and draws the existential witness once above its two obligations. A curve with several crossings illustrates how several witnesses can satisfy the same target. The [real-valued DSL statement](gallery/ivt/IVT.lean) is checked directly against mathlib’s general `intermediate_value_Icc`. Run `python3 gallery/ivt/draw.py` from this package with Matplotlib, NumPy, and the map’s compiled mathlib to regenerate the worked figures. The grouping in this example is hand-designed.

In the general Graphviz view, each oval is one clause, colored and labeled by type. It carries the mathematical notation and the corresponding DSL fragment. Graphviz groups context and target, ranks nodes by their dependencies, and routes the arrows. A solid arrow goes from a binder or connective to its body or operand. A dashed arrow goes from a declaration to a clause that uses it. The SVG node tooltips include the LaTeX and the complete DSL subtree. An assumption can matter to a proof even when the target expression never references its evidence.

From the repository root, give the compiler a closed Lean proposition or an explicitly partitioned theorem:

```sh
python3 code/statement_dsl/print_graph.py \
  --term '∀ n : Nat, ∃ m : Nat, m = n + 1' -o successor.svg

python3 code/statement_dsl/print_graph.py \
  --dsl 'requires { bind P : Nat → Prop; } results { forall x : Nat, assert P x }' \
  -o predicate.svg
```

For an imported declaration use `--mathlib --decl NAME`. For a theorem in a local file:

```sh
python3 code/statement_dsl/print_graph.py \
  --file code/statement_dsl/gallery/Division.lean --decl divisionWithQuotient \
  --title 'Euclidean division' -o division.svg
```

SVG is the standalone vector drawing. Use `-o division.dot` to edit the layout in Graphviz or run `dot -Tpdf division.dot -o division.pdf` to print. Existing `.html` output paths display the same SVG directly. Rendering uses the installed Graphviz `dot` executable or its Node build `@viz-js/viz` (available in the bundled runtime here). Exporting DOT needs only Lean and Python 3.9+. Authored declarations retain their written DSL, while imported Lean theorems display reconstructed DSL.

## Working with the structure

- [Core](StatementDSL.lean). `extract` peels the maximal outer prefix of universal binders, assumptions and local definitions. `extractPrefix` accepts an explicit cut. `Interface.ctx` is an ordered array of frames. `Interface.target` is a scoped clause. `all` and `ex` implement BIND. `letE` implements DEF, `atom` implements ASSERT, and `imp` and `comp` implement COMP. Implication can bind evidence usable by its consequent. Nested terms use Lean’s expression grammar and reference local binders by ID.
- [Authoring](Surface.lean). `math_statement` persists the chosen boundary in its Lean module. `StatementDSL.Surface.load` reconstructs that graph. `statement%` embeds an anonymous interface wherever Lean expects a proposition. Reusable mathematical functions, predicates and their types use ordinary Lean definitions. The DSL provides local definitions on either side.
- [Editing](tests/ClauseEdits.lean). Change the context or target in the in-memory graph and call `StatementDSL.compile`. The compiler validates scope, binder uniqueness, operator arity, clause roles and the resulting Lean type. In Euclidean division, deleting the positive-divisor assumption produces a well-formed claim that fails at zero. Removing the remainder bound as well gives a true claim for all natural divisors. Deleting the divisor declaration leaves dangling references and compilation fails. Each mathematical outcome is checked against the graph-generated proposition.
- [Refinement exposure](Exposure.lean). The default import preserves packaged domains. The optional view replaces universal or existential `Fin` and `Subtype` binders using four registered lemmas. It preserves the authored cut, rebuilding scope as declarations expand. It returns the new graph and a kernel-checked equality of propositions. For an existential refined value, the condition is introduced as a locally bound evidence witness, so a later term can use it to reconstruct the package. [Tests](tests/ExposureChecks.lean)
- [Mathlib interpretations](evaluation/mathlib-views.md). Three more experimental rules expose a closed-interval image inclusion, unique existence, and nonemptiness. These use verified correspondences to specific library concepts. They illustrate the additional work a domain library must supply.

## What the tests say about the design

**Keep the four clause families and lexical scope.** The [mathlib evaluation](evaluation/mathlib-findings.md) reconstructed all 30,797 selected declarations to exactly the original Lean expressions. That included 36 familiar theorems. The [adversarial suite](Adversarial.lean) tested 30 directed fixtures and 3,072 generated Boolean cases. It compared the truth of the *compiled graph* with an independent truth-table evaluator, including cases where moving a quantifier or separating a witness changes the answer. Six regressions cover nonsemantic Lean annotations that initially hid exposed logical constructors.

**Preserve the interface cut for author-facing presentation.** On the intermediate value theorem, expanding image membership exposes a new target-local universal input and an implication. The authored view has 14 context frames. Maximal reimport gives 16 frames with the same mathematical meaning. The changed cut is not a mathematical correctness failure. The source retains the authored presentation; compilation only needs to preserve the mathematics. The latest design additionally requires common compilation across supported equivalent inputs, which these round-trip tests do not establish. [Worked result](evaluation/mathlib-views.md)

**Treat exposure as a separate, measured property.** On baseline import, 26,056 of the 30,797 targets had an atomic root. Of those, 15,984 were equalities. An equation can already be the desired editable claim. An atomic `UniformContinuous`, by contrast, does not give an editor direct access to the order of the epsilon and delta binders. Certifying a concept-specific presentation is what makes those edits possible. The current interpretations cover a small set of concepts. General structure-law exposure and automatic selection of a useful presentation remain open.

**Distinguish scoping from storage sharing.** Binder references already share the same declaration across multiple consumers, including across the two roots. Repeated logical subexpressions still expand into separate clause occurrences. On a deliberately shared conjunction with 15 distinct logical subexpressions, the current shape printer produces 32,767 occurrences. This is a count of the expanded representation. The experiment did not measure heap allocation. [Sharing probe](tests/SharingProbe.lean)

The current profile checks the statement in its loaded Lean environment. It does not establish theorem truth through compilation, decide semantic equivalence, supply a general normalization algorithm, or implement proof search. The [specification](../archive/theorem_dsl_specification.md) describes the broader research design.

## Reproduce

From the repository root, the first command builds the libraries and runs the authored, adversarial, edit, refinement and sharing suites. The last two use the compiled mathlib checkout in the map workspace.

```sh
code/statement_dsl/test.sh
python3 code/statement_dsl/evaluation/run_corpus.py
code/statement_dsl/evaluation/run_views.sh
```

The [machine-readable corpus report](evaluation/mathlib-results.json) records the mathlib revision, sample selection, all named checks, failure count and corpus fingerprint. The [view results](evaluation/mathlib-views.json) record the separate checks on expanded targets.
