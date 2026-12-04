# The best idea so far: a language for mathematical formulation

Consolidated December 4, 2026. This is the current synthesis, not a final architecture or a claim that the research problem is solved. It incorporates the final decisions in **Organize repo into map and code folders**, read alongside **Consider New Ideas**, the supplied DSL documents, and the repository evidence. Earlier proposals remain in the [source archive](../archive/README.md).

## Description in established terminology

This is a **human-oriented mathematical specification language**, with a **typed, scoped intermediate representation (IR)**, a **dependent context (telescope)** and target proposition, and **elaboration to Lean**. The proposed normalization problem is **canonicalization modulo a specified equivalence relation on formulations**. Later stages connect to **theory exploration**, **logical abduction**, **proof refactoring**, and **mathematical knowledge management**.

These terms locate the project among existing work; they do not claim that its standard components are inventions. Lean supplies a precedent for elaboration and source-linked metadata; OMDoc/MMT addresses modular mathematical knowledge and theory interpretations. The research question here is whether organizing edits and proof reuse around mathematical formulations gives people useful control over mathematics with less need to inspect underlying arguments. [Lean elaboration](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/) · [MMT](https://kwarc.info/systems/mmt/)

The [field terminology guide](field-terminology.md) gives the detailed vocabulary, primary references, and a short expert-facing description. It also separates candidate techniques such as e-graphs from guarantees the project has actually established.

## What we are trying to make possible

We want people to work with mathematics beyond the amount of argument they can hold in their heads. They should be able to formulate a situation, use its consequences, change its assumptions, and recognize new possibilities while a formal system checks the underlying reasoning. They should also be able to inspect the particular detail that matters when an abstraction stops being sufficient.

The organizing intuition is **“proofs are going to become cheap.”** This is a premise for deciding what to build toward. It is not a measured claim that our software can prove arbitrary theorem variants cheaply. Under that premise, the scarce contribution shifts toward choosing questions, discovering useful structure, and making the resulting mathematics accessible to humans.

The programming analogy concerns capability. A useful mathematical language should let a person construct and modify something they could not manage by following every implementation step. A searchable store of proofs, an explanatory dashboard, or a faster prover can contribute machinery, but their existence alone does not demonstrate that capability. The earlier atlas experiments made this distinction especially clear: working storage, checked applications, and persistence did not establish a better way to think mathematically.

The long-term scope has three connected parts:

1. **Formulation and verification:** express mathematical requirements and guarantees, vary them, and obtain checked evidence or an honest unresolved outcome.
2. **Proof insight:** expose the mechanisms that explain why several related claims work and what changes when a condition changes.
3. **Organization and search:** let mathematics accumulate in a shared, reusable structure that humans and agents can navigate at different levels of detail.

Linear algebra is the setting for developing the ideas with Sam. The wider tests remain using or doing group theory more effectively, understanding his higher-dimensional origami proof, and understanding and simplifying a sprawling AI-generated formal argument. These are validation ambitions, not completed results. Domain-specific mathematical libraries are expected; a different bespoke language for each demonstration would miss the goal. [Intuitions and validation tasks](../archive/consider-new-ideas/vision/sam-intuitions.md)

## The strongest concrete starting point

**Make a mathematical formulation an explicit, editable object.** A theorem has a context describing what is supplied or assumed and a target describing what is guaranteed. Both contain scoped clauses and share references to the same objects. Definitions belong in this first stage too.

Treat this as a **context–goal pair**: $\Gamma$ is the context and $G$ is the target. The notation $\Gamma \vdash G$ describes the judgment we seek to establish, not an assertion that the pending goal is already proved. The context is an ordered sequence of declarations, assumptions, and local definitions. Each entry can depend on earlier entries. The target is a nested logical expression that can introduce its own local inputs, witnesses, conditions, and definitions. Calling these two interconnected DAGs is useful, provided we retain the different meanings of containment, scope, and references.

Consider a square real matrix $A$ and a vector $b$. A schematic statement is:

```text
context
  let n be a natural number
  let A be an n-by-n real matrix
  let b be a real vector of length n
  assume A is invertible

target
  there exists x in R^n such that
    A*x = b
    for every y in R^n
      if A*y = b, then y = x
```

This is illustrative mathematical notation, not the prototype's exact parser syntax. The same $x$ occurs in existence and uniqueness. It can depend on $A$ and $b$. The variable $y$ and its equation are local to the uniqueness claim.

Now three changes have three different meanings. Removing invertibility leaves a well-formed claim that can be false. For the zero matrix and nonzero $b$, existence fails; for the zero matrix and zero $b$, uniqueness fails when $n>0$. Removing the uniqueness clause asks only for existence. Removing the declaration of $A$ leaves unresolved references, so there is no well-formed statement to prove. A useful representation makes these differences explicit before proof search begins.

The four working clause families are:

| Family | Responsibility |
|---|---|
| **BIND** | Introduce a typed input or existential witness with a scope. |
| **DEF** | Name a specified term determined by the objects in scope. |
| **ASSERT** | State a proposition, including an equation or a named mathematical property. |
| **COMP** | Combine clauses using logical operations such as conjunction, implication, and negation. |

Hypothesis and conclusion are roles determined by position. They are not two different kinds of mathematical proposition. A definition of $G=A^{\mathsf T}A$ supplies a particular object; an existential clause promises some object meeting conditions. Scope must preserve that distinction and the allowed dependencies of each choice.

These families are a well-tested starting representation. They do not settle the final syntax or storage model. In particular, the current implementation stores recursive clause occurrences and Lean expression payloads; it is not yet a fully shared, backend-independent DAG store. [Detailed structure](theorem-language.md) · [Implementation](../statement_dsl/README.md)

## Human clauses, author presentation, and common compilation

The human formulates the mathematics in clauses. The type checker checks that the objects, references, and propositions make sense. The compiler translates the formulation into the formal backend. This division should let the human think in mathematical concepts rather than reconstruct Lean's implementation details.

**A named property can remain a clause.** “$a$ and $b$ are coprime” is enough. The author need not unfold primality, divisibility, or existential witnesses before compiling it. Opening a definition or selecting a characterization is useful when the intended operation needs it; compulsory expansion is not a requirement.

There are two related but distinct commitments in the latest discussion:

- **Presentation follows the author.** Keep the source and its chosen context–target split so the person can work with the formulation they wrote.
- **Compilation uses a common representation.** Starting from any admitted member of the same mathematical equivalence class must select the same representative under the same library and compilation rules.

For example, supplying $x$ and assuming $P(x)$ in the context with target $Q(x)$ can express the same proposition as supplying $x$ with target $P(x)\Rightarrow Q(x)$. Reimporting one as the other is acceptable if the mathematics is preserved. We already have the author's source; recovering its exact wording or split from Lean is not the correctness criterion.

This is stronger than deterministic printing. A compiler can deterministically preserve two equivalent inputs and still produce two different outputs. The required representative must be independent of the starting member of the supported class. **That guarantee is a design requirement; the current prototype does not supply it.** Class membership, admissible transformations, checked evidence, and the selection rule are central open work.

Naming a property also differs from explicitly selecting one of its characterizations. Writing `Coprime(a,b)` delegates a representation choice. Writing a particular gcd equation makes an explicit formulation choice. The source needs to retain that distinction even when both happen to lower to the same Lean expression. Under appropriate domains and assumptions, the map should record checked relationships between the formulations.

The final chat requires common compilation within a class; the preceding discussion also preserves explicit characterization choices as distinct formulations. Both can be retained by distinguishing authored formulations from their compiled representatives. Exactly which formulations are admitted to which class, and what operations respect the explicit choice, still needs specification. This document records the requirement without pretending that the quotient or its algorithm has been chosen.

**Here “formulation equivalence” cannot simply mean arbitrary provable logical equivalence.** Any two proved closed propositions imply each other, so that relation would identify all established theorems. The admissible transformations and preserved mathematical interface must be specified. Checking an equivalence certificate is also distinct from discovering one or computing a canonical form. This sharpens the open class-membership question; it does not select a relation in this document.

A practical first theory of equivalence should name its supported transformations and conditions. Renaming bound variables, reordering independent declarations, moving suitable outer assumptions across the context boundary, and applying registered mathematical equivalences are different operations. General mathematical equivalence is not established merely because two graphs look alike. Quantifier order and shared witnesses remain part of the mathematics.

## How the language should support exploration

The discussion converged on three anchored query modes:

| Fixed information | Question |
|---|---|
| Context and target | Can this exact claim be proved or refuted? If neither is established, report unknown. |
| Context | Which useful guarantees follow? |
| Target | Which useful contexts would suffice? |

Leaving both sides unrestricted gives no mathematical anchor. It is outside this basic query model. On an open side, filtering candidates for a property and editing the property out of every candidate are different requests; the precise matching policy remains open.

Adding an assumption or removing a required conjunct can transport an existing proof when the edit is well scoped and the retained claim is unchanged. Removing an assumption or adding a required conclusion generally requires new evidence. Removing the last recorded proof route means that support is missing from the current record, not that the claim is false. Several premises may be needed together for one route, while alternative routes can independently establish the same result.

The statement graph tracks what is needed to *form* the claim. A proof tracks one way of establishing it. A counterexample can establish that the modified claim fails. Those are separate kinds of evidence. In the matrix example, the target refers to $A$ and $b$ without referring syntactically to evidence of invertibility; that does not make invertibility mathematically irrelevant.

LLMs would propose variants, search for constructions or proofs, and help translate mathematical English into clauses. Formal checking would validate the exact produced statement and evidence. Type checking a statement does not prove it, and a proof of a mistranslated statement does not establish what the author intended. [Edits and query semantics](10-recent-ideas.md)

## The best ideas for the later proof and map stages

The most promising proof-organization idea is **shared mathematical structure across variations**. If several hypothesis bundles supply a common intermediate construction or property, and several conclusions use it, that intermediate object may explain the family. A longer individual proof could be preferable if it exposes a mechanism that makes many nearby questions easier to understand and modify.

This remains a research hypothesis. Saving a human-supplied intermediate lemma or drawing its dependencies does not show that the system discovers useful abstractions. A candidate objective should account for the cost of the shared definitions and proofs as well as the remaining work across the family. Reuse frequency, proof length, graph distance, and compression are possible signals; none alone measures mathematical usefulness or human understanding.

A particularly concrete later step from the final discussion is **align equivalent hypotheses before searching further**. Compare what the current context provides with what a proposed theorem application requires. If the available property and required property have a checked equivalence under the current assumptions, align them first. The map's role becomes a supply of known relationships, usable constructions, and alternative routes.

The broader ambitions also include systematic tool–problem matching, efficient diffs between related proofs, inspectable key moves, and a common structure accessible through human interfaces and agent tools. Human understanding reports may provide additional evidence about an explanation. They are distinct from kernel correctness; a ledger or blockchain is not a settled architectural choice.

The mathematical atlas may contain cycles of implication and equivalence even when an individual scoped expression or derivation is acyclic. We should not force every relationship into one undifferentiated DAG. [Proof-family ideas](../archive/consider-new-ideas/research/formulation-graph-objectives.md) · [Sam's formulation](../archive/consider-new-ideas/vision/my-formulation.md)

## Where the evidence puts us

The repository contains a substantial research base and a working statement prototype. It has not yet demonstrated the full higher-level mathematical environment.

| Evidence | What it supports | What it does not establish |
|---|---|---|
| 30,797 selected mathlib statements reconstructed as identical Lean expressions; 36 named familiar cases included | Fidelity of the implemented clause extraction and reconstruction on the tested corpus | Common normalization of mathematically equivalent formulations, human authoring quality, or proof generation |
| 30 directed adversarial fixtures, 3,072 generated logical checks, malformed-edit and annotation regressions | Tested preservation of scope, connective meaning, and witness identity; rejection of specified invalid edits | A proof of compiler correctness for all inputs |
| Checked clause edits and selected library views, including IVT, unique existence, and nonemptiness | Concrete edits and certified changes of presentation are feasible | Automatic discovery or selection of all useful characterizations |
| Graph output and worked IVT/division illustrations | The implementation can expose its clauses and references visually | A validated general interface for mathematical reasoning; the IVT grouping is hand-designed |
| Earlier MathRecord extraction, replay, and graph studies | Reusable formal infrastructure, evidence fixtures, and lessons about proof granularity | A solution to mathematical organization or autonomous proof of arbitrary variants |

The corpus contained 26,056 atomic target roots, including 15,984 equalities. Atomic does not mean unusable: a named property or equation may be exactly the clause the author intends. Optional checked views are needed when an operation must reach inside that property. The sharing probe also exposed 32,767 clause occurrences for only 15 distinct logical subexpressions, so graph sharing remains an engineering question with a concrete motivating case.

The older proof-search work reports exact replay of 380 reference theorems and 8,252 nodes. Those are historical conformance results. Its DEV80 cases were reused during development, and reference-guided/oracle results must not be treated as an independent generalization result. The map's dated reports retain the detailed qualifications. [Corpus findings](../statement_dsl/evaluation/mathlib-findings.md) · [Library views](../statement_dsl/evaluation/mathlib-views.md) · [Map evidence and limits](map-and-conversations.md)

The map history also contains an important negative result. On the recorded 60-theorem premise-retrieval comparison, map hints gave recall@10 of 0.464, compared with 0.444 and 0.476 for two unaided LLM runs; map-only recall was 0.098. This did not establish a useful retrieval advantage. Deterministic, auditable structure remains valuable infrastructure, but it must earn its relevance to the current language through the mathematical work it enables. [Historical retrieval assessment](../../map/studies/phase6_stable_local_geometry/LLM_VS_MAP_DEEP.md)

## What is settled, and what still needs to be worked out

**Settled direction:** work first on theorems and definitions; use explicit scoped clauses with context and target; allow named properties to remain intact; preserve the author's presentation separately; preserve the mathematics through compilation; require a common compiled representative within each supported equivalence class; and keep formation, proof, and relevance distinct.

**Strong candidates with implementation support:** the four clause families, explicit binder identities, a Lean backend, local definitions, and checked optional views. Python-style blocks and graph views are useful presentation candidates. Hash-consing is a storage proposal, not an adopted solution.

**Open in the statement/definition stage:** the exact equivalence classes and their checking rules; representative selection with independence from the starting member; context–target passing and discharge rules; a data model that retains explicit characterization intent; reusable top-level definitions authored in the DSL; human mathematical syntax and diagnostics; visual presentation; bidirectional Lean compilation at the intended mathematical level; LaTeX/mathlib packaging; other backend interpretations; and LLM-assisted English-to-DSL translation. Several of these have prototype fragments, not complete solutions.

**Later:** proof-term representation, key moves, efficient proof diffs, directed LLM proof construction, the broader mathematical environment, and the full workflow for navigating and changing it. Sam explicitly put the structure first and the larger interface later. Small authoring examples can test whether the structure captures the intended claim without turning this stage into a new UI project.

The next substantive advance would be a precise, checked account of the supported equivalences and representative selection, exercised on familiar theorem and definition variants. It should show that different admitted formulations converge to the same compiled representation while preserving the authored choices needed for subsequent edits. That is a proposed next research milestone, not work completed by this cleanup.

The current achievement is a clearer candidate for the first abstraction and evidence that its basic clause representation works. The central research question remains whether working with these formulations, and later with shared proof mechanisms, lets a person make useful mathematical moves that were previously out of reach.
