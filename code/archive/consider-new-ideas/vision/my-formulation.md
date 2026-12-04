# My formulation

Sam, 27 November 2026.

*Lightly organized from my message, keeping my thoughts and wording close to the original. The “[to figure out: …]” tags mark unresolved questions. Options in these tags are possibilities, not decisions or commitments. Where I did not suggest options, the tag says so; it does not fill in an answer for me. The assistant's assessment belongs in a separate document.*

## Proofs are cheap

I think I've figured it out, at least partially at an outline level.

Proofs are cheap. We live in a world of proof abundance. So what is interesting is proposing ideas, changing hypotheses, and working with intuition to see if we can get ideas to work together.

With each theorem, you have hypothesis statements and conclusion statements. Each of these are certified with a proof.

If I had a magic proof builder that would automatically tell me whether a statement exists, or what conclusions I can draw from a specific set of hypotheses, that would be pretty interesting. I would get pretty creative with how I change the setups.

[to figure out: what the automatic proof builder can establish; how to handle what it cannot establish; other. Specific options are not yet settled.]

## Work with hypotheses and conclusions

I would want to work with the mathematical statements, see all the different conclusions, and be able to search over the immediate conclusions, filtered by whatever metrics I choose.

[to figure out: what counts as an immediate conclusion; which metrics I can choose; other. Specific options are not yet proposed.]

I change hypotheses and see different conclusions, or I fix a conclusion and see different hypotheses that would support it.

## Triviality, filtering, and relevance

A lot of things could be trivial. Including a false statement in the hypotheses will make any conclusion true.

Likewise, proving the Riemann hypothesis from its theorem statement can also prove the original conclusion and \(1=1\).

So there is a filtering and relevance problem on both ends.

We will work on how to approach that later, but I suspect there are some good heuristics based on how we actually do math, some rules based on graph-theoretic dependency structure, and some based on the proof contents themselves.

[to figure out: heuristics based on how we actually do math; rules based on theorem-dependency graph structure; rules based on proof contents; combinations of these; other. These are possible approaches, not a settled selection.]

## Creating and storing the proof terms

There is also the creation of the proof terms and how to store them. I suspect there is some natural driving structure that forces the proof creation to fall out very nicely.

If you have a theorem that is interesting, and you change different conditions of the hypotheses, a good proof term is one that naturally organizes these theorem variations together.

There are a lot of different ways to go about this.

We could want to share the most amount of Lean code possible. That is a heuristic, but probably not the whole idea.

We might also want to shorten the proof term.

It should highlight the key moves of the proof term in a way that is relevant to asking new questions about hypotheses and conclusions. For example: you get rid of this one compactly supported term, and then you can no longer invoke theorem XYZ.

The proof term should be suggestive, short, and inclined toward further steps or understanding.

[to figure out: maximize shared Lean code; shorten the proof term; highlight moves relevant to changing hypotheses or conclusions; combine these objectives; other. Shared code and length are possible heuristics, not the whole objective.]

[to figure out: the natural structure that should drive proof creation and organize theorem variations; other. A particular data structure has not been chosen.]

## A data structure for mathematical variations

All of this is connected and can help each other.

Ideally, we want a data structure to store these proof terms that handles these differences very well. It should highlight key moves, connect hypotheses and conclusions to those moves, and provide the right playground to move hypotheses and conclusions around so we can massage things until we find the right problem we want to solve.

The data structure should also make generating a new variant very easy. It should not rewrite everything. It should do the minimum amount of rewriting necessary. I suspect this will drive structure.

[to figure out: how proof terms, their differences, key moves, hypotheses, and conclusions should be represented together; other. Specific structural options are not yet proposed.]

[to figure out: what the minimum necessary rewriting means and how it should be achieved; other. The criterion is not yet specified.]

## Three types of interaction

I do not know the right answers here. I only know my intuitions and how it should be used.

I think the higher-level mathematical language should really consist of three types of interaction:

1. Specify hypotheses, or see which hypothesis options fit a conclusion.
2. Specify conclusions, or see which conclusion options fit the hypotheses.
3. Specify both and get back **proven**, **disproven**, or **failed to verify**.

[to figure out: how to express these interactions; how the options are presented and searched; other. The exact language and interaction format are not yet specified.]

[to figure out: the precise meaning and evidence for proven, disproven, and failed to verify; other. The three intended outcomes are stated, but their detailed treatment is not yet specified.]

## Automatic proof generation and proof insight

The proof term should come from automatic proof generation via an LLM, working with the correct data structure, harness, constraints, and objectives for that generation.

[to figure out: the data structure; the harness; the constraints; the objectives for LLM proof generation; how these work together; other. These are unresolved components, not selected designs.]

It should also highlight the key intuitions of the proof to inform better hypothesis construction or conclusion construction. This is still vague and not well defined: I do not yet know how it should show this.

[to figure out: how to identify the key intuitions; how to show them in a way that informs better hypotheses or conclusions; other. Specific methods are not yet proposed.]

## An atlas of mathematics

The data structure should serve as an atlas or map that is searchable and well defined, does not unnecessarily reprove things, and is extremely searchable.

[to figure out: how the data structure supports the atlas, search, indexing, and avoidance of unnecessary reproving; other. The organizing structure is not yet selected.]

## The overall outline

This is the right high-level outline of how a higher-level language of mathematics should look.

The main features are:

1. **Specification with automatic verification.**
2. **Proof insight.**
3. **Organization and searchability:** a Dewey Decimal System and an effective way to index mathematics to avoid the coming mathslop avalanche.

## Follow-up: work through the combinations

I agree with basically everything in the assessment. I want to fill out the full cross between fixed/not fixed, hypotheses/conclusions, and adding/subtracting statements, and then think about the proof-term organization.

*The assistant's elaboration of these combinations and their consequences is recorded separately in [Hypotheses, conclusions, and the organization of proof families](../research/hypothesis-conclusion-variation.md). It is analysis of this request, not additional wording attributed to me.*

My fuller dictated follow-up—proof-graph filtering, relevance, theorem and proof ranking, shared structure, understanding verification, and the interaction cases—is recorded in [My formulation: additional thoughts](my-formulation-additions.md).
