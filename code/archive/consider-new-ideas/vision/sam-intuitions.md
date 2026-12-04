# Sam on reorganizing mathematics

Complete intuition record, revised November 25, 2026.

*An edited first-person account of Sam's messages and the earlier reconstruction he supplied. This is not a verbatim transcript. The ideas, analogies, reservations, and open questions are preserved; the assistant's proposed architectures are not presented as Sam's decisions. A source and attribution note appears at the end.*

Later formulations: [My formulation, November 27](my-formulation.md) and [its additional thoughts](my-formulation-additions.md) record my more specific hypothesis/conclusion proposal, including edits, proof organization, relevance, and human understanding. They extend this earlier intuition record.

## Mathematics needs a new organization

Math needs to be reorganized. Even today, it is too vast and unwieldy for humans to navigate. No mathematician can understand more than a small fraction of it. Entire fields can require years or decades of specialized study before someone can meaningfully enter them, use their capabilities, or contribute.

AI is going to make this problem dramatically larger. It will open mathematical territory that we would never have dreamed of touching. We cannot assume that the way we have traditionally learned and understood mathematics will let us inhabit that territory.

Math needs a new structure, a new place to sit, and a new ordering. I want new mathematics to accumulate in a form that humans and agents know how to search, navigate, understand, and extend. I want us to know what to look for, how to make sense of what we find, and how to make progress from there.

This is the larger objective behind the language, data structure, compiler, dependency graph, and search engine we have been discussing. Those are possible pieces of the machinery. The need is to make mathematical knowledge accessible for thought and action at a much greater scale.

## The computing analogy is about a change in human capability

Early computing required people to manipulate machine instructions directly. Work that once required teams can now be done by an individual programmer. Higher-level languages changed the complexity of what people could conceive, construct, modify, and maintain.

A programmer can work on many kinds of software without knowing how the transistors work, how memory is physically represented, or how every imported library is implemented. They need to understand what the abstractions let them do.

I suspect mathematics has not undergone the corresponding practical revolution in how people can work with it. In my analogy, group theory, functional analysis, and algebraic geometry are like different programs. It is difficult to enter one, understand its higher-level capabilities, modify it, or contribute without first learning an enormous amount of its underlying stack.

Some limitations that we attribute to human mathematical ability may actually be limitations of the level at which humans are required to interact with mathematics.

The question is not only how to make the existing work faster. It is how to change the scale and kind of mathematical work a person can do. What is the mathematical equivalent of assembly language, symbolic addressing, reusable functions, higher-level data structures, and eventually Python?

## Abstract mathematical objects can still require low-level work

I think mathematics is still low level in an important sense. The fact that its objects are abstract does not mean that the way we work with them is high level.

If I have to perfectly understand the transformation from one line of a proof to the next in order to establish correctness, I am carrying a low-level responsibility. That remains true even if the objects are extremely abstract.

When my attention is consumed by checking every transition, it is distracted from what I am actually trying to do with the mathematics. With formal verification available, that should not always be a responsibility I must personally carry.

I want to operate at a higher level while retaining the ability to inspect the underlying steps when they matter. The level at which correctness is established does not have to be the level at which a human ordinarily thinks and acts.

## Proofs are going to become cheap

“Proofs are going to become cheap.” This is a key organizing principle for the system I want to build. Whatever we make should be designed with that future in mind.

I want us to be ambitious about what this makes possible. We need to turn AI proof writing into mathematics that mathematicians can actually work with. Cheap proof production does not by itself give us the language, organization, or control needed to do that.

## Bring mathematical ideas to the surface and prevent mathslop

An agent using this system should be able to avoid the kind of unnecessarily sprawling Lean development I have been referring to through the seventeen-million-line Claude/Riemann-hypothesis example. The system should get rid of mathslop and create an atlas that humans can navigate. As I said earlier, a large development is not a failure merely because of its size; the problem is unnecessary redundancy and inaccessible mathematical structure.

