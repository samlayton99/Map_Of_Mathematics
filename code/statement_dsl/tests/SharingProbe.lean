import StatementDSL

/-! A compact source expression where occurrence count grows faster than
distinct subexpressions. This measures the compiled interface's public
shape rendering. No assumption about heap sharing follows from text length. -/
open Lean Meta StatementDSL

private def sharedConjunction (depth : Nat) : Expr := Id.run do
  let mut sub := mkConst ``True
  for _ in [:depth] do
    sub := mkApp2 (mkConst ``And) sub sub
  return sub

set_option maxHeartbeats 0 in
run_meta do
  for depth in [4, 8, 12, 14] do
    let e := sharedConjunction depth
    let g ← extract e
    let lowered ← StatementDSL.compile g
    unless e == lowered do throwError "readback changed a repeated subexpression"
    logInfo m!"depth={depth} distinct clause expressions={depth+1}, clause occurrences={(2^(depth+1)-1 : Nat)}, shape characters={(shape g).length}"
