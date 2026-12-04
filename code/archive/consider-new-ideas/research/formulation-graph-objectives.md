# Graph structure, theorem value, and proof-family objectives

Research assessment, 27 November 2026. This develops Sam's hypotheses about pruning proof DAGs, reuse, counterfactual shortcuts, connectedness, and unifying proofs across adjacent specifications. It builds on [the formulation](../vision/my-formulation.md) and [the variation analysis](hypothesis-conclusion-variation.md). It proposes mathematical constraints and objectives, not an implementation.

## The positive recommendation

The most defensible combination is:

1. **A scoped AND/OR graph of checked derivations**, retaining alternative ways to establish a conclusion.
2. **Provenance telling which assumptions support each route**, so hypothesis changes alter availability without destroying the mathematical record.
3. **Shared intermediate lemmas or constructions learned across a fixed family of specifications**, with the cost of the shared abstraction charged.
4. **Task-relative counterfactual evaluation**, measuring what a proposed intermediate result saves compared with the best available alternatives.

This is stronger than minimizing edges or selecting the shortest proof of each theorem independently. It also has substantial prior art. The remaining research question is which shared structures make nearby changes and mathematical ideas understandable to a person.

## 1. Prune routes, not every descendant

Suppose a conclusion \(C\) has two checked routes:
\[
A\land B\Rightarrow C,\qquad D\Rightarrow C.
\]
Suppose a later conclusion \(E\) follows from \(C\land F\).

Write lower-case letters for the availability of the corresponding assumptions. The known support formulas are
\[
\lambda(C)=(a\land b)\lor d,\qquad
\lambda(E)=((a\land b)\lor d)\land f.
\]

After removing \(A\), the first route disappears from the active context, but \(C\) and \(E\) remain available through \(D\), provided \(D,F\) are available. A simple traversal that deletes all descendants of \(A\) is wrong.

Setting \(a=0\) here means that assumption \(A\) is not supplied. It does **not** mean that the mathematical proposition \(A\) is false, nor that \(\neg A\) has been added. The original conditional certificate remains valid and can be reused if its assumptions become available again.

These formulas record **known derivations**. If all recorded routes break, the conclusion becomes unavailable from the current record; it does not become false. A new proof may establish a new supporting route.

