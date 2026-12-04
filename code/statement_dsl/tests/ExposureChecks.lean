import Exposure
open Lean Meta Elab Command Term StatementDSL StatementDSL.Exposure

elab "#exposure " source:term " becomes " expected:term : command => liftTermElabM do
  let elabP (s : Syntax) := do
    let e ← elabTermEnsuringType s (mkSort .zero)
    synthesizeSyntheticMVarsNoPostponing
    instantiateMVars e
  let src ← elabP source
  let want ← elabP expected
  let view ← expand (← extract src)
  let actual ← compile view.graph
  unless (← isDefEq actual want) && shape view.graph == shape (← extract want) do
    throwError "unexpected exposed result {actual}; shape {shape view.graph}"

#exposure (∀ i : Fin 4, i.val ≤ 4) becomes (∀ i : Nat, i < 4 → i ≤ 4)
#exposure (∃ i : Fin 0, i.val = 0) becomes (∃ i : Nat, ∃ _ : i < 0, i = 0)
#exposure (∀ x : {n : Nat // n > 10}, x.val ≥ 3) becomes
  (∀ n : Nat, n > 10 → n ≥ 3)
#exposure (∃ x : {n : Nat // n > 10}, x.val = 11) becomes
  (∃ n : Nat, ∃ _ : n > 10, n = 11)
#exposure (∀ n : Nat, ∃ i : Fin n, ∀ j : Fin i.val, j.val < n) becomes
  (∀ n : Nat, ∃ i : Nat, ∃ _ : i < n, ∀ j : Nat, j < i → j < n)
#exposure (∀ p : Fin 3 → Prop, ∀ x : Fin 3, p x) becomes
  (∀ p : Fin 3 → Prop, ∀ x : Nat, ∀ h : x < 3, p ⟨x,h⟩)
#exposure (∀ p : Fin 3 → Prop, ∃ x : Fin 3, p x) becomes
  (∀ p : Fin 3 → Prop, ∃ x : Nat, ∃ h : x < 3, p ⟨x,h⟩)
#exposure (∀ x : Nat, x = x) becomes (∀ x : Nat, x = x)

def boundaryTest : Prop := ∀ i : Fin 4, ∀ j : Fin i.val, j.val < 4
run_meta do
  let .defnInfo d ← getConstInfo ``boundaryTest | throwError "missing fixture"
  for (originalCut, expectedCut) in [(0,0),(1,2),(2,4)] do
    let view ← expand (← extractPrefix d.value originalCut)
    unless view.graph.ctx.size == expectedCut do
      throwError "wrong boundary after expanding a refined binder"
