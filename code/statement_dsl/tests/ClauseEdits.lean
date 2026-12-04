import Inspect
import Exposure
open Lean Meta StatementDSL

namespace ClauseEdits

math_statement divisionSpec
  requires { bind a : Nat; bind b : Nat; assume _hb : 0 < b; }
  results {
    exists q : Nat, exists r : Nat,
      all { assert a = b*q + r; assert r < b }
  }

theorem original : divisionSpec := by
  intro a b hb
  exact ⟨a/b, a%b, by rw [Nat.add_comm]; exact (Nat.mod_add_div a b).symm, Nat.mod_lt a hb⟩

def noGuard : Prop := ∀ a b : Nat, ∃ q r : Nat, a = b*q+r ∧ r < b

theorem zeroDivisorRefutes : ¬ noGuard := by
  intro h
  obtain ⟨_, r, _, hr⟩ := h 1 0
  exact Nat.not_lt_zero r hr

def noBound : Prop := ∀ a b : Nat, ∃ q r : Nat, a = b*q+r

theorem alwaysDecomposes : noBound := by
  intro a b
  exact ⟨0,a,by simp⟩

private def equalsBody (g : Interface) (n : Name) : MetaM Unit := do
  let out ← StatementDSL.compile g
  let .defnInfo d ← getConstInfo n | throwError "missing oracle"
  unless ← isDefEq out d.value do throwError "edited graph disagrees with {n}"

-- Edit the stored graph, including the conjunction inside both witnesses.
run_meta do
  let g ← Surface.load ``divisionSpec
  let weakerCtx := { g with ctx := g.ctx.pop }
  equalsBody weakerCtx ``noGuard
  let .ex q tq (.ex r tr (.comp .conj #[equation, _]) ur dr sr) uq dq sq := g.target
    | throwError "unexpected division interface"
  let weakened := Clause.ex q tq (.ex r tr equation ur dr sr) uq dq sq
  equalsBody {weakerCtx with target := weakened} ``noBound
  let some (Frame.bind b _) := g.ctx[1]? | throwError "expected divisor"
  unless ((collectFVars {} (← match equation with
    | .atom e => pure e | _ => throwError "expected equation")).fvarIds.contains ⟨b.key⟩) do
    throwError "equation lost its cross-root reference to the divisor"
  let invalid := { g with ctx := g.ctx.eraseIdxIfInBounds 1 }
  let rejected ← try let _ ← StatementDSL.compile invalid; pure false catch _ => pure true
  unless rejected do throwError "dangling divisor reference accepted"

run_meta do
  let hole ← mkSorry (mkSort .zero) false
  let rejected ← try let _ ← extract hole; pure false catch _ => pure true
  unless rejected do throwError "unfilled proposition accepted"

end ClauseEdits
