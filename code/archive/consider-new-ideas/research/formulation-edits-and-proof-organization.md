# Editing mathematical specifications and organizing their proofs

27 November 2026. Assistant analysis of [Sam's additional thoughts](../vision/my-formulation-additions.md), read against [his full intuition record](../vision/sam-intuitions.md) and [initial formulation](../vision/my-formulation.md).

The additions sharpen the research question: can changing hypotheses and conclusions create enough pressure to discover a useful organization of the arguments between them? The advance in this formulation is to judge a proof partly by how it helps explain and support neighboring mathematical questions.

Some of the mechanics have exact answers. The proposed measures of usefulness do not yet. Below, established logical rules, existing research, and my proposed objectives are distinguished. This is analysis, not an implementation or a new experiment.

## 1. The mathematical object and the four modes

Let \(x\) denote the objects under discussion, with their types and definitions. Let \(H(x)\) be the hypotheses and \(C(x)\) the conclusions. The specification is
\[
\forall x,\quad H(x)\Rightarrow C(x).
\]

A hypothesis bundle means its statements hold together. A conclusion bundle means all its statements are requested together. A ranked list of bundles contains alternative answers to the query, not a demand that every listed bundle be selected.

A proof connects a specification's two sides, but there need not be a unique output bundle or proof. “Function” is a useful analogy for supplying inputs and receiving outputs. The full mathematical structure is a relation among specifications, with multiple certified routes and possibly constructed objects.

| Hypotheses | Conclusions | What the system is being asked to do |
| --- | --- | --- |
| Fixed | Fixed | Establish or refute this exact specification, or report unresolved verification. |
| Fixed | Open | Find and rank conclusions supported by this situation. |
| Open | Fixed | Find and rank admissible situations supporting this result. |
| Open | Open | Explore related specifications and tradeoffs while keeping a stated aim or region of interest. |

“Open” is permission to propose changes, not permission to quietly redefine success. Even both-open exploration needs some direction; otherwise arbitrary tautologies and contradictory premises trivially populate it.

**Fixed constrains the agent, not the human.** Sam can edit a fixed hypothesis set; the new query then holds the revised set fixed. An agent cannot add an assumption to that query and report that the original question was proved.

Within each side, individual statements, objects, or requirements can also be protected. These four modes describe the coarse cases.

## 2. The literal full cross: sixteen cells

In this table the edit is explicitly requested by the human. All sixteen cells are meaningful. The fixed/open flags say what further changes the agent may propose after honoring that edit.

Here \(H'\) and \(C'\) mean the edited bundles. Reuse statements assume an existing proof of the original \(H\Rightarrow C\).

| Mode after the explicit edit | Add hypothesis | Remove hypothesis | Add conclusion | Remove conclusion |
| --- | --- | --- | --- | --- |
| **H fixed, C fixed** | Check the exact \(H'\Rightarrow C\); the old proof applies. | Check the exact \(H'\Rightarrow C\); seek a surviving proof, repair, or counterexample. | Check the exact \(H\Rightarrow C'\); retain old results and establish the addition. | Check the exact \(H\Rightarrow C'\); project the old result. |
| **H fixed, C open** | Hold \(H'\) fixed; rank what the extra condition makes available. | Hold \(H'\) fixed; rank surviving conclusions and proposed replacements. | Hold H fixed; establish the requested addition and explore related outputs. Do not silently drop the request. | Hold H fixed; explore the reduced output target. An omitted output may still be an internal lemma. |
| **H open, C fixed** | Hold C fixed; honor the added condition and explore explicitly proposed supporting contexts around it. | Hold C fixed; honor removal and search for support that does not simply reinstate it. | Hold \(C'\) fixed; find hypothesis bundles supporting the whole stronger target. | Hold \(C'\) fixed; find weaker or alternative hypotheses for the reduced target. |
| **H open, C open** | Explore what the added condition buys and what other tradeoffs it permits. | Explore what survives without the condition and which explicit compensations are useful. | Explore supporting conditions and related output packages around the added requirement. | Explore simpler assumptions and related outputs around the reduced requirement. |

An open-side proposal may recommend reversing an edit, but must label that as a different proposal. It cannot count as satisfying the edit. In particular, removing an assumption is not meaningfully honored by inserting a renamed equivalent without saying so.

There are only **eight basic mathematical edit patterns** because, once a deliberate edit is specified, the key remaining distinction is whether the opposite side may adapt:

| Deliberate edit | Opposite side fixed | Opposite side open |
| --- | --- | --- |
| **Add hypothesis** | Existing conclusions remain proved. Inspect consistency, redundancy, or a better argument. | Find additional or sharper conclusions enabled by the stronger situation. |
| **Remove hypothesis** | Generalize the same result: reuse, repair, refute, or leave unresolved. | Find what survives and which weaker or different conclusions can replace lost guarantees. |
| **Add conclusion** | Establish the extra requirement from the same hypotheses. | Find supporting hypotheses for the stronger requested package. |
| **Remove conclusion** | Retained outputs remain proved; their derivation may simplify. | Find which assumptions can now be relaxed or replaced. |

The sixteen-cell table describes control; the eight-cell table describes the principal mathematical questions. They are compatible counts, not competing language designs.

## 3. What is easy, and what actually follows

For these rules, adding a statement means adding a conjunct. Removing one means withdrawing that requirement, not asserting its negation. Types and object identities remain unchanged.

| Edit | Effect on a known proof | Effect on a known counterexample |
| --- | --- | --- |
| Add a hypothesis | Old proof still works. | Must check that the example satisfies the new hypothesis. |
| Remove a hypothesis | Need a route that no longer relies on assuming it. | Old counterexample still works. |
| Add a conclusion | Need evidence for the added requirement. | Old counterexample still works. |
| Remove a conclusion | Old proof supplies the retained part. | Must check that some retained requirement still fails. |

Thus adding a hypothesis and removing a conclusion are the two operations guaranteed to preserve a proof. Sam's proposed “easy” operations have a different sense:

- **Removing a hypothesis** can be mechanically cheap when sufficient alternative proofs are already recorded. It can be mathematically very hard when the missing route has not been discovered.
- **Adding a conclusion** can be organized as an extra proof obligation. The obligation itself may be arbitrarily difficult.

These distinctions support the proposal. They identify where the organization can do reliable work immediately and where enrichment is still needed.

If both sides change, adding hypotheses while removing conclusions preserves a proof. Removing hypotheses while adding conclusions preserves a counterexample. Adding on both sides or removing on both sides has no uniform answer.

For a fixed universe of candidate statements, weakening hypotheses can only reduce logical consequences. For a fixed universe of candidate hypothesis bundles, strengthening the requested conclusions can only reduce the sufficient bundles. This supplies a genuine order to navigate.

**Ranked displays need not shrink monotonically.** Previously hidden results can enter a top-ten list after higher-ranked results disappear. New proof search can also reveal old truths that were not previously recorded. Keep mathematical entailment, recorded evidence, and current ranking separate.

## 4. The proof graph: keep alternatives and joint requirements

Sam's pruning proposal has a precise realization. A proof step can need several premises jointly; a claim can have several alternative proofs. Represent both:

- An **AND** connection means every listed premise is needed for this step.
- An **OR** choice means any certified route suffices for the claim.

For example, suppose the recorded routes establish C from A and B together, or alternatively from D alone. Its known support is
\[
(A\land B)\lor D.
\]
This expression describes which available assumptions supply recorded proofs. It is not a new definition of C or a claim that these are all mathematically possible proofs.

Withdrawing assumed A disables the first route. It does not disable C if D is available. If neither route is supported, C becomes unsupported by the recorded evidence. It does not become false.

There is a further distinction: **withdrawing A as an assumption does not prohibit proving A.** If the remaining assumptions establish A, a checked replacement proof of A can restore the route. The system should invalidate the missing assumed evidence, not forbid every internal occurrence of the proposition.

This kind of context-indexed reuse has a direct predecessor in assumption-based truth maintenance. It records alternative supporting assumption sets and uses them across hypothetical contexts. That provides machinery for availability, not a complete account of humanly useful mathematical organization. [De Kleer, 1986](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf).

There are two scales:

1. A particular checked proof has a well-founded derivation.
2. The atlas can contain separately proved implications in both directions, equivalences, alternative arguments, and links between representations.

The second need not be a DAG. A and B can imply one another without either being available in the current context. Cycles must never create evidence from nothing. Keep the proof certificates and the larger navigational network distinct.

Filtering should create a view of the stored mathematics, not delete historical proofs. Restoring an assumption should recover its recorded consequences without rebuilding them.

## 5. Your relevance proposal needs one important adjustment

The useful question is:

> What mathematical capability did these hypotheses, or this particular edit, add?

A background fact can be de-emphasized in that view. But this should not make it disappear from the library or from searches where it is useful.

There are three different tests:

| Test | What it can establish |
| --- | --- |
| A known proof of C uses H | This route used H. It might have used H unnecessarily. |
| A checked proof establishes C without H | C is already available without that hypothesis bundle. |
| A checked counterexample satisfies the remaining hypotheses but violates C | The proposed weakened theorem is false. |

Failing to find the second kind of proof does not establish necessity.

Also, excluding whole bundles provable without H does **not** by itself remove the redundancy in
\[
C\land(1=1).
\]
If C requires H, the entire bundle may require H too. The redundant conjunct survives the whole-bundle test.

Instead, the system can recognize that \(C\land(1=1)\) and C have the same content, with checked evidence, and avoid showing them as two discoveries. Known componentwise redundancies should be collapsed in the “what changed?” view. Useful names and alternate presentations can remain accessible.

This redundancy check must use the declared background and the retained outputs, rather than indiscriminately using H. Because H proves every accepted conclusion, using H could make every output look equivalent to “true” and destroy the distinction we wanted to preserve.

The background also needs a visible scope. If choosing a group supplies its structure through a type-class parameter, those structural commitments still belong to the selected mathematical situation. Their syntactic location must not make their consequences appear unrelated to the user's choice.

Requiring every supplied hypothesis to be necessary would also be too restrictive. A result using only two of five assumptions may be an important discovery: it reveals a generalization. And forcing a proof to mention every assumption is easily gamed with useless detours.

I would therefore separate:

- **Available:** checked support exists in this situation.
- **Already available:** checked support exists in the comparison situation too.
- **Newly supported by our current evidence:** support was found here but not in that comparison; necessity remains unknown.
- **Fails in the comparison situation:** there is checked refuting evidence.

These are evidence descriptions, not a final ranking algorithm. They make the proposed relevance heuristic honest without giving up its purpose. The system should also suppress copies of assumptions masquerading as discoveries and avoid treating known inconsistent contexts as useful sources of unlimited consequences.

## 6. Which graph should be optimized?

The proposed reuse and shortcut measures are promising signals, but “fewest edges and greatest connectivity” cannot be the objective by itself.

An enormous conjunction of the whole library can become a hub from which every result is one projection away. That makes a graph look well connected while making the human interface worse. Inlining lemmas changes edge counts without changing mathematical content. Splitting one theorem into many names can inflate reuse.

These are not merely hypothetical objections. Kaliszyk and Urban's lemma-mining work evaluates dependency counts, reuse counts, statement size, PageRank, and graph-cut criteria. It explicitly discusses the tendency of raw PageRank to favor large conjunctions. The measured outcome is theorem-proving utility, which is narrower than Sam's human-navigation objective. [Learning-assisted Theorem Proving with Millions of Lemmas, §5](https://ckaliszyk.github.io/d/15/ckju-jsc-lemmas.pdf).

The better counterfactual is:

> Without this reusable result or mechanism, how much more work would be needed to represent, obtain, explain, or modify a fixed collection of mathematical results?

Removing a proved lemma normally does not remove logical truths: its proof can be inlined. What is lost may be compression, a useful boundary, search efficiency, or an understandable connection. An independently assumed axiom is different; deleting it can change the theory.

A fixed comparison collection matters. Otherwise a system can manufacture thousands of trivial variants and then congratulate itself for reusing their common lemma.

A preliminary compression objective could be
\[
\operatorname{size}(\text{shared library})
+\sum_i\operatorname{size}(\text{proof of specification }i
\mid\text{shared library}).
\]

All new helper definitions and proofs must be charged somewhere. The encoding and background library must be specified. Charging both the library and the programs using it has precedent in library learning, including Stitch; applying that pressure to mathematical variation and human use is a further proposal. [Stitch, POPL 2023](https://mlb2251.github.io/stitch.pdf). This is a candidate accounting rule, not a measure of mathematical importance.

It should sit beside separate measures:

| Property | What we would want evidence of |
| --- | --- |
| Reuse | Shared mathematics serves genuinely distinct, relevant tasks. |
| Stability under edits | A changed assumption requires changing a small mathematical interface, rather than independently reconstructing every proof. |
| Explanatory usefulness | A person can anticipate which conclusions survive a change and why. |
| Construction access | Useful objects, algorithms, and modification laws remain usable. |
| Representation cost | The full family is compact without hiding costs in giant helpers. |
| Formal cost | Checking time, term size, and dependency burden remain reasonable. |
| Discovery value | A proposed connection or mechanism opens a productive next question, even before it is frequently reused. |

There is no reason to assume all these measures have one optimum. Keep a small selection of valuable proof routes. Rank them relative to what the person is trying to do.

The sprawling-case-proof intuition also needs a qualification. Literal unending enumeration is not a finite Lean proof; induction or a uniform argument over infinitely many cases is often precisely the valuable mechanism. Finite exhaustive proofs can be useful too. The concern is whether the representation hides common structure and makes variations opaque, not whether case analysis occurred.

## 7. The most promising organizing pressure is variation

The part I find most consequential is Sam's proposal that a good proof organizes nearby hypotheses and conclusions together.

Suppose different conditions \(H_1,H_2,\ldots\) establish a common property or construction M, and M supports several results \(C_1,C_2,\ldots\):
\[
H_i\xrightarrow{a_i}M\xrightarrow{b_j}C_j.
\]
The arrows are checked mathematical arguments, with compatible objects and parameters.

This organization lets a person ask:

- Does my changed situation still provide M?
- Can another condition supply M instead?
- Which further conclusions does M support?
- Is M stronger than what my desired conclusion actually needs?

The machine can work below those boundaries while the person changes the mathematical situation above them. If M is understandable and useful, it becomes a unit of higher-level mathematical thought.

The optimization should therefore operate over **a family of specifications and its shared explanations**, rather than independently minimizing every proof. A slightly longer individual proof may expose the common M and make the whole family much easier to understand and modify.

This is related to existing work, not an established new technique. REFACTOR learns to extract reusable theorems from formal proofs and uses them to refactor a proof library. Its results support investigating learned proof boundaries; they do not demonstrate a human atlas or solve selection of the right M. [ICLR 2024 paper](https://proceedings.iclr.cc/paper_files/paper/2024/hash/b21ae5a5df83632324b61b595ab653b9-Abstract-Conference.html).

The additional research hypothesis here is that **deliberate mathematical variations can help select the boundaries worth exposing**. A repeated obligation across varied proofs is evidence for a candidate common mechanism. We can propose that mechanism, prove the factorization, and inspect whether it actually helps a person reason about changes.

There may be several useful mechanisms, no single common factorization, or a better representation that requires new mathematics. A giant conjunction called M does not count as success just because the arrows can be drawn.

Nor is literal sharing of Lean text sufficient. Two proofs can implement the same idea differently; identical text can occur in unrelated explanations. Bound variables, definitions, substitutions, and context matter.

This gives the atlas a more definite organizing role. A specification can be found through its supplied conditions, desired conclusions, known alternative supports, or the intermediate mechanisms used by its proofs. Checked implications and substitutions connect variants; shared mechanisms connect families. These are overlapping relationships, so a single nested tree need not be the underlying truth. Several navigable views can be generated from the same certified structure. Deciding which views and mechanisms make unfamiliar mathematics predictable to navigate remains research.

## 8. Preserve constructions and the identity of choices

The four edits remain domain-general only if their underlying contexts can express mathematical objects and their relationships.

Adding a new object, changing a type, or altering a definition is not always an ordinary conjunct edit. It can change what the remaining statements even mean. The system needs checked substitutions or translations, not just labels in a set.

In particular,
\[
(\exists z\,P(z))\land(\exists z\,Q(z))
\quad\text{does not imply}\quad
\exists z\,(P(z)\land Q(z)).
\]

Adding a requirement about **the construction already chosen** can force us to revisit that construction. It is not always an independent proof that can be appended in parallel.

This preserves the earlier intuition about agency. Keeping the original urn draw, preserving a patch throughout an origami motion, or making one map satisfy two laws are mathematical commitments. A different witness with the right final theorem may violate the requested operation.

Similarly, removing a desired output need not remove that statement from the proof. It might still be an intermediate fact needed for the retained result.

## 9. Understanding verification is valuable social evidence

I agree with retaining human judgments of clarity separately from formal correctness. They answer different questions.

A useful attestation could identify:

- The exact statement, proof route, and explanation revision reviewed.
- The prerequisites the reader relied on.
- Which mechanism the reader understood.
- What the reader could subsequently do: explain a dependency, predict an edit's effect, or apply the result to another problem.
- Where the explanation remained unclear.

These are proposed ways to make the evidence more informative than an undifferentiated “understood” vote. Understanding is relative to a reader and a task; an attestation is not a second mathematical truth certificate.

The explanation must also be linked to the actual argument. A readable PDF could establish the same theorem by a different route, in which case it need not explain the Lean proof's dependencies. That alternative may be valuable, but should be identified.

A blockchain-like record could preserve public provenance or support an incentive scheme. Proofgold is a direct precedent for publishing formal theories, definitions, conjectures, and proofs with blockchain records. Its existence does not establish an understanding-verification mechanism. [Proofgold, FMBC 2022](https://drops.dagstuhl.de/storage/01oasics/oasics-vol105-fmbc2022/OASIcs.FMBC.2022.4/OASIcs.FMBC.2022.4.pdf). Whether decentralization is useful remains separate from the mathematical representation; it would not itself establish comprehension or alignment between prose and proof.

I would also question making a separately human-written PDF mandatory for every low-level Lean proof. That could recreate the human bottleneck in a future of cheap proofs. A possible alternative is a maintained, human-reviewable explanation of each exposed mechanism or proof family, with precise links to lower-level evidence and optional deeper reviews. This is my proposal, not a change to Sam's recorded idea.

## 10. What has become clearer, and what has not

The interaction rules, direction of proof reuse, and distinction between joint premises and alternative proofs are now precise enough to guide a representation. They work across domains.

The new proposal also gives proof insight a more definite job: explain why a contemplated change does or does not preserve a mechanism, and what other changes that suggests. A proof summary alone is not enough.

The remaining research question is whether suitable generation, comparison, and refactoring objectives cause useful mathematical mechanisms to emerge and persist. Graph statistics can guide attention. They cannot by themselves certify expressiveness, insight, or usefulness.

The three North Stars remain the checks: access to group theory, understanding the actual origami argument, and reorganizing a real sprawling formal development. This analysis does not claim to have passed them.

The strongest next formulation of the research aim is:

> Organize cheap proofs so that a person can change a mathematical specification, understand the consequences through a small number of meaningful mechanisms, and use those mechanisms to formulate the next question.

The proof graph is the evidence underneath that activity. The shared mechanisms and their variation laws are candidates for the mathematical language the person actually uses.

## Supporting investigations

- [Independent edit-semantics analysis](formulation-edit-semantics.md).
- [Graph objectives and proof-family organization](formulation-graph-objectives.md).
- [Targeted research precedents for ranking and review](formulation-ranking-precedents.md).
- [Earlier eight-way analysis and proof transport](hypothesis-conclusion-variation.md).

These reports assess the proposal; they do not add decisions to Sam's formulation.