It should also help agents navigate mathematics more effectively and produce proofs that are shorter and more accessible. It should make proving easier. The key mathematical ideas should come to the surface, while the low-level implementation sinks underneath them and remains inspectable when needed.

The organizing machinery must affect the mathematics an agent produces and how a human can work with it. A small problem solved correctly, or a short proof generated in isolation, does not demonstrate that this has happened.

A head-to-head comparison must test those capabilities. Comparing agents on small algebra problems does not by itself show that the system prevents sprawling proof production, removes redundant mathematical work, exposes the decisive ideas, or produces a human-navigable atlas. I do not think the prototype or its current comparison demonstrates the purpose I have been describing.

## More proofs and more proof explanations do not settle the problem

AI theorem proving and formal verification create an opportunity, but neither automatically supplies the abstraction I want.

An AI could generate enormous amounts of correct mathematics that humans cannot usefully access. We could also spend enormous effort explaining every generated proof, while continuing to assume that people should eventually understand all its low-level reasoning.

That is like generating machine code with AI and then investing our effort in teaching humans to understand the generated machine code. The more significant change in computing was the ability to work through higher-level abstractions without needing to understand the implementation underneath every time.

I want humans to be freed from some of the need to understand low-level mathematics, not merely helped to read more of it. Rigor is essential to making that freedom possible.

Proof assistants already exist. I do not want to build just another one. Putting an LLM on top of formal mathematics, improving proof authoring, or producing a correct answer does not by itself meet the objective.

Formal verification is half the equation. It is necessary, but it is not enough.

## Understanding should expose what becomes possible

I am not satisfied with saying that the purpose of mathematics is to prove theorems. I am also not satisfied with stopping at the claim that its purpose is mathematical understanding.

Understanding is valuable, but understanding an object's internal workings is not necessarily the most valuable thing to understand about it. When I use Python, I am grateful that I do not need to understand machine instructions. I want to understand what I can accomplish with Python.

I want to ask the corresponding questions about mathematics:

- What is possible with this structure?
- What does it explain?
- What can it predict?
- What can it construct?
- What other phenomena does it connect to?
- What new possibilities does discovering it open?

I think mathematics places too much emphasis on understanding internal workings relative to understanding what the existence of a structure lets us do.

I want to explore the structures of symmetry in group theory without first spending a decade learning group theory. I want to experience the intricate beauty of the Langlands program without getting caught in every technical definition and detail before I can participate.

Having someone explain a mathematical world to me is different from being able to enter it and do something there. I want the latter capability too.

## Fibonacci and the sense that mathematics can be magic

My experience encountering Fibonacci patterns as a child captures something central to this intuition. An extraordinarily simple procedure connects to intricate patterns in nature. The contrast between the simplicity of the rule and the complexity and diversity of its manifestations produces wonder.

How can something so simple explain something so complex? Why do apparently unrelated things share the same underlying organization?

Then come the active questions. Can I predict something I could not predict before? Can I reproduce the phenomenon? Can I manipulate it? Can I construct something entirely new with the same principle?

I want mathematics to give people something resembling magic: discover hidden rules governing reality, then use those rules to accomplish things that would otherwise seem impossible.

I suspect an important part of mathematics' highest virtue is identifying shared underlying structure, discovering how that structure manifests, and using it to explain, predict, and control the world.

Mathematics expands human agency. It allows us to impose our intentions on the physical universe through knowledge of its organization. Correctness, guarantees, and understanding proofs matter, but they may serve something deeper than themselves.

## We may not know what mathematics could become

Computers began with relatively narrow purposes, including computation and cryptanalysis. Higher-level abstractions helped turn computing into a medium for construction, communication, experiences, simulation, and augmenting human intelligence. Many of those possibilities would have been difficult to anticipate at the beginning.

