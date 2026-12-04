# Proof structure for Sam's formulation

Research assessment, 27 November 2026. This assesses [My formulation](../vision/my-formulation.md), not the previous implementation. Existing systems were checked through primary papers or official documentation. No software, intuition record, or source proof was changed.

## The strongest answer currently justified

Sam's variation requirement does constrain the representation. A useful starting point is **a graph of scoped mathematical judgments with multiple checked derivations, together with supporting-assumption information**. Shared proof terms can live underneath it. They should not be its only representation.

The judgment is something like \(\Gamma\vdash C\): parameters, definitions, assumptions and a conclusion in a specified mathematical environment. A derivation records how jointly supplied premises yield that conclusion. A theorem may have several derivations with different assumptions, constructions, strategies or costs. A variant is related by an explicit context change, substitution, implication or representation map.

This is a recommendation about semantic distinctions the data must preserve, not a settled schema or a claim of novelty. Assumption-based truth maintenance, modular theories, proof repair, and conditional equality saturation provide substantial prior machinery.

## A particularly close predecessor: ATMS and clause management

De Kleer's assumption-based truth maintenance system caches conclusions with the assumption sets supporting them, preserves multiple hypothetical contexts, and records inconsistent assumption combinations. Its purpose includes carrying work across alternative situations without repeating it. The reasoner supplies justifications; the maintenance system organizes their consequences. [De Kleer, 1986](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf).

Reiter and de Kleer's later clause-management formulation explicitly answers a conclusion query with minimal supporting hypotheses, rejects inconsistent explanations, and notes that the conclusion itself is a trivial explanation. It characterizes the computation using prime implicants. Its reasoning layer is propositional: arbitrary predicate-calculus atoms are treated as propositional symbols. It does not solve arbitrary mathematical hypothesis generation or decide relevance. [Reiter and de Kleer, 1987](https://dekleer.org/Publications/Foundations%20of%20Assumption-Based%20Truth%20Maintenance%20Systems.pdf).

This is unusually close to Sam's outline. It should be a central predecessor rather than hidden behind a generic claim about dependency graphs.

### What the assumption structure means mathematically

Fix a finite vocabulary \(H\) of editable assumptions, in a fixed typed parameter context. For a conclusion \(C\), retain a collection \(\mathcal S_C\) of known supports. Each support \(S\subseteq H\) has a checked proof
\[
\bigwedge S\Rightarrow C.
\]

If the user selects assumptions \(E\subseteq H\), this stored proof is applicable whenever \(S\subseteq E\). It need not be proved again. For an inference requiring \(C_1,\ldots,C_k\), combine known supports by taking their union and compose the certificates. Alternative derivations yield alternative supports. Keeping only inclusion-minimal known supports avoids some redundant assumption combinations.

Three qualifications are essential:

1. Minimal means minimal among the represented assumptions and discovered derivations; it does not mean logically weakest among every conceivable mathematical condition.
2. A newly found proof can supply a smaller or incomparable support. Losing an old support does not refute the conclusion.
3. Contradictions need their own certificates and status. Absence of a known contradictory subset does not establish consistency of a rich mathematical context.

The support collection can be exponentially large. It is a principled structure, not a promise that every variant can be displayed or stored cheaply. In higher-order mathematics, binders, types, definitions and ambient assumptions must remain explicit; identifying formulas as identical strings across different contexts is unsound.

An antichain of supports is an availability index, not an instruction to delete every derivation with a dominated support. A stronger-assumption proof may still expose a useful construction or a clearer mechanism. Its logical redundancy and its mathematical usefulness are separate questions.

## Other close primary precedents

