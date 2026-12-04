# My formulation: additional thoughts

Sam, 27 November 2026. Continuation of [My formulation](my-formulation.md).

*Lightly edited from my dictated message. Repetitions and obvious transcription errors have been cleaned up, including “DAG” for the transcribed “Tag.” These are my intuitions and proposed directions, not established claims. The uncertainty tags preserve questions I have not settled. Their alternatives are possibilities, not commitments. The assistant's corrections and proposals belong in the [separate analysis](../research/formulation-edits-and-proof-organization.md).*

## Hypotheses and conclusions are the main dividing line

I agree with basically everything in the previous assessment. Here are some additional thoughts. I want to write them down, fill out the full cross between fixed/not fixed, hypotheses/conclusions, and adding/subtracting statements, and then think about proof-term organization.

The primary dividing line is hypotheses and conclusions. We can almost look at this like a function: there are different statements in the hypothesis set, different statements in the conclusion set, and different proofs that connect the two.

The idea is to see what maps between them.

On either side, we can add or subtract conditions or statements. We can add constructions or anything like that as well. So there are four basic mechanisms the system or compiler needs to handle:

1. Add something to the hypotheses.
2. Subtract something from the hypotheses.
3. Add something to the conclusions.
4. Subtract something from the conclusions.

[to figure out: how statements and constructions should fit into these two sides; how the maps and proof terms should be represented; other. I have not settled the representation.]

## Subtracting a hypothesis and filtering the proof graph

Suppose we already have a complete, or at least decently enriched, collection of proof terms. For a hypothesis set and a conclusion set, there can be different possible proofs connecting them.

If we take a hypothesis away, we can look at the dependency chains of those proofs. Think of the proof terms as a directed acyclic graph. Identify the arguments that are no longer available and eliminate the proof terms or parts of the graph that depend on them.

There may be different ways to reach the same conclusion. Removing one hypothesis would eliminate a subset of those routes.

If the collection is sufficiently rich—if we have enough proof terms—this kind of elimination should be sufficient. Of course, we will not always have every possible way to prove something. There could be another route we missed. We could always have an enrichment feature that searches for more.

[to figure out: how rich the recorded proofs need to be; how to represent alternative routes; how filtering and enrichment should interact; other.]

This seems like one of the easier operations: go through the existing proof structure and filter it.

## Adding a conclusion

Adding a conclusion also seems relatively simple. We already have some conclusions from the hypotheses. To add another one, we need to prove that extra statement from what we currently have.

This seems like a piece of work that could happen separately or in parallel: establish another proof term and add it.

So the two operations that initially seem easiest to me are subtracting a hypothesis and adding a conclusion. One filters existing proofs; the other establishes a new term.

## Conclusions form a space we can explore

Given a list of hypotheses, there is a whole set of things we can conclude: different statements, different combinations, and different conclusion sets.

We would filter that down to a relevant subset of what can be concluded.

There can be levels to this. As we remove assumptions, the available conclusions should contract. Continuing to remove assumptions should reveal more of this structure.

[to figure out: how these levels should be represented; how to filter the conclusion space; how to expose the changes in the relevant subset; other.]

When I say a “conclusion list,” I mean a list of possible **sets of conclusions**. Each entry can contain multiple statements that all follow from the hypothesis set. I do not just mean a flat list of individual statements.

## A relevance rule: did these assumptions contribute anything?

One thought about prioritizing conclusions is that if we can conclude something without the proposed hypothesis assumptions, it should not be considered part of the relevant set of conclusions.

I think this should automatically eliminate redundancy such as proving the Riemann hypothesis and \(1=1\). We did not need the proposed hypotheses to conclude \(1=1\), so this should not be part of the relevant conclusion set.

I am sure people have thought about this before, but it seems like a sensible starting point.

[to figure out: how to determine whether the assumptions contributed; how to apply this to a bundle containing both relevant and redundant conclusions; whether this is an exclusion rule or a prioritization heuristic; other.]

## Rank theorems by their role in mathematics

A theorem joins hypotheses and conclusions. How should we judge the usefulness or relevance of that theorem, and therefore prioritize suggested conclusions or hypotheses?

