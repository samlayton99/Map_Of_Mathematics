# A Clause-Based DSL for Mathematical Theorem Statements

*Two scoped DAGs for requirements and results* — Version 0.1

A technical proposal for exposing, normalizing, comparing and compiling mathematical theorem interfaces without representing their proofs.

> **Core decision** Retain two graph roots. Require every clause to have an explicit structural type and scope. Preserve quantifier order, expose hidden per-instance hypotheses, and treat nested interfaces as first-class clauses.

## The language at a glance

```text
theorem spectral_exists
  requires
    bind n : Nat
    bind A : Matrix(Real, n, n)
    assert transpose(A) = A
  results
    exists Q : Matrix(Real, n, n)
      exists D : Matrix(Real, n, n)
        all
          assert transpose(Q) * Q = identity(n)
          assert diagonal(D)
          assert A = Q * D * transpose(Q)
```

A declaration such as “let A be a real symmetric matrix” is not permitted to remain a bundled binding in the normalized interface. The binding introduces A; symmetry is a separate assertion. Result witnesses receive the same treatment.

## Design commitments

- Four mutually exclusive clause constructors: binding, definition, assertion, composition.
- Two outer graph components; nested scopes and explicit cross-graph references retain the meaning of difficult theorems.
- Lossless statement encoding for the specified first-order and Lean fragments; strict semantic exposure is library-relative.
- Decidable structural identity under a versioned normalization profile; sound, incomplete discovery of broader equivalences.
- Lean-first compiler; shared mathematical concept libraries with foundation-specific realizations.

Status: proposed specification, not a working compiler or an empirically validated completeness theorem. The document defines the intended guarantees, their precise boundaries, and the tests required before making implementation claims.

## 1. Scope and architecture

The theorem statement is the unit of representation; a proof is not part of this DSL.

A theorem interface is an explicit specification of what is supplied, what is guaranteed, and how both depend on one another. The DSL describes the statement even before a proof exists. Consequently, an imported proven theorem and an unproved conjecture can have identical statement graphs, but different external verification status.

### The data model

```text
Theorem = {
  id, source, foundation_profile, library_version,
  requirements : ScopedDAG,
  results      : ScopedDAG,
  scopes, links, symbol_table,
  normalization_profile, source_map
}
```

| **Component**        | **Normative meaning**                                                                                                  |
|----------------------|------------------------------------------------------------------------------------------------------------------------|
| **Requirements**     | An ordered, dependency-aware outer telescope: arbitrary inputs, explicit assumptions, and local definitions.           |
| **Results**          | A rooted clause expression: obligations, witnesses, logical alternatives, nested conditional interfaces.               |
| **Scopes and links** | Binder ownership, branch boundaries, order constraints and cross-graph references.                                     |
| **Environment**      | Versioned logical profile, definitions, type constructors, symbols, universe parameters and theory/axiom declarations. |
| **Source map**       | Original wording or formal expression; maps exposed clauses to origin and reconstruction metadata.                     |

### Two graph roots, not two independent collections

The top-level split is the outer interface boundary. A nested universal quantifier inside an existential result remains part of the results graph; it is a local input, not a new global requirement. Each nested implication can be viewed as a local requirements–results split. Graph ownership and local logical role are therefore distinct metadata.

This choice preserves the simple two-column presentation while avoiding quantifier flattening; compare structured Isar and OMDoc statements \[3,4\]. Context is the environment plus the bindings, assumptions and definitions available at a particular scope. A requirement is an interface-level role; a context is an availability relation, not a competing clause type.

### Out of scope

No proof terms for the theorem body, tactic scripts, proof search, proof composition, or automatic proof of the stated results. Existing definition bodies and embedded terms required to state a theorem (including dependent evidence references) are not theorem proofs. Equivalence checking may use certified transformations, but it does not prove the theorem itself.

## 2. The MECE clause grammar

Classify each clause by its outer syntactic constructor, not by its mathematical subject or whether it is an input or output.

| **Tag**    | **Constructor**                 | **Role**                                                                                                       |
|------------|---------------------------------|----------------------------------------------------------------------------------------------------------------|
| **BIND**   | bind(q, x, T, body)             | Introduces an object in a scope. q is universal or existential; T is a domain/type.                            |
| **DEF**    | define(x, T, t, body)           | Introduces a name for a well-formed, determined term t.                                                        |
| **ASSERT** | assert(J)                       | An atomic judgment at the current abstraction level; equality, membership, a predicate or a named proposition. |
| **COMP**   | compose(op, children, metadata) | Logical combination of clauses, including conditional and branching forms.                                     |

```text
Clause ::= BIND(q, binder_id, Domain, Clause)
         | DEF(binder_id, Type, Term, Clause)
         | ASSERT(Judgment)
         | COMP(op, ordered children, metadata)
q      ::= forall | exists
op     ::= and | or | implies | iff | not | true | false
```

In this grammar, body links are scoped edges; children have ordered operand roles even if an operator is commutative. The top-level interface adds a telescope encoding of nested universal bindings, antecedents and definitions. It is a serialization of the grammar, not an extra clause constructor.

### Classification rules

A variable declaration or quantifier is BIND. A definitional alias is DEF. A relation applied to existing terms is ASSERT. An explicit logical connective is COMP; its operands are clauses. A named predicate may remain an ASSERT and carry a library expansion. At the selected exposure level, a known connective must not be hidden in an assertion payload. The logical constants true and false are nullary COMP nodes.

