import Surface

/-! Authored interfaces and independently written Lean oracles. Definitional
equality checks the statement on each example. Selected pairs additionally
have different truth values over the same concrete mathematical domain. -/
namespace StatementExamples

-- Euclid's division theorem. The remainder obligation uses the same r as the equality.
math_statement divisionAlgorithm
  requires { bind a : Nat; bind b : Nat; assume _hb : 0 < b; }
  results {
    exists q : Nat, exists r : Nat,
      all { assert a = b * q + r; assert r < b }
  }

example : divisionAlgorithm =
    (∀ a b : Nat, 0 < b → ∃ q r : Nat, a = b * q + r ∧ r < b) := rfl

-- Pigeonhole principle on Fin. Here the hypothesis is one named compound predicate.
math_statement pigeonhole
  requires { bind m : Nat; bind n : Nat; bind f : Fin m → Fin n; assume _h : n < m; }
  results { exists i : Fin m, exists j : Fin m, all { assert i ≠ j; assert f i = f j } }

example : pigeonhole =
    (∀ (m n : Nat) (f : Fin m → Fin n), n < m → ∃ i j : Fin m, i ≠ j ∧ f i = f j) := rfl

-- The group-theoretic cancellation pattern with the cancellation law supplied explicitly.
math_statement cancelOnLeft
  requires {
    bind G : Type; bind mul : G → G → G;
    assume _law : ∀ a b c : G, mul a b = mul a c → b = c;
    bind a : G; bind b : G; bind c : G; assume _eqn : mul a b = mul a c;
  }
  results { assert (b = c) }

example : cancelOnLeft =
    (∀ (G : Type) (mul : G → G → G), (∀ a b c, mul a b = mul a c → b = c) →
      ∀ a b c, mul a b = mul a c → b = c) := rfl

-- Cantor's diagonal argument, stated with predicates as subsets.
math_statement cantor requires { bind X : Type; }
  results { not { exists f : X → X → Prop, forall S : X → Prop, exists x : X,
      forall y : X, iff { assert f x y; assert S y } } }
example : cantor =
    (∀ X : Type, ¬ ∃ f : X → X → Prop, ∀ S : X → Prop, ∃ x, ∀ y, f x y ↔ S y) := rfl

-- Inverse image respects intersections. A local alias in the outer telescope and
-- a second alias inside the target must both preserve lexical scope.
math_statement preimageInter
  requires {
    bind X : Type; bind Y : Type; bind f : X → Y;
    bind S : Y → Prop; bind T : Y → Prop;
    define U : Y → Prop := fun y => S y ∧ T y;
  }
  results { forall x : X, define y : Y := f x,
    iff { assert U y; all { assert S y; assert T y } } }

example : preimageInter =
    (∀ (X Y : Type) (f : X → Y) (S T : Y → Prop),
      let U := fun y => S y ∧ T y
      ∀ x, let y := f x; U y ↔ (S y ∧ T y)) := rfl

-- The existential in uniqueness scopes over the nested universal and implication.
math_statement uniqueSolution
  requires { bind P : Nat → Prop; }
  results { exists x : Nat,
    all { assert P x; forall y : Nat, if _h : P y then assert (y = x) } }
example : uniqueSolution = (∀ P : Nat → Prop, ∃ x, P x ∧ ∀ y, P y → y = x) := rfl

-- Proof-valued parameters can occur in later data. Losing the implication's
-- evidence binder would break the dependency in the conclusion.
math_statement safeIndex
  requires { bind xs : Array Nat; bind i : Nat; assume h : i < xs.size; }
  results { assert (xs[i]'h = xs[i]'h) }
example : safeIndex =
    (∀ (xs : Array Nat) (i : Nat) (h : i < xs.size), xs[i]'h = xs[i]'h) := rfl

math_statement deMorgan
  requires { bind P : Prop; bind Q : Prop; }
  results { iff { not { any { assert P; assert Q } }; all { not { assert P }; not { assert Q } } } }
example : deMorgan = (∀ P Q : Prop, ¬(P ∨ Q) ↔ (¬P ∧ ¬Q)) := rfl

-- The boundary is author-selected even when the first target is universal.
math_statement pointwiseChoice
  requires { }
  results { forall x : Bool, exists y : Bool, assert x = y }
math_statement uniformChoice
  requires { }
  results { exists y : Bool, forall x : Bool, assert x = y }

/-- info: ctx[] => forall(exists(atom)) -/
#guard_msgs in
#statement_shape pointwiseChoice

example : pointwiseChoice := fun x => ⟨x, rfl⟩
example : ¬uniformChoice := by
  rintro ⟨b, hb⟩
  cases b
  · exact Bool.noConfusion (hb true)
  · exact Bool.noConfusion (hb false)

-- Two witnesses with the same name in sibling branches are independent.
math_statement separateChoices
  requires { }
  results { all { exists x : Bool, assert x = true; exists x : Bool, assert x = false } }
math_statement sharedChoice
  requires { }
  results { exists x : Bool, all { assert x = true; assert x = false } }
example : separateChoices := ⟨⟨true, rfl⟩, ⟨false, rfl⟩⟩
example : ¬sharedChoice := by
  rintro ⟨x, ht, hf⟩
  exact Bool.noConfusion (ht.symm.trans hf)

-- Shadowing rebinds exactly the inner occurrences.
math_statement shadow
  requires { bind x : Nat; }
  results { all { assert x = x; forall x : Bool, assert x = x } }
example : shadow = (∀ n : Nat, n = n ∧ ∀ b : Bool, b = b) := rfl

-- Invalid frame/target roles and escaped witnesses must be rejected at authoring time.
example : True := by
  fail_if_success have _ : Prop := statement% requires { assume h : Nat; } results { assert True }
  fail_if_success have _ : Prop := statement% requires { bind p : True; } results { assert True }
  fail_if_success have _ : Prop := statement% requires {} results { if x : Nat then assert True }
  fail_if_success have _ : Prop := statement% requires {} results { forall p : True, assert True }
  fail_if_success have _ : Prop := statement% requires {} results { assert Nat.succ }
  fail_if_success have _ : Prop := statement% requires {}
    results { all { exists x : Nat, assert x > 0; assert x > 0 } }
  fail_if_success have _ : Prop := statement% requires { define m : Nat := n; bind n : Nat; }
    results { assert m = n }
  trivial

end StatementExamples