Perhaps mathematics is in a comparable position. We may think of it primarily in terms of conjectures and proofs partly because those are the activities accessible at our current level of abstraction.

Theorem proving may be like manually executing computations in early computing: a valuable foundational activity that represents only part of what the eventual technology can enable.

If humans could manipulate mathematical systems of much greater complexity, entirely new mathematical activities might become possible. We may not yet have the language to describe all of them, because we have not had the capabilities needed to experience them.

## From swimming to sailing

AI is going to unlock vast oceans and foreign lands of mathematics. It is neither feasible nor prudent to expect to understand those future continents in the same way we have understood mathematics in the past. We need to understand something greater: the machinery that lets us travel through them and work there.

The analogy is swimming to sailing. We need the ropes, pulleys, rudder, and sails that make a different scale of movement possible. We need tools with which to tame the frontier.

Otherwise, we risk being overwhelmed by unintelligible tsunamis of AI mathslop: results that give us an answer without giving us access to their virtues.

Being told that there is gold in a foreign land is not the same as being able to sail there, set foot on the land, and claim it. Formal verification can tell us that the gold is there without giving us the ability to extract it.

We need the cargo ships of mathematics. We should be able to explore these mathematical worlds and bring their gold and wealth back to humanity.

The objective includes reaching the mathematics, acting within it, and carrying its benefits into other human work. An inaccessible verified answer does not accomplish all of that.

## The foundation should be a natural mathematical data structure

What I am looking for feels more like a data structure than the early prototypes we considered. I want a natural structure that can be reasoned over at a higher level, gives higher-level control, and leaves details to a compiler.

The organization must help mathematical reasoning itself. A collection of commands or a nicer way to display proof steps would not establish that the underlying structure is right.

The compiler should take responsibility for details that do not need to occupy the user's attention, while the user retains meaningful control over the mathematics. The data structure should make working at that level natural and understandable.

I have not settled what the right data structure is. Finding it is part of the research.

## Proofs may be better understood as a web or network

I suspect that requiring proofs to be thought about or presented as a single sequence is overly restrictive. A web or network may be a more natural way to represent the reasoning.

There may be substantial parallel action and structure within an argument. Keeping everything sequential can obscure that structure and make it harder to understand and navigate. I want room to explore whether different parts can be developed, inspected, and related without forcing them into one linear path.

This is still an abstract intuition. I do not yet know what the right network representation would be; I want to record the possibility without settling the design.

## Higher-level reasoning must remain intuitive and traversable

At any point in mathematics, there can be many possible steps or moves. Even at the low level, it is often not obvious how to move from one step to another.

At a higher level, those moves can feel even more arbitrary if the structure is not set up correctly. Giving me more room to think does not help if I lose the ability to understand where I can go or why a move makes sense.

There is a second difficulty: the crucial “aha” often happens at the low level. If abstraction hides the detail where the insight lives, it can handicap the reasoning it was supposed to enable.

The system must remain intuitive and traversable across levels. I should be able to work broadly, descend into a local mechanism when it matters, and continue from that insight. The tradeoff that creates more room for high-level thought must not make the mathematics harder to reason about.

This is a central constraint on the representation, not an optional improvement to its interface.

## Systematically match tools and problems

An ideal system would automatically perform the tool-and-problem practice I associate with Feynman: keep a collection of tools and a collection of problems, and systematically try them against one another. When a new tool appears, try it against the existing problems. When a new problem appears, work through the available tools.

I want that process to help reveal what becomes available as I specifically change things in the mathematics. Which tools now apply? What new situations or constructions become accessible? What possibilities change when I change an assumption, an object, or the problem itself?

My attention should be on those possibilities and changes, with the system carrying the burden of checking correctness. The organization should help me notice useful connections between the tools I have and the problems I care about, including connections opened by a modification.

I do not yet have a precise design for this. For now, the intuition is to automate that systematic exchange between tools and problems and make the changing space of possibilities visible.