An implication can name its evidence, e.g. if h : P then Q(h). This is a COMP node with an antecedent clause and an optional evidence-binder identity scoped over its consequent. In first-order logic the label is just a name; in Lean it can denote a term of type P. Thus the distinction does not force proof-dependent targets into an incorrect nondependent arrow.

> **MECE claim** Exactly one constructor tag per exposed occurrence. This is a grammar theorem by construction, not a claim that all meaningful mathematical concepts have a unique semantic classification. Domain and term expressions use a separate exhaustive grammar (section 7).

## 3. Membership, binding and mandatory exposure

The same surface phrase may denote either an introduction or an assertion; the distinction must be explicit in the normalized representation.

### 3.1. Membership is a proposition; introduction is a binder

If x and S already exist, x ∈ S is an ASSERT. “Let x ∈ S” introduces a variable and restricts its admissible values. When S is a subset of an ambient type X, it is represented by a BIND and a separate membership ASSERT. If S is itself a type, x : S is a genuine typed BIND, not a membership judgment.

| **Surface text**                     | **Normalized semantics**                                                                                      |
|--------------------------------------|---------------------------------------------------------------------------------------------------------------|
| **Let x ∈ S ⊆ X.**                   | ∀ x : X, x ∈ S ⇒ C(x).                                                                                        |
| **For every x ∈ S, P(x).**           | ∀ x : X, Member(x,S) ⇒ P(x).                                                                                  |
| **There exists x ∈ S with P(x).**    | ∃ x : X, Member(x,S) ∧ P(x).                                                                                  |
| **Suppose x ∈ S (x already bound).** | ASSERT Member(x,S), an antecedent.                                                                            |
| **Let x : ℝ.**                       | BIND x with the registered carrier Real.                                                                      |
| **Let S ⊆ X.**                       | BIND S as a subset of X, or BIND in a broader carrier plus explicit inclusion if that is the chosen encoding. |

### 3.2. The no-hidden-hypotheses invariant

```text
surface: let A be a real symmetric n-by-n matrix
requires
  bind n : Nat
  bind A : Matrix(Real, n, n)
  assert transpose(A) = A
results
  ...
```

The dimension n must be declared if it is not already in scope. If the theorem requires n \> 0, that inequality is a separate assertion. Do not add it unless the source actually requires it. A square shape may be encoded by using the same dimension twice: this is a type formation constraint, not a separate proposition about two independently chosen dimensions.

For a result “there exists a real symmetric matrix A”, the corresponding normalized result is ∃ A : Matrix(Real,n,n), (transpose(A) = A) ∧ rest. The symmetry clause is a guarantee, not an input assumption.

> **Mandatory** Surface shorthand that bundles a per-instance predicate into a declaration MUST elaborate to an explicit assertion in the correct logical scope. Never infer that a newly introduced name automatically satisfies a hidden law.

## 4. Structures, refinements and definitions

Exposing every instance-specific constraint requires a deliberate distinction between carrier data, structural laws and library background.

### 4.1. Structure expansion

```text
surface: let G be a finite Abelian group
requires
  bind G : Type(u)
  bind mul : G × G -> G
  bind e : G
  bind inv : G -> G
  assert Associative(mul)
  assert Identity(mul, e)
  assert Inverse(mul, e, inv)
  assert Finite(G)
  assert Commutative(mul)
```

This is an illustrative mathematical presentation of a group, not an exact field list for a particular Lean version. The type of mul already specifies closure. The library supplies explicit expansions for Associative, Identity, Inverse, Finite and Commutative. In Lean, a class can contain additional operational fields and coherence laws: preserve them or use an explicitly validated packaging adapter. Never discard computational data merely because it looks redundant.

### 4.2. A precise exposure boundary

A profile designates carrier constructors (Real, Nat, Matrix, function space, Type(u)), structural packages and refinement predicates. For every declared instance of a registered package, expose its data fields and all per-instance law fields; for every refinement, expose the carrier and its condition. Fixed background facts about ℝ belong to the environment, not a new hypothesis on every real variable. Assertions such as Compact(X) can remain named, expandable clauses. A nested constrained domain is unfolded at its own scope, not as an unrelated global hypothesis. For example, a map out of a subtype has a restricted argument domain, not a global assertion about every ambient element.

Example: for i : Fin(n), the strict view introduces i : Nat and asserts i \< n, with a link reconstructing the original dependent value. For an arbitrary Lean type with no verified carrier/refinement presentation, preserve its typed representation and mark exposure unresolved. Full structural import is not a license to claim every semantic restriction has been identified.

### 4.3. Definitions are not assertions

A local definition B := transpose(A) \* A adds a deterministic alias; it need not introduce an independently chosen B. A statement “define x as the unique minimizer” is allowed only if a corresponding construction already exists with its required conditions available. Otherwise, split the existence and uniqueness specification into explicit requirements or results. A total choice/default operator is a term, but it does not itself guarantee that a desired predicate holds.

> **Validation** A declaration with hidden constraints is rejected by the strict exposure profile unless a verified expansion and reconstruction are supplied. The lossless core may still store the original type expression and report the unresolved clause.

## 5. Quantifier order, scope and graph semantics

Ordinary reference dependency is insufficient. Quantifier scope is part of the mathematical content and must be represented directly.

