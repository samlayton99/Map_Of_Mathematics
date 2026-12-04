import StatementDSL

/-! Regression tests at the graph/API boundary. Run with `lake env lean Adversarial.lean`.
The closed Boolean family has an independent truth-table oracle, including false statements.
The invalid graphs are constructed *after* extraction, where a parser would offer no protection. -/
open Lean Meta StatementDSL
namespace StatementDSL.Adversarial

private def demand (ok : Bool) (message : String) : MetaM Unit :=
  unless ok do throwError "{message}"

private def expectFailure (label : String) (action : MetaM Unit) : MetaM Unit := do
  let rejected ← try action; pure false catch _ => pure true
  demand rejected s!"invalid graph accepted: {label}"

private def checked (source : Expr) : MetaM Interface := do
  let g ← extract source
  let out ← StatementDSL.compile g
  check out
  demand (← isProp out) "compiled expression is not a proposition"
  demand (← isDefEq source out) s!"proposition changed: {← ppExpr source} -> {← ppExpr out}"
  return g

/-- The strings here encode *only* scope and exposed clause constructors. Two graphs
with the same skeleton may still refer to different binders. Readback and reference
tests below check that information separately. -/
private partial def skeleton : Clause → String
  | .atom _ => "a"
  | .all _ _ b => "U(" ++ skeleton b ++ ")"
  | .ex _ _ b _ _ _ => "E(" ++ skeleton b ++ ")"
  | .letE _ _ _ _ b => "D(" ++ skeleton b ++ ")"
  | .imp _ p q => "I(" ++ skeleton p ++ "," ++ skeleton q ++ ")"
  | .comp op cs =>
    let tok := match op with
      | .conj => "&" | .disj => "|" | .iff => "=" | .neg => "!" | .top => "T" | .bot => "F"
    if cs.isEmpty then tok else tok ++ "(" ++ String.intercalate "," (cs.toList.map skeleton) ++ ")"

private def prefixOf (g : Interface) := g.ctx.toList.map fun
  | .bind _ _ => "U"
  | .define .. => "D"
  | .assume _ p => "H(" ++ skeleton p ++ ")"

