# Describing the project in established terminology

December 4, 2026. This vocabulary guide supports [The best idea so far](best-so-far.md); it does not choose a new architecture. The correspondences below distinguish standard terminology, relevant precedents, and proposed extensions. Sources were checked against primary papers and project documentation.

## A short description for experts

We are investigating a **human-oriented mathematical specification language** for formulating and varying theorem statements and definitions. Its working representation is a **typed, scoped intermediate representation** with a **dependent context (telescope)** and a target proposition, elaborated into Lean. The author-facing presentation is retained separately from the proposed canonical representation.

The immediate research problem is **canonicalization modulo a specified equivalence relation on formulations**, with checked evidence that transformations preserve their mathematical meaning. The longer-term goal is **interactive theory exploration**: vary assumptions and guarantees, reuse and repair proofs, and discover lemmas or abstractions shared across related statements. A mathematical knowledge-management layer would organize the resulting definitions, statements, interpretations, and proof dependencies for humans and agents.

The current implementation demonstrates statement round trips, scoped edits, and selected certified transformations. General canonicalization, the exploration workflow, and a demonstrated human benefit remain research goals. The intended contribution is the mathematical control this combination gives a person; the underlying logic, graph storage techniques, and compiler concepts have substantial precedents.

## The core language

| Project wording | Established vocabulary | What to communicate |
|---|---|---|
| Higher-level language for mathematics | **Mathematical specification language**, **domain-specific language (DSL)**, **formalization interface** | A language for statements and definitions, with formal semantics. Here “domain-specific” means mathematics rather than general computation; it does not mean a bespoke language for each mathematical subject. |
| Context and target | **Context–goal pair**, **sequent-shaped proof obligation** | The context supplies local declarations and assumptions; the target is the proposition to establish. Writing a goal does not assert that it is derivable. |
| Ordered context with dependencies | **Dependent context**, **telescope** | Later declarations may depend on earlier ones. This is more precise than “a hypothesis DAG” when discussing the language's binding structure. |
| The two interconnected DAGs | **Scoped abstract syntax**, **typed intermediate representation (IR)**, optionally a **term graph** | Explain the syntax and binding rules first. Sharing nodes is a separate representation choice. Containment, binder references, and proof dependencies are different edge relations. |
| The four clause families | **Quantifiers/binders**, **local definitions (`let`)**, **proposition nodes**, **logical connectives** | BIND/DEF/ASSERT/COMP are our grouping of familiar syntax. “Clause” here means a human-facing statement unit, not necessarily a clause in conjunctive normal form. |
| Compile the DSL to Lean | **Elaboration** and **lowering** to Lean expressions | “Compilation” is acceptable broadly, but Lean calls the translation from surface syntax into its core theory elaboration; its executable compiler is a later component. |
| Keep the original presentation | **Source provenance**, **source mapping**, **separation of surface and core representations** | Retain authored syntax and explicit choices alongside the elaborated representation. The core alone need not reconstruct every authoring decision. |
| Leave coprimality intact; unfold when useful | **Named predicates**, **definitional unfolding/folding**, **abstraction boundaries**, **lemma-based rewriting** | Unfolding a definition and applying a proved alternative characterization are different operations. Both can support an optional view. |

Lean's elaboration pipeline and source-linked metadata are direct precedents for separating surface syntax, formal expressions, and interactive information. Its telescope operations show how dependent binders are opened while maintaining local scope. These precedents do not establish our canonicalization or editing design. [Lean: elaboration and compilation](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/) · [Lean metaprogramming: telescopes](https://leanprover-community.github.io/lean4-metaprogramming-book/main/04_metam.html)

