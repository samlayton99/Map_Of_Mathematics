# Ranking, proof-family compression, and understanding attestations

Targeted primary-source assessment, 27 November 2026. This follows Sam's proposed ranking by use, counterfactual removal, graph shortcuts, shared proof structure across neighboring statements, and a human-readable companion with understanding attestations. It builds on [the earlier formulation comparison](formulation-existing-systems.md). No software or benchmark was run, and no novelty claim is made.

## Six relevant precedent clusters

| Precedent | What it establishes or implements | What it does not establish |
| --- | --- | --- |
| **Kaliszyk–Urban: lemma mining in large proof graphs** | The paper ranks candidate lemmas using recursive dependency counts, reuse counts, statement size, PageRank and graph cuts. Its size penalties address large conjunctions, and it discusses splitting conjunctions in traces. The methods mine HOL Light/Flyspeck proof graphs and are evaluated through downstream automated proving. [Primary paper, §5](https://arxiv.org/pdf/1402.3578). | These scores estimate utility relative to recorded proofs and a proving workload. They do not establish logical necessity or human interest. The paper also distinguishes evaluation scenarios that leak future proof information from more stringent ones. |
| **REFACTOR (ICLR 2024)** | It learns subproof boundaries by expanding human-used lemmas and training a model to recover their proof components. Extracted results are checked and reused to refactor the library. The Metamath experiments report reusable new lemmas, smaller proofs and improved downstream proving. Compression is an observed consequence rather than its explicit training objective. [Published paper](https://proceedings.iclr.cc/paper_files/paper/2024/file/b21ae5a5df83632324b61b595ab653b9-Paper-Conference.pdf). | It does not select a universally best decomposition, prove that shorter proofs are clearer, or demonstrate Sam's human interaction over adjacent hypothesis/conclusion sets. It is strong precedent for discovering reusable structure inside proofs. |
| **LILO, using Stitch and building on DreamCoder** | LILO combines LLM program synthesis, symbolic library compression and generated names/documentation. This explicitly separates shared structure from its interpretable presentation. It reports improved synthesis using learned libraries in three supplied program-synthesis domains, including experiments using human task descriptions. [Primary paper](https://arxiv.org/html/2310.19791v1). | Its task-solving results are not a certificate that a person understands a mathematical proof. Its supplied languages and domains are substantive inputs. The relevant hypothesis for Sam is corpus-level shared abstractions with useful names, not that arbitrary mathematical libraries are already solved. |
| **MATHsAiD** | It distinguishes temporary facts, retained lemmas and theorems presented as interesting. Filters concern redundancy, proof sketches, theorem-producing rules and whether a result has a trivial proof. This is direct precedent for using proof contents and existing theory to control what is shown. [Primary paper](https://www.pure.ed.ac.uk/ws/files/38413907/10.1007_2Fs10489_017_0954_8.pdf). | Its criteria are designed heuristics; they do not define mathematical interest objectively. An implementation's concept of a trivial proof can differ from a person's relevant insight. |
| **Lean blueprints** | Human-authored exposition can link definitions, statements, proofs and dependencies to formal declarations. The official documentation describes declaration links and author-supplied formalization markers. [Official project](https://github.com/PatrickMassot/leanblueprint). | A link or supplied checkmark is not itself verification that the prose faithfully expresses the Lean statement, nor that a reader understands it. This supplies useful companion-document infrastructure; semantic alignment and understanding remain separate evidence. |
| **Proofgold and its explorer** | Proofgold already combines a formal proof checker, theory/document publication, hash-based identities, provenance and a blockchain. Its 2025 explorer provides navigation over formal content. [Proofgold paper](https://drops.dagstuhl.de/storage/01oasics/oasics-vol105-fmbc2022/OASIcs.FMBC.2022.4/OASIcs.FMBC.2022.4.pdf), [explorer paper](https://arxiv.org/abs/2509.08267). | The ledger does not make an arbitrary theory consistent, prove informal/formal alignment, or certify human understanding. A formal checker establishes derivability under the encoded theory; consensus records accepted publication state. This is a direct precedent, not a reason to accept or reject a blockchain for Sam's requirements in advance. |

## Support, necessity and counterfactual value are different

The following distinctions are mathematical analysis, rather than performance claims from those systems.

1. **Recorded support:** a particular proof invokes lemma \(L\), or a particular subproof uses hypothesis \(H\). This is a fact about that derivation.
2. **Known alternative support:** another stored proof reaches the same result without that invocation or hypothesis. This immediately refutes the claim that the recorded support is the only known route.
3. **Bounded counterfactual cost:** after hiding a lemma from a prover, it needs more steps, produces a larger proof, or fails within a specified budget. This measures the usefulness of a shortcut under that procedure and budget.
4. **Logical necessity of a hypothesis:** removing it permits a counterexample to the theorem, or another appropriate semantic argument establishes the distinction. Failure to recover a proof is insufficient.

In particular, removing a proved lemma from a consistent formal library normally does not remove its logical consequences: its proof can be inlined using the remaining foundational material. The interesting counterfactual is the work that must be reconstructed, the extra representation size, or the loss of accessible routes. These may be very valuable, but they should not be labeled logical necessity.

The same distinction applies to statements that hold without the current hypotheses. Their *incremental contribution to this hypothesis-centered exploration* may be zero while their global mathematical value is large. Marking a result as independent of the supplied hypotheses can be more informative than deleting it from the atlas.

## What a principled compression score would need to charge

Sam's shortcut intuition fits established library learning: judge a candidate abstraction against the collection of arguments expressed through it, while charging for the abstraction itself. A name must not make a large hidden proof free.

A useful research comparison should keep at least these quantities distinct:

- The cost of stating the lemma or interface, including its prerequisites.
- The cost of establishing it once.
- Savings across the family of subsequent proofs.
- The difficulty of adapting it when assumptions or conclusions change.
- The amount of mathematics a human must understand to use it safely.

These need not move together. A slightly longer proof can reveal a shared mechanism across several neighboring theorems; the shortest independent proofs might obscure that mechanism. Retaining several certified proof presentations, with different purposes, is therefore compatible with Sam's objective. There is no obligation to select one globally shortest proof as the only representative.

A counterfactual compression estimate should state its reference library, corpus, allowed refactorings, and resource budget. It should separate actual reductions obtained by verified rewriting from estimates of reductions an optimizer might find. Repeated synthetic variants should not automatically count as independent evidence of broad usefulness.

## A sparse, connected graph needs mathematical edge semantics

“Few edges with good connectivity” is a promising compression intuition only after specifying what the connections mean and what reachability must preserve. A spanning tree is sparse and connected, but is not thereby a faithful mathematical library.

A theorem application often needs several premises jointly. Representing it by unrelated ordinary edges can erase that conjunction. A dependency structure must retain the inference step and its complete input context, whether represented as a hyperedge, an explicit application node, or another faithful form. Merely removing an edge to improve a graph score is not a valid refactoring.

Conversely, many explicit edges may be derivable compositions of a smaller set of checked transformations. Those are candidates for compression if the reconstruction remains available. The proper target is a concise presentation preserving supported mathematical operations and distinctions, not graph sparsity alone.

For conclusions like \(C\land(1=1)\), the first step is to recognize that the added conjunct gives no new information relative to the base theory. Store the certified equivalence or normalization, rather than awarding a new discovery merely because a new node was created. This is a local, provable redundancy judgment; it does not require solving general mathematical interestingness.

## A human companion and an understanding attestation can add real evidence

A human-readable account linked to the exact formal development serves a different role from kernel checking. It can explain the intended objects, important choices, mechanisms, and relationships among variants. A human-written or human-reviewed companion can expose a mismatch between what was intended and what was formalized, even when Lean correctly checks the formal statement.

There are at least three distinct attestations:

- **Formal check:** this exact artifact was accepted by this checker/environment under these axioms.
- **Alignment review:** the informal statement or explanation corresponds to these formal declarations and their scope.
- **Understanding report:** this person reports understanding this specified part, at this stated level.

The third is useful social/epistemic evidence. It should not be presented as another mechanically decidable truth value. “I understand the statement,” “I can follow the argument,” and “I can use the construction on a new case” are different claims. They may all be worth recording without pretending to observe a person's internal understanding directly.

Attestations should refer to exact versions of the companion and formal artifacts, name their scope, and distinguish the reviewer from the author. A later edit should not silently inherit the old review. That is an evidential requirement; it does not prescribe a particular storage platform.

The granularity remains an open design choice. One literal PDF for every kernel proof or auxiliary lemma could overwhelm the same users the system is intended to help. A human account organized around a theorem family, with links to the covered variants, is one possible way to preserve Sam's intent. This is an assistant proposal, not a change to Sam's stated requirement.

## What a blockchain-type record adds

A signed, tamper-evident record can bind an identity, an artifact version and a scoped claim, and preserve the history of later revisions or withdrawals. A blockchain can additionally provide replicated agreement on publication order/state under its consensus assumptions, particularly when participants do not want one operator to control the record.

Some of that function is also available through signed append-only transparency logs. Certificate Transparency specifies Merkle inclusion and consistency proofs; its purpose is making publication and log behavior auditable, not establishing the truth of the logged assertion. [RFC 9162](https://www.rfc-editor.org/rfc/rfc9162.html).

The useful question is therefore what coordination guarantee Sam wants: exact-version attribution, an auditable history, decentralized publication, incentives, or some combination. A blockchain is a legitimate option for some of those goals. Its presence would not turn an “I understand” signature into proof of understanding, certify a PDF's mathematics, or replace the proof checker. Those distinctions remain even if all records are immutable.

## Research implication

The sources give strong reasons to investigate support, graph shortcuts and shared abstractions as ranking signals. They also show why the signals should remain a portfolio rather than a single definition of importance. Proof derivations, theorem-family relationships, human explanations and signed reviews provide different evidence. Preserving their links while keeping their meanings separate is more defensible than merging them into one confidence score.

This note concerns research design and evidence semantics. It does not select a blockchain, prescribe a universal ranking formula, claim that a PDF proves understanding, or claim that the complete proposed system is novel.
