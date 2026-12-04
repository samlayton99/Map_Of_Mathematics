# The theorem language

Supporting design note. Read [The best idea so far](best-so-far.md) for the consolidated decisions, including the later separation of author presentation from common mathematical compilation.

A mathematician should be able to point to a clause in a theorem, change it, and say exactly what new statement would need a proof. That requires a representation in which “assume a symmetric matrix” introduces both an object and a condition one can edit. It must also say whether a matrix in the conclusion is supplied, chosen as a witness, or computed from earlier objects. **The working design is the theorem DSL v0.1.** Sam's commitment is to a two-sided interface with explicit clauses and dependencies. The particular four constructors, exposure profiles, and compiler contracts below are the specification's proposed realization. [DSL v0.1](../archive/theorem_dsl_specification.md) · [Design intuitions, Part I](../archive/theorem_dsl_design_intuitions.md)

## Read one theorem through the two graphs

For any square real symmetric matrix, one can choose an orthogonal matrix of eigenvectors and a diagonal matrix of eigenvalues. Once chosen, the same pair gives a formula for the quadratic form at **every** vector. The last sentence is a useful test of what the split into context and conclusion means. Here is the specification's worked example in its proposed notation. [Spectral theorem, §13](../archive/theorem_dsl_specification.md#13-worked-example-spectral-theorem)

```text
theorem spectral_with_quadratic_form
  requires
    bind n : Nat
    bind A : Matrix(Real,n,n)
    assert transpose(A) = A
  results
    exists Q : Matrix(Real,n,n)
      exists D : Matrix(Real,n,n)
        all
          assert transpose(Q)*Q = identity(n)
          assert Diagonal(D)
          assert A = Q*D*transpose(Q)
          forall x : Vector(Real,n)
            define z := transpose(Q)*x
              assert transpose(x)*A*x =
                sum(i in Fin(n), D[i,i]*z[i]^2)
```

Start with the first three lines inside `requires`. The two occurrences of `n` in the type of `A` make it square. The next line requires symmetry of this particular matrix. A reader who wants to vary symmetry can now find the assumption directly. The real field and matrix operations come from the library. The source places no positivity condition on the dimension.

In the result, `exists Q` and `exists D` bind the witnesses once. All four children of `all` use that choice wherever they refer to either matrix. In particular, the choice of basis may depend on `A`. It must already have been made when the vector `x` arrives. The inner `forall` introduces a local input *inside the conclusion*. The coordinate vector `z` is then determined by `Q` and `x`. Its components express the quadratic form as a sum of squared coordinates weighted by the diagonal entries of `D`. The displayed scalar expression requires a compatible interpretation of vector transpose and multiplication in the matrix library. The source gives a hand encoding and records the backend adapters as future work.

This example also gives a precise question for an edit. Remove `assert transpose(A) = A`, leaving the conclusion fixed. The revised claim asks for such a factorization for *every* square real matrix. But if $A=Q D Q^{\mathsf T}$ with $D$ real diagonal, then $A^{\mathsf T}=Q D^{\mathsf T} Q^{\mathsf T}=A$. The matrix with rows $(0,1)$ and $(0,0)$ is consequently a counterexample. This argument identifies which two result clauses already force the deleted hypothesis: diagonality and the displayed factorization. Orthogonality and the quadratic-form clause were unnecessary to this particular diagnosis. This is a hand analysis of an edit one could ask the language to represent.

## What gets stored

