# The complete edit cross, proof subtraction, and relevance

27 November 2026. Assistant analysis of Sam's latest formulation and follow-up. This note owns only the logical interpretation and its consequences. The tables and repaired relevance rule are proposals/deductions, not additional wording attributed to Sam. No software or experiments were run.

The controlling ideas are: work with sets of hypotheses and conclusions; independently hold either side fixed or leave it open; add or remove statements; reuse a sufficiently rich collection of proof terms by eliminating invalid routes; and exclude conclusions obtainable without the proposed assumptions from the relevant consequence view. The earlier [formulation](../vision/my-formulation.md) and [assessment](my-formulation-assessment.md) remain separate.

## 1. Sets, bundles, alternatives, and the meaning of fixed

Fix a background mathematical environment \(B\), a shared typed parameter context \(\Xi\), a hypothesis bundle \(H\), and a conclusion bundle \(C\). A theorem certifies
\[
B;\Xi;H\vdash \bigwedge C.
\]

Within a bundle, all statements are required together. Several candidate bundles are alternatives: the system is not claiming that every proposed hypothesis bundle must hold at once. Empty conjunctions mean true.

The following four edits concern these conjunctive bundles:

- \(H+\): add a condition \(A\), obtaining \(H\cup\{A\}\).
- \(H-\): remove a specified condition from \(H\).
- \(C+\): add a requested conclusion \(D\).
- \(C-\): remove a requested conclusion from \(C\).

Removing a condition does not assert its negation. Adding a disjunctive alternative has a different effect from adding a conjunctive requirement.

**Fixed constrains the agent, not the human's ability to revise the query.** An explicit user edit of a fixed side creates a new query with that revised side fixed. The agent cannot silently make further edits to it. An open side permits explicit proposals for further changes. The requested edit itself remains an anchor: “open” should not let the agent quietly undo the user's addition or deletion.

This last anchoring convention is an interpretation that makes user control precise. If Sam wants an open-side edit to be merely a tentative seed that can itself be reconsidered, that should be stated as a different permission.

The four overall modes are:

| Hypothesis bundle | Conclusion bundle | What the agent may explore |
| --- | --- | --- |
| Fixed | Fixed | Proofs, refutations, alternate derivations of this specification |
| Fixed | Open | Consequences of the fixed setup |
| Open | Fixed | Setups supporting the fixed requested result |
| Open | Open | Explicit tradeoffs and candidate specifications |

## 2. All sixteen explicit user-edit cases

Assume a certified proof for the initial bundle is available. “Old proof survives” below refers to the direct requested edit before any further proposal changes another condition.

| Current mode | User adds a hypothesis | User removes a hypothesis | User adds a conclusion | User removes a conclusion |
| --- | --- | --- | --- | --- |
| **H fixed, C fixed** | Revise and refix H. Old proof survives; check whether the setup is vacuous. | Revise and refix H. Same C must be established without the deleted assumption; repair, refute, or report unresolved. | Revise and refix C. Prove the additional claim from the same H; retain existing evidence. | Revise and refix C. Project the old proof to the retained output. |
| **H fixed, C open** | Revise and refix H. Old conclusions survive; explore what the extra condition makes available. | Revise and refix H. Explore retained, weakened, or replacement conclusions, distinguishing refutation from loss of a known route. | H remains fixed. Establish the requested addition; any proposed changes to the rest of the open conclusion bundle are explicit. | H remains fixed. Retained conclusions are proved; the open bundle can be explored further without treating the deleted output as still requested. |
| **H open, C fixed** | C remains fixed. The direct addition preserves its proof; other hypothesis changes may be proposed without silently withdrawing the requested addition. | C remains fixed. Seek a route under the reduced context or propose explicit permissible replacement conditions. Do not silently re-add the removed assumption. | Revise and refix C. Seek hypothesis bundles supporting the entire stronger goal, starting by checking whether existing H suffices. | Revise and refix C. Existing H suffices; explore weaker or alternative supporting contexts for the smaller goal. |
| **H open, C open** | Old conclusions survive the direct addition. Explore explicit changes on either side, keeping the added condition anchored. | Explore what survives and candidate repairs on either side, keeping the deletion anchored. | Explore supporting hypotheses and explicit changes to the remaining conclusion bundle, preserving the requested addition. | Existing H supports the retained bundle. Explore reduced assumptions and other explicit changes, preserving the requested deletion. |

No cell is excluded, because the table concerns explicit user instructions. A separate table governing **unsolicited agent edits** would exclude edits to locked sides.

The familiar eight cases arise by forgetting whether the **edited side** stays fixed afterward and retaining only: edited side H/C, addition/removal, and opposite side fixed/open. That coarser table gives the immediate mathematical question. The full sixteen-cell table additionally records what further changes remain permitted.

## 3. The exact directions of proof and refutation reuse

