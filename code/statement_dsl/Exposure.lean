import StatementDSL

namespace StatementDSL.Exposure

/-- Expand a refined domain at the binder that owns it. Keep the evidence
parameter because the rest of the statement can use the packaged value. -/
theorem subtypeAll {α : Sort u} {p : α → Prop} (Q : Subtype p → Prop) :
    (∀ x, Q x) ↔ ∀ a, ∀ h : p a, Q ⟨a,h⟩ :=
  ⟨fun f a h => f ⟨a,h⟩, fun f ⟨a,h⟩ => f a h⟩

theorem subtypeEx {α : Sort u} {p : α → Prop} (Q : Subtype p → Prop) :
    (∃ x, Q x) ↔ ∃ a, ∃ h : p a, Q ⟨a,h⟩ :=
  ⟨fun ⟨⟨a,h⟩,q⟩ => ⟨a,h,q⟩, fun ⟨a,h,q⟩ => ⟨⟨a,h⟩,q⟩⟩

theorem finAll {n : Nat} (Q : Fin n → Prop) :
    (∀ x, Q x) ↔ ∀ a, ∀ h : a < n, Q ⟨a,h⟩ :=
  ⟨fun f a h => f ⟨a,h⟩, fun f ⟨a,h⟩ => f a h⟩

theorem finEx {n : Nat} (Q : Fin n → Prop) :
    (∃ x, Q x) ↔ ∃ a, ∃ h : a < n, Q ⟨a,h⟩ :=
  ⟨fun ⟨⟨a,h⟩,q⟩ => ⟨a,h,q⟩, fun ⟨a,h,q⟩ => ⟨⟨a,h⟩,q⟩⟩

open Lean Meta

structure View where
  graph : Interface
  /-- Equality between the original and expanded propositions. -/
  certificate : Expr

-- Mark the interface cut during congruence rewriting. Unfolding this private
-- identity in the kernel recovers the actual source/target propositions.
private def targetBoundary (p : Prop) : Prop := p

private def markTarget : Nat → Expr → MetaM Expr
  | 0, e => pure (mkApp (mkConst ``targetBoundary) e)
  | n+1, .forallE name t body bi => return .forallE name t (← markTarget n body) bi
  | n+1, .letE name t v body nd => return .letE name t v (← markTarget n body) nd
  | _, _ => throwError "invalid authored context boundary"

private partial def unmarkTarget (e : Expr) : MetaM (Expr × Nat) := do
  match e with
  | .app (.const ``targetBoundary _) p => return (p, 0)
  | .forallE name t body bi =>
    let (rest,n) ← unmarkTarget body
    return (.forallE name t rest bi, n+1)
  | .letE name t v body nd =>
    let (rest,n) ← unmarkTarget body
    return (.letE name t v rest nd, n+1)
  | _ => throwError "exposure could not preserve the authored boundary"

/-- An optional derived view. Keep the original graph for lossless readback.
Only the registered binder rewrites below are supplied as simp lemmas. -/
def expand (g : Interface) : MetaM View := do
  let original ← compile g
  let mut thms : SimpTheorems := {}
  for n in [``subtypeAll, ``subtypeEx, ``finAll, ``finEx] do
    thms ← thms.addConst n
  let ctx ← Simp.mkContext (config := { zeta := false, iota := false, proj := false, decide := false, autoUnfold := false }) (simpTheorems := #[thms])
    (congrTheorems := ← getSimpCongrTheorems)
  let marked ← markTarget g.ctx.size original
  let (r, _) ← simp marked ctx
  let (expanded,cut) ← unmarkTarget r.expr
  let graph ← extractPrefix expanded cut
  let output ← compile graph
  let proof ← r.getProof' marked
  checkWithKernel proof
  unless ← isDefEq (← inferType proof) (← mkEq original output) do
    throwError "exposure certificate does not match the exported view"
  return ⟨graph, proof⟩

end StatementDSL.Exposure