```text
forall x : X
  exists y : Y
    forall z : Z
      exists w : W
        assert R(x,y,z,w)
```

| **Binder** | **Local role**            | **Permitted dependency**        |
|------------|---------------------------|---------------------------------|
| **x**      | Supplied input            | Outer environment only.         |
| **y**      | Existential result        | May depend on x; not z or w.    |
| **z**      | Nested supplied input     | Chosen within the scope of x,y. |
| **w**      | Nested existential result | May depend on x,y,z.            |

Even when y does not appear in the type of z and neither type mentions x, the binding sequence matters. ∀ x ∈ ℝ, ∃ y ∈ ℝ, x = y is true; ∃ y ∈ ℝ, ∀ x ∈ ℝ, x = y is false. Both have the same raw variable-reference edges. Store their different binder scopes and order explicitly.

### Graph representation

| **Relation**    | **Meaning / constraint**                                                                                       |
|-----------------|----------------------------------------------------------------------------------------------------------------|
| **Containment** | Clause root → owned subclause; operands and bodies retain explicit positions.                                  |
| **Scope**       | Scope owner, parent scope, entry and exit; occurrences cannot escape lexical scope.                            |
| **Reference**   | Stable ID of a binder or library symbol used in a term, type or assertion.                                     |
| **Sequence**    | Earlier-to-later constraints for telescope entries; scope crossing is allowed only by visibility rules.        |
| **Dependency**  | Producer → consumer for local declared values; inferred from references, including types and definition terms. |

The containment graph and local declaration dependency graph are acyclic. References are typed backpointers, not an invitation to interpret the union of all differently oriented edges as one DAG. Store each binder once; share closed or identically scoped expression subgraphs only. Library recursion is represented by named definitions or mutually recursive groups, not by infinite expansion.

For ∃ x, (P(x) ∧ Q(x)), both children refer to the same binder ID. For (∃ x, P(x)) ∧ (∃ x, Q(x)), the two binder IDs differ even if the printed names coincide. Do not merge them based on textual similarity.

> **Invariant** Any valid serialization or reordering must preserve binding, visibility, branch ownership, dependency and the quantifier alternation structure, unless a certified equivalence explicitly changes it.

## 6. Surface language and extraction

The syntax is intentionally lightweight; the scoped clause grammar is the authoritative internal representation.

```text
theorem <name> [profile <id>]
  requires
    bind x : T                         # universal input
    assume h : P(x)                    # named assertion
    define a : U := t(x)               # scoped alias
  results
    exists y : V(x)                    # scoped body follows
      all
        assert Q(x,y)
        forall z : W
          if H(z)
            assert R(x,y,z)
```

Indentation defines lexical bodies. “all” and “any” are conjunction and disjunction. “if” and “iff” are logical compositions, not procedural commands; “not” is negation. In requires, “assert P” and “assume h : P” introduce antecedents (the latter names evidence). Both may refer to a compound clause. “bind” in a requirements telescope is universal. An existential is never hoisted into that telescope.

### 6.1. Extraction from a formal statement

```text
extract(phi, env):
  C = parse_and_typecheck(phi, env)
  C = expose_registered_declarations(C)
  req = []
  while C is outer forall / implication / local let:
    if forall x:T in C: append binding to req
    if implication h:P in C: append assumption to req
    if let x:T := t in C: append definition to req
    C = body_or_consequent(C)    # preserve IDs and order
  res = recursively_encode(C)   # retain all nested scope
  return validate(req, res, env, scope_links)
```

The loop stops at any other constructor, including ∃, conjunction, disjunction, negation or an atomic judgment. Implication includes a Lean dependent Pi whose domain is a proposition, with the evidence binder preserved. A compound antecedent is recursively encoded as one assumption subtree, not flattened into independently true children. An IFF is retained or given a certified two-directional view.

### 6.2. Reconstruction

Starting at the result root, fold the requirements telescope in reverse order: bind → ∀, assume → implication (dependent Pi if required), define → local let. Reinsert nested bodies and logical compositions recursively. In FOL, definitions are substitution or definitional extensions. In Lean, the core representation is a typed expression. Certified exposure adapters recover the original packaged presentation when needed.

> **Round-trip contract** Parse → core graph → readback must preserve the original statement up to alpha-renaming and agreed representation changes. If normalization is not definitional, use a verified equivalence or an explicit input/output packaging correspondence.

## 7. Expressive completeness and formal profiles

Two levels of completeness are necessary: lossless expression encoding and the richer, curated clause exposure that humans actually use.

### 7.1. ZFC with first-order logic

Interpret “FOC” as classical first-order calculus. Over the language of set theory, terms are variables (and any conservative defined symbols), and primitive atomic formulas are equality and membership. All formulas are built from atomic formulas, Boolean connectives and quantifiers. Therefore BIND, ASSERT and COMP cover the entire syntax by structural induction; DEF is optional definitional sugar. ZFC axioms live in the environment. Separation and replacement schemas are represented by their individual formula instances or by explicit metalevel schemas, not by silently quantifying over all classes.

### 7.2. Lean: exhaustive expression layer

The clause layer alone does not encode all dependent types and terms. Use an expression IR, with references rather than raw source strings, sufficient to reconstruct the elaborated expression in its original environment. Lean’s Expr constructors provide the initial implementation contract \[1\].

