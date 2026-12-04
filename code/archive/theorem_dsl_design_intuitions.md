# Theorem DSL: Design Intuitions and Conversation Overview

*A synthesis of the user's contributions, design principles, and the evolution of the formulation in this conversation.*

## Purpose of this document

This document records the ideas that motivated the theorem DSL, rather than restating its technical specification. It focuses on the user's input: the intuitions, architectural preferences, requirements, and corrections that shaped the project. A shorter account of the back-and-forth discussion follows.

The distinction between the user's contributions and the assistant's proposed solutions is intentional. Some decisions were explicitly required by the user; others were suggested by the assistant and broadly accepted as directions to investigate. The latter should not be mistaken for settled requirements.

# Part I — The user's design intuitions and principles

## 1. Find the atoms and molecules of theorem statements

The original question was foundational: what are the constituent pieces of a theorem? What counts as a hypothesis, and what smaller units are used to build it?

The user wanted more than a conventional description of theorems as hypotheses implying conclusions. They wanted a mutually exclusive, collectively exhaustive (MECE) classification of the kinds of components that occur in theorem statements.

The desired representation should make it possible to take an arbitrary mathematical theorem apart, identify the function of every component, and understand how those components combine. A complicated theorem should be understandable as a composition of a relatively small number of well-defined kinds of clauses, rather than as an opaque block of mathematical prose.

This is a search for the appropriate *structural units of mathematical statements*, not necessarily the smallest symbols of a foundational logic. A mathematical assertion may be a meaningful clause at the intended level of abstraction while itself being composed of smaller mathematical expressions.

## 2. Preserve the fundamental distinction between requirements and results

The user's strongest architectural intuition is that a theorem should be understood through two sides:

- What the theorem requires of the mathematical objects, structures, and relationships supplied to it.
- What the theorem guarantees about those objects, or what new objects and properties it establishes.

The aim is to make this division systematic. Given a theorem, the representation should identify what has to be supplied or satisfied and what follows from supplying it.

This is more than separating text before and after the word “then.” Both sides may contain complicated structures, and the distinction must reflect their mathematical roles rather than their placement in ordinary prose.

The user repeatedly emphasized that reliably distinguishing the context and target is central to the project. It should be possible even in cases where the conclusion contains its own quantifiers, conditional statements, or introductions of mathematical objects.

The terminology evolved from *context and target* to *hypothesis and conclusion DAGs*, and then to *requirements and results*. The important invariant is the division between what the theorem receives and what it establishes.

## 3. Represent both sides as directed acyclic graphs

The user's preferred architecture is two DAGs: a hypothesis or requirements DAG, and a conclusion or results DAG. Their nodes are called **clauses**.

The graphs should expose the individual components of a theorem as well as their relationships. A clause can introduce an object, impose a condition, define an expression, or contribute to the logical structure of a more complicated statement. The graph should record how these clauses depend on one another.

The user specifically proposed constructing variables and quantifiers with ordering and dependency information, imposing hypotheses on those variables, and introducing definitions as appropriate.

The same structural language should apply to both sides. The results graph is not merely a list of predicates; it can introduce objects, impose specifications on them, and contain complex logical relationships in much the same way that the requirements graph can.

The user expressed a clear preference for this simple architecture, while allowing it to be abandoned or modified if it proves insufficient:

> “I am fine to part with this model if it is not expressive enough ... but I would like to stay as close to this simple split as possible.”

This establishes a useful design discipline: retain the two-DAG interface wherever possible, and introduce nesting or additional machinery only when necessary to preserve mathematical meaning.

## 4. Use one small, exhaustive taxonomy of clause types

The graphs should not consist of arbitrary pieces of text. Each node should belong to a well-defined category, and the available categories should collectively be sufficient to represent everything that can occur in a theorem statement.

The user wanted the same MECE breakdown to work across contexts and targets, not separate ad hoc grammars for each.

The conversation arrived at a candidate taxonomy of binding, definition, assertion, and composition clauses. This particular taxonomy was proposed by the assistant; the user broadly agreed with the formulation but continued to challenge the boundary between binding and assertion.

The underlying user requirement is stronger and more important than that specific four-way classification: the DSL must have a principled, exhaustive vocabulary of clause constructors, with clear criteria for distinguishing them.

## 5. Never hide a hypothesis inside an object declaration

This was one of the user's most concrete corrections to the representation, and eventually became an explicit requirement.

A declaration such as:

> Let $A$ be a real symmetric matrix.

should not be represented as one opaque declaration of an object of type `RealSymmetricMatrix`. The relevant mathematical condition must be exposed separately:

```text
bind n : Natural
bind A : Matrix(Real, n, n)
assert transpose(A) = A
```

