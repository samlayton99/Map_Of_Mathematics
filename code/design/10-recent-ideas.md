# 10. What changes when a theorem is edited?

Supporting design note. Read [The best idea so far](best-so-far.md) for the consolidated decisions, including the later separation of author presentation from common mathematical compilation.

This note continues the nine documents from *Consider New Ideas*. The first formulation asked what conclusions follow from a context and what hypotheses support a chosen conclusion. Sam’s later correction changes what an answer to either question looks like. A candidate can introduce objects, make constructions using them, and return a witness with several properties. The answer must carry those dependencies. A list of sentences alone cannot tell us which choices may depend on which earlier choices. The new theorem DSL gives this idea a working representation. [Sam’s follow-up messages](../archive/consider-new-ideas/recent-chat-excerpts.md) · [Source chat’s account of the revisions](../archive/consider-new-ideas/source-chat-handoff.md) · [DSL §§1–6](../archive/theorem_dsl_specification.md)

## A conclusion worth holding fixed

Take a square real matrix A and a vector b of the matching dimension. Ask for **exactly one solution to Ax = b**. The result introduces a witness x, asserts that x solves the equation, and says that every other solution y equals that same x. Both occurrences refer to one witness. To hold the result fixed across hypotheses, we must also preserve what A and b denote and where x and y are bound. This is the worked serialization in §17 of the DSL. [Original graph and reconstruction](../archive/theorem_dsl_specification.md)

One sufficient hypothesis is that the determinant of A is nonzero. Remove that single assertion while keeping all the declarations and the result. The new statement is still well formed. For A the two-by-two zero matrix and b zero, every vector solves the equation. Existence holds on this input and uniqueness fails. Keeping A zero and choosing a nonzero b instead makes existence fail. A useful diff tells the reader *which part of the guarantee* each input defeats. These are mathematical examples worked here, without a DSL or Lean execution.

Now keep the result fixed and ask for other supporting contexts. “A is diagonal with all diagonal entries nonzero” is an alternative with more structure. “A is symmetric” is insufficient, as the same zero-matrix example shows. “A is invertible” over the reals can express the original condition differently. Whether its graph should appear as a new answer, a linked equivalent, or a different presentation depends on the user’s question and the available equivalence evidence. A result list that merely counts three changed strings loses all three distinctions.

Finally, hold A and b fixed as parameters, require only that b lies in the image of A, and ask for **a** solution. Existence now follows from the definition of image. The at-most-one component would also need control of the kernel. This variation changes both a requirement and a result clause. It explains something a token diff misses about the original determinant condition. For square matrices it supplies both the range and kernel facts used by the two parts of the guarantee. This kind of explanation is what the later proof work should help recover.

## Three queries and four edits

Sam dropped the unbounded both-loose query from the earlier sixteen-cell table. The three remaining modes each have an anchor. When both sides are fixed, the answer concerns one exact claim. When a side is loose, each returned item is a whole admissible context or result graph. The rows below carry the chat’s **proposed** loose-side convention through the DSL. Sam asked whether adding to a loose side should filter candidates. The convention and its subtraction rule remain open. [Sam’s question](../archive/consider-new-ideas/recent-chat-excerpts.md) · [Earlier sixteen-case analysis](../archive/consider-new-ideas/research/formulation-edit-semantics.md)

| Query | Add a hypothesis | Remove a hypothesis | Add a conclusion | Remove a conclusion |
|---|---|---|---|---|
| Fixed hypotheses, loose conclusions | More consequences may follow. | Some consequences may cease to follow. | Require a matching clause in the candidate result. | Lift that matching requirement. |
| Both fixed | An existing proof carries to the stronger context. | Check whether the result still follows without it. | Establish the added obligation with the same witnesses where required. | Project the retained obligations from the old result. |
| Loose hypotheses, fixed conclusion | Require a matching clause in candidate contexts. | Lift that matching requirement. | Sufficient contexts must now support both obligations. | More contexts may suffice for the remaining obligations. |

The logical directions in the table assume a common background, unchanged bindings and well-scoped edits that add or remove conjunctive assumptions or obligations. They describe the full space under those conditions. A ranked search may return fewer suggestions even when the logical space grows. Deleting the declaration of A would leave Ax = b ill scoped. Deleting an alternative under a disjunction strengthens it. Moving a witness outside a universal binder can demand one choice that works for everyone. Each needs a different description from removing a conjunct.

