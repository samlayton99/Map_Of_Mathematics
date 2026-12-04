import Mathlib
import StatementDSL

/-! Three local library interpretations for the statement DSL. Each rule is an
ordinary parametric theorem; the library theorem under inspection supplies
only its type. Scope/equality checks are performed on its compiled view. -/
open Lean Meta StatementDSL

namespace MathlibViews

universe u v

theorem intervalImageView {α : Type u} {β : Type v} [Preorder α] [Preorder β]
    (f : α → β) (a b : α) (c d : β) :
    (Set.Icc c d ⊆ f '' Set.Icc a b) ↔
    (∀ t : β, (c ≤ t ∧ t ≤ d) →
      ∃ x : α, (a ≤ x ∧ x ≤ b) ∧ f x = t) :=
  Iff.rfl

theorem uniqueView {α : Sort u} (p : α → Prop) :
    ExistsUnique p ↔ ∃ x, p x ∧ ∀ y, p y → y = x :=
  Iff.rfl

theorem nonemptyView (α : Sort u) :
    Nonempty α ↔ ∃ _x : α, True :=
  ⟨fun ⟨x⟩ => ⟨x, trivial⟩, fun ⟨x, _⟩ => ⟨x⟩⟩

/-- Instantiate an Iff lemma by matching its left side against the selected
target. Fully determined parameters are required; no search for a theorem
proof is involved. Return the closed-over-inputs proof and the new statement. -/
def applyView (statement : Expr) (rule : Name) : MetaM (Expr × Expr × Expr) :=
  forallTelescope statement fun inputs oldTarget => do
    let lemmaConst ← mkConstWithFreshMVarLevels rule
    let (args, _, conclusion) ← forallMetaTelescope (← inferType lemmaConst)
    unless conclusion.isAppOfArity ``Iff 2 do throwError "expected a binary Iff rule"
    let sides := conclusion.getAppArgs
    unless ← isDefEq sides[0]! oldTarget do throwError "{rule} does not match the target"
    let applied ← instantiateMVars (mkAppN lemmaConst args)
    let newTarget ← instantiateMVars sides[1]!
    if applied.hasMVar || newTarget.hasMVar then throwError "{rule} has undetermined arguments"
    let viewed ← mkForallFVars inputs newTarget
    let cert ← mkLambdaFVars inputs applied
    let expected ← mkForallFVars inputs (mkApp2 (mkConst ``Iff) oldTarget newTarget)
    checkWithKernel cert
    unless ← isDefEq (← inferType cert) expected do throwError "wrong conditional equivalence certificate"
    return (viewed, cert, expected)

def inspect (declName rule : Name) (expectedShape : String) (expectedDefeq : Bool) : MetaM Json := do
  let t := (← getConstInfo declName).type
  let before ← extract t
  let (viewed, cert, certType) ← applyView t rule
  -- Retain the author's boundary: the target view of subset begins with ∀.
  let graph ← extractPrefix viewed before.ctx.size
  let out ← StatementDSL.compile graph
  checkWithKernel out
  unless ← isDefEq out viewed do throwError "compiled graph differs from certified view"
  unless graph.target.shape == expectedShape do throwError "unexpected target shape {graph.target.shape}"
  -- Check the certificate again against this output rather than only the proposed tree.
  forallBoundedTelescope t before.ctx.size fun ins oldTarget => do
    -- out is a universally quantified proposition, so substitute the same
    -- inputs into its telescope instead of treating a proposition as a function.
    let mut newTarget := out
    for x in ins do
      let .forallE _ domain body _ := newTarget | throwError "compiled context changed"
      unless ← isDefEq domain (← inferType x) do throwError "compiled input domain changed"
      newTarget := body.instantiate1 x
    let checked ← mkForallFVars ins (mkApp2 (mkConst ``Iff) oldTarget newTarget)
    unless ← isDefEq certType checked do throwError "certificate does not relate compiled and original views"
    checkWithKernel (mkAppN cert ins)
  let defeq ← isDefEq t out
  unless defeq == expectedDefeq do throwError "unexpected definitional equality {defeq}"
  let maximal ← extract out
  return Json.mkObj [("declaration", toJson declName.toString), ("rule", toJson rule.toString),
    ("original", toJson before.target.shape), ("view", toJson graph.target.shape),
    ("reimport_maximal_context", toJson maximal.ctx.size),
    ("context_frames", toJson before.ctx.size), ("definitionally_equal", toJson defeq),
    ("kernel_checked_contextual_iff", true)]

run_meta do
  let mut rows := #[]
  for (n, r, s, expectedEq) in [
    (``intermediate_value_Icc, ``intervalImageView, "forall(implies(and(atom,atom),exists(and(and(atom,atom),atom))))", true),
    (``existsUnique_eq, ``uniqueView, "exists(and(atom,forall(implies(atom,atom))))", true),
    (``Sylow.nonempty, ``nonemptyView, "exists(true)", false)] do
    rows := rows.push (← inspect n r s expectedEq)
  -- A deliberately mismatched interpretation must fail before a view is accepted.
  let t := (← getConstInfo ``Sylow.nonempty).type
  let matched ← try
    discard <| applyView t ``intervalImageView
    pure true
  catch _ => pure false
  if matched then throwError "interval-image view accepted a Sylow nonemptiness target"
  IO.println (Json.mkObj [("views", Json.arr rows), ("mismatched_rule_rejected", true)]).compress

end MathlibViews