Here the declaration introduces the matrix, while the assertion explicitly states the symmetry condition.

The user objected to treating all of the information contained in such a declaration as mere context. A declaration can conceal multiple mathematical assumptions, and those assumptions are precisely the information that needs to be exposed if the theorem is to be inspected, compared, or composed with another theorem.

The principle is not specific to matrices. It applies to declarations of structured and constrained objects throughout mathematics: for example, a finite Abelian group, a continuous function, or a positive-definite operator.

The user stated the requirement explicitly:

> “I want any declaration that hides a hypothesis to be expanded out.”

The same principle should govern the results side when an output is described by a constrained object. For instance, the existence of an orthogonal matrix should expose orthogonality as a property that the theorem guarantees, rather than concealing it inside an output declaration.

An unresolved design question is how far to unfold background structures. The user wants hidden assumptions exposed, but also wants a usable mathematical library with concepts such as the reals and inequalities. A practical implementation must therefore distinguish the chosen ambient vocabulary from theorem-relevant refinements and structural guarantees. The exact expansion policy was not independently specified by the user.

## 6. Distinguish introducing an object from asserting a property about it

The user's challenge to the treatment of $x \in S$ reveals an important concern about the clause taxonomy.

In ordinary mathematical writing, “let $x \in S$” often introduces an object and constrains it at the same time. Classifying the entire expression as an assertion overlooks the fact that a new variable has been bound; classifying it solely as a binding can hide the membership constraint.

The desired DSL must disambiguate these functions rather than inherit the ambiguity of conventional notation. The proposed resolution in the discussion was to introduce $x$ in an appropriate ambient domain and state membership in $S$ as a separate assertion, where that encoding is appropriate.

The user did not merely want a grammatical classification of symbols. They wanted the representation to recover the mathematical information communicated by the statement.

## 7. Preserve quantification, ordering, and dependencies

The user repeatedly asked whether the representation handles quantifier order correctly, and explicitly included order dependency in their proposed graph architecture.

A theorem may introduce several objects, but the order in which those objects are quantified is substantive. For example:

$$
\forall x\;\exists y\;\forall z\;R(x,y,z)
$$

is not generally interchangeable with

$$
\forall x\;\forall z\;\exists y\;R(x,y,z).
$$

In the first, one witness $y$ must work for every later choice of $z$; in the second, $y$ may vary with $z$.

A representation must therefore record more than which variables are mentioned by each assertion. It must retain their quantification and the regions in which they are bound. It must also preserve shared witnesses and dependencies that are implicit in mathematical notation.

This is a core correctness requirement of the user's proposed architecture, not merely a feature for unusually complicated theorems.

## 8. Make the split systematic and robust to adversarial mathematics

The user was dissatisfied with a taxonomy that works only on elementary statements. They explicitly requested that difficult examples be used to find cases that break the proposed representation, followed by systematic revisions that resolve the failures.

The evaluation target is not merely whether a person can manually invent some graph for a theorem. The representation should provide reliable rules for determining its clauses and separating requirements from results.

Examples that expose meaningful differences in quantifier order, hidden structural assumptions, or logical scope are especially important. A representation that succeeds on a matrix identity but loses information when encoding a universal property is not sufficient.

The user ultimately wanted the DSL tested against both ordinary mathematical statements and complex, adversarial theorems, with two requirements: it must be able to encode them, and the encodings must make mathematical sense to a reader.

Expressiveness without a useful decomposition is not enough.

## 9. Be independent of any one mathematical foundation

The user explicitly rejected a representation whose usefulness depends on committing to one particular foundation.

They want a formulation that can serve as a guide across foundations, with a precise enough language to encode arbitrary theorem statements in ZFC with first-order logic (referred to in the conversation as “ZFC + FOC”) or Lean.

This means the primary representation should not simply be Lean syntax with different formatting, nor a particular set-theoretic encoding of every mathematical object. Different formal systems can represent the same mathematical ideas differently, while the DSL should expose the intended mathematical structure above those implementation details.

This is both a portability goal and a completeness requirement. The language should not be limited to a handpicked subset of familiar mathematical statements.

The exact meaning of completeness across different foundations still needs formal specification. The ability to represent every statement in each foundation is distinct from the ability to translate every statement, preserving its meaning and validity, into every other foundation.

## 10. Build the representation as a DSL for theorem writing

The user ultimately framed the project explicitly as a domain-specific language for theorem statements.

The DSL should give mathematical theorems a consistent syntax and structure. A user should be able to write a theorem and have its constituent clauses clearly identified and its requirements and results separated.

It should support both mathematical abstractions and their expansion, so that a theorem can be examined at an appropriate level of detail without being reduced immediately to low-level foundational expressions.

