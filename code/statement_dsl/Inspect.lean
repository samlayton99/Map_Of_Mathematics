import Surface

/-! Inspect the *actual* scope and reference links of a statement graph.
The JSON is a diagnostic projection. Typed Lean expressions remain authoritative. -/
open Lean Meta Elab Command Term
namespace StatementDSL

private def termView (e : Expr) : Json :=
  let refs := (collectFVars {} e).fvarIds.map (fun f => toString f.name)
  Json.mkObj [("expr", e.dbgToString), ("refs", toJson refs)]

private def binderView (b : Binder) : Json :=
  Json.mkObj [("key", toString b.key), ("name", toString b.name), ("mode", toString (repr b.info))]

private partial def clauseView (c : Clause) : Json := Json.mkObj <| match c with
  | .atom j => [("tag","ASSERT"), ("judgment",termView j)]
  | .all b t body => [("tag","BIND"),("quantifier","forall"),("binder",binderView b),
      ("domain",termView t),("body",clauseView body)]
  | .ex b t body .. => [("tag","BIND"),("quantifier","exists"),("binder",binderView b),
      ("domain",termView t),("body",clauseView body)]
  | .letE b t v _ body => [("tag","DEF"),("binder",binderView b),("type",termView t),
      ("value",termView v),("body",clauseView body)]
  | .imp b p body => [("tag","COMP"),("operator","implies"),("evidence",binderView b),
      ("antecedent",clauseView p),("consequent",clauseView body)]
  | .comp op cs => [("tag","COMP"),("operator",op.label),("operands",Json.arr (cs.map clauseView))]

def graphView (g : Interface) : Json :=
  let ctx := g.ctx.map fun f => Json.mkObj <| match f with
    | .bind b t => [("role","bind"),("binder",binderView b),("domain",termView t)]
    | .assume b p => [("role","assume"),("evidence",binderView b),("premise",clauseView p)]
    | .define b t v _ => [("role","define"),("binder",binderView b),("type",termView t),("value",termView v)]
  Json.mkObj [("context",Json.arr ctx),("target",clauseView g.target)]

/-- Read a registered DSL statement at its authored boundary, or a Lean theorem
at its maximal outer prefix. Accept an ordinary proposition-valued definition's body too. -/
elab "#statement_graph " n:ident : command => liftTermElabM do
  let name ← realizeGlobalConstNoOverloadWithInfo n
  let g ← if (Surface.cuts.getState (← getEnv)).contains name then Surface.load name else do
    let info ← getConstInfo name
    if ← isProp info.type then extract info.type
    else if let .defnInfo d := info then extract d.value
    else throwError "{name} has no theorem statement to inspect"
  logInfo m!"{(graphView g).pretty}"

end StatementDSL