| Work | Established contribution relevant here | Limit for this project |
| --- | --- | --- |
| Isabelle locales | Persistent parameter/assumption contexts, combination and interpretation, and reuse of conclusions once interpretation obligations hold. | Does not automatically discover the humanly useful assumptions or conceptual boundary. [Official tutorial](https://isabelle.in.tum.de/doc/locales.pdf) |
| MMT | Theories, globally addressed declarations, and composable views preserving typing judgments. | A well-typed theory graph does not by itself identify relevant variation or explanatory importance. [Official modules documentation](https://uniformal.github.io/doc/language/modules) |
| PUMPKIN PATCH / Pi | Repair by learned example patches; configurable proof-term transport across supplied type equivalences, with suggested tactic decompilation. | Supported changes and supplied correspondence matter. Arbitrary hypothesis edits do not come with a repair theorem. [Plugin](https://github.com/uwplse/PUMPKIN-PATCH), [PLDI 2021 paper](https://arxiv.org/html/2010.00774v4) |
| Colored E-Graphs | Shares equational reasoning across assumption-specific cases, tracking which equalities hold under which assumptions. | Equational alternatives and case assumptions are narrower than arbitrary dependent mathematical theories and human insight. [Primary paper](https://arxiv.org/html/2305.19203v1) |
| REFACTOR | Learns reusable theorem extraction from expanded proof trees; evaluates refactoring and subsequent proof search in Metamath. | Reuse and shorter proofs are measured; general human comprehension of theorem variations is not established. [ICLR 2024 paper](https://proceedings.iclr.cc/paper_files/paper/2024/hash/b21ae5a5df83632324b61b595ab653b9-Abstract-Conference.html) |
| LeanLean | Repository-scale Lean compression while preserving protected mathematical statements; includes mathematical, dependency and syntactic restructuring. | Size reduction does not measure whether a reader can formulate better hypotheses or understand sensitivity to changes. [Author publication page](https://www.sri.inf.ethz.ch/publications/rognvaldsson2026leanlean) |

The Colored E-Graphs paper is especially relevant to Sam's intuition that variation and sharing should be represented together. Its case-specific layers allow common work to be shared without treating a conclusion obtained under one assumption as globally valid. It is a useful mechanism to investigate, not a sufficient universal backend.

## Why one “best proof term” is probably the wrong target

The same proposition can have proofs that are useful for different future questions. One might expose a constructive witness, another remove an assumption, another minimize code, and another make a dependency clear. Choosing a single shortest proof can discard the route that makes a later variation easy.

In Lean this distinction is particularly important: proofs of the same proposition are definitionally interchangeable, and propositions are erased from compiled programs. Kernel-level proof equality therefore does not preserve the differences Sam wants to inspect. Keep the logical claim separate from the identity and provenance of a particular derivation. [Lean propositions reference](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/).

That does not make proof terms useless. They remain the exact evidence. But to recover mathematical moves it is also useful to retain source-level structure, named intermediate declarations, and their links to formal terms. Lean's elaborator already records syntax-linked information trees with proof states, types and elaborated expressions. Such metadata is a starting point, not automatic mathematical explanation. [Lean elaboration reference](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/).

If the useful object is a computable construction, it should be retained explicitly as data/functions with correctness laws. A proposition asserting existence is not automatically an executable interface: elimination from Lean's Prop into arbitrary data types is restricted.

The plausible objective is therefore to retain a small, useful **portfolio of derivations** for a statement or family, allowing common pieces to be shared. The selection criterion remains research. One must not silently treat “different proof” as useless duplication.

## Three dependency questions must remain separate

1. **Does this particular proof use the assumption?** A question about its actual formal dependencies and their scopes.
2. **Can an alternative proof avoid the assumption?** A new proof-search or mathematical discovery question.
3. **Does the conclusion become false without the assumption?** A counterexample/refutation question.

Only the first can be read directly from a particular derivation. A failed application of a compact-support lemma establishes that one route no longer applies; it does not establish that the result is false or that compact support is necessary.

A useful explanatory statement should therefore read: “This route uses compact support to establish integrability. Removing it leaves that step unproved. Another route through a dominating integrable function would restore the same intermediate property.” Each part should link to its appropriate evidence; the alternative is merely suggested until checked.

For example, continuous compactly supported real functions on the real line are integrable. A proof about their integrals may use compact support only to establish integrability, after which its argument depends solely on integrability. A variation admitting noncompact support could reuse that latter argument under an independently established integrability hypothesis. The common mathematical boundary is the intermediate property, not the textual location of the removed phrase. This is an illustrative argument, not a new formalization.

## What “minimal rewriting” can mean

There are several distinct costs:

- Source-text edits.
- Changed proof-expression nodes.
- Rechecking/elaboration work.
- New mathematical lemmas or ideas.
- Changes to the explanation a human must understand.

These can disagree. Replacing a long proof by one invocation of a library theorem is tiny in source but may hide its insight. A short change from finite-dimensional to infinite-dimensional hypotheses can invalidate the entire strategy. A larger rewrite may reveal a much simpler mathematical mechanism than the smallest local patch.

I would treat reuse as a default objective, not a correctness requirement or a universal optimization target. First reuse a checked derivation if its context still maps into the new one. Otherwise preserve unaffected subarguments, expose the failed interfaces, and permit a new strategy. A candidate should be allowed to improve the mathematical organization even when its source diff is larger.

A stored judgment in context \(\Gamma\) can transfer to context \(\Delta\) when there is checked evidence that \(\Delta\) supplies the parameters and assumptions required by \(\Gamma\). Deleting an assumption does not generally provide such a map. Merely noticing a small textual difference is insufficient.

## Constraints on any eventual data structure

These are best-supported requirements, not a finalized architecture:

**Scoped identity.** A mathematical statement must retain its typed binders, definitions and environment. Alpha-renaming can be normalized; logical equivalence requires evidence or a justified normalization. Changing a definition or imported theorem can change the meaning of an unchanged string.

**Joint premises and alternatives.** An inference consumes premises together, so a hypergraph or equivalent structured representation is more faithful than an untyped collection of binary links. Alternative derivations must remain distinguishable. A particular proof can be acyclic even when the larger graph contains separately certified implications in both directions.

**Shared immutable evidence.** Common terms and declarations can be shared without duplicating their bytes. Reuse must respect variable binding and the versioned environment. Hashing is a storage aid; a matching name is not proof of matching semantics.

**Explicit variation relations.** Specialization, hypothesis strengthening, hypothesis replacement, conclusion weakening, proved equivalence, and changed definitions have different validity conditions. The representation should not give them one undifferentiated “related” edge.

**Separate discovery state from mathematical evidence.** Proposed lemmas, successful proof certificates, checked counterexamples, failed tactics, and timeouts play different roles. The search history is informative but does not alter truth.

**Multiple readable views.** The formal evidence graph should support task-specific cuts through its structure. A single minimal DAG is not automatically an intelligible atlas. The public explanation should identify intermediate mathematical properties and why a change affects them, with links to exact evidence.

## What can be answered now, and what cannot

It is already clear that explicit contexts, shared proof structure, alternative supports, certified context maps and environment-aware reuse are necessary ingredients. It is also clear that aggressive proof deduplication, shortest source, and minimal edits cannot each serve as the sole objective.

What remains unsettled is which intermediate facts and constructions should become visible, how to identify them automatically, how to rank variations by mathematical relevance, and how to compress large families without hiding the distinctions useful for new questions.

The research opportunity is to make proof generation produce reusable mathematical structure **for subsequent specification changes and human insight**, while evaluating it against strong existing context management, proof repair and compression methods. The available precedents support taking that direction seriously; they do not establish that combining their names yields the desired system.
