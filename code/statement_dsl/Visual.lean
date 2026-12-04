import Surface

/-! Projection of a checked theorem interface for the two-sided dependency diagram.
The core's binder IDs determine reference edges. The kernel readback supplies an
actual local context for displaying the same expressions in Lean notation. -/
open Lean Meta Elab Command Term
namespace StatementDSL.Visual

structure Edge where
  source : String
  target : String
  kind : String
  label : String
  deriving ToJson, FromJson, BEq, Inhabited

structure Node where
  id : String
  side : String
  tag : String
  role : String
  math : String
  dsl : String
  fullDsl : String
  authored : Bool
  deriving ToJson, FromJson, Inhabited

private structure GraphState where
  nodes : Array Node := #[]
  edges : Array Edge := #[]
  producers : NameMap (String × String) := {}
  ctxCount : Nat := 0
  sources : Surface.ClauseSources := {}

private abbrev GraphM := StateRefT GraphState MetaM

private structure Slot where
  index : Nat
  id : String
  side : String
  path : String

private def reserve (side path : String) : GraphM Slot := do
  let st ← get
  let ctx := side == "context"
  let i := st.nodes.size
  let id := (if ctx then "H" else "T") ++ toString (1 + (if ctx then st.ctxCount else i - st.ctxCount))
  set { st with nodes := st.nodes.push default, ctxCount := st.ctxCount + (if ctx then 1 else 0) }
  return ⟨i,id,side,path⟩

private def place (s : Slot) (tag role math header whole : String) : GraphM String := do
  let written := (← get).sources.get? s.path
  let dsl := written.map (·.header) |>.getD header
  let full := written.map (·.full) |>.getD whole
  let n := Node.mk s.id s.side tag role math dsl full written.isSome
  modify fun st => { st with nodes := st.nodes.set! s.index n }
  return full

private def edge (a b kind label : String) : GraphM Unit :=
  modify fun s => { s with edges := s.edges.push ⟨a,b,kind,label⟩ }

private def addRefs (s : Slot) (es : Array Expr) : GraphM Unit := do
  let uses := es.foldl collectFVars {}
  for ref in uses.fvarIds do
    let some (id,label) := (← get).producers.find? ref.name
      | throwError "visual projection found an unresolved binder: {ref.name}"
    edge id s.id "reference" label

private def declare (b : Binder) (id label : String) : GraphM Unit :=
  modify fun s => { s with producers := s.producers.insert b.key (id,label) }

private def showTerm (e : Expr) : GraphM String := do
  return (← ppExpr e).pretty 10000

private def readableName (b : Binder) (baseName := "x") : GraphM Name := do
  let n := b.name.eraseMacroScopes
  let requested := if n.isAnonymous || n.isInternal || n.isInaccessibleUserName then Name.mkSimple baseName else n
  -- Keep cached graph names aligned with Lean's pretty-printer across shadowing.
  return (← getLCtx).getUnusedName requested

private def newChild (parent : Slot) (index : Nat) (label : String) : GraphM Slot := do
  let child ← reserve parent.side (parent.path ++ "/" ++ toString index)
  edge parent.id child.id "scope" label
  return child

private def opText : Op → String × String
  | .conj => ("∧","all") | .disj => ("∨","any") | .iff => ("↔","iff")
  | .neg => ("¬","not") | .top => ("True","assert True") | .bot => ("False","assert False")

private def bodyExpr (e : Expr) : Expr :=
  -- Metadata around a partial connective application also occurs in elaborated input.
  match e with
  | .mdata _ inner => bodyExpr inner
  | .app f a => e.updateApp! (bodyExpr f) a
  | _ => e

