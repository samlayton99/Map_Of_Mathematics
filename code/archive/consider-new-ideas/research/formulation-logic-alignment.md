# Semantic and intuition audit of Sam's formulation

27 November 2026. Independent assessment of [My formulation](../vision/my-formulation.md) against [Sam's intuition record](../vision/sam-intuitions.md). This note does not revise Sam's words or select an implementation.

## What becomes clearer

The formulation specifies the human activity: explore a neighborhood of mathematical specifications, changing assumptions, desired consequences, or both. Proof generation carries the checking burden. Proof insight helps formulate the next question. Organization makes those experiments cumulative instead of producing unrelated artifacts.

This is strongly aligned with the earlier intuition. It gives concrete meaning to working above individual proof steps, the automatic exchange between tools and problems, and a shared language for humans and agents. It also gives an endogenous pressure on organization: neighboring specifications should expose what they share and where they differ.

The strongest part is the coupling of the three objectives. A proof is valuable partly because it helps organize variations and suggest further mathematical choices. That is more specific than asking for a fast prover, a short proof, or an explanation separately. Whether the coupling delivers a new useful abstraction remains a research question.

Two tensions remain. First, a statement-only interface must retain access to mathematical constructions and choices if it is to satisfy the earlier agency objective. Second, shared proof structure may make variants cheap to generate without making their important differences understandable. Neither tension requires replacing the formulation.

## Semantic questions that can be answered now

### 1. The certified object is a conditional judgment

Write \(B,\Gamma\vdash C\), where \(B\) is the fixed mathematical foundation/library and \(\Gamma\) is the local context. A proof certifies the conclusion relative to that context; it does not certify that all assumptions hold or that the context has a realization.

A context also contains typed objects and definitions, not only a bag of propositions. Removing a type or definition can make later statements ill formed. Changes should preserve explicit binding and meaning.

Lean's own validation documentation separates proof validity from whether the formal statement expresses the intended claim. The latter still needs scrutiny. [Lean reference](https://lean-lang.org/doc/reference/latest/ValidatingProofs/).

### 2. Keep the three outcomes, but attach the right evidence

For a query \(\forall x\,(\Gamma(x)\Rightarrow C(x))\):

- **Proven:** a checked proof of that exact statement in the selected background.
- **Disproven:** a checked refutation; often a witness \(x\) satisfying \(\Gamma(x)\land\neg C(x)\).
- **Failed to verify:** neither outcome established in the available search. Timeout, unsupported reasoning, an unverified counterexample and an elaboration failure should remain distinguishable underneath this broad outcome.

Proving \(\Gamma(x)\Rightarrow\neg C(x)\) is not the same as disproving \(\forall x\,(\Gamma(x)\Rightarrow C(x))\). For example, “every nonzero real is positive” has counterexample \(-1\), while “every nonzero real is nonpositive” is also false.

Cheap proofs make an ambitious search interface plausible; they do not warrant treating unproved claims as false or promising a complete decision oracle for unrestricted mathematics.

### 3. Inconsistent premises and unknown premises are different

An inconsistent context entails every conclusion. Merely having a hypothesis whose truth is unknown does not create a contradiction.

The system can separately record whether the proposed hypotheses have a demonstrated realization, have been refuted together, or remain unresolved. No general claim of consistency follows from failure to find a contradiction. Nor must every exploratory theorem wait for a consistency proof before its conditional proof can be retained.

### 4. Reverse hypothesis discovery needs an admissible search space

If arbitrary hypotheses are allowed for a desired conclusion \(C\), then \(C\) itself is always a sufficient hypothesis—and is the weakest unrestricted sufficient hypothesis in the entailment order. False is a sufficient hypothesis too.

Thus “find assumptions supporting this conclusion” needs a declared range of permissible changes: for example, remove some current assumptions, vary a parameter bound, or search among specified kinds of regularity conditions. The best answer may consist of several incomparable alternatives.

This need not settle relevance ranking now. It fixes the meaning of the mathematical request, before ranking its answers.

### 5. “Immediate conclusion” needs a reference point

A theorem library, a proof-step budget, an allowed statement vocabulary, or a chosen family of transformations can define a useful neighborhood. Logic alone does not supply the one humanly meaningful immediate neighborhood. Adding a convenient lemma can change which result is one step away without changing the underlying mathematics.

This is another semantic choice that can be made provisionally while leaving interestingness heuristics open.

### 6. A proof dependency is not logical necessity

These are different claims:

1. The current derivation uses an assumption or lemma.
2. Removing it prevents reuse of this derivation or one of its steps.
3. A different derivation proves the conclusion without it.
4. A counterexample proves that deleting it invalidates this particular theorem variant.

Failure to find a repair establishes neither (3) nor (4). A counterexample to deleting an assumption does not establish that it is the only possible sufficient assumption.

The compact-support example in Sam's formulation is therefore a useful proof-insight query: identify which application loses its premise. The resulting conclusion should be “this route no longer applies,” unless further evidence settles the theorem itself.

## A small exact family in which the organization is meaningful

Let \(f:X\to X\) satisfy \(d(fx,fy)\le q\,d(x,y)\), with \(0\le q<1\).

If \(x,y\) are fixed points, then
\[
d(x,y)\le q\,d(x,y),
\]
so \(x=y\). This uniqueness result needs no completeness.

For nonempty complete \(X\), the contraction theorem additionally supplies a fixed point and convergence of iteration. Removing completeness retains uniqueness but can destroy existence: on \(X=(0,1)\), \(f(x)=x/2\) is a contraction whose only possible fixed point, zero, is absent.

The variation identifies a conceptual boundary: contraction controls separation and iteration; completeness supplies the limit inside the space. Mathlib already reflects parts of this distinction: its two-fixed-point uniqueness theorem has no completeness hypothesis, while fixed-point construction does. [Contracting maps](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/MetricSpace/Contracting.html).

### How sharing can mislead in the same family

One could prove every uniqueness corollary by calling the full existence-and-uniqueness theorem. Those corollaries would be extremely short and share a large dependency. They would also inherit or appear to require completeness, hiding the fact that uniqueness survives its deletion.

Factoring out the smaller uniqueness mechanism can require additional declarations and slightly more library text while improving the variation interface. Maximum sharing or minimum local proof length therefore cannot be the entire objective.

This is not an argument against sharing: it shows why the unit shared should be judged by the meaningful variations it supports.

## Preserving the earlier construction-and-control objective

The three interaction types can express constructive work. A conclusion may request an object, map, coupling or path satisfying stated properties; hypotheses can include an existing object that must be preserved in a specified relationship. The generated mathematical artifact should expose that witness and its laws when they matter.

Merely retaining an existential proposition is insufficient for every intended computational use. Lean propositions are proof-irrelevant and erased from compiled code, with restricted elimination into data. Thus semantic equality of proofs is not an appropriate identity for retaining different explanatory mechanisms or construction histories. Named mathematical objects and derivation provenance can remain available alongside the proof certificates. [Lean propositions](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/).

This allows the formulation to retain the earlier distinction between a fresh redraw and an update of an existing sample, or between endpoint agreement and a path that fixes a region throughout. Those distinctions belong in the hypotheses/conclusion specifying the task, and the useful witness must remain accessible.

## What should remain unresolved

The available evidence does not yet select a universally best proof representation, a relevance metric, or an automatic method for identifying the most useful insight. It does support investigating theorem families, multiple proof routes, explicit hypothesis changes and selective reuse together.

“Key insight” has both checkable and judgmental parts. We can check that a certain premise licenses a particular step and that a replacement proof succeeds. Calling that step the best insight for Sam's next question remains a judgment. The representation should preserve this distinction.

The minimal semantic commitments above should prevent invalid conclusions without converting the project into an exhaustive consistency checker or settling the relevance problem prematurely. Sam's proposed human interaction remains the controlling design.
