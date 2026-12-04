# Assessment of Sam's formulation

27 November 2026. This is the assistant's assessment, separate from [My formulation](../vision/my-formulation.md). Sam's latest formulation controls this discussion. The earlier implementation and our earlier preferred architectures are set aside. No new implementation or model comparison was run.

## My overall judgment

This formulation makes the intended human activity much clearer: propose a mathematical situation, inspect what it permits, revise its assumptions or desired conclusions, and use proof insight to decide the next revision. Proof generation becomes a service supporting that activity. The persistent object is a related family of mathematical statements, their evidence, and the mechanisms connecting them.

That is a coherent interpretation of the higher-level language Sam has been seeking. The three proposed interactions are domain-general and fit ordinary mathematical practice. They do not require us to choose a special catalogue of geometric or algebraic actions in advance.

The strongest part is the coupling among the three features. Proofs provide evidence and material for insight; insight suggests statement changes; related statements create pressure for shared lemmas and proofs; the resulting structure supports retrieval and further exploration. Treating these as unrelated features would lose much of the proposal.

The biggest qualification is that substantial parts already exist, including unusually close predecessors in mathematical theory exploration, abduction and assumption-based truth maintenance. A plausible contribution would be a persistent, human-directed mathematical environment that combines these capabilities with proof-family organization and useful explanations of variation. This review does not establish novelty of that complete combination.

## Comparison with the intuition record

| Earlier intuition | What this formulation supplies | What still needs protecting |
| --- | --- | --- |
| Proofs become cheap; human attention moves upward | The human edits statements and situations while proof generation is delegated. | Keep failed search distinct from mathematical impossibility. |
| Explore what becomes possible as something changes | Forward conclusion discovery and reverse hypothesis discovery directly express this. | Expose scope and alternatives rather than an apparently exhaustive list. |
| Generality across domains | Contexts, statements, certificates and changes can use a common foundation. | Domain content must enter as mathematics; avoid new engine code for each example. |
| A natural, traversable structure | Related theorem variations and shared intermediate results provide possible organizing pressure. | A large proof DAG alone does not establish useful organization. |
| The important local insight must remain accessible | Proof insight is an explicit feature and informs new hypotheses/conclusions. | Preserve mathematical mechanisms and constructions, not only a compressed certificate. |
| Feynman-style tool/problem matching | New conclusions can be tested against standing goals; goals can prompt searches for supporting hypotheses. | Distinguish a suggested match from a checked applicability result. |
| Efficient compilation and meaningful compression | Reuse and proof differences are part of the generation objective. | Source length, kernel-term size, checking effort and conceptual simplicity can disagree. |
| Open-endedness and a shared human/LLM language | New mathematical statements can be proposed without a fixed menu of domain moves. | Definitions, objects, algorithms and constructive witnesses must remain accessible too. |
| The three North Stars | All three can be approached through statement families, mechanisms and reusable evidence. | This formulation has not yet demonstrated faster group-theory work, understanding of the origami argument, or large-proof simplification. |

The earlier construction-and-control ambition can remain within these three interactions. A conclusion may request a map, a coupling, an algorithm, or a path with specified properties. Its witness and relevant laws must be returned as usable mathematics. Merely reporting that an existential proposition is true would leave part of the original ambition unfulfilled.

## Closest research, rather than only generic proof assistants

The [companion survey](formulation-existing-systems.md) records eight clusters with primary sources and evidence limits. Three deserve particular attention.

