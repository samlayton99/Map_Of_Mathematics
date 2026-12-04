# Hypotheses, conclusions, and the organization of proof families

27 November 2026. Assistant analysis of Sam's follow-up to [My formulation](../vision/my-formulation.md). Sam broadly agreed with the preceding assessment and asked for the full cross of fixed/not fixed, hypotheses/conclusions, and adding/subtracting statements. The interpretations and proposals below are deductions to consider, not further claims attributed to Sam. This is research analysis; no implementation or model experiment was run.

The main implication is that the language should let someone deliberately vary a mathematical specification while preserving selected commitments. Its persistent structure should explain what survives, what becomes possible, and what needs new reasoning. Proof reuse and proof insight then concern the same changes.

## 1. What is fixed, and what does adding a statement mean?

Write a specification as
\[
H(x)\Longrightarrow C(x),
\]
where \(x\) denotes the mathematical objects under discussion, \(H\) their assumed properties, and \(C\) the requested properties or results. A theorem normally quantifies over \(x\). The underlying types, definitions, quantifiers, and library environment are part of the specification.

For the tables below, a list of hypotheses means they hold **together**; a list of conclusions means **all** are requested. Thus:

- Add a hypothesis \(A\): replace \(H\) by \(H\land A\).
- Remove a hypothesis: remove a conjunct from \(H\).
- Add a conclusion \(D\): replace \(C\) by \(C\land D\).
- Remove a conclusion: remove a conjunct from \(C\).

Removing \(A\) does not mean assuming \(\neg A\). Removing a conclusion does not assert that it is false. Adding an alternative using “or” has different logical effects. These distinctions must be represented explicitly.

In the eight-case table, **fixed means the opposite side must stay unchanged**. The selected edit is the deliberate change. If the other side is open, the system may propose explicit compensating changes there. “Open” does not authorize silently undoing the requested edit.

There are also four overall modes, covering independent choices about holding either side fixed:

| Hypotheses | Conclusions | Activity |
| --- | --- | --- |
| Fixed | Fixed | Verify or refute this exact specification; inspect or reorganize its proofs. |
| Fixed | Open | Explore what follows from this situation. |
| Open | Fixed | Explore what situations support this result. |
| Open | Open | Explore tradeoffs and formulate a worthwhile problem. |

A user can deliberately revise a previously fixed side to create a new query. The agent cannot make that revision secretly. Fixing a side need not freeze irrelevant typography or bound-variable names; it preserves the mathematical commitment. A certified reformulation can be displayed as such.

In practice, some individual statements may be protected while others remain open. These four modes are the coarse cases, not a requirement for all-or-nothing control.

For the literal cross of both fixed/open flags with every proposed edit, the permission table is:

| Mode | Add hypothesis | Remove hypothesis | Add conclusion | Remove conclusion |
| --- | --- | --- | --- | --- |
| Both fixed | Excluded | Excluded | Excluded | Excluded |
| Hypotheses fixed; conclusions open | Excluded | Excluded | Allowed | Allowed |
| Hypotheses open; conclusions fixed | Allowed | Allowed | Excluded | Excluded |
| Both open | Allowed | Allowed | Allowed | Allowed |

The eight allowed cells are the eight interactions below. “Excluded” means excluded from the current query; the user can explicitly start a revised query.