The requirements form an ordered **telescope**. Each entry can use the parameters, assumptions, or local names introduced before it. The result is a rooted clause expression in the resulting context. The two graphs share the environment, symbol table, and scope information. A reference from the factorization back to `A` crosses the interface. A reference from the sum to `z` stays inside the body of a local definition. Keeping the binder identity on each use lets a reader follow both references even when names are repeated in different scopes. [Architecture and scope, §§1–2, 5](../archive/theorem_dsl_specification.md#5-quantifier-order-scope-and-graph-semantics)

| Clause | Meaning in this example |
|---|---|
| `BIND(q, id, T, body)` | Introduce an object of type `T` within its body. The quantifier `q` determines whether the body must work for all inputs or some witness. |
| `DEF(id, T, term, body)` | Give a determined expression a local name. Substituting the expression for that name in its body recovers its meaning, with renaming where needed to avoid capture. |
| `ASSERT(judgment)` | State a proposition about objects in scope. Its position gives it the role of a hypothesis, a guarantee, or a condition within a nested clause. |
| `COMP(op, children, metadata)` | Combine clauses logically. Here `all` forms a conjunction with a shared pair of witnesses. Other forms include disjunction, implication, equivalence, negation, and the logical constants. |

Clause containment tells us which body or connective owns an occurrence. References tell us which earlier declaration or library symbol it uses. Scope and sequence tell us which choices were available when a binder was entered, even when none of their names occurs in the binder's type. These are different relations. The specification requires acyclic containment and acyclic local declaration dependencies. It gives a typed direction and role to each relation. An implementation that traverses every edge indiscriminately loses that distinction. [Graph relations, §5](../archive/theorem_dsl_specification.md#5-quantifier-order-scope-and-graph-semantics)

For a formal input, the outer split has a reproducible reading. Peel off successive universal binders, implication antecedents, and local definitions in their original order. The first other expression becomes the result root, with its internal scopes intact. For a dependent implication, later terms may refer to its evidence by name. For example, the proof of a bound can occur inside the construction of a bounded index. To recover the statement, start at the result and wrap it with the requirements in reverse order. A theorem starting with an existential can have an empty requirements telescope. Finding an equivalent presentation that a person prefers is a further operation. [Extraction and reconstruction, §6](../archive/theorem_dsl_specification.md#6-surface-language-and-extraction)

## How definitions carry mathematical meaning

Three things that look like definitions on a blackboard ask different things of the language.

- In the example, `z := transpose(Q)*x` names a term already determined by the local context. It introduces no mathematical obligation beyond forming and typing that term.
- `Diagonal(D)` names a reusable predicate. It can expand to the assertion that every off-diagonal entry vanishes. A library entry records its parameters, scope, expansion, and realization in the backend. A person can read the name, inspect its expansion, or change its occurrence in a theorem. A change to the *library definition* instead affects the interpretation of every occurrence using that version.
- “Define $x$ to be the unique minimizer” signals a genuine choice unless the environment supplies a construction with the required properties. With no such construction, the statement must say that a minimizer exists and is unique, or explicitly assume what licenses the construction. Merely binding a name does not obtain either property.

Sam's current scope includes definitions alongside theorem statements. The specification gives local `DEF` a concrete semantics and sketches records for shared concepts and their implementations. Top-level authoring of new library definitions, names, imports, and changes between versions still needs a surface design. Nor does the source establish a rule for importing every dependent Lean package as a familiar mathematical definition. The proposed fallback retains a typed representation and identifies the unresolved exposure. [Definitions and exposure, §4](../archive/theorem_dsl_specification.md#4-structures-refinements-and-definitions) · [Mathematical library, §10](../archive/theorem_dsl_specification.md#10-the-mathematical-library) · [Sam’s module and naming notes](<../archive/Math Statement Language Sam's Design Input and Conversation Overview.md#modules-names-and-definitions>)

## What a Lean export would establish

The proposed compiler resolves names against a versioned library, checks types and scopes, expands registered refinements in place, applies the selected normalization rules, and lowers the resulting statement to Lean. Importing an elaborated Lean statement also needs a typed expression layer for functions, applications, universes, local definitions, projections, and implicit arguments. A proposition that lacks a curated expansion can still carry its full expression. Operators, index bounds, and imported structure instances must resolve before a strict, fully exposed export can be claimed. [Expression layer, §7](../archive/theorem_dsl_specification.md#7-expressive-completeness-and-formal-profiles) · [Compiler, §11](../archive/theorem_dsl_specification.md#11-compiler-design-lean-first)

For the smaller example “the square of a positive real is positive,” the specification proposes `def positiveSquareStmt : Prop := ∀ x : ℝ, x > 0 → x * x > 0` after importing Mathlib. Checking the type of this declaration establishes that the output expresses a proposition. Reading it back tests whether it expresses the *intended* proposition. A proof of its truth would be a further term of type `positiveSquareStmt`. In Sam’s longer-term workflow an LLM could propose a proof for an edited version and Lean could check it against that exact proposition. The statement representation is already valuable before a proof has been found. [Worked export, §11.3](../archive/theorem_dsl_specification.md#113-worked-statement-only-export)

## Boundaries that matter when comparing edits

| Question | Working rule and remaining choice |
|---|---|
| Did the statement merely acquire different binder names? | Compare scoped references under alpha-renaming. Reusing a name for two independent witnesses leaves two binders. |
| Did unfolding a concept or repackaging an input change the interface? | Preserve the original expression and use a registered correspondence with checked side conditions. The scope and coverage of the first mathematical library are open. |
| Do two presentations describe the same admissible inputs and guarantees? | Align inputs and witnesses, then compare their requirements and guarantees in the common environment. A contrapositive can be logically equivalent in a classical profile while presenting a different input to the reader. A stable structural key and a readable presentation answer different questions. |
| Can the same DSL target a second foundation? | Keep the meaning of each backend interpretation explicit. Syntactic representation of first-order set theory and reconstruction of Lean expressions are separate contracts. General portability, complete recognition of mathematical equivalence, and successful proof search are stronger claims. |
| Does this notation work for a person? | The indented blocks above record scope in v0.1. Sam's readable notation, including the inline `where` and separate `suppose`, supplies constraints on a future authoring view. A clause with several inputs must remain legible without appearing under every input it mentions. |

The source proposes tests that can distinguish a useful human-level representation from a faithful but opaque import. Can readers recover which assumptions are required for a witness, including a condition originally bundled into a type? Does moving a universal binder past an existential change the recognized interface? Does a reconstructed Lean expression preserve dependent references? Can an edit identify a precise failed expansion or unavailable symbol? Those are acceptance questions. The source specification proposed these fixtures before implementation. The [prototype and evaluation](../statement_dsl/README.md) now test a subset of the design; common compilation across equivalence classes remains open. [Normalization and equivalence, §§8–9](../archive/theorem_dsl_specification.md#8-normal-forms-and-equivalence-classes) · [Validation plan, §16](../archive/theorem_dsl_specification.md#16-validation-plan-and-implementation-milestones)