## The system should feel open ended

I want this to feel open ended. I do not want the available mathematical activity to be exhausted by the specific examples or moves someone anticipated when designing the tool.

An actual programming language may be closer to the right interface than the earlier proposals, but I have not decided that a programming language is the answer.

The interface matters, but it is secondary. The main focus is the underlying structure: how to reason at a higher level, retain control, navigate possible moves, and preserve access to the local insights that make the mathematics intelligible.

We should explore ways of expressing and working with that structure without mistaking a surface format for the abstraction itself.

## Organization should make mathematics predictable to navigate

I want a new ordering that typechecks not only against correctness, but also against expressiveness. That phrase names a requirement I want us to investigate; I have not supplied a finished technical definition of it.

As new mathematics is discovered, it should be able to file itself in neat, nested little rows. We should have a known way to approach what has been added.

Humans and agents should know how to search it, navigate it, and parse it at whatever level of detail they want. We should know what to look for, how to understand it quickly, and how to make progress in it.

I want mathematical knowledge to have a structure whose use we can learn and predict, even as the amount of knowledge grows far beyond what any individual can read.

The images I have used include a mathematical Dewey Decimal System, a dependency graph, cargo ships, a higher-level mathematical programming language, a Python for math, and a Google search for math. They express different needs: ordering, relationships, access and transport, construction, and discovery.

These are ways of pointing at the desired machinery. I have not chosen one of them as the complete architecture.

## Humans and agents should share the organization

The structure should be usable by both humans and agents. Both should be able to search over it, navigate it, reason with it, and construct within it.

Agents should be able to be post-trained on this organization so that the mathematics they produce remains understandable and well compressed. The organization should shape how new mathematical work is produced, as well as how existing work is found.

We should be able to parse the resulting work at the level of detail we need. The scale of agent output should not force humans to choose between accepting opaque answers and reading everything from the bottom up.

## The system needs a useful MCP interface

I want an effective Model Context Protocol interface. An LLM connected to it should be able to use, reason with, and construct according to the higher-level language, with the resulting pieces compiled together.

The model needs access to the mathematical structure itself. It should be able to contribute within the same grounded environment that makes the mathematics accessible to humans.

This is part of the system I want, not merely a presentation feature for a human-facing tool.

## Large Lean developments reveal the need for a scaffold

I pointed to the recent Riemann-hypothesis development, described in our conversation as seventeen million lines of Lean. I called it incredible and also an example of a failed compiled system.

The qualification matters: seventeen million lines of proofs, ideas, or other mathematics can be completely acceptable if they are necessary. The problem is unnecessary size caused by redundant constructions.

AI is going to produce enormous amounts of mathslop. We need a scaffold that keeps the work grounded. Each piece should be systematically interpretable if we choose to inspect it, while the whole also supports working at higher levels.

The point of this example is the relationship between the mathematical organization and its compiled form. A huge artifact needs an intelligible structure through which we can access and use it.

## Compression and efficient compilation are signals of success

One heuristic is that a mathematical argument should admit some kind of compression and efficient representation or compilation to Lean, and that the relationship should work in the other direction as well.

I want the higher-level organization to connect to rigorous formal mathematics. I also want to be able to recover or interpret meaningful structure when starting from the formal development.

Useful compression and efficient compilation would be evidence that the abstraction is doing its job. They are not the goal by themselves. This is one heuristic among the other properties I have described.

The qualification about necessary size applies here too. The aim is not to reject every large development, but to avoid redundant construction and preserve a usable relationship between the mathematical idea and its representation.

## A separate intuition about description complexity and reach

There may be another useful heuristic: mathematical usefulness has something to do with the relative complexity of a description or statement and the complexity of the mathematics it engages with.

The Riemann hypothesis is my example of a relatively simple statement to understand whose proof, uses, and surrounding structure are broad, consistent, and foundational.