One possible measure is how often the theorem is reused by other proofs in the graph of mathematics.

We can also think counterfactually: if we did not have this result, how much more complicated would the graph be? How much does this theorem simplify or shortcut it?

Maybe the graph itself could help define an objective. We want it to be well connected with relatively few edges, or to have some related structural property that makes mathematics easier to navigate.

[to figure out: frequency of reuse; counterfactual simplification; shortcutting the graph; connectivity relative to the number of edges; other graph properties; combinations of these; other. These are ideas, not a settled objective.]

The point is that the dependency graph of proved theorems might tell us something about which mathematical structure is most useful.

## Rank proofs too, not only theorem statements

There is a separate question about the individual proof terms.

Suppose we find a nicer proof that simplifies a lot of things. It might use fewer theorems or require fewer connections. A sprawling case-by-case proof could establish something without exposing a useful structure. I used the extreme image of “proving everything by cases up to infinity” to get at that concern.

I do not yet know exactly how to formulate this. Perhaps we can prioritize proof terms by how much they simplify the surrounding structure.

But we do not always want the simplest proof.

A proof might be especially useful because it shares a lot of structure with proofs of adjacent hypothesis sets and adjacent conclusion sets. If one proof structure works across many such variations, that is something we really want to see. Some proofs are unifying in this way and others are not.

So perhaps it is not just about shortcutting or simplifying the graph. Reusing as much of the same structure or the same edges as possible could also be valuable.

[to figure out: fewer theorem dependencies; simpler individual proofs; more shared proof structure; wider coverage of adjacent hypotheses and conclusions; a balance among these; other.]

I suspect the graph can help prioritize both the theorems we pursue and the proofs we use. It might also help us identify the structure we should bring to the surface.

## Human verification of understanding

Another thought is something like a blockchain format, where people verify how easily a proof can be understood.

Every Lean proof could have a companion human-written PDF proof. People could verify, in some sense, “This is a proof I understand,” or “This is something that can be understood.”

That would be a second kind of verification: understanding verification.

It could become another measure used to improve the presentation of this formal atlas of mathematics.

[to figure out: what an understanding verification means; who supplies it; how the companion human-written proof relates to the Lean proof; whether a blockchain-like format is useful; how this affects presentation or prioritization; other.]

## Fixed and not fixed introduce further directions

There are more combinations than just the four add/subtract operations.

If both the hypothesis set and the conclusion set are fixed, verification should return something like true, false, or unverified.

If the hypotheses are fixed and the conclusions are not, the system should generate a ranked list of conclusion sets that follow. I could tell an LLM, “I am looking for a conclusion that looks something like this,” and that could help with ranking.

I could then add or subtract hypotheses and see how that changes the list of conclusions.

Conversely, I could fix one conclusion set and leave the hypotheses open. Then the system would show supporting hypothesis sets. I could add or subtract conclusions and see how the hypothesis options change.

So we have fixed/not fixed, hypothesis/conclusion, and add/subtract. There seem to be about eight scenarios here. I want us to fill out the complete cross and work through what each one means.

[to figure out: the complete set of cases; what “fixed” means during an edit; what happens when both sides are open; how rankings change; other.]

[to figure out: how an LLM uses my description of the result I am looking for to guide ranking; how that combines with the mathematical structure; other.]

## The compiler works with this structure

Under the hood, the mathematics compiler would be an LLM working with this data structure.

The structure should guide which conclusions or theorems to prove, what not to prove, how to rank them, and how to find and reuse things that are already in the database.

As I add and subtract things from either side, I should learn and understand more about what is going on. I should be able to program mathematics by making these changes and getting increasingly specific ideas about the mathematical situation.

The key moves of the proof would help me do that.

Hypotheses and conclusions are the fundamental units, and the proof terms connect them. The proof terms also supply the insight portion of the system, which I have not defined very well yet.

[to figure out: how the structure directs the LLM's choices; how proof terms expose the key moves; how those moves help me formulate the next hypothesis or conclusion; other.]

I think this is making the setup of the language clearer: a way to do mathematics at a more abstract level without necessarily having to understand every underlying step.