- **MATHsAiD** already targets changing definitions and inspecting their theorem consequences, with proof sketches and interestingness filters. [2017 paper](https://www.pure.ed.ac.uk/ws/files/38413907/10.1007_2Fs10489_017_0954_8.pdf).
- **IsaAbduct** suggests additional assumptions and exposes information from failed proof search in Isabelle. [FMCAD 2026 paper](https://repositum.tuwien.at/bitstream/20.500.12708/230475/1/Campos-2026-IsaAbduct%20A%20Multi-Strategy%20Abduction%20Pipeline%20for%20IsabelleHOL-vor.pdf).
- **Assumption-based truth maintenance and clause-management systems** organize conclusions by alternative supporting assumptions and track inconsistent combinations. [De Kleer, 1986](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf), [Reiter–de Kleer, 1987](https://dekleer.org/Publications/Foundations%20of%20Assumption-Based%20Truth%20Maintenance%20Systems.pdf).

These are direct predecessors, not merely adjacent technologies. They mean that changing hypotheses, discovering consequences, and suggesting sufficient conditions should not be presented as wholly new activities.

Other relevant mechanisms include Hipster's theory exploration, AlphaProof's generated theorem variants, learned conjecturer/prover loops, PUMPKIN's proof repair, Colored E-Graphs' assumption-conditioned equality sharing, and theorem extraction/refactoring. Their documented objectives and scopes differ. None should be treated as proof that a coherent human atlas has already been achieved; equally, a bounded survey cannot establish that nobody has attempted the full combination. The [proof-structure report](formulation-proof-structure.md) gives the closest mechanisms and their limitations.

## Semantic questions we can answer now

### 1. A certificate belongs to a conditional claim

The core judgment is
\[
B;\Gamma\vdash C,
\]
where \(B\) is the fixed mathematical environment and \(\Gamma\) contains the parameters, definitions and hypotheses being considered. A certificate proves the conclusion under that context. It does not separately establish that every hypothesis holds or that they can all hold together.

For a statement about objects \(x\), the claim may be
\[
\forall x\,(\Gamma(x)\Rightarrow C(x)).
\]
The binders and the objects they range over are part of the specification. Changing “finite-dimensional” to “arbitrary,” or changing a definition, is not merely editing a text label.

The interface should allow unproved hypotheses: conditional exploration is part of mathematics. It should separately record whether the context has a known contradiction, has a checked satisfying instance, or has not had realizability established. Failure to find a contradiction is not a certificate of consistency.

### 2. Keep the three outcomes, but attach the right evidence

**Proven:** there is a checked certificate for the exact requested statement, in the stated environment.

**Disproven:** there is checked evidence refuting that exact statement. For a universal claim, this can be an instance satisfying its hypotheses and violating its conclusion.

**Failed to verify:** the available procedure has not established the requested result. This can include an exhausted search budget, missing lemmas, unsupported reasoning or an unresolved mathematical question. A malformed specification should be reported as such rather than silently counted as a mathematical failure.

For example, a counterexample to “every nonzero real number is positive” does not prove “every nonzero real number is nonpositive.” Refuting \(\forall x\,(\Gamma(x)\Rightarrow C(x))\) and proving \(\forall x\,(\Gamma(x)\Rightarrow\neg C(x))\) are different tasks.

This formulation does not need an all-powerful oracle to be meaningful. Sam's failed-to-verify outcome already accommodates partial automation. The system should report what evidence it actually obtained.

### 3. Reverse hypothesis search needs an admissible range

If every formula is allowed as a hypothesis, the conclusion \(C\) itself is always sufficient. In ordinary entailment order it is also the weakest unrestricted sufficient condition for itself. An inconsistent condition supplies another useless route.

Thus a reverse query needs some meaning for “which hypotheses may vary?” Examples include deleting existing conditions, replacing a named regularity condition, varying a numerical bound, or proposing conditions from a specified vocabulary. These are possible search scopes, not additions to Sam's raw formulation.

This need not settle the relevance algorithm now. It defines the search problem before ranking its answers.

Also distinguish a **missing lemma** from a **new assumption**. If the original context proves a suggested condition, adding it as an intermediate lemma leaves the theorem unchanged. If that condition must instead be adopted, the resulting theorem is different.

### 4. “Immediate conclusions” is relative

Logical consequence alone does not give a unique human-scale notion of immediate. Naming a long result as a lemma can make it one proof step away. Redundant conjunctions create indefinitely many variants without adding useful content.

A workable meaning therefore has to be relative to a library, an allowed statement vocabulary, a bounded inference distance, an interaction history, or another explicit notion of neighborhood. The alternatives remain open. We can defer ranking metrics while acknowledging this necessary scope.

## A principled candidate for the proof structure

The following distinctions appear necessary; their concrete implementation is not settled.

1. **A mathematical claim in context.** Its binders, assumptions, definitions, conclusion and environment are explicit.
2. **One or more derivations of that claim.** Each retains the intermediate facts and constructions through which it works.
3. **Relations between variants.** Specialization, changed hypotheses, changed conclusions, proved equivalence and definition changes carry different meanings and obligations.
4. **Shared formal evidence underneath.** Repeated definitions, lemmas and proof fragments can be retained once when their binding and environment agree.

A proof step can require several premises jointly, and several proof routes can establish the same conclusion. This calls for a representation of joint premises and alternative routes, such as a scoped proof hypergraph, rather than plain binary dependency links alone. The graph is a candidate representation of evidence, not the finished human atlas.

There is a precise way to support the two browsing directions. For each conclusion, retain its alternative **known supporting assumption sets**, with certificates. Under a selected context, a stored result can be reused whenever that context supplies one of those sets. Conversely, fixing the result lets the system expose its known supports. Joint proof steps combine supports; new proofs may supply smaller or incomparable supports.

Minimality here is relative to the supplied vocabulary and discovered proofs. It is not a claim to know the weakest possible mathematical assumptions. A support set removed from a minimal availability index may still have a useful proof whose construction or intuition should remain accessible. Support collections may grow exponentially, so this gives semantic structure without guaranteeing cheap storage.

This is one concrete answer to the intuition that variations should drive structure: the organization of supporting assumptions follows from the actual derivations. It still does not identify the most informative intermediate mathematical concepts automatically.

### Separate logical identity from a proof's identity

Two proofs can establish the same proposition while exposing different mechanisms and useful future changes. Lean intentionally treats proofs of the same proposition as definitionally interchangeable. That is appropriate for logical correctness, but it means logical proof equality cannot be the atlas's identity for an explanatory route. [Lean propositions reference](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/).

I would preserve selected alternative derivations and their mathematical constructions, while sharing common evidence. I would not select one canonical shortest proof as the whole stored meaning of a theorem.

Nor would I make raw kernel expressions the only human-facing structure. Exact evidence, authored source/proof structure and readable mathematical intermediates have different jobs. Their correspondence must be retained, rather than assuming that one level can be reconstructed cheaply and unambiguously from another.

## The crucial distinction for proof insight

Sam's compact-support example identifies three separate questions:

1. Does this proof use compact support at this step?
2. Could a different proof avoid compact support?
3. Is the conclusion false without compact support?

The proof dependency structure directly answers only the first. The second requires another argument; the third requires a refutation or counterexample.

A useful response after a hypothesis edit could therefore be:

> This route used compact support to establish integrability. That intermediate step is no longer justified. The remainder of the argument only requires integrability. An alternative sufficient condition is available; here is its certificate, or its current unverified status.

That exposes a mathematical role, a change boundary and a possible repair. It gives Sam information with which to formulate another hypothesis. It is more informative than an error at a Lean line, and more grounded than a free-form claim that an assumption is “essential.”

The proof-insight research question becomes: which intermediate statements or constructions explain these changes best? Candidate evidence includes repeated use across variants, which obligations open under edits, alternative routes, and counterexamples distinguishing nearby contexts. None of these alone certifies human insight.

## A mathematical example of the organizing pressure

Let \(f:X\to X\) be a contraction on a metric space, with constant \(0\le q<1\). If \(x,y\) are fixed points, then
\[
d(x,y)=d(f(x),f(y))\le q\,d(x,y),
\]
so \(x=y\). This uniqueness argument does not require completeness or nonemptiness.

Existence for the usual contraction theorem uses a nonempty complete space. Remove completeness and uniqueness survives, but existence can fail: \(f(x)=x/2\) maps \((0,1)\) into itself and has no fixed point there.

That variation suggests separating a uniqueness mechanism from the existence/convergence mechanism. An efficient-looking proof that always obtains uniqueness by invoking the full existence-and-uniqueness theorem may share more code while concealing an unnecessary completeness requirement.

Mathlib already exposes both a uniqueness statement without completeness and a fixed-point construction with completeness and nonemptiness. This is an existing example of the desired mathematical factoring, not a proposed new theorem. [Contracting maps](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/MetricSpace/Contracting.html).

The lesson is a research criterion: useful structure should make nearby valid and invalid changes legible. It is not enough to minimize text or count shared subterms.

## Which optimization objectives I would trust

**Reuse should be the default, not an absolute requirement.** If an existing certificate still applies under a checked context mapping, use it. If a step breaks, preserve the unaffected work and expose the obligation. Allow a different strategy when local repair obscures the mathematics.

**Account for the cost of abstractions themselves.** A one-line call to a new enormous helper is not free compression. Count the shared helper and its dependencies consistently across the family.

**Keep different costs separate.** Source length, number of shared proof nodes, kernel-term size, checking effort, new lemmas, and the explanation a person must absorb can move in different directions.

**Optimize over related work, not only one final proof.** A slightly longer general lemma may make many variants simpler, support a weaker hypothesis boundary, or expose a reusable construction. The best objective for recognizing that benefit remains open.

**Keep useful proof diversity.** A second route may support weaker assumptions or reveal a tool the shortest proof hides. Logical redundancy is not automatically explanatory redundancy.

I would not now choose fixed weights trading these objectives against each other. Sam has explicitly identified them as heuristics. The next research question is which combinations actually produce more usable families of mathematics.

## Search, indexing and the atlas

The atlas needs several complementary ways to find the same mathematics:

- Exact/formal matching of statements and their parameters.
- Retrieval by informal mathematical intention.
- Supporting-assumption and consequence relations.
- The intermediate constructions and mechanisms exposed by proofs.
- Relations to nearby variants and known counterexamples.

Search relevance is a ranking signal; applicability is a mathematical obligation. A similarity match must not be promoted to a valid theorem application without checking its instantiation and hypotheses.

Scoped identity, certified equivalences and shared references can avoid much unnecessary reproving. Perfect recognition of every semantic duplicate is not generally available. A system can preserve known equivalences without pretending to possess a unique canonical representation of all mathematical meaning.

The resulting atlas may naturally admit several views: by problem, assumptions, construction, proof mechanism or variation. Sam's requirement is predictable navigation; a single rigid tree is not yet established as the right way to achieve it.

## What is already clear about the LLM harness

The LLM can propose statements, search directions, proofs, generalizations and refactorings. It should not be the authority declaring its own output proved. Checked certificates and checked refutations must come from the verification path; proposed or unsuccessful work must remain distinct.

The interpreted specification must also remain visible and stable. An LLM must not silently add an assumption or weaken a conclusion to make a proof succeed. Such an edit is a proposed new variant, not a proof of the original request. This is especially important when translating an informal mathematical intention into a formal statement: kernel acceptance checks the translated statement, not the fidelity of the translation to Sam's intention.

Known applicable results should be reused before generating another proof. Repairs can work on the affected subarguments, but must be rechecked against the unchanged specification. Alternative strategies and family-level refactoring can be considered when they improve mathematical structure. Those are justified constraints on the harness; the agent policy, training procedure and allocation of search effort remain open.

## What I think is answered, and what remains research

| Question | Assessment |
| --- | --- |
| Can the three interactions have precise meanings? | Yes: conditional verification, bounded consequence exploration and constrained abduction. |
| Must hypotheses themselves already be proved? | No. Their role and the context's consistency evidence must be explicit. |
| Does a failed proof refute the statement? | No. Refutation needs its own evidence. |
| Can proof dependencies prove an assumption necessary? | Not by themselves. They establish use by a route. |
| Can variations share proofs without rewriting everything? | Yes when context/substitution/transport conditions hold; arbitrary changes still require new mathematics. |
| Is an assumption-support structure a justified starting point? | Yes, with strong precedent and precise scope. Its higher-order realization and usability remain work. |
| Is one shortest proof the right stored object? | Probably not. Distinct derivations can have distinct mathematical uses. |
| Will maximum sharing or minimal edits produce the right abstractions automatically? | No established reason to expect that. These are useful but conflicting heuristics. |
| Can we define interestingness or proof insight once and for all? | Not from this analysis. The user-specific, mathematical and structural criteria remain research. |
| Does this settle the universal atlas or meet the North Stars? | No. It supplies a much clearer research target and relevant foundations. |

## My recommended interpretation of the formulation

Use Sam's three interactions as the working research specification. Treat a theorem together with its neighboring variants, alternative supports, constructions and proof routes as the object of investigation. Use existing proof systems and research on exploration, abduction, truth maintenance and repair as foundations.

The question to pursue is whether generating and organizing these families together can make the mathematical consequences of a change clear enough that people can formulate better questions and work beyond the proof details they can hold in mind.

This preserves the original ambition while giving it a concrete activity. It does not require returning to a domain-specific dashboard or selecting a universal architecture before we understand the mathematics.

## Supporting notes and evidence

- [Existing systems and exact overlap](formulation-existing-systems.md).
- [Proof structure, support sets and reuse](formulation-proof-structure.md).
- [Logical semantics and intuition alignment](formulation-logic-alignment.md).
- [Sam's unmodified formulation](../vision/my-formulation.md).
- [Earlier intuition record](../vision/sam-intuitions.md).

Primary papers, official documentation and formal library declarations were inspected. Author-reported experiments were not reproduced. The formulation received a separate coverage/attribution check against Sam's message; no substantive omission or assistant proposal misattributed to Sam was found. All recommendations above remain the assistant's assessment, not additions to Sam's formulation.