The later [full sixteen-cell analysis](formulation-edits-and-proof-organization.md#2-the-literal-full-cross-sixteen-cells) treats each edit as explicitly requested by the user. In that table no cell is excluded: editing a fixed side creates a revised query with that side fixed at its new value. The exclusions here concern changes the agent may make without such a request.

## 2. The full eight-way cross

Assume first that a proof of the original specification is available.

| Deliberate edit | Other side | Mathematical question | What carries over, and what remains to do |
| --- | --- | --- | --- |
| **Add hypotheses** | Conclusions fixed | “Does this result still hold in this more restricted situation?” | The old proof still applies. Check whether the added conditions make the situation impossible or are already consequences of the old conditions; inspect whether a different proof exposes something useful. |
| **Remove hypotheses** | Conclusions fixed | “Can I obtain the same result under fewer assumptions?” | This asks for a generalization. Reuse a route that avoids the removed conditions, establish their former role another way, find a counterexample, or leave the question unresolved. |
| **Add conclusions** | Hypotheses fixed | “What more can I establish from the same situation?” | Existing conclusions stay proved. The new conclusions need evidence, possibly from intermediate results already retained inside the proof. |
| **Remove conclusions** | Hypotheses fixed | “What if I only care about this part of the result?” | The retained conclusions are already proved. Their proof may simplify or reveal fewer necessary inputs for a later query; those inputs remain fixed in this query. |
| **Add hypotheses** | Conclusions open | “What new possibilities does this extra structure buy?” | Old conclusions remain available. Search for additional or sharpened conclusions and expose how the new assumption helps. Adding an assumption need not produce anything interesting. |
| **Remove hypotheses** | Conclusions open | “What survives, and what can replace what fails?” | Retain supported conclusions; distinguish refuted claims from claims whose known proofs no longer work. Propose weaker or different conclusions with evidence. |
| **Add conclusions** | Hypotheses open | “What conditions would let me obtain this stronger result?” | First check whether existing hypotheses suffice. Otherwise propose admissible supporting changes. Recheck the whole requested conclusion package under each candidate. |
| **Remove conclusions** | Hypotheses open | “Now that I want less, which assumptions can I dispense with?” | The old hypotheses suffice, but may be excessive. Search for weaker or different sufficient conditions and a proof exposing the reduced requirements. |

The first four cases isolate a change. The last four investigate its consequences or negotiate a new specification.

For the open cases, an answer must report the complete resulting specification. A valid theorem obtained by changing the other side is a proposed variant, not a proof that the original fixed request succeeded.

“Add more assumptions” and “ask for less” both make a theorem easier to satisfy, but do different mathematical work. More assumptions describe fewer situations. Fewer conclusions promise less about a situation. Keeping those distinctions visible is part of the user's control.

## 3. Simultaneous changes and the direction of evidence

The eight cases describe interactions. For completeness, here is the logical cross when both sides actually change. “Reuse” means the old proof is sufficient by ordinary logical composition, possibly with a wrapper. “New reasoning” includes searching for an already stored applicable proof; it does not necessarily mean inventing a new argument.

| Hypothesis edit / conclusion edit | Add conclusions | Keep conclusions | Remove conclusions |
| --- | --- | --- | --- |
| **Add hypotheses** | No automatic answer: do the extra assumptions justify the extra conclusions? | Reuse the proof. | Reuse the proof. |
| **Keep hypotheses** | New evidence for the added conclusions. | Reuse, inspect, or refactor. | Reuse the proof. |
| **Remove hypotheses** | New reasoning: ask for more from less. | New reasoning: generalize. | No automatic answer: does asking for less compensate for assuming less? |

These are guarantees from the edit alone, not predictions of difficulty. A removed assumption may be redundant. A new conclusion may already be available. Two differently written conditions may be equivalent.

Counterexamples move in the other direction. Suppose an object satisfies the original hypotheses but violates the requested conclusions.

| Edit, with the other side unchanged | Existing proof | Existing counterexample |
| --- | --- | --- |
| Add hypotheses | Carries over. | Carries over only if the example satisfies the added hypotheses. |
| Remove hypotheses | Must check or find a route avoiding them. | Carries over. |
| Add conclusions | Must establish the added claims. | Carries over: the previously violated claim is still required. |
| Remove conclusions | Carries over. | Carries over only if a retained conclusion still fails. |

A counterexample therefore marks a meaningful boundary in the same atlas as the proofs. In particular, an example refuting the old claim also refutes a new claim with fewer hypotheses and more conclusions. Neither a failed search nor a timeout has this status.

Adding contradictory hypotheses preserves the conditional theorem but makes it vacuous. That is mathematically different from making useful progress. Known inconsistency, demonstrated realizability, and unresolved realizability should stay distinct; exhaustive consistency checking is not a prerequisite for all exploration.

## 4. A general law for proof reuse

There is a simple exact rule underneath the tables.

Suppose \(p\) is a proof of \(H\Rightarrow C\). For a proposed new specification \(H'\Rightarrow C'\), suppose we have checked bridges
\[
a:H'\Rightarrow H,
\qquad
b:C\Rightarrow C'.
\]
Then a proof of the new specification is
\[
p'=b\circ p\circ a.
\]

The first bridge supplies what the old argument requires. The old argument runs unchanged. The second bridge extracts or transforms what it provides into the requested conclusion.

Adding hypotheses and removing conclusions are the simplest instances. If a replacement condition establishes an internal property \(M\) without implying the original hypothesis \(H\), this rule does not reuse the entire old proof. Instead, expose and reuse the suffix \(M\Rightarrow C\), as described in the next section. Replacing compact support by another route to an integrability condition can have this form.

This gives precise content to minimal rewriting: reuse the checked argument wherever its mathematical requirements are supplied, and prove the bridges. It does not promise that every useful edit has such a convenient factorization.

For general dependent mathematics, these are typed substitutions and context mappings, not merely functions between strings. The same notation may conceal changed types, definitions, witnesses, or quantifiers. Each bridge has to mean what the query intends.

An important qualification: two proved, closed theorem propositions are both true, so ordering them solely by logical implication does not recover the distinctions we want. The useful comparisons here concern their **hypothesis and conclusion conditions on the same objects**, and the particular constructions and evidence relating those conditions.

## 5. The organizing object is a family of arguments

I would now investigate a family of scoped specifications with several derivations and checked relationships between variants. A single proof file is too narrow; a theorem statement alone hides the mechanisms needed to ask the next question.

There are three kinds of structure to preserve:

1. **Specifications and their relationships.** What is assumed, what is promised, what was edited, what is held fixed, and which implications or equivalences have been established.
2. **Mathematical derivations and constructions.** Which intermediate facts jointly enable a move, which alternative routes exist, and which witnesses or functions the argument actually produces.
3. **Formal evidence.** Shared checked declarations and terms, with their binding and library environment. Proposed work and failed searches are recorded separately from evidence.

This does not mandate three databases or a particular file format. It identifies distinctions that cannot safely be collapsed.

Proofs of the same proposition can be logically interchangeable while revealing different constructions or opportunities for variation. Lean's proof irrelevance makes that separation especially clear. The identity of an explanatory derivation must therefore be retained separately from the proposition it proves. [Lean language reference](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/).

### How a useful intermediate concept might emerge

Suppose several hypothesis variants \(H_1,H_2,\ldots\) can each establish an intermediate property or construction \(M\). Several useful conclusions \(C_1,C_2,\ldots\) follow from \(M\):
\[
H_i\xrightarrow{a_i}M\xrightarrow{b_j}C_j.
\]

Every checked pair of compatible arrows gives a reusable argument \(b_j\circ a_i\). We need not keep independently rediscovering all the combinations.

More importantly, \(M\) can explain the family:

> These different assumptions all provide this resource. Once it is available, these conclusions become accessible.

After a hypothesis edit, the user can ask whether \(M\) is still available. After a conclusion edit, the user can ask whether \(M\) is enough. That is a candidate mathematical abstraction with an intelligible role in both directions.

The research step is discovering a useful \(M\), not drawing the arrows after an expert supplies it. An LLM could compare related arguments, identify a common obligation, propose a more general intermediate lemma, and prove the new factorization. This may require new mathematics or a substantially different proof.

Not every family factors through one useful intermediate object. Some require several jointly used facts, incomparable routes, or constructions depending on different choices. Packaging all theorems into a giant conjunction would create a formal middle object without producing a useful abstraction. Common syntax alone does not select the right \(M\).

This is where the proof-organization intuition becomes a research hypothesis: **the changes a person wants to make may reveal which mathematical boundaries should become visible and reusable.**

### A small example in linear algebra

Let \(T\) be a linear map on a finite-dimensional real inner-product space. Consider the assumptions:

- \(T^2=T\): applying \(T\) twice has the same effect as applying it once.
- \(T^*=T\): \(T\) is self-adjoint.

The first assumption alone gives the unique decomposition
\[
x=Tx+(x-Tx),\qquad Tx\in\operatorname{im}T,\quad x-Tx\in\ker T.
\]
Indeed, \(T(x-Tx)=Tx-T^2x=0\). The intersection of image and kernel is zero because an image vector is fixed by an idempotent map.

The second assumption alone makes image and kernel orthogonal:
\[
\langle Tu,z\rangle=\langle u,Tz\rangle=0
\quad\text{when }z\in\ker T.
\]

Together they make the displayed decomposition orthogonal. The natural organization separates the decomposition mechanism from the orthogonality mechanism and then combines them.

If we remove self-adjointness, the decomposition survives. Orthogonality can fail: for
\[
T=\begin{pmatrix}1&1\\0&0\end{pmatrix},\qquad x=(0,1),
\]
the two summands are \((1,0)\) and \((-1,1)\), with inner product \(-1\).

If instead we stop requiring orthogonality and allow hypotheses to change, the same organization immediately suggests dropping self-adjointness. Forward and backward exploration use the same mathematical structure.

This example illustrates the principle; it is not a proposed linear-algebra-specific engine or evidence that automatic concept discovery has been solved.

## 6. What a proof change should explain

A useful mathematical difference should answer:

- Which conclusions remain supported by existing evidence?
- Which step used the edited assumption, and what intermediate property did it obtain?
- Which alternative route or replacement condition restores that property?
- Which new conclusion needs an additional mechanism?
- Does a checked counterexample establish failure, or is the result merely unresolved?
- If a construction is being used, is it the same construction or a replacement?

Three claims must remain distinct: “this route used the assumption,” “another route avoids it,” and “the conclusion is false without it.” The first is derivation information; the second needs another proof; the third needs refuting evidence.

Deleting a claim from a requested package also does not necessarily delete it from the mathematics underneath. A result no longer desired as an output may still be a necessary intermediate in the retained argument.

Likewise, adding a conclusion does not merely mean appending another proof when witnesses must agree. The statements
\[
(\exists y\,P(y))\land(\exists y\,Q(y))
\quad\text{and}\quad
\exists y\,(P(y)\land Q(y))
\]
ask for different things. Existing separate witnesses may not supply a shared one. If Sam has chosen a particular construction, preserving that choice is part of the specification. A different proof of existence may not honor it.

The desired insight is thus more specific than a short proof summary. It explains a mathematical role in relation to a contemplated change, with access to the detailed argument if that is where the insight lies.

## 7. What this suggests for search and compression

For each result, record alternative known sufficient contexts. For each context, retrieve results whose requirements it supplies. Store shared derivations without generating an independent theorem file for every weaker consequence or stronger context.

Assumption-based truth maintenance already organizes consequences by alternative supporting assumption sets and reuses them across contexts. This is a strong precedent for this part of the structure, not a new discovery here. Its known justifications do not by themselves discover useful mathematical intermediate concepts. [De Kleer, 1986](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf).

The atlas could show a selected region: currently available conclusions, candidate stronger conclusions, alternative supporting assumptions, and nearby refutations. These are boundaries of **current evidence**, not an exhaustive frontier of truth. Scope depends on the chosen vocabulary, library, and search.

Several supporting contexts may be incomparable: either \(A\) or \(B\) might independently suffice without either implying the other. The atlas should preserve those alternatives rather than manufacture one “best” set of hypotheses. Allowing every possible new assumption would also admit the conclusion itself as an unhelpful answer; an admissible edit range is needed even while the detailed relevance heuristics remain open.

More general or stronger results can serve as representatives from which routine variants are derived on demand. But logical redundancy does not justify deleting every alternate proof: one may expose a valuable construction or a much clearer explanation.

Family-level compression is more appropriate than optimizing a single proof's line count. Count common lemmas once, but include their actual cost. Preserve small alternative derivations when they support meaningful changes. Do not reward hiding everything inside one enormous helper.

I would investigate these objectives separately before assigning weights:

- Shared mathematical work across variants.
- Amount of new reasoning needed for a meaningful edit.
- Clarity of which assumptions support which conclusions.
- Useful constructions and alternate mechanisms preserved.
- Formal size and checking cost.
- What the person must understand to choose the next edit.

These can conflict. A larger refactoring may create a much better mathematical interface than the smallest textual patch. Minimum rewriting is a useful preference, not a rule forbidding a better abstraction.

## 8. What is established and what remains research

The logical directions of change, the proof-composition rule, the distinction between fixed and open specifications, and the need to preserve witness dependencies are clear now. They do not depend on a particular mathematical field.

Existing research supplies important pieces. MATHsAiD already investigates consequences of changing mathematical definitions and assumptions. PUMPKIN Pi transports proofs across supported type equivalences. Neither fact establishes a general solution to identifying the humanly useful organization of theorem families. [MATHsAiD](https://www.pure.ed.ac.uk/ws/files/38413907/10.1007_2Fs10489_017_0954_8.pdf), [PUMPKIN Pi](https://arxiv.org/abs/2010.00774).

The unresolved questions are sharper:

- [to figure out: how to discover useful intermediate properties or constructions from related arguments; comparison of proofs, deliberate statement variations, synthesis of general lemmas, other. These are candidate approaches, not selected methods.]
- [to figure out: how to select a small but informative collection of proof routes; useful changes supported, construction differences, explanatory clarity, compression, other.]
- [to figure out: how to define the permitted changes and a relevant neighborhood without closing the language to new mathematical ideas.]
- [to figure out: how to preserve understandable relationships when statements, definitions, or object types change substantially.]
- [to figure out: how to demonstrate that people can formulate and use mathematics beyond the arguments they can hold in mind, rather than merely receive more generated theorems.]

My current judgment is that the formulation is becoming a plausible specification for a higher-level mathematical activity. The user controls what is assumed, what is desired, and what must remain unchanged. The system supplies evidence and an organized explanation of the consequences.

The difficult research contribution is making this activity produce good mathematical organization: finding and retaining the intermediate mechanisms through which many variants become understandable together. A generic graph, a proof generator, or a short certificate alone does not establish that contribution.