```text
Expr ::= Var(id) | Const(id, universe_levels) | Sort(level)
       | App(Expr, Expr) | Lam(id, type, body, binder_info)
       | Pi(id, type, body, binder_info)
       | Let(id, type, value, body, flags)
       | Lit(value) | Proj(struct_id, index, Expr)
       | Metadata(data, Expr)   # nonsemantic where valid
Level ::= zero | succ(Level) | max(Level,Level)
        | imax(Level,Level) | param(id)
```

Use stable IDs or de Bruijn indices for bound variables. Local free variables must resolve to an explicit context; close them on export. Unsolved metavariables, dangling variables and missing symbols are errors. The source profile preserves universe parameters, coercions, inserted instance arguments, implicitness and projection information. No raw opaque “Lean code” escape is needed for ordinary elaborated expressions.

At proposition positions, decode recognized forall/implication, Exists, And, Or, Iff, Not and local let into clause constructors. Other well-typed Prop expressions become ASSERT nodes with structural Expr payloads and expandable library references. Non-propositional Pi, lambda and let within a term are retained as expressions; they do not necessarily introduce theorem-level requirements.

> **Precise claim** An exhaustive encoder/decoder for Lean’s elaborated theorem-type expressions can be lossless relative to a pinned environment. This does not imply every possible Lean predicate has a unique human-intelligible exposure, or that Lean and ZFC prove the same mathematics.

## 8. Normal forms and equivalence classes

Separate decidable structural identity from stronger, generally undecidable mathematical equivalence.

| **Class of sameness**      | **Definition and policy**                                                                                                                                 |
|----------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Exact / alpha**          | Same elaborated structure modulo binder names and designated nonsemantic metadata.                                                                        |
| **Structural normal form** | Same normalized labeled scoped graph under a fixed, sound terminating and confluent rewrite system (possibly modulo graph isomorphism).                   |
| **Interface equivalence**  | Same admissible inputs and same guarantees under certified alignments or packaging maps; retains scope and quantifier dependencies.                       |
| **Logical equivalence**    | Provably equivalent formulas, possibly with different exposed requirements/results. Record as an alternate formulation, not automatic interface identity. |

For a simple input x and witness y, aligned domains, classical proposition-valued guarantees A and G, one useful interface test is: A(x) iff A′(x) for all x; and for admissible x and all y, G(x,y) iff G′(x,y). For general dependent interfaces, require scoped bidirectional translations preserving the input/output contract. A logical IFF alone is not enough. Construction-valued results require stronger data-preserving maps.

### 8.1. Proposed versioned normalization rules

| **Rule**                           | **Guard**                                                                                                                |
|------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Alpha normalization**            | Canonical binder IDs; preserve references, scope and universes.                                                          |
| **Expand declaration packages**    | Only registered verified projections and refinement adapters.                                                            |
| **Inline or retain local aliases** | Capture-avoiding substitution; preserve a readable alias in the presentation view.                                       |
| **Flatten/sort AND, OR**           | Only propositional connectives for which associativity/commutativity are certified; preserve scope and shared witnesses. |
| **Permute same-kind binders**      | Only mutually independent binders, same scope and appropriate certified exchange; do not cross quantifier alternation.   |
| **Canonical equation orientation** | Only using symmetry of the appropriate equality; typed operand order and relations otherwise preserved.                  |
| **Curry/uncurry antecedents**      | Only with certified equivalence and evidence-dependency checks.                                                          |

Do not remove a requirement merely because it seems implied by others. Removing redundant premises requires a verified entailment and a specified interface policy. Likewise, implication versus contrapositive is an alternative interface, and the classical reverse contraposition rule must not be silently used in constructive profiles.

A rewrite set is not automatically terminating or confluent. The graph-normalization approach in \[2\] is a concrete precedent. Until these properties are shown, deterministic traversal produces a reproducible representation, not a proof that all rewrite-equivalent terms share one normal form.

## 9. Selecting and recognizing representations

A stable identity key and a human-preferred presentation are related, but they should not be the same mechanism.

### 9.1. Stable identity

```text
profile = (logic_version, library_version,
           exposure_rules, normalization_rules)
normal = canonicalize(typed_scoped_graph, profile)
key    = hash(canonical_serialization(normal))
lookup(key) -> candidates
verify structural isomorphism / canonical equality
return confirmed matches + transformation records
```

Canonical serialization must incorporate binder scope, ordered argument positions, relation types, universe parameters and symbol identities. A hash is a bucket key, not an equality proof. Equality of canonical forms decides the profile-defined relation if the profile has a proven canonicalizer. Different profiles or missing alignments must not be compared as if their identities were interchangeable.

### 9.2. Human-preferred representatives

Among certified equivalent interface presentations, choose the best one according to an explicit cost. Use a fixed lexicographic order or a versioned weighted cost with a deterministic tie-break. A candidate cost vector could be:

```text
Cost(G) = (unexposed_constraints,
           scope_ambiguities,
           exposed_clause_count,
           nesting_depth,
           reference_complexity,
           vocabulary_penalty,
           canonical_tiebreak)
```

The first two components are hard constraints for a conforming presentation: they must be zero. The remaining terms are user- or domain-dependent preferences. A shorter theorem using an established concept may be easier to understand than an expanded primitive formula. The normalized graph still retains the explicit law clauses and expansion links. A UI may collapse them, but may not hide the fact that they are required.

### 9.3. Two-stage search