Complex statements, objects, and definitions can also be useful. I suspect their usefulness is relative to “the level of complexity they dance with.” The point is not that simplicity is always better. It is the relationship between what it takes to describe something and the mathematical reach that description gives us.

This is a subsidiary intuition to investigate. I explicitly put it on a separate track so that it would not displace the main problem of organizing mathematics. I have not specified a formula or a definitive measure of usefulness.

## The abstraction must work across domains

A design that has to be domain specific is a failure for this project. The abstraction should work across mathematical domains.

I stated the stronger version this way: if you have to understand the domain first in order to build the abstraction, that is a total failure. I do not want us to build a separate bespoke abstraction for each field and call the collection a general solution.

Linear algebra can help us develop and judge the idea. It cannot become the boundary of what the idea supports.

A domain-specific lookup table with Lean attached is not the compiler I am asking for. A working demonstration in an extremely narrow slice is not enough. The underlying mathematical language and structure must support going beyond the domain that was used to build the prototype.

The ambition is access to unfamiliar mathematics. A solution that only works where we already have the expertise to design the entire experience misses that ambition.

## Test whether the machinery actually helps

Have fresh Codex sessions been tested head to head with exactly the same prompt, one with the MCP and one without it? I want that comparison. Showing that a fresh agent can use the system does not answer whether the system gives it an advantage.

The system also needs to create a data structure for mathematical knowledge and naturally support an atlas or a new mathematical Dewey Decimal System. These belong in what we are building. If they are easy fixes, make them; if they are foundational changes, explicitly add them to the requirements.

## It should help mathematicians, engineers, and students now

This should have immediate value for people already doing mathematics. It is not only a philosophical project.

| Person | Desired capability |
| --- | --- |
| Mathematician | Discover and prove new mathematics, extend theories, and work beyond an existing specialization. |
| Engineer | Describe the world through intuition, exploit mathematical structure, and construct systems with desired behavior. |
| Student | Explore unfamiliar mathematics, encounter its beauty, and develop intuition about what is possible. |

The tool should be useful enough to mathematicians to become part of mathematical practice, while also opening mathematics to engineers and students.

My own background makes the problem concrete. I know considerable linear algebra, functional analysis, and deep learning theory, while having comparatively little knowledge of abstract algebra and geometry. I want access to what those unfamiliar fields let me do without first completing the conventional educational journey through them.

As a first-year graduate student, how can I understand and learn the fringes of group theory, and contribute, without having understood the whole stack on the way up? What is my Python for math? What is my Google search for math?

## The three North Stars

These are the tasks the system should be designed to serve:

1. **Use or do group theory much faster.** A successful higher-level abstraction should let me do or use group theory much faster than I could by working through it myself in the usual way.
2. **Understand my higher-dimensional origami proof.** I have an origami proof in higher dimensions that I currently do not understand. The system should make it possible for me to understand it.
3. **Understand and simplify a real AI-generated Lean proof.** We should take a recent AI-generated Lean proof known for being sprawling or sloppily organized, understand it, and reimplement it much more simply and briefly.

These are concrete validation tasks. They should stay central as the design changes. A demonstration that does something easier or different should not quietly replace them.

## Linear algebra is where we develop the system together

The machine-learning analogy is useful here: the three North Stars are validation tasks, and linear algebra is the training task.

We should iterate and develop the system together on linear algebra. I have good taste there, so I can offer substantial input, recognize what feels mathematically natural, and help judge whether an abstraction actually helps.

That feedback should shape a system intended for the three validation tasks. We are not designing a linear-algebra-only tool and hoping the broader purpose eventually follows.

Do not over-index on the training/validation analogy. It is a way of describing how we can work together and judge progress. It does not replace the original goals.

## The abstraction should grow from mathematical practice

Successful computing abstractions took recurring activities and responsibilities and made them reliable mechanisms. I want the mathematical counterpart.