For one edit with the other side unchanged:

| Edit | Existing proof | Existing counterexample |
| --- | --- | --- |
| Add hypotheses | Remains valid by ignoring the addition | Valid only if it also satisfies the added hypotheses |
| Remove hypotheses | May need a different route | Remains a counterexample |
| Add conjunctive conclusions | Existing part remains proved; new part needs evidence | Remains a counterexample because the violated old requirement remains |
| Remove conjunctive conclusions | Remains valid after projection | Valid only if it violates a retained conclusion |

These facts follow directly from sets of models. Adding hypotheses shrinks the set of admissible situations. Adding conjunctive conclusions shrinks the set of satisfactory outcomes. The directions reverse under deletion.

For simultaneous edits:

- Add hypotheses and remove conclusions: the old proof transports.
- Remove hypotheses and add conclusions: an old counterexample transports.
- Add both: neither old evidence type automatically settles the result.
- Remove both: neither old evidence type automatically settles the result.

These statements assume the same typed objects, interpretations, and background. Changing a definition, domain, quantifier, or type is not justified by a textual add/remove rule alone.

The same monotonicity applies to complete candidate spaces only when their universe is held fixed. If \(\mathcal C\) is a fixed collection of candidate conclusion bundles, define
\[
\mathcal F(H)=\{C\in\mathcal C:B;\Xi;H\vdash\bigwedge C\}.
\]
Deleting assumptions can only shrink \(\mathcal F(H)\); adding assumptions can only enlarge it. Conversely, within a fixed admissible universe \(\mathcal A\) of hypothesis bundles, asking for more conclusions can only shrink the set of sufficient hypotheses, while asking for fewer can only enlarge it.

Ranked displays need not be nested. A result previously below the top-\(k\) cutoff can become visible after other results disappear or its relevance score changes. Enrichment can also discover a previously unknown consequence while assumptions are being weakened; that consequence was logically available under the old, stronger assumptions too. Neither effect contradicts monotonicity of the underlying logical sets.

Likewise, lists of **minimal** sufficient hypothesis sets need not be nested: strengthening the conclusion can make a previously nonminimal supporting set become minimal. The inclusion guarantee concerns all admissible sufficient sets, not just the currently displayed minimal representatives.

A useful general transport rule is: given
\[
a:H'\Rightarrow H,\qquad p:H\Rightarrow C,\qquad b:C\Rightarrow C',
\]
compose them to obtain
\[
b\circ p\circ a:H'\Rightarrow C'.
\]
This preserves the whole old proof only when the new conditions actually supply its input conditions. If a replacement assumption supplies an internal resource \(M\) without implying all of \(H\), expose and reuse the tail \(M\Rightarrow C\); do not claim the unchanged whole proof applies.

The nominally easy cases are easy for **logical validity**, not automatically for the whole interaction. Adding hypotheses can introduce inconsistency; dropping conclusions can expose a chance to simplify assumptions, but identifying their weakest sufficient replacement is a separate search.

## 4. When DAG subtraction is sufficient

Sam's qualified proposal is sound as a reuse mechanism: with a rich stock of checked proof routes, deleting an assumption can often be handled by filtering routes rather than reproving everything.

The exact guarantee is relative to the stored mathematics. A route remains available if its required assumptions can still be supplied. If all known routes disappear, the conclusion is **unsupported by the current stock**, not disproven.

The graph must distinguish two forms of dependence:

- One proof application can require several premises jointly.
- Several proof applications can independently establish the same claim.

A DAG can encode this by giving proof applications their own nodes and preserving which premises are jointly required. Ordinary binary reachability on a graph of claims alone is insufficient.

For example, suppose the stock contains
\[
A\Rightarrow M,\qquad E\Rightarrow M,\qquad (M\land D)\Rightarrow C.
\]
Then \(C\) has known supports \(\{A,D\}\) and \(\{E,D\}\). Removing \(A\) should disable the first route while retaining the second. Deleting every graph descendant of \(A\) would wrongly delete \(M\) and \(C\).

More precisely, a support index can retain minimal known supporting subsets
\[
\operatorname{Supp}(C)
=\min_{\subseteq}\{S:\text{a stored checked route establishes }B;\Xi;S\vdash C\}.
\]
Under active assumptions \(H'\), a support remains available when its assumptions are supplied by \(H'\). Literal containment is the simplest test; checked entailments can supply more general context mappings.

Two further distinctions prevent incorrect subtraction:

1. **Deleting an assumption does not ban deriving its statement.** If a retained foreground hypothesis \(E\) implies \(A\), deleting the assumption \(A\) can leave an argument using the now-derived \(A\) valid. Remove its assumption leaf, not every occurrence of the proposition.
2. **Deleting an output does not ban using it internally.** From \(H\Rightarrow D\Rightarrow C\), removing \(D\) from the requested bundle \(\{C,D\}\) leaves the proof of \(C\) free to use \(D\). It is not a request to erase \(D\) from the library.