First, run exact and certified structural matching. Second, search more broadly through sound domain rewrites, library alignments and equivalence candidates, possibly using binding-aware e-graphs \[5,6\]. Budget the second stage. Return “confirmed equivalent”, “confirmed distinct under this profile” or “unresolved”. The latter is not evidence of mathematical inequality.

A general exact semantic equivalence decider for first-order formulas is impossible. In addition, all proved closed propositions in one theory are interderivable as propositions, so unrestricted logical equivalence destroys the intended interface. Do not use the original theorem proofs to certify two interfaces as identical. Use structural transformation certificates or separately justified correspondence rules.

## 10. The mathematical library

Library definitions and alignments carry domain meaning; clause types remain universal. See MMT and interface theories \[7,8\].

```text
ConceptEntry = {
  id, version, namespace, parameters, result_sort,
  formation_signature, field_schema, law_schema,
  expansion_template, exposure_policy,
  dependency_imports, aliases,
  backend_realizations, reconstruction_adapters,
  equivalence_rewrites, source_and_status
}
```

| **Library tier**         | **Illustrative contents**                                                                                                                       |
|--------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|
| **Core logic and types** | Quantifiers, equality, propositional composition, membership, functions, products, universes and binding conventions.                           |
| **Shared mathematics**   | Natural numbers, integers, real numbers, sets, inequalities, arithmetic, finite sums, sequences, metric and order primitives.                   |
| **Branch libraries**     | Linear algebra: matrices, linear maps, kernels, rank. Group theory: operations, laws, homomorphisms. Analysis: limits, continuity, compactness. |
| **Backend adapters**     | Lean/mathlib symbol IDs and imports, type/instance arguments, law projections, coercions, representations and certified correspondences.        |

### Example: one shared concept entry

```text
id: analysis.continuous@1
parameters: metric spaces X,Y; f : X -> Y
kind: predicate
expansion (metric-space version):
  forall x : X
    forall eps : Real
      if eps > 0
        exists delta : Real
          all
            assert delta > 0
            forall y : X
              if dist_X(x,y) < delta
                assert dist_Y(f(x),f(y)) < eps
lean: Continuous f    # require appropriate metric instances
alignment: metric characterization, certified in backend
```

Do not equate metric continuity and arbitrary topological continuity without the appropriate domain assumptions. A concept entry may offer several equivalent realizations under explicitly stated conditions. Mathlib’s actual typeclass and implicit arguments are part of its adapter, not invisible DSL requirements.

Reuse common IDs across domains and avoid independent copies of the same definition. Library import graphs should be versioned and dependency-aware. Recursive definitions remain named, finite entries. Fixed library definitions provide vocabulary; arbitrary per-theorem structure instances provide data and explicit laws.

## 11. Compiler design: Lean first

Compile theorem statements, not theorem proofs. A successful output is a well-typed proposition, not a verified theorem.

### 11.1. Pipeline

```text
input: structured DSL / imported formal statement
  1 resolve identifiers, infer or check domains and types
  2 elaborate shorthand; expose all registered constraints
  3 validate clause tags, references, scopes and order
  4 normalize according to the selected profile
  5 lower clauses into typed expressions using adapters
  6 construct Lean Expr or emit Lean syntax
  7 elaborate and kernel-check statement : Prop
  8 read back and compare with the source/core graph
```

Natural-language extraction is a separate, fallible front end. A model can propose a parse, but ambiguous quantifier scope, unspecified domains, implicit positivity, and missing assumptions must be surfaced for resolution. Formal input is the baseline for deterministic import.

### 11.2. Constructor lowering

| **DSL**                 | **Lean encoding**                                            |
|-------------------------|--------------------------------------------------------------|
| **Universal bind**      | ∀ (x : T), body; retain explicit/implicit/instance metadata. |
| **Existential bind**    | ∃ (x : T), body, where the profile admits that domain.       |
| **Assume P / if h : P** | P → Q or ∀ (h : P), Q h when evidence is referenced.         |
| **Define x := t**       | let x : T := t; body; preserve necessary type information.   |
| **Assert J**            | Resolve the typed Prop expression for J.                     |
| **Composition**         | And, Or, Iff, Not, True, False; implication via Pi.          |

### 11.3. Worked statement-only export

```text
theorem positive_square
  requires
    bind x : Real
    assert x > 0
  results
    assert x*x > 0

-- Lean output (no proof, no new axiom):
import Mathlib
def positiveSquareStmt : Prop :=
  ∀ x : ℝ, x > 0 → x * x > 0
#check positiveSquareStmt
```

A def of type Prop names a statement; it does not establish its truth. Never emit an axiom or sorry-filled theorem as if verification succeeded. When importing a Lean theorem, retain its external provenance but do not import or generate its proof body.

## 12. Portability and correctness contracts

Foundation independence comes from a shared interface layer plus explicit semantics, not from pretending all mathematical foundations are identical.

### 12.1. Formal contracts

| **Property**                | **Required guarantee**                                                                                                      |
|-----------------------------|-----------------------------------------------------------------------------------------------------------------------------|
| **Well-formedness**         | Every graph denotes a well-scoped statement under its declared profile and library.                                         |
| **Readback**                | decode(encode(s)) equals s up to declared syntactic equivalence in the same environment.                                    |
| **Exposure preservation**   | Expansion of a bundle/refinement is related to the original by a verified packaging map or a justified logical equivalence. |
| **Normalization soundness** | Every accepted rewrite preserves the selected notion of equivalence, with necessary side conditions checked.                |
| **Canonical completeness**  | Within a proven normalization fragment, equivalent inputs obtain the same identity key modulo checked graph equality.       |
| **Translation soundness**   | Each cross-foundation adapter preserves the specified statement interpretation or explicitly declares its limitations.      |