This is the organizing role of assumption-based truth maintenance. General provenance frameworks likewise combine alternative derivations by addition and joint dependencies by multiplication; Boolean evaluation gives an availability interpretation. Recursive provenance requires explicit semantics rather than indiscriminately counting every derivation. [De Kleer, ATMS](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf), [Bourgaux et al., KR 2022](https://proceedings.kr.org/2022/10/kr2022-0010-bourgaux-et-al.pdf).

## 2. What the graph must preserve

Each inference should retain:

- Its open typed parameter context and exact conclusion.
- Premises that are required jointly.
- Its substitution/instantiation and any additional applicability conditions.
- A checked certificate for this particular inference.
- The identities of constructions or witnesses shared across its premises.

An AND/OR hypergraph is an appropriate semantic description: AND within one derivation, OR among alternative derivations. A binary graph can encode this by introducing inference nodes, but a bare “depends on” edge loses the distinction.

Hypothesis labels are an index over this structure. They cannot replace scopes, bound variables, type-class requirements, or mathematical interpretation maps. A proof using \(x\ne0\) cannot be reused at another \(x\) merely because the textual hypothesis looks the same. Context-specific equalities must not be globally merged. Colored E-Graphs is a direct precedent for sharing equational work while preserving assumption-specific validity. [Primary paper](https://arxiv.org/html/2305.19203v1).

The broad atlas may contain cycles: \(P\Rightarrow Q\) and \(Q\Rightarrow P\) can both have independent certificates. Individual proof witnesses must still be grounded. The cycle \(P\to Q\to P\), with neither premise supplied, proves neither proposition unconditionally. A least-fixed-point interpretation of positive support propagation starts from actual assumptions and established facts; circular self-support adds nothing.

For non-Boolean provenance, counting all traversals of a cycle can generate infinitely many derivations without adding any mathematical capability. Therefore proof-count multiplicity is not a safe usefulness metric.

## 3. Useful sharing is not the same as a small textual diff

Let the specifications be open judgments \(H_i(x)\Rightarrow C_j(x)\). A useful shared factorization is
\[
H_i(x)\xrightarrow{a_i}M(x)\xrightarrow{b_j}C_j(x).
\]

The intermediate \(M\) is useful when changing a hypothesis requires repairing only an incoming adapter, or changing a conclusion requires another outgoing adapter, while the shared mathematics remains valid. \(M\) can contain a construction and its laws; it need not be a single proposition.

Every adapter is mathematical evidence. Small source edits do not establish their validity. Conversely, a large change to one adapter can preserve the rest of the family, which is meaningful mathematical locality even when the Lean text changes substantially.

A purely formal unification is easy to manufacture. One can put every original theorem into a huge conjunction, then project the desired component. That produces a shared hub without discovering a useful mechanism. Another weak unification is a giant case split that repeats each original proof. The shared node's statement, proof and use overhead must all be counted, and the human still needs to understand its scope.

A genuinely useful \(M\) should explain common behavior across the variations, expose where the variants diverge, and support some uses beyond the exact examples from which it was extracted. Syntax sharing can nominate \(M\); it cannot establish those properties alone.

## 4. “Most connected with the fewest edges” is not invariant

Edge count depends on the level of representation.

- Inlining a lemma replaces a single invocation by its proof body.
- Naming that same body reverses the change.
- Combining many lemmas into one conjunction creates a highly connected hub.
- Splitting one meaningful statement into many named fragments increases apparent reuse.
- Adding harmless reformulations or tautological consumers can inflate degree and frequency.

The mathematics can remain effectively unchanged through all of these operations. Consequently, minimizing raw edge count or maximizing degree cannot by itself select the best organization.

A shortcut usually **adds** a checked edge while making a long route unnecessary to inspect repeatedly. The underlying evidence should remain accessible. Thus “few edges in the whole archive” and “a short useful route through the archive” are different objectives.

This does not make graph heuristics useless. Kaliszyk and Urban's lemma-mining work explicitly studies recursive use counts, dependency counts, statement size, PageRank and graph cuts. Their quality measures include combinations such as use count times dependency size divided by statement size. These are heuristic candidates evaluated for subsequent proving, not definitions of mathematical value. [Author-hosted paper, Sections 5–7](https://ckaliszyk.github.io/d/15/ckju-jsc-lemmas.pdf).

## 5. Charge the abstraction as well as its applications

A principled structural objective is a two-part description of a fixed body of work:
\[
\operatorname{Cost}_{\mathcal B}(\mathcal L,D)
=\operatorname{size}_{\mathcal B}(\mathcal L)
+\operatorname{size}_{\mathcal B,\mathcal L}(D).
\]

Here:

- \(\mathcal B\) is the fixed background library and encoding.
- \(D\) is a fixed family of requested specifications and their certified derivations.
- \(\mathcal L\) is a proposed set of additional shared lemmas/constructions.
- The first term charges their statements, definitions, certificates and necessary dependencies.
- The second term charges the residual proofs and instantiations after reuse, with shared stored material counted consistently.

This guards against one-line wrappers around enormous new helpers. It also permits a somewhat larger reusable theorem to win by simplifying many variants.

Library learning already studies this form of objective: Stitch charges the abstraction itself and the rewritten corpus, while searching for parameterized functions capturing repeated structure. Its demonstrations are in supplied program-synthesis languages; the mathematical adaptation requires binding-aware, type-correct proof transformations and is not supplied by the compression objective alone. [Bowers et al., POPL 2023](https://mlb2251.github.io/stitch.pdf).

For storage, repeated visits to the identical result should not multiply the number of bytes supposedly saved. For interaction cost, expected usage frequencies may appropriately weight the cost of finding, understanding or applying it. Those are different objectives and should not be combined accidentally.

The proposed description objective measures a structural benefit, not the full purpose of the system. Checking cost, sensitivity to edits and human understanding must remain separate observations until there is evidence for a useful way to combine them.

## 6. The counterfactual must permit alternative proofs

Sam's “what if we did not have this result?” is stronger than raw use frequency.

For a candidate lemma \(M\), compare the cost of accomplishing the same fixed tasks with and without its available interface/certificate. Hold the background, specifications, allowed assumptions and measurement definition fixed.

Simply counting descendants of \(M\) is insufficient. They might have equally short alternative proofs. Conversely, a result used only once might replace a very expensive reconstruction or expose an entirely new capability.

The counterfactual must allow the system to seek those alternatives. If it rediscovers an equivalent lemma, charge that derivation and any subsequent reuse once rather than forbidding the mathematics. Removing a proved lemma does not normally remove the truths it establishes from the deductive closure of the underlying foundations; it changes the work required to access and organize them.

There are at least three different counterfactual measurements:

1. **Representation savings:** how much shorter is the best found certified family representation with the shared result?
2. **Construction/search savings:** how much work does a fixed-budget search avoid when the result is already available?
3. **Human-use savings:** what reconstruction or prerequisite understanding can a person avoid while still making valid changes?

The first two can suggest useful abstractions, but do not establish the third. If proof production is cheap, the third becomes especially important.

Any practical estimate uses the best alternatives found within stated effort, not an oracle for the globally shortest proof or every possible insight. If a model can create its own evaluation workload, it can inflate a lemma's value by generating many nearly identical consumers. Use an independently specified collection of tasks or future variations, and distinguish historical reuse from predicted future usefulness.

## 7. A positive objective for automatic proof organization

I would investigate **family-level abstraction discovery driven by variation**:

1. Retain checked proofs for several adjacent specifications.
2. Determine which proof interfaces survive each edit and which fail.
3. Propose a shared intermediate statement or construction explaining the stable work.
4. Prove the incoming/outgoing adapters, including any generalized assumptions.
5. Re-express the family through that intermediate object and account for its full cost.
6. Check whether it supports additional independently chosen variations and makes the failure boundaries easier to understand.

The important search output is a common mathematical mechanism with explicit validity conditions, not necessarily the globally shortest proof or maximally shared syntax.

This gives Sam's intuition a concrete positive form: **prefer a library of mechanisms that makes a neighborhood of specifications inexpensive to express, verify, change and understand.** The data structure records the evidence; the generation objective seeks the mechanisms.

The corresponding research deliverables are not only compression percentages. They include which hypothesis changes can reuse an argument, which alternative proof routes exist, which new constructions become available, and whether a reader can identify the mathematical reason a change succeeds or fails.

## 8. Preserve alternatives even when a support index can prune them

Suppose one proof establishes \(C\) under \(A\), and another under \(A\land B\). The latter support is redundant for answering whether \(C\) is currently available when \(A\) holds. It may nevertheless contain a constructive witness, sharper bound, or explanatory route absent from the former.

Pruning the availability index should not erase that derivation. A small portfolio of useful proofs can be more valuable than a single canonical proof. What constitutes a sufficiently useful portfolio remains an optimization question, but the logical distinction is already clear.

Likewise, adding assumptions or weakening conclusions yields easy variants through proof transport. These variants should not count as independent discoveries merely because the graph contains more theorem nodes.

## 9. What is settled versus open

**Established or directly justified:** conjunctive premises and alternative derivations require AND/OR semantics; support propagation can reuse checked evidence; deleting an assumption removes availability, not truth; shared abstractions must be charged; graph counts are sensitive to naming/inlining; counterfactual reuse must account for alternative routes; and individual proof grounding must be preserved even in a cyclic atlas.

**Promising research choice:** optimize the organization of related specifications together, using measured marginal reuse and charged library compression to nominate shared mechanisms, while preserving meaningful proof alternatives.

**Not established:** that these objectives automatically select humanly illuminating concepts, that one scalar theorem-value measure is adequate, that the resulting atlas stays navigable at arbitrary scale, or that sparse/highly connected graphs achieve Sam's goals.

No implementation or model experiment was run. Primary research was consulted for ATMS, conditional equality sharing, provenance, lemma mining and library learning. The recommendations above are assessment, not additions to Sam's own formulation.
