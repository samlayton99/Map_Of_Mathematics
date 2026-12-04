# What survived the mathlib round trip

**30,797 real theorem statements passed, with zero changes to the reconstructed Lean expressions.** The graph preserved binder names and annotations, not just logical equivalence. The most consequential limitation appeared in theorem exposure. For example, the pinned mathlib spectral theorem states an equality using a previously constructed eigenbasis. Faithfully importing that equality produces an atomic target. A reader who wants to vary the orthogonality guarantee still needs a separate, justified presentation of the result.

## Population and checks

The run used Lean 4.33.0 and mathlib revision `db584cd6d46c92f209a44c0f1c829460d327499d`. The population comprised 276,024 theorem declarations in modules under `Mathlib`, excluding internal and numerical names. A deterministic name hash selected 30,766 of them without looking at their statements. We also selected 36 familiar declarations explicitly, including five that were already sampled. The resulting 30,797 declarations spanned 5,940 distinct modules. Some public generated lemmas are part of this population. The cases are real library declarations, not 30,797 independent mathematical disciplines or reader judgments.

For each declaration the runner extracted its graph, compiled that graph to a fresh Lean expression and asked the kernel to check that expression. It verified that the expression has type `Prop`, compared it to the input by definitional equality, and independently counted outer universal, implication and local-definition frames on the raw expression. All 30,797 also passed the stronger `Expr.equal` comparison, which includes binder names and annotations. All 36 familiar declarations had the expected target-root tag. Thirteen of them had additional checks on a nested quantifier pattern, a scoped premise, or the head of a named atomic target. No theorem proof was needed for these tests.

## How much structure was visible?

| Target root | Number of statements |
|---|---:|
| Atomic judgment | 26,056 |
| Iff | 3,781 |
| Existential | 581 |
| Negation | 156 |
| Conjunction | 131 |
| Disjunction | 88 |
| False | 4 |

The 84.6% atomic rate measures the shape of the target after stripping the maximal outer prefix. An equality between two elaborate mathematical terms still has an atomic proposition root. In particular, 15,984 targets were equalities. Other atomic targets included 194 applications of `Function.Injective`, 173 of `Filter.Tendsto` and 143 of `Continuous`. All their typed arguments are preserved. Changing a bound inside the definition of one of these predicates would require an expansion with its proper scopes and reconstruction rule.

Across the **whole interface**, including premises and nested targets, 1,146 cases had an explicit existential binder. There were 24,434 cases with at least one instance-implicit binder, and 670 with a binder whose domain directly applied `Fin` or `Subtype`. These are syntactic counts. The latter misses domains hidden under aliases or coercions and does not measure how many refinements admit a correct expansion. An instance binder can carry data, laws, or both.

## Cases that separate fidelity from exposure

| Actual library statement | Observed result and implication |
|---|---|
| Fixed point of a contraction | A single witness owns three guarantees. It is a fixed point, its iterates converge to it, and an error bound holds for every iteration index. The last universal stays local. The source version uses an extended metric and an explicit finiteness hypothesis on the initial displacement. |
| Geometric Hahn–Banach separation | Two existential witnesses, a functional and a threshold, govern two separately quantified comparisons. Membership in each set remains an antecedent inside that comparison. A flat set of outputs would lose which choices are shared. |
| Hahn–Banach extension with the same norm | One extension is the witness for agreement on the subspace and equality of norms. Agreement is quantified over the subspace, inside the first conjunct. |
| Tensor product lift uniqueness | The last premise is one universally quantified statement about all pairs of factors. The result is equality of two linear maps. Its two universals stayed inside that single premise. |
| Intermediate value theorem on a closed interval | The target says the interval between the endpoint values is contained in the image of the source interval. Lean encodes the subset relation here using `LE.le`. The familiar “there exists a point” formulation is mathematically available through the meaning of image and containment. Obtaining it from the declaration requires an interpretation of those concepts. |
| Spectral theorem for Hermitian matrices | The target is equality between the matrix and the conjugation of a diagonal matrix by a constructed unitary. A second named theorem about a nonzero Hermitian matrix has an explicit eigenvector existence target. These are different formal interfaces within the same subject. |
| Dominated convergence and Heine–Cantor | The target heads are `Filter.Tendsto` and `UniformContinuous`. Measurability and domination occur as separate hypotheses in the dominated convergence example. An epsilon–delta editor would require an appropriate library characterization. |
| Existence of Sylow subgroups and unique existence | `Sylow.nonempty` returns `Nonempty`; `existsUnique_eq` returns `ExistsUnique`. Both are atomic under the unexpanded core profile. A user editing uniqueness would need to see the shared witness and quantifier scopes hidden by the latter declaration. |

These observations identify where to test library expansions first. An equality can be the precise editable output desired by a user. A named predicate can also contain exactly the mathematical choice the user wants to vary. The sample establishes structural fidelity under the tested Lean profile. It provides no estimate of the fraction of claims that a human could already vary at the desired level of abstraction.

Three explicit interpretation rules subsequently made these limitations testable on actual declarations. They expose the IVT, unique existence, and nonemptiness. [Library views and checked results](mathlib-views.md)

## Reproduction

From the repository root run:

```sh
python3 code/statement_dsl/evaluation/run_corpus.py
```

The command builds the core, uses the pinned compiled mathlib cache from `map/corpusenv/mathlib`, and rewrites [the aggregate and named-case results](mathlib-results.json). A different local mathlib checkout can be supplied with `--mathlib PATH`. Supply `--retain-rows PATH` to retain every attempted declaration, or `--modulus 1` to run the whole eligible population. The report includes the toolchain, mathlib revision, hash of the sorted case-name list, exact failures, atomic heads and the individual checks. The [Lean harness](../Corpus.lean) contains the complete list of named cases.