### 12.2. Foundation adapters

For ZFC, store first-order formulas and set-theoretic definitions in an explicit signature. A future Lean backend could embed first-order syntax and a ZFC axiom system in Lean, or use a validated shallow interpretation of set-theoretic constructs. An embedding of the assertion “ZFC derives φ” is not the same as asserting an arbitrary shallow Lean translation of φ. Select and record the semantics. Record the axioms and universe assumptions available in the profile. A statement alone cannot reveal which axioms a particular proof uses; this DSL makes no such claim.

The common core remains bindings, definitions, judgments and logical composition; other logical systems may supply their own connective or judgment interpretations. For resource-sensitive foundations, contexts preserve resource multiplicity and structural rules; a set of interchangeable facts is not sufficient. This is an extension point, not an implemented portability guarantee.

### 12.3. Failure is a valid compiler result

Report the exact symbol, scope, axiom, typeclass, alignment or expansion that failed. Distinguish a source that is syntactically malformed, a well-formed statement with an unresolved strict exposure, an unsupported backend translation, and a statement successfully typechecked. None of these statuses says whether the theorem is true.

> **Boundary of the claim** Full Lean expression coverage can be achieved independently of complete semantic library coverage. Universal, automatic recognition of all mathematical equivalences and total translation across inequivalent foundations cannot be promised.

## 13. Worked example: spectral theorem

Expose both input constraints and output constraints, including a result that introduces its own universally quantified inputs.

```text
theorem spectral_with_quadratic_form
  requires
    bind n : Nat
    bind A : Matrix(Real,n,n)
    assert transpose(A) = A
  results
    exists Q : Matrix(Real,n,n)
      exists D : Matrix(Real,n,n)
        all
          assert transpose(Q)*Q = identity(n)
          assert Diagonal(D)
          assert A = Q*D*transpose(Q)
          forall x : Vector(Real,n)
            define z := transpose(Q)*x
              assert transpose(x)*A*x =
                sum(i in Fin(n), D[i,i]*z[i]^2)
```

Here transpose(x)\*A\*x denotes the scalar quadratic form, not an uncoerced 1-by-1 matrix. The vector, matrix, index, scalar product and finite-sum concepts must have compatible library signatures. A named Diagonal assertion can expand to ∀ i,j : Fin(n), i ≠ j ⇒ D\[i,j\]=0; the strict view of the indices exposes their bounds within that expansion.

| **Requirements graph**                                 | **Results graph**                                       |
|--------------------------------------------------------|---------------------------------------------------------|
| **BIND n : Nat**                                       | BIND exists Q and D, scoped together.                   |
| **BIND A : Matrix(Real,n,n)**                          | COMP all: three assertions plus nested universal scope. |
| **ASSERT transpose(A)=A**                              | ASSERT QᵀQ=I; ASSERT Diagonal(D); ASSERT A=QDQᵀ.        |
| **No supplied decomposition, no supplied eigenbasis.** | BIND forall x; DEF z; ASSERT quadratic form identity.   |

### What the graphs must enforce

- Q and D are one shared pair for the factorization and the quadratic form guarantee.
- The choice of Q,D may depend on A and n, but cannot depend on x. Moving forall x before the existential binders weakens the specification.
- QᵀQ=I and diagonal structure are outputs; writing “there exist an orthogonal Q and a diagonal D” must expose these as assertions in the results graph.
- The alias z is deterministic and local. It does not become a new requirement or another existential degree of freedom.

This is a manually specified example, not a Lean-compiled test. The DSL uses abstract matrix-library concepts whose adapters must be implemented and checked.

## 14. Worked example: tensor product

A universal property tests alternating inputs and results, structural declarations, and dependent uniqueness.

```text
theorem tensor_universal_property
  requires
    expand_bind K : Field
    expand_bind V : VectorSpace(K)
    expand_bind W : VectorSpace(K)
  results
    exists_structure T : VectorSpace(K)
      exists tau : Function(V × W,T)
        all
          assert Bilinear(tau)
          forall_structure X : VectorSpace(K)
            forall b : Function(V × W,X)
              if Bilinear(b)
                exists L : Function(T,X)
                  all
                    assert Linear(L)
                    assert compose(L,tau) = b
                    forall L2 : Function(T,X)
                      if Linear(L2) and compose(L2,tau) = b
                        assert L2 = L
```

The expand_bind, exists_structure and forall_structure forms above are surface macros, not additional primitive clauses. The strict graph expands Field into a carrier, operations and law assertions; VectorSpace into carrier, addition, zero, negation, scalar action and all registered vector-space laws. An input structure’s laws become antecedents; an existential structure’s laws become conjunctive guarantees. The original packaged representation remains reconstructible by adapters.

### Quantifier and dependency ledger