In a dependent type theory, distinguish **statement formation**, such as checking that a target is a proposition in context, from **proof checking**, which checks a term of that proposition. In the usual notation, $\Gamma\vdash G:\mathrm{Prop}$ expresses the former and $\Gamma\vdash p:G$ the latter. A pending context–goal pair is an obligation to find such a $p$. This project can work on the first task before implementing proof search. [Lean expressions and local contexts](https://leanprover-community.github.io/lean4-metaprogramming-book/main/03_expressions.html)

Moving an assumption from context into an implication is **assumption discharge / implication introduction** in natural deduction. Closing over an input variable uses universal quantification, represented through dependent function types in Lean. This vocabulary is more precise than a single general “passing between DAGs” operation: different binders and logical positions have different rules.

## Equivalence and canonicalization

There are several notions to keep separate:

| Notion | Meaning here |
|---|---|
| **Alpha-equivalence** | Renaming bound variables without changing which binder each occurrence refers to. |
| **Definitional equality / conversion** | Equality recognized through the backend's computational equality rules; this is what Lean automatically uses in type checking. |
| **Propositional equality** | An equality `a = b` with an explicit proof. |
| **Logical equivalence** | A proof of `P ↔ Q`; in Lean, propositional extensionality can turn this into equality of propositions. |
| **Formulation equivalence** | The relation the project still needs to specify for grouping admissible presentations of a mathematical interface. This name describes our design problem; it is not a standard, already-defined universal relation. |

Do not say that the project already “type-checks equivalence.” Say that it aims to **check equivalence certificates** and to **normalize a specified class of formulation changes**. Checking supplied evidence, discovering evidence, and producing canonical forms are separate tasks. [Lean: propositional equality](https://lean-lang.org/doc/reference/latest/Basic-Propositions/Propositional-Equality/) · [Lean: propositional extensionality](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/)

**Logical equivalence alone is too coarse to define the desired theorem identity.** If closed propositions $P$ and $Q$ have both been proved, then $P\to Q$ follows by ignoring its input and returning the proof of $Q$; the reverse implication follows the same way. Thus all proved closed propositions belong to one class under provable biconditional equivalence. This elementary observation is a constraint on our design, not a claim attributed to the systems cited here. Useful formulation identity must specify the admissible transformations and the mathematical interface it preserves. A truth-preserving transformation can be valid without being an appropriate identification for navigation or editing.

The precise name for the final requirement in the chat is **canonicalization modulo a specified equivalence relation**. Fix an environment and an intended formulation relation $\sim_E$; the subscript $E$ records the chosen equivalence policy. For a canonicalizer $N_E$ on its supported inputs, useful obligations are:

- **Representative soundness:** $s\sim_E N_E(s)$.
- **Class invariance:** if $s\sim_E t$, then $N_E(s)=N_E(t)$, using a fixed structural equality convention for the outputs.
- **Idempotence:** $N_E(N_E(s))=N_E(s)$.
- **Mathematical preservation:** the admitted formulation transformations carry the required checked relationship between the interpreted statements, including any context alignment.

These are proposed specification obligations, not established properties of the prototype. The environment and policy must be fixed: changing a library or its normalization rules can change the representative.

For a rewrite-based implementation, the relevant vocabulary is **term rewriting**, **normal forms**, **termination**, and **confluence**. A terminating, confluent rewrite system gives a unique normal form for each class generated by its conversions. It does not thereby recognize every intended mathematical equivalence; the rewrite system must also represent the intended relation. This is one candidate mechanism, not a decision to use rewriting for the entire language. [Formalized abstract rewriting](https://isa-afp.org/entries/Abstract-Rewriting.html)

An **e-graph** compactly represents discovered equivalences; **equality saturation** adds consequences of rewrite rules, and **extraction** chooses a represented expression according to a cost model. This is relevant to retaining alternative characterizations. It is not automatically a solution to our guarantee: a bounded run can discover different alternatives from different starting inputs, and optimal extraction from the discovered graph need not select a global canonical representative. Binding, dependent types, assumptions, and proof certificates also need explicit treatment. [egg paper](https://arxiv.org/abs/2004.03082) · [egg's terminology and tutorial](https://github.com/egraphs-good/egg/blob/main/src/tutorials/_01_background.rs)

For the checked optional views already prototyped, **certified statement transformations** is a useful description. The broader compiler pattern is **translation validation**: validate an individual translation rather than claiming a proof that the whole translator is correct. A well-typed target alone is insufficient; a preservation certificate must relate it to an independently meaningful source interpretation. [Pnueli, Shtrichman, and Siegel: translation validation](https://cs.nyu.edu/home/people/in_memoriam/pnueli/pss00.pdf)

## Exploration, proof reuse, and the map

| Project operation or ambition | Established vocabulary | Relevant distinction |
|---|---|---|
| Fix hypotheses and propose useful conclusions | **Theory exploration**, **conjecture generation**, followed by proof search | Proposed or tested conjectures are not automatically theorems. QuickSpec is a concrete precedent for generating equational conjectures; it does not cover the full proposed interaction. |
| Fix a conclusion and seek sufficient hypotheses | **Logical abduction**, **abductive synthesis** | Search for hypotheses $H$ with background theory $B$ such that $B\cup H\vdash G$, subject to admissibility and consistency constraints. This is broader than retrieving known premises for a prover. |
| Fix both sides | **Theorem proving**, **refutation / counterexample search** | Failure to find a proof supports unknown, not false. |
| Align available and required hypotheses | **Matching/unification**, **rewriting modulo known equivalences**, **proof transport** | Choosing a theorem is premise selection; matching its parameters and justifying a change of hypothesis representation are additional steps. |
| Change assumptions and determine which recorded arguments survive | **Proof dependency analysis**, **incremental proof checking/repair**, **assumption-based truth maintenance** | Joint premises and alternative derivations form AND/OR support. Missing recorded support does not prove semantic necessity or falsity. |
| Find common mechanisms across proof families | **Lemma discovery**, **theorem extraction**, **proof refactoring**, **abstraction discovery** | REFACTOR supplies a concrete precedent for extracting reusable theorems from proofs. Human insight and useful control over variations remain separate evaluation goals. |
| Store repeated structure once | **Hash-consing**, **structural sharing**, **persistent data structures** | Sharing structurally equal nodes does not discover mathematical equivalence. Source occurrences and binder identity still need care. |
| A searchable atlas across mathematical subjects | **Mathematical knowledge management (MKM)**, **formal libraries**, **theory graphs** | A theory graph with checked interpretations has more structure than an untyped graph of related concepts. |
| Transfer mathematics across theories or foundations | **Theory interpretations**, **theory morphisms**, **logical frameworks** | A new output printer alone does not establish a semantics-preserving translation. OMDoc/MMT is directly relevant to this part of the ambition. |
| Mathematical English as input | **Controlled natural language** or **autoformalization** | A constrained authored language and an LLM's interpretation of unrestricted prose have different ambiguity and validation problems. Naproche/ForTheL is a precedent for the former. |

Primary anchors for these correspondences:

- **Theory exploration:** Johansson and Smallbone explain QuickSpec's conjecture generation through term enumeration and testing, and connections to proving. Our goal additionally concerns scoped specification edits and human choice among useful variants. [Conjectures, Tests and Proofs](https://arxiv.org/abs/2109.03721)
- **Abduction:** Piazza, Pulcini, and Sabatini study the search for missing premises relative to a background. Our target is mathematical hypothesis synthesis with restrictions on what counts as a useful answer. [Abduction as Deductive Saturation](https://link.springer.com/article/10.1007/s10992-023-09718-3)
- **Alternative support:** de Kleer's ATMS tracks assumption environments supporting consequences and keeps multiple alternatives. It is a precedent for support bookkeeping, not a ready-made representation of dependent mathematical proofs. [An Assumption-Based TMS](https://www.dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf)
- **Reusable proof structure:** REFACTOR learns to extract reusable theorems and refactors formal proofs around them. Our proposed objective also asks whether such organization helps people understand and vary a family of claims. [REFACTOR](https://proceedings.iclr.cc/paper_files/paper/2024/hash/b21ae5a5df83632324b61b595ab653b9-Abstract-Conference.html)
- **Storage:** hash-consing shares structurally equal values. It can support the representation without settling semantic identity. [Filliâtre and Conchon: Type-Safe Modular Hash-Consing](https://usr.lmf.cnrs.fr/~jcf/publis/hash-consing2.pdf)
- **Mathematical organization:** OMDoc/MMT represents modular knowledge through theories and theory morphisms, enabling reuse through interpretations. It is a close precedent for the atlas and portability ambitions, rather than just a generic graph database. [Representing, Archiving, and Searching the Space of Mathematical Knowledge](https://kwarc.info/people/mkohlhase/papers/icms14-flatsearch.pdf) · [MMT project](https://kwarc.info/systems/mmt/)
- **Readable formal input:** Naproche accepts ForTheL, a controlled mathematical language, and connects it to automated checking. We should compare its handling of mathematical text with our proposed clause authoring. [Naproche publications](https://naproche.github.io/publications.html)

## How to position the research contribution

For a programming-languages audience, lead with **a typed specification IR, source provenance, certified transformations, and canonicalization**. For automated-reasoning researchers, lead with **theory exploration, abduction, premise alignment, and proof reuse**. For mathematical-knowledge researchers, lead with **structured formal libraries, theory interpretations, and navigation across formulations**.

The central research question can then be stated without introducing a private vocabulary:

> Can a structured mathematical specification language, coupled to certified transformations and reusable proof structure, let people formulate and explore useful theorem variants while inspecting substantially less of the underlying proof machinery?

This is a proposed contribution and evaluation question. The existence of a DSL, an e-graph, or a theorem database would not by itself answer it. The project still needs evidence about mathematical authoring and use, alongside compiler fidelity and formal correctness.