What are mathematicians repeatedly doing that should be abstracted away? Which tasks are fundamental to the thinking, and which are consequences of being forced to work at an unnecessarily low level?

The answer should be native to mathematical practice. I do not want us to invent an elaborate universal scheme from first principles and expect mathematicians to adopt it merely because it sounds attractive.

The new structure must preserve correctness. As a programming language connects reliably to machine instructions, the higher-level mathematical language must connect reliably to rigorous foundations.

The desire for a new overall organization and the requirement that it emerge from practice belong together. The organization needs to help with work people actually do.

## Study existing machinery before inventing another system

Proof assistants and other mathematical tools already exist. I asked for a wide and full accounting of them because we need to understand what is available before deciding what to build.

I do not want a new name for another proof assistant, or an implementation that is technically functional but unusable for the intended mathematical work. I rejected the earlier attempts because they were not giving me the kind of structure and control I was trying to describe.

The research into existing tools should inform how we build the machinery for navigating and using mathematics. It should remain anchored in the larger ambition rather than letting a familiar category of software redefine the problem.

## Find the next independently useful abstraction

The eventual vision may require enormous infrastructure. That is not a reason to try to construct the whole thing at once.

Computing did not jump from binary instructions to natural-language-generated software. It advanced through a sequence of useful abstractions, each helping make the next possible.

I want the corresponding next step in mathematics: the smallest, most natural, most useful abstraction above the level where we currently have to do rigorous work.

It should solve a real problem today, be reliable and composable, and be useful without requiring the entire eventual vision to exist. Identifying that step may be the hardest part of the project.

I want concrete proposals and prototypes that we can inspect and iterate on. But building something is not enough; it must free the mathematician's mind to operate at a higher level.

## How I want to develop the idea with an assistant

Focus first on my intuition. Help identify which candidate abstraction levels are promising and which paths would be fruitful to develop.

Part of that assessment is the division of work. Some aspects need my mathematical thought and judgment. Others may be particularly suited to the assistant's capabilities. I want an honest view of what the assistant can develop most effectively and where my involvement matters.

I want my intuitions recorded separately from the assistant's best thoughts and assessments. From there, I want a concrete proposal and a first prototype we can iterate on, with examples that show me what has actually been built.

Linear algebra gives us a place to combine those strengths. The purpose of the iteration is to discover the right structure, not to defend the first proposal or lock in a language before we know whether it helps.

## What remains unresolved

I have described a direction, a set of constraints, several analogies, and ways to recognize progress. I have not selected a final architecture.

The unresolved questions include what the natural data structure is; whether an actual programming language is the best interface; how to make higher-level moves intelligible; how to retain access to low-level insight; what checking expressiveness should mean; and how new discoveries should organize themselves.

The metaphors of a Dewey Decimal System, a dependency graph, a programming language, a search engine, and cargo ships are all attempts to get at the same larger need. Mathematics should become something we can navigate, construct with, and bring into human use at a scale that its current organization does not permit.

## Source and attribution note

This account combines Sam's direct messages with Part I, “Your intuition, reconstructed,” of the [supplied attachment](sources/2026-11-24-supplied-intuition-attachment.txt). The latter is an earlier assistant reconstruction supplied by Sam as part of his intuition collection; it is not a verbatim record of his original wording. Later direct statements control where they sharpen or correct that reconstruction.

Part II of the attachment explicitly contains the assistant's own thoughts and proposals. Its particular architecture, vocabulary of mathematical moves, proposed research method, and formulations such as “discover necessity within possibility” have not been silently converted into Sam's stated positions. The later proposal for checked abstraction boundaries also remains an assistant proposal.

The Riemann-hypothesis examples above record how Sam used them to express his intuition. This compilation does not independently establish the proof's status, the provenance of the line count, or how much redundancy it contains.

The [coverage and attribution record](../reports/sam-intuition-coverage.md) maps the source material to the sections above and identifies assistant contributions that remain separate.