The DSL is intended to be an intermediate representation of theorem statements: more structured than ordinary mathematical prose, but capable of translation to an existing formal language.

The first implementation target is Lean. Other formal backends should be possible through compilers or explicit translations.

**The scope of this phase is theorem statements, not proofs.** The user explicitly excluded proof representation from the requested design. The immediate goal is to identify, organize, normalize, compare, and compile what a theorem says, independently of the argument used to establish it.

## 11. Use a universal mathematical library and branch-specific libraries

The user proposed a library-based architecture, with a universal mathematical library and specialized libraries for individual branches of mathematics.

The universal library would supply broadly used concepts such as real numbers and inequalities. Branch-specific libraries would contain the mathematical vocabulary needed for domains such as linear algebra and group theory.

The clauses of a theorem would be constructed using these library concepts. Their meanings should be sufficiently well-defined that a compiler can translate them into the selected formal system.

This is important for maintaining a useful level of abstraction. The DSL should not require the author to restate the entire construction of the reals whenever an inequality is used, or expand every mathematical expression into raw set membership. At the same time, library abstractions must not be allowed to conceal the assumptions that the theorem requires.

The library is therefore central to reconciling two of the user's goals: retaining recognizable mathematical concepts and exposing the relevant underlying clauses.

## 12. Account for equivalent theorem presentations

The user recognized that there can be multiple ways of expressing the same theorem. For example, an implication, its contrapositive, and a disjunctive formulation can express equivalent propositions in classical logic, despite presenting different apparent requirements and results.

Rather than accepting arbitrary representational variation as unavoidable, the user proposed organizing theorem presentations into equivalence classes.

The design should provide well-defined criteria for when two different representations count as identical or equivalent, and support automatic recognition of equivalent presentations.

This is necessary if the DSL is to represent mathematical information consistently rather than simply reproduce every variation in how mathematicians write it.

The user particularly suggested that there should be a simplest or otherwise preferred representative for a class of equivalent formulations, including alternative ways of expressing a theorem's context.

## 13. Select representations according to desirable mathematical qualities

Canonicalization is not merely a technical convenience in the user's proposal. The chosen representative should be useful: it should present the theorem in a clean form, expose its clauses, and make its requirements and results easy to understand.

The user did not prescribe a particular simplicity metric. Instead, they identified the need for systematic representation selection according to desired qualities.

This leaves room for research into what makes one mathematical presentation preferable to another: for instance, clarity of requirements, dependency structure, unnecessary assumptions, appropriate abstraction, or ease of comparison with other theorems.

There is an important distinction between the user's ambition and the limits discussed in response. Automatically recognizing *all* logically equivalent formulas in sufficiently expressive foundations is not generally decidable. A practical design may use defined structural equivalence classes, certified transformations, and broader equivalence discovery. Those are proposed implementation strategies, not a reduction in the user's underlying ambition.

## 14. Prefer the best mathematical formulation over artificial novelty

The user asked for an independent formulation first, followed by a review of the literature to determine which parts already exist and which ideas could improve the design.

They explicitly said not to copy the literature for its own sake, and not to make the DSL different merely to distinguish it from existing work.

The criterion is the quality of the resulting representation. Existing mathematical and computational machinery should be adopted wherever it solves the problem well.

This establishes a useful research methodology: formulate the desired mathematical interface, stress-test it, compare it against prior work, and revise it toward the best available solution.

# Part II — Overview of how the conversation developed

## 1. From logical atoms to theorem architecture

The conversation began with the distinction between terms, atomic formulas, compound formulas, and inference. The assistant initially described the syntax of first-order logic and distinguished hypotheses from the internal structure of propositions.

The discussion then moved to a five-part classification of theorem architecture: context, definitions, hypotheses, background knowledge, and conclusion.

The user questioned whether that classification was genuinely exhaustive and mutually exclusive, where quantifiers belonged, and what context actually meant. A longer theorem from variational analysis was used to illustrate the proposed categories visually.

## 2. The five-part classification failed to separate information reliably

The user identified the crucial flaw: a declaration such as “let $A$ be a real symmetric matrix” hides an assumption inside what had been classified as context. They also questioned whether a theorem's conclusion could always be identified cleanly.

The assistant then tested examples involving groups, definitions by unique specification, implications used as hypotheses, uniform continuity, equivalence statements, and reordered quantifiers.

These examples revealed that mathematical information can be bundled into declarations, that logical roles depend on scope, and that quantifier ordering cannot be recovered from an unordered collection of assertions.

The discussion consequently moved away from the original flat classification. Context was reconceived as available mathematical information, and the target as information to be established at a particular judgment boundary.

## 3. Foundation independence and scoped requirements