Individual proof certificates can be acyclic while the library's implication relationships contain cycles, including equivalences. A cycle without established premises must not create a proof by supporting itself.

Enrichment supplies new routes, intermediate lemmas, or alternate proofs when the existing stock is inadequate. It can also reveal a smaller support. That improves the current knowledge boundary; it does not retroactively make failed search a counterexample.

## 5. The proposed relevance rule: what it removes and what it does not

Sam suggests excluding conclusions that can be established without the proposed hypotheses. This captures a useful distinction: a result can be true but contribute no new consequence of the selected assumptions.

There is an important counterexample to the stronger claim that this automatically removes padding such as an interesting conclusion conjoined with \(1=1\).

Let \(B\) be ordinary propositional logic and let the foreground hypothesis be \(P\), where \(B\) alone does not prove \(P\). The candidate output is
\[
P\land\mathrm{True}.
\]
The output follows from the foreground hypothesis. It does **not** follow from \(B\) alone, because that would imply \(P\). Therefore the whole-output exclusion rule retains this padded result.

The rule does remove the standalone output \(\mathrm{True}\). To remove irrelevant parts of a bundle, it must inspect components or proved equivalences, not merely whether the entire bundle follows from the background.

There are other limits:

- \(P\) itself follows from the foreground assumption \(P\), but merely echoing it need not be an interesting discovery.
- A derivation can be padded with unnecessary uses of a hypothesis. Syntactic occurrence in a proof is not evidence that the conclusion requires it.
- Failure to find a background-only proof is not evidence that no such proof exists.
- A useful known mathematical tool may already follow from the background. Excluding it from an “additional consequences of H” view need not exclude it from tool search, proof insight, or the atlas.
- The contextual conclusion \(C(x)\) must be distinguished from the complete theorem \(\forall x\,(H(x)\Rightarrow C(x))\). A library can know the latter without knowing \(C(x)\) for an arbitrary \(x\).

The distinction between background and foreground must include mathematical structure carried by types and instances. If the user chooses a group, encoding its group structure in a type-class parameter must not silently make all consequences of that choice count as unrelated background facts.

## 6. A cautious repaired relevance rule

The following is a proposal, not a settled interestingness metric.

For the view “what do these hypotheses add?”:

1. Keep the background, typed objects, and selected foreground conditions explicit.
2. Prefer candidates with checked evidence under the selected conditions.
3. Mark candidates with a known background-only derivation as background-supported, and normally suppress or deprioritize them in this particular view.
4. For a conjunctive output bundle, remove or fold away a component when there is a checked proof that it already follows from the background or from the other retained components alone.
5. Preserve the full original statement and the equivalence/projection evidence so simplification does not silently change meaning.
6. Distinguish “a known proof uses these assumptions,” “a proof avoids them,” and “a counterexample shows that dropping them invalidates this claim.” Absence of a background proof belongs to none of the stronger categories.
7. Rank the remaining candidates by the human's mathematical purpose and the proposed structural/insight heuristics. Foreground dependence alone is not a complete relevance measure.

The redundancy test in item 4 must not use the full active foreground context indiscriminately: that context proves every accepted candidate conclusion, which would make every output look dispensable. Compare components under the declared background and their other retained components, or use another explicitly scoped equivalence relation.

Known inconsistency needs its own label. When the foreground assumptions contain a checked contradiction, explosion can generate every conclusion; those consequences should not be advertised as useful progress. Failure to establish realizability still does not establish inconsistency.

## 7. Witnesses and dependent contexts

Conjunctive bundling is only the simplest case. The requests
\[
(\exists z\,P(z))\land(\exists z\,Q(z))
\quad\text{and}\quad
\exists z\,[P(z)\land Q(z)]
\]
are different. Adding a property of the **same chosen object** may require reconstructing it and rechecking the earlier properties; independently proving another existence result is insufficient.

Likewise, a typed context is an ordered dependency structure. Removing a type, value, or definition can invalidate statements referring to it. Such an edit needs a typed replacement or transport, rather than raw set subtraction.

Preserving a particular construction, a coupling to an old sample, or a stationary region throughout a path can all be expressed among the commitments. Reusing a theorem of existence is not enough when it loses those choices.

## Outcome

The logical edit directions are settled for the stated conjunction semantics. The enriched-proof subtraction idea is valid as incremental reuse of known evidence, provided alternative routes and joint premises remain distinct. It does not itself discover missing mathematics.

The background-only relevance rule is a useful first filter, but its whole-bundle version does not remove tautological decorations and its necessity test cannot be inferred from search failure. Component-level certified simplification and explicit evidence status repair those defects while leaving broader relevance and insight open.