| **Scope**              | **Supplied**                                                 | **Required**                                                  |
|------------------------|--------------------------------------------------------------|---------------------------------------------------------------|
| **Outer interface**    | K, V, W and their laws                                       | Existence of T and τ, with vector-space laws and bilinearity. |
| **Universal property** | Arbitrary X and b, with their laws/bilinearity               | A linear L satisfying L∘τ=b.                                  |
| **Uniqueness**         | Arbitrary competing L2 with linearity and same factorization | L2=L.                                                         |

T and τ may depend on the initial spaces, not on X or b. L depends on the chosen T, τ and on X,b. A competing map L2 may refer to L in scope, but the existential L is chosen before it. The result is not merely a bag of facts about some maps.

> **Stress test** Two graph roots suffice if the results DAG retains nested interfaces and the scope table. A flat split into globally universal inputs and globally existential outputs is incorrect.

## 15. Adversarial statements and expected behavior

These are semantic regression fixtures. All formulas shown are illustrative statements, not necessarily valid theorems in every structure.

| **Adversarial fixture**                              | **Expected normalized behavior**                                                                                     |
|------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------|
| **∀ x ∃ y: x=y vs. ∃ y ∀ x: x=y**                    | Distinct scope trees; distinct keys. Never commute alternating quantifiers.                                          |
| **∀ x∈S P(x) vs. ∃ x∈S P(x)**                        | Membership becomes a guard in the first and a conjunctive obligation in the second.                                  |
| **∃ x(P(x)∧Q(x)) vs. (∃ x P(x))∧(∃ x Q(x))**         | One witness ID vs. two. Not equivalent in general.                                                                   |
| **(P⇒Q)⇒R**                                          | Entire implication is a supplied clause; never independently assume P or Q.                                          |
| **(P∨Q)⇒R**                                          | Keep a disjunctive antecedent. Optional branch view with separate P and Q contexts.                                  |
| **P iff Q**                                          | Two directional views under a retained equivalence node; no privileged direction inferred.                           |
| **∀ ε\>0 ∃ δ\>0 ∀ x,y: d(x,y)\<δ ⇒ d(f(x),f(y))\<ε** | δ positivity is a witness obligation; ε positivity is an input guard. δ precedes x,y.                                |
| **∀ x∈X ∃ y∈Y R(x,y) vs. ∃ f:X→Y ∀ x R(x,f(x))**     | Do not substitute a global choice function unless a valid choice principle and interpretation are recorded.          |
| **∃! x P(x)**                                        | One witness satisfying P, with ∀ y, P(y)⇒y=x inside the witness scope.                                               |
| **∀ (h : n\>0), P(Fin.mk 0 h)**                      | Lean dependent implication. h is an evidence binder referenced in a term; do not discard it.                         |
| **∀ (P : Prop), P∨¬P**                               | P is an arbitrary proposition-valued object; the result may be classical. Do not mistake P for an assumed proof.     |
| **Let x := argmin f**                                | A choice expression does not establish optimality. Require the intended existence/uniqueness or explicit guarantees. |

### Additional failure fixtures

Reject unbound identifiers, escaped existential witnesses, circular local definitions, incompatible matrix dimensions, coercions that change meaning, dropped universe parameters, unresolved implicit instances, and unsupported structure expansion. Keep axioms and typeclass data visible in the environment or the proper declaration scope.

Each fixture should be tested for parse → exposure → normalization → compile → readback, plus positive and negative equality tests. This table specifies expected outcomes; it is not a report of executed tests.

## 16. Validation plan and implementation milestones

The research claim should be demonstrated by tests of structural faithfulness and actual usefulness, not merely by expressing every statement in a sufficiently general syntax.

### 16.1. Acceptance criteria

| **Criterion**              | **Test / target**                                                                                                                      |
|----------------------------|----------------------------------------------------------------------------------------------------------------------------------------|
| **Syntax coverage**        | Round-trip every closed elaborated Lean theorem type in a pinned corpus; report failures and constructors.                             |
| **Exposure coverage**      | 100% of registered hidden instance laws appear as explicit clauses at correct scopes; report unresolved packages separately.           |
| **Quantifier fidelity**    | No false positive matches on alternation, witness sharing, scope or dependency adversarial pairs.                                      |
| **Normalizer correctness** | Machine-check each rewrite’s certificate and side conditions; establish termination/confluence for the declared canonical fragment.    |
| **Identity precision**     | No confirmed false matches; distinguish graph matches, certified alternate interfaces and unresolved cases.                            |
| **Compiler correctness**   | Every accepted DSL instance elaborates to the intended Prop without new axioms, sorry or unsolved metavariables.                       |
| **Human intelligibility**  | Readers correctly identify requirements and guarantees, including nested ones, faster and more reliably than from baseline statements. |

### 16.2. Initial corpus

Start with 30–50 hand-selected theorems: rank-nullity, spectral theorem, SVD, Hahn–Banach, Lax–Milgram, Heine–Borel, uniform continuity, implicit function theorem, dominated convergence, conditional expectation, Lagrange, Sylow, quotient-group universal property, tensor universal property, Yoneda, Zorn, compactness of first-order logic, and dependent-type examples. Add negative pairs that differ only by one law, one binder scope, or one shared witness. Include classical/constructive contrasts and intentionally bundled structure declarations.

### 16.3. Implementation sequence

Phase 1: implement core syntax, scope checking and Lean Expr import/readback. Phase 2: create exposure manifests for real arithmetic, sets, linear algebra, groups and basic analysis; build a theorem-to-two-DAG viewer. Phase 3: add certified structural normalization and indexing. Phase 4: test coverage, equivalence precision and human-facing comprehension; expand libraries based on observed failure modes. Phase 5: add ZFC profile and a formally specified translation semantics.