The user introduced two further requirements: the representation should survive changes of mathematical foundation, and the context–target split should have a reliable, systematic procedure capable of handling difficult statements.

The assistant proposed the general judgment form

$$
\Gamma \vdash_{\mathcal F} J,
$$

where the foundation determines the meaning of the available context, the target judgment, and derivability.

Stress tests included nested universal and existential quantifiers, existential hypotheses, biconditionals, higher-order implications, shared witnesses, classical versus constructive existence, and resource-sensitive logic. The tensor product's universal property provided a more substantial worked example.

The emerging conclusion was that a single flat context and target could not express all of the internal structure. Nested context–target interfaces were needed, while the distinction itself remained useful.

## 4. The user restored the two-DAG architecture as the design target

The user proposed representing theorems as a hypothesis DAG and conclusion DAG, built from a common set of MECE clauses. They explicitly preferred preserving that simple architecture as far as expressiveness allowed.

The assistant suggested using two rooted components of a shared scoped graph and proposed four primitive clause constructors:

| Proposed clause | Structural role |
|---|---|
| Binding | Introduces quantified objects |
| Definition | Names determined expressions |
| Assertion | States mathematical judgments |
| Composition | Organizes clauses logically |

The assistant distinguished reference dependencies, binding scopes, and logical composition, and proposed an outer requirements–results interface with nested subinterfaces where needed.

The discussion also introduced equivalence classes, structural normalization, cost-based representative selection, and theorem interface matching. These were proposals for implementing the user's goals, rather than demonstrated capabilities of an existing DSL.

## 5. Literature comparison

The conversation considered several bodies of related work, including Isabelle/Isar, OMDoc, MMT, dependent telescopes, theory presentation combinators, assume–guarantee contracts, graph-based theorem normalization, type isomorphisms, and equality saturation.

The main takeaway was that many pieces of the proposal have established precedents: structured theorem declarations, dependent contexts, modular mathematical libraries, formal translations, and normalization of equivalent expressions.

The discussion suggested that the contribution worth investigating is their integration into a single theorem-statement representation organized around explicitly exposed requirements and results. It did not establish a novelty claim or exhaustively verify the literature.

## 6. Consolidation into a DSL specification

The user broadly agreed with the emerging design while returning to three important issues: the role of membership expressions as bindings or assertions, mandatory expansion of hidden hypotheses, and preservation of quantifier order.

They then requested a full technical specification for a theorem-writing DSL, explicitly covering completeness, equivalence classes, preferred representations, automatic recognition, mathematical libraries, and compilation to formal languages, beginning with Lean.

The resulting specification adopted the four-clause proposal, the two-DAG architecture with scoped structure, mandatory exposure of bundled assumptions, and a foundation-parametric compilation approach. It also proposed adversarial tests and distinguished expressive completeness from general equivalence recognition.

The specification was subsequently converted into Markdown. It is a design document, not a verified implementation or a completed proof of the language's completeness.

# Part III — The current research objective

A concise restatement of the user's objective is:

> Design a foundation-independent DSL for mathematical theorem statements that decomposes each theorem into explicit requirements and results, preferably represented as two dependency-aware DAGs. Both graphs are constructed from a small, mutually exclusive and collectively exhaustive collection of clause types. The representation must expose assumptions hidden in declarations, preserve quantifier order and mathematical dependencies, use reusable mathematical libraries, support equivalence and systematic selection of preferred presentations, and compile into existing formal languages. Its adequacy should be demonstrated on standard and adversarial theorems, without introducing proof representation at this stage.

The immediate research problem is to determine the exact clause grammar, scoping semantics, expansion policy, equivalence relation, and compilation rules that make this objective realizable without sacrificing the simplicity of the two-sided interface.

The following decisions remain open rather than having been specified conclusively by the user:

- The exact boundary between ambient domains, mathematical structures, and assumptions that must be explicitly expanded.
- Whether the two graphs are the primary semantic representation or a view of a more general scoped structure.
- The precise equivalence relation and simplicity criteria for preferred presentations.
- The formal completeness claims that can be established for different foundations, and the limits of automatic translation and recognition.
- The library design and benchmark suite necessary to demonstrate that the representation is useful, not merely expressive.

These are implementation and research questions within the user's stated design direction. The central commitments are the explicit decomposition of theorem statements, the separation of requirements from guarantees, the shared clause language, and preservation of mathematical meaning.

---

*Source and scope: this conversation, from the initial question about the atoms and molecules of a theorem through the request for a Markdown DSL specification. The prose above is a synthesis, not a verbatim transcript. It deliberately distinguishes user-stated requirements from assistant-proposed mechanisms and does not incorporate unrelated prior conversations or independently revalidate the earlier literature review.*