On a loose side, “show contexts that contain symmetry,” “stop requiring symmetry,” “exclude contexts that mention symmetry,” and “delete symmetry from each candidate and recheck it” are four different requests. An invertible diagonal matrix already satisfies symmetry, even if its context never says so explicitly. A match against an explicit clause and a match against a property implied by the context can therefore return different answers. Sam has left the matching policy open.

With both sides fixed, Sam wants proven, disproven or unknown. A checked proof supports the first answer. A checked refutation or certified counterexample to the exact claim supports the second. An unsuccessful proof search supports only a report of what was tried. Ill-scoped graphs and missing backend realizations need diagnostics before this three-way question can even be asked.

## What should count as a graph difference?

Sam proposed using DAG differences to surface the most relevant variations. The following distinctions are editorial proposals for making that question testable.

| What the reader asks | What could answer it |
|---|---|
| Did the wording change? | A source comparison can show a renamed parameter or a different ordering of independent clauses. |
| Did the requirements or guarantees change shape? | Compare scoped constructors, binder references, operands, evidence links and the active library profile. Record which clause and which occurrences changed. |
| Did the mathematics change? | A checked implication, equivalence or separating example can establish how the two claims relate. Structural difference by itself leaves this question open. |
| Is the difference worth showing? | Link the edit to the user’s selected goal. Losing uniqueness while retaining existence speaks directly to a user choosing assumptions for a solver. Rewriting the determinant condition may matter to a user looking for a better surface formulation. |

Reverse search also needs a stated range. Allowing the result itself as a hypothesis always yields a sufficient context. Allowing inconsistent assumptions makes every result follow in the intended classical examples. Restricting candidate concepts and reporting whether a proposed assumption participates in a recorded argument make these cases visible. A proof that uses an assumption establishes one route through it. Another proof might bypass it. [Assessment of reverse search](../archive/consider-new-ideas/research/my-formulation-assessment.md) · [Relevance and known routes](../archive/consider-new-ideas/research/formulation-graph-objectives.md)

## Blocks on screen, sharing in storage

Sam proposed Python-style blocks for displaying the two DAGs. The linear-system example explains what indentation buys. Indent the uniqueness condition inside the body of “there exists x,” and it is clear which x must equal every other solution. Inside that block the equation still refers back to A and b, both introduced in the context. Indentation shows containment, while resolved names show the other dependencies. The DSL’s own examples already use blocks. The open design question is how much of its explicit notation can disappear while a mathematician can still reconstruct the scopes. [Surface-language discussion](design-history.md)

Sam also proposed investigating **hash-consing**, storing one representative of a repeated structural node and reusing references to it. Many theorem variants could share the expression Ax and most of a result graph. Two expressions printed as x may belong to different binders. Sharing must respect binding and the meaning of imported symbols, and editing a shared term in one variant must preserve the others. Stable source locations still belong to individual occurrences. Before choosing storage, ask whether two variants with a common result can share that result while reporting the right origin for each displayed clause. A shared node alone gives no certificate that two mathematically equivalent formulations belong together. [DSL §§8–9, 17](../archive/theorem_dsl_specification.md)

## Where definitions and proofs touch

Sam distinguished the two statement DAGs, the internal structure of a future proof, definition dependencies down toward primitives, and uses of earlier theorems by later ones. The boundary matters even during statement design. An expression denoting a chosen object can depend on evidence that such an object exists. A definition with an evidence parameter must preserve that reference when lowered. A bare existence assertion supplies neither a named choice nor a portable construction. Whether a particular backend can realize the construction is a separate obligation.

The chat asks to revisit the “4 primitives of a formal language” without naming them in that turn. The supplied foundations notes describe symbols, grammar, inference rules and axioms as four ingredients of a formal system. The DSL separately names BIND, DEF, ASSERT and COMP as four clause constructors. A language designer needs both levels of description. The available wording leaves the precise earlier reference uncertain. [Foundations discussion](../archive/Your%20input%20and%20our%20conversation%20formal%20systems%2C%20ZFC%2C%20and%20Lean.md) · [Source chat reply](../archive/consider-new-ideas/source-chat-handoff.md)

The current brief settles the order of work. First represent theorems and definitions, make changes to their clauses legible, and give the statements a Lean interpretation. Later, an LLM can propose neighboring claims and attempt proofs or recover reusable reasoning from existing proofs. Checked evidence can then explain why an edit preserves a result or breaks one known argument. The choice of proof-term representation, graph store, ranking rule, and final human syntax remains open. Later discussion settled mathematical equivalence as the compilation criterion and required a common representative within each supported equivalence class; class membership and representative selection still need specification.