-- Each source is *data*, not an axiom. We test the statement even if it is false.
def alternates : Prop := ∀ x : Bool, ∃ y : Bool, x = y
def uniformChoice : Prop := ∃ y : Bool, ∀ x : Bool, x = y
def shared : Prop := ∃ x : Bool, x = true ∧ x = false
def splitWitnesses : Prop := (∃ x : Bool, x = true) ∧ (∃ x : Bool, x = false)
def disjPremise : Prop := ∀ p q : Prop, (p ∨ q) → p
def conditionalPremise : Prop := ∀ p q r : Prop, (p → q) → r
def scopedNeg : Prop := ∀ p q : Prop, ¬ (p ∧ q)
def bicond : Prop := ∀ p q : Prop, p ↔ q
def dependent : Prop := ∀ (p : Prop) (f : p → Nat) (h : p), f h = f h
def innerDefinition : Prop := ∃ x : Nat, let z := x + 1; z = x
def outerDefinition : Prop := ∀ x : Nat, let z := x + 1; z = x
def hiddenRefinement : Prop := ∀ x : { n : Nat // n > 0 }, x.val ≠ 0
def exposedRefinement : Prop := ∀ n : Nat, n > 0 → n ≠ 0
def nonlambdaExists : Prop := ∀ p : Bool → Prop, Exists p
def implicitBinder : Prop := ∀ {α : Type} [Inhabited α] (x : α), x = default
def shadows : Prop := ∀ x : Nat, (x = 0) ∨ (∃ x : Nat, x = 0)
def universalGuard : Prop := ∀ x : Bool, x = true → x = false
def existentialGuard : Prop := ∃ x : Bool, x = true ∧ x = false
def emptyDomain : Prop := (∀ x : Empty, x = x) ∧ ¬ (∃ x : Empty, x = x)
def classicalForm : Prop := ∀ p : Prop, p ∨ ¬ p
def assumeIdentity : Prop := ∀ x : Bool, x = true → x = true
def dependentBranch : Prop := ∀ (p : Prop) (f : p → Nat), ∃ n, ∀ h : p, f h = n
def nestedGuards : Prop := ∀ p q : Prop, ((p → q) ∧ (q → p)) → (p ↔ q)
def anonymousExistsProp : Prop := ∃ p : Prop, p ∨ ¬ p
def nestedContrapositive : Prop := ∀ p q : Prop, (p → q) → (¬ q → ¬ p)
def uniquenessClause : Prop := ∀ (a b : Nat), ∃ x, a*x=b ∧ ∀ y, a*y=b → y=x
-- Quantifier swap in pointwise versus uniform continuity, abstracting the
-- distance inequalities to a predicate of point, tolerance, and radius.
def pointwiseScope : Prop := ∀ near : Nat → Nat → Nat → Prop,
  ∀ x eps, ∃ delta, near x eps delta
def uniformScope : Prop := ∀ near : Nat → Nat → Nat → Prop,
  ∀ eps, ∃ delta, ∀ x, near x eps delta
-- Factorization/uniqueness pattern of a universal mapping property. The
-- competitor is supplied only after the mediating witness has been chosen.
def universalFactorScope : Prop := ∀ factors : Nat → Nat → Prop,
  ∀ test, ∃ lift, factors test lift ∧ ∀ alt, factors test alt → alt = lift
def dependentDomain : Prop := ∀ (n : Nat) (i : Fin n), i.val < n

private def fixtures : List (Name × List String × String) := [
  (``alternates, ["U"], "E(a)"), (``uniformChoice, [], "E(U(a))"),
  (``shared, [], "E(&(a,a))"), (``splitWitnesses, [], "&(E(a),E(a))"),
  (``disjPremise, ["U","U","H(|(a,a))"], "a"),
  (``conditionalPremise, ["U","U","U","H(I(a,a))"], "a"),
  (``scopedNeg, ["U","U"], "!(&(a,a))"), (``bicond, ["U","U"], "=(a,a)"),
  (``dependent, ["U","U","H(a)"], "a"),
  (``innerDefinition, [], "E(D(a))"), (``outerDefinition, ["U","D"], "a"),
  (``hiddenRefinement, ["U"], "a"), (``exposedRefinement, ["U","H(a)"], "a"),
  (``nonlambdaExists, ["U"], "E(a)"), (``implicitBinder, ["U","U","U"], "a"),
  (``shadows, ["U"], "|(a,E(a))"), (``universalGuard, ["U","H(a)"], "a"),
  (``existentialGuard, [], "E(&(a,a))"), (``emptyDomain, [], "&(U(a),!(E(a)))"),
  (``assumeIdentity, ["U","H(a)"], "a"),
  (``dependentBranch, ["U","U"], "E(I(a,a))"),
  (``nestedGuards, ["U","U","H(&(I(a,a),I(a,a)))"], "=(a,a)"),
  (``anonymousExistsProp, [], "E(|(a,!(a)))"),
  (``nestedContrapositive, ["U","U","H(I(a,a))","H(!(a))"], "!(a)"),
  (``uniquenessClause, ["U","U"], "E(&(a,U(I(a,a))))"),
  (``pointwiseScope, ["U","U","U"], "E(a)"),
  (``uniformScope, ["U","U"], "E(U(a))"),
  (``universalFactorScope, ["U","U"], "E(&(a,U(I(a,a))))"),
  (``classicalForm, ["U"], "|(a,!(a))"), (``dependentDomain, ["U","U"], "a") ]

private def valueOfDef (n : Name) : MetaM Expr := do
  let .defnInfo d ← getConstInfo n | throwError "expected a definition"
  return d.value

private def runFixtures : MetaM Unit := do
  for (n, prefixExpected, bodyExpected) in fixtures do
    let g ← checked (← valueOfDef n)
    demand (prefixOf g == prefixExpected && skeleton g.target == bodyExpected)
      s!"{n}: expected {prefixExpected} -> {bodyExpected}, got {prefixOf g} -> {skeleton g.target}"
  let implic ← valueOfDef ``dependent
  -- Author-selected boundaries: the same proposition can have four interfaces.
  for count in List.range 4 do
    let g ← extractPrefix implic count
    demand (g.ctx.size == count) "requested boundary moved"
    demand (← isDefEq (← StatementDSL.compile g) implic) "authored boundary changed meaning"
  expectFailure "overlong context" <| do let _ ← extractPrefix implic 4; pure ()
  expectFailure "peeling an existential" <| do
    let _ ← extractPrefix (← valueOfDef ``uniformChoice) 1
    pure ()
  let g ← checked (← valueOfDef ``implicitBinder)
  let #[.bind α _, .bind inst _, .bind x _] := g.ctx | throwError "unexpected context"
  demand (α.info == .implicit && inst.info == .instImplicit && x.info == .default)
    "binder implicitness changed"
  let g ← checked (← valueOfDef ``shadows)
  let (#[.bind outer _], .comp .disj #[.atom lhs, .ex inner _ (.atom rhs) ..]) := (g.ctx, g.target)
    | throwError "unexpected shadows graph"
  demand (outer.key != inner.key && lhs.containsFVar ⟨outer.key⟩ && rhs.containsFVar ⟨inner.key⟩
    && !rhs.containsFVar ⟨outer.key⟩) "shadowed reference captured"
  let g ← checked (← valueOfDef ``dependent)
  let (#[_, _, .assume h _], .atom target) := (g.ctx, g.target) | throwError "unexpected dependent graph"
  demand (target.containsFVar ⟨h.key⟩) "evidence binder disappeared"
  let #[.bind n _, .bind _ finN] := (← checked (← valueOfDef ``dependentDomain)).ctx
    | throwError "unexpected dependent domain graph"
  demand (finN.containsFVar ⟨n.key⟩) "dependency in binder type disappeared"

-- One 3-argument Boolean predicate per mask. Varying the mask traverses all 256
-- truth tables rather than trying more spellings of the same atomic predicate.
def tableBit (mask : Nat) (x y z : Bool) : Bool :=
  mask.testBit (4 * x.toNat + 2 * y.toNat + z.toNat)

private def boolDomain := mkConst ``Bool

private def quantified (univ : Bool) (name : Name) (body : Expr) : Expr :=
  if univ then .forallE name boolDomain body .default
  else mkApp2 (mkConst ``Exists [.succ .zero]) boolDomain (.lam name boolDomain body .default)

private def tableStatement (mask order : Nat) := Id.run do
  let val := mkApp4 (mkConst ``tableBit) (mkNatLit mask) (.bvar 2) (.bvar 1) (.bvar 0)
  let atom := mkApp3 (mkConst ``Eq [.succ .zero]) boolDomain val (mkConst ``Bool.true)
  return quantified (order.testBit 2) `x <| quantified (order.testBit 1) `y <|
    quantified (order.testBit 0) `z atom

/-- Independently fold the eight truth values in their natural row order. This
oracle never examines the extracted graph or calls the Lean proposition checker. -/
private def tableTruth (mask order : Nat) : Bool := Id.run do
  let mut bits := (List.range 8).map mask.testBit
  for depth in List.range 3 do
    bits := (List.range (bits.length / 2)).map fun k =>
      if order.testBit depth then bits[2*k]! && bits[2*k+1]!
      else bits[2*k]! || bits[2*k+1]!
  return bits.head!

private def checkTruth (g : Interface) (want : Bool) : MetaM Unit := do
  let e ← StatementDSL.compile g
  let b ← mkDecide e
  let expected := toExpr want
  unless ← withTransparency .all <| isDefEq b expected do
    throwError "expected {want} for {← ppExpr e}"

private def allTables : MetaM Unit := do
  let mut trueCount : Nat := 0
  for order in List.range 8 do
    let quantifiers := [order.testBit 2, order.testBit 1, order.testBit 0]
    let ctxLen := (quantifiers.takeWhile id).length
    let wantShape := (quantifiers.drop ctxLen).foldr (fun x s => (if x then "U(" else "E(") ++ s ++ ")") "a"
    for mask in List.range 256 do
      let g ← extract (tableStatement mask order)
      demand (g.ctx.size == ctxLen && skeleton g.target == wantShape)
        s!"incorrect split for mask {mask}, order {order}"
      let expected := tableTruth mask order
      try checkTruth g expected catch e => throwError "mask {mask}, order {order}: {e.toMessageData}"
      if expected then trueCount := trueCount + 1
  logInfo m!"2048 finite-model checks passed ({trueCount} true, {2048 - trueCount} false)."



-- Vary association and negation independently. In particular (P → Q) → R
-- and P → (Q → R) can have different truth and different prefix lengths.
private def logicalTerm (op : Nat) (x y : Expr) : Expr :=
  match op with
  | 0 => mkApp2 (mkConst ``And) x y
  | 1 => mkApp2 (mkConst ``Or) x y
  | 2 => mkApp2 (mkConst ``Iff) x y
  | _ => .forallE .anonymous x y .default  -- both operands here are closed

private def logicalValue (op : Nat) (x y : Bool) : Bool :=
  match op with
  | 0 => x && y | 1 => x || y | 2 => x == y | _ => !x || y

private def logicalTables : MetaM Unit := do
  let mut n : Nat := 0
  let mkAtom := fun b => mkConst (if b then ``True else ``False)
  let neg := fun e => mkApp (mkConst ``Not) e
  for op in List.range 4 do
    for sub in List.range 4 do
      for left in [false, true] do
        for negateChild in [false, true] do
          for negateRoot in [false, true] do
            for bits in List.range 8 do
              let a := bits.testBit 0
              let b := bits.testBit 1
              let c := bits.testBit 2
              let (x,y,z) := if left then (a,b,c) else (b,c,a)
              let inner := logicalTerm sub (mkAtom x) (mkAtom y)
              let child := if negateChild then neg inner else inner
              let term := if left then logicalTerm op child (mkAtom z)
                else logicalTerm op (mkAtom z) child
              let innerTruth := (logicalValue sub x y) != negateChild
              let want := (if left then logicalValue op innerTruth z
                else logicalValue op z innerTruth) != negateRoot
              let expectedPrefix := if negateRoot || op != 3 then 0
                else if !left && !negateChild && sub == 3 then 2 else 1
              let g ← extract (if negateRoot then neg term else term)
              demand (g.ctx.size == expectedPrefix) "incorrect implication prefix length"
              checkTruth g want
              n := n+1
  logInfo m!"{n} connective/negation/association/valuation cases passed."

private def edits : MetaM Unit := do
  let g ← checked (← valueOfDef ``shadows)
  let #[.bind x xTy] := g.ctx | throwError "unexpected context"
  let .comp .disj #[left, .ex inner innerTy right us predicateDomain short] := g.target
    | throwError "unexpected branches"
  let checkBad := fun label (bad : Interface) => expectFailure label <| do
    let _ ← StatementDSL.compile bad
    pure ()
  checkBad "deleted declaration" {g with ctx := #[]}
  checkBad "duplicate binding key" {g with ctx := g.ctx.push (.bind x xTy)}
  checkBad "witness outside branch" {g with target := right}
  checkBad "dangling local in type" {g with ctx := #[.bind x (.fvar ⟨`missing⟩)]}
  checkBad "loose de Bruijn variable" {g with target := .atom (.bvar 0)}
  checkBad "metavariable" {g with target := .atom (.mvar ⟨`missing⟩)}
  checkBad "missing constant" {g with target := .atom (mkConst `NoSuch.DSL.Constant)}
  checkBad "non-Prop assertion" {g with target := .atom (mkNatLit 42)}
  checkBad "hidden logical head in atom" {g with target := .atom (mkConst ``True)}
  checkBad "mislabelled assumption" {ctx := #[.bind x (mkConst ``True)], target := .comp .top #[]}
  checkBad "wrong connective arity" {g with target := .comp .iff #[left]}
  checkBad "operand supplied to true" {g with target := .comp .top #[left]}
  checkBad "exchanged declaration order"
    {g with ctx := #[.define inner innerTy (.fvar ⟨x.key⟩) false, .bind x xTy]}
  checkBad "edited witness type mismatches its predicate"
    {g with target := .ex inner (mkConst ``Unit) right us predicateDomain short}
  let dep ← checked (← valueOfDef ``dependent)
  checkBad "removed evidence referenced by term" {dep with ctx := dep.ctx.pop}
  let defn ← checked (← valueOfDef ``outerDefinition)
  checkBad "removed local definition used in target" {defn with ctx := defn.ctx.pop}
  let intact ← checked (← valueOfDef ``assumeIdentity)
  checkTruth intact true
  checkTruth {intact with ctx := intact.ctx.pop} false
  -- Dropping an unused hypothesis is well formed, but the resulting claim may
  -- change truth value. One Boolean context has an explicit counterexample.
  let guarded ← checked (← valueOfDef ``universalGuard)
  checkTruth guarded false
  let valid : Interface := {guarded with target := .comp .top #[]}
  checkTruth valid true
  let weakened := {valid with ctx := valid.ctx.pop}
  checkTruth weakened true
  let sharedG ← checked (← valueOfDef ``shared)
  let .ex b d (.comp .conj #[first, _]) levels pd sh := sharedG.target
    | throwError "unexpected shared witness"
  checkTruth sharedG false
  let weakenedResult : Interface := {sharedG with target := .ex b d first levels pd sh}
  checkTruth weakenedResult true
  checkTruth (← checked (← valueOfDef ``splitWitnesses)) true

-- An elaborator annotation can wrap the function or a partial application.
-- Neither changes the mathematical operator or its binding occurrence.
private def annotations : MetaM Unit := do
  let ann := Expr.mdata {}
  let andFn := mkConst ``And
  let t := mkConst ``True
  let f := mkConst ``False
  for e in #[ann (mkApp2 andFn t f), mkApp2 (ann andFn) t f, mkApp (ann (mkApp andFn t)) f] do
    let g ← checked e
    demand (skeleton g.target == "&(T,F)") "annotation hid a conjunction"
  let bool := mkConst ``Bool
  let ex := mkConst ``Exists [.succ .zero]
  let pred := Expr.lam `x bool (mkApp2 andFn t f) .default
  for e in #[mkApp2 (ann ex) bool pred, mkApp (ann (mkApp ex bool)) pred,
             mkApp2 ex bool (ann pred)] do
    let g ← checked e
    demand (skeleton g.target == "E(&(T,F))") "annotation hid an existential or its body"

private def run : MetaM Unit := do
  annotations
  runFixtures
  edits
  logInfo m!"{fixtures.length} directed fixtures, 16 malformed graph edits, 2 invalid boundary requests, 6 annotation placements, and positive edit checks passed."
  allTables
  logicalTables

set_option maxHeartbeats 0 in
run_meta run

end StatementDSL.Adversarial