/-- Readback and graph are traversed together. Binder names used in generated
DSL are local-context names, while the input clause supplies the reference IDs. -/
private partial def visit (s : Slot) (c : Clause) (expr : Expr)
    (assumed : Option String := none) : GraphM String := do
  let e := bodyExpr expr
  let finish := fun tag role math dsl whole => do
    if let some name := assumed then
      let line := "assume " ++ name ++ " : " ++ (← showTerm expr) ++ ";"
      place s tag "assumption" math line line
    else place s tag role math dsl whole
  match c with
  | .atom j =>
    addRefs s #[j]
    let math ← showTerm e
    let dsl := "assert " ++ math
    finish "ASSERT" "judgment" math dsl dsl
  | .all b t body | .ex b t body .. =>
    let existential := c matches .ex ..
    let (dom, bi, getBody) ← match existential,e with
      | false, .forallE _ d f i => pure (d,i,fun x => f.instantiate1 x)
      | true, .app (.app (.const ``Exists _) d) f =>
        match f.consumeMData with
        | .lam _ d' f' i => pure (d',i,fun x => f'.instantiate1 x)
        | _ => pure (d,BinderInfo.default,fun x => mkApp f x)
      | _, _ => throwError "invalid quantified readback"
    match c with
    | .ex _ _ _ _ predDom _ => addRefs s #[t,predDom]
    | _ => addRefs s #[t]
    let n ← readableName b
    let name := toString n
    let var := name ++ " : " ++ (← showTerm dom)
    let header := (if existential then "exists " else "forall ") ++ var ++ ","
    declare b s.id name
    let child ← newChild s 0 "body"
    let rest ← withLocalDecl n bi dom fun x => visit child body (getBody x)
    finish "BIND" (if existential then "witness" else "universal")
      ((if existential then "∃ " else "∀ ") ++ var) header (header ++ " " ++ rest)
  | .letE b t v nd body =>
    let .letE _ dom val f _ := e | throwError "invalid definition readback"
    addRefs s #[t,v]
    let n ← readableName b
    let name := toString n
    let assign := name ++ " := " ++ (← showTerm val)
    let header := "define " ++ name ++ " : " ++ (← showTerm dom) ++ " := " ++ (← showTerm val) ++ ","
    declare b s.id name
    let child ← newChild s 0 "body"
    let rest ← withLetDecl n dom val (fun x => visit child body (f.instantiate1 x)) (nondep := nd)
    finish "DEF" "definition" assign header (header ++ " " ++ rest)
  | .imp b premise body =>
    let .forallE _ dom f bi := e | throwError "invalid implication readback"
    let n ← readableName b "h"
    let name := toString n
    let antecedent ← newChild s 0 "if"
    let _ ← visit antecedent premise dom
    declare b antecedent.id name
    let consequent ← newChild s 1 "then"
    let rest ← withLocalDecl n bi dom fun x => visit consequent body (f.instantiate1 x)
    let header := "if " ++ name ++ " : " ++ (← showTerm dom) ++ " then"
    finish "COMP" "implication" "→" header (header ++ " " ++ rest)
  | .comp op cs =>
    let (math,kw) := opText op
    let mut children := #[]
    let args := e.getAppArgs
    for i in [:cs.size] do
      let child ← newChild s i (if cs.size == 1 then "operand" else toString (i+1))
      children := children.push (← visit child cs[i]! args[i]!)
    let header := if cs.isEmpty then kw else kw ++ " {"
    let full := if cs.isEmpty then kw else header ++ " " ++ String.intercalate "; " children.toList ++ " }"
    finish "COMP" op.label math header full

private partial def frames (g : Interface) (i : Nat) (e : Expr) : GraphM Unit := do
  let some f := g.ctx[i]? | let root ← reserve "target" "t"; discard <| visit root g.target e; return
  let s ← reserve "context" ("h" ++ toString i)
  match f with
  | .bind b t =>
    let .forallE _ dom body bi := e | throwError "invalid input readback"
    addRefs s #[t]
    let n ← readableName b
    let name := toString n
    let decl := name ++ " : " ++ (← showTerm dom)
    let line := "bind " ++ decl ++ ";"
    discard <| place s "BIND" "input" decl line line
    declare b s.id name
    withLocalDecl n bi dom fun x => frames g (i+1) (body.instantiate1 x)
  | .assume b p =>
    let .forallE _ dom body bi := e | throwError "invalid assumption readback"
    let n ← readableName b "h"
    let name := toString n
    discard <| visit s p dom (some name)
    declare b s.id name
    withLocalDecl n bi dom fun x => frames g (i+1) (body.instantiate1 x)
  | .define b t v nd =>
    let .letE _ dom val body _ := e | throwError "invalid definition readback"
    addRefs s #[t,v]
    let n ← readableName b
    let name := toString n
    let term ← showTerm val
    let line := "define " ++ name ++ " : " ++ (← showTerm dom) ++ " := " ++ term ++ ";"
    discard <| place s "DEF" "definition" (name ++ " := " ++ term) line line
    declare b s.id name
    withLetDecl n dom val (fun x => frames g (i+1) (body.instantiate1 x)) (nondep := nd)

def toGraphJson (title : String) (g : Interface) (src : Surface.ClauseSources := {}) : MetaM Json := do
  let e ← StatementDSL.compile g
  let (_,st) ← (frames g 0 e).run { sources := src }
  return Json.mkObj [("title",title),("nodes",toJson st.nodes),("edges",toJson st.edges)]

private def writeGraph (path : String) (title : String) (g : Interface)
    (src : Surface.ClauseSources := {}) : MetaM Unit := do
  IO.FS.writeFile path (← toGraphJson title g src).pretty

elab "#export_statement_graph " n:ident " to " dest:str : command => liftTermElabM do
  let name ← realizeGlobalConstNoOverloadWithInfo n
  let env ← getEnv
  if (Surface.cuts.getState env).contains name then
    writeGraph dest.getString name.toString (← Surface.load name)
      ((Surface.sources.getState env).find? name |>.getD {})
  else
    let info ← getConstInfo name
    let g ← if ← isProp info.type then extract info.type
      else if let .defnInfo d := info then extract d.value
      else throwError "{name} is not a theorem statement"
    writeGraph dest.getString name.toString g

private partial def stripParens : Term → Term
  | `(($t)) => stripParens t
  | t => t

elab "#export_statement_term " t:term " to " dest:str : command => liftTermElabM do
  let e ← elabTermEnsuringType t (mkSort .zero)
  synthesizeSyntheticMVarsNoPostponing
  let e ← instantiateMVars e
  match stripParens t with
  | `(statement% requires { $fs:statementFrame* } results { $r:statementClause }) =>
    writeGraph dest.getString "Theorem statement" (← extractPrefix e fs.size) (Surface.captureSources fs r)
  | _ => writeGraph dest.getString "Theorem statement" (← extract e)

end StatementDSL.Visual