> **Success** A person can write a complex theorem, inspect every requirement and result clause, expand the mathematical vocabulary, verify quantifier dependencies and obtain a checked formal statement. No theorem proof needs to be generated.

## 17. Concrete graph serialization

A minimal interchange example: solve Ax=b uniquely. This is an illustrative JSON-like representation; stable IDs rather than names determine identity.

```text
requires [r1,r2,r3,r4]   # ordered telescope
  r1 = BIND forall n : Nat
  r2 = BIND forall A : Matrix(Real,n,n)  refs=[r1]
  r3 = BIND forall b : Vector(Real,n)    refs=[r1]
  r4 = ASSERT det(A) != 0               refs=[r2]
results = s1
  s1 = BIND exists x : Vector(Real,n)   body=s2
  s2 = COMP and [s3,s4]
  s3 = ASSERT A*x = b                    refs=[r2,r3,s1]
  s4 = BIND forall y : Vector(Real,n)   body=s5
  s5 = COMP implies [s6,s7]
  s6 = ASSERT A*y = b                    refs=[r2,r3,s4]
  s7 = ASSERT y = x                      refs=[s4,s1]
```

Domain references from s1 and s4 to r1 are implicit in the displayed type expressions and must be recorded by the serializer. Required bindings in the prefix scope extend across later requirements and the result root. The graph records each clause occurrence; local declaration references are not repeated binders.

| **Scope ID** | **Parent / contents**               | **Visibility**                                                |
|--------------|-------------------------------------|---------------------------------------------------------------|
| **S0**       | Environment; requirements telescope | r1 → r2 → r3 → r4; all required variables visible in results. |
| **S1**       | S0; existential body s2             | x visible in both branches s3 and s4.                         |
| **S2**       | S1; universal body s5               | y visible in antecedent s6 and consequent s7.                 |
| **S3**       | S2; implication consequent s7       | Evidence of Ay=b available here only.                         |

### Reconstruction

```text
forall n : Nat, forall A : Matrix(Real,n,n),
forall b : Vector(Real,n), det(A) != 0 ->
exists x : Vector(Real,n),
  (A*x = b) and (forall y : Vector(Real,n), A*y = b -> y=x)
```

The normalized interface uses exactly four clause types; this example needs three of them. A DEF could be inserted at any legal scope (for example, define B := transpose(A) \* A). The graph itself is a theorem statement, not a computation of x. No witness value or proof of uniqueness is stored.

Serialization contract: every record carries a clause tag, scope ID and stable ID; ordered child/body slots, typed payload, optional evidence-binder ID, reference IDs, exposure origin, and source mapping are validated where applicable. A requirements entry is a telescope frame; it is reconstructed as a body-scoped BIND, DEF or implication.

## 18. Prior art and design rationale

The proposed DSL integrates established ideas; the research question is whether this interface-level representation delivers a better way of working with mathematical statements.

**\[1\] Lean language reference and source** Lean 4 Expr constructors and propositions-as-types. Use for exhaustive elaborated expression coverage, Pi semantics and evidence references.

https://github.com/leanprover/lean4/blob/master/src/Lean/Expr.lean  
https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/

**\[2\] Leßmann, Henniger, Poesia & Amin (2026)** Hashing Theorems Modulo Rewrites and Binder Permutation Enables Equivalence Search over 200k Mathlib Theorems. Closest graph/normalization precedent; the paper restricts its equivalence fragment.

https://arxiv.org/abs/2611.29603

**\[3\] Isabelle/Isar reference manual** Structured theorem statements, fixes, assumes, shows, obtains, and locales. Prior art for exposing contexts, conclusions and scoped parameters.

https://isabelle.in.tum.de/library/Doc/Isar_Ref/Proof.html

**\[4\] Kohlhase, OMDoc 1.1, §3.2** Formal mathematical properties can distinguish assumptions and conclusions and support alternative formal languages.

https://www.omdoc.org/pubs/omdoc1.1.pdf

**\[5\] Willsey et al. (2021)** egg: Fast and Extensible Equality Saturation. Useful for cost-based extraction from certified equivalence classes; ordinary e-graphs need care with binders.

https://arxiv.org/abs/2004.03082

**\[6\] Tiurin, Ghica & Hu (2025)** E-Graphs With Bindings. A relevant framework for representing rewrites with variable binding.

https://arxiv.org/abs/2505.00807

**\[7\] Rabe & Kohlhase (2011 preprint)** A Scalable Module System. MMT supplies foundationally uncommitted theory/module infrastructure.

https://arxiv.org/abs/1105.0548

**\[8\] Müller, Rothgang, Liu & Rabe (2017)** Alignment-based Translations Across Formal Systems Using Interface Theories. Direct precedent for library concepts and backend alignments.

https://arxiv.org/abs/1712.01489

**\[9\] Liang & Miller (2009)** Focusing and polarization in linear, intuitionistic, and classical logics. Invertibility and polarity motivate disciplined local decomposition.

https://doi.org/10.1016/j.tcs.2009.07.041

The references inform this specification; none establishes all of its desired guarantees. The normalizer, strict exposure profiles, library adapters and statement compiler remain to be implemented and validated.
