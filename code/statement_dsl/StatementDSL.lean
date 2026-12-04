import Lean

open Lean Meta

namespace StatementDSL

/-- The key identifies a binding occurrence even when display names coincide.
Term payloads use .fvar ⟨key⟩ to refer to that binder. -/
structure Binder where
  key : Name
  name : Name
  info : BinderInfo := .default
  deriving Inhabited

inductive Op where
  | conj | disj | iff | neg | top | bot
  deriving Repr, DecidableEq, Inhabited

inductive Clause where
  | atom (judgment : Expr)
  | all (b : Binder) (domain : Expr) (body : Clause)
  | ex (b : Binder) (domain : Expr) (body : Clause) (levels : List Level)
      (predicateDomain : Expr) (short : Bool)
  | imp (b : Binder) (premise body : Clause)
  | letE (b : Binder) (type value : Expr) (nondep : Bool) (body : Clause)
  | comp (op : Op) (children : Array Clause)
  deriving Inhabited

inductive Frame where
  | bind (b : Binder) (domain : Expr)
  | assume (b : Binder) (premise : Clause)
  | define (b : Binder) (type value : Expr) (nondep : Bool)
  deriving Inhabited

structure Interface where
  ctx : Array Frame
  target : Clause
  deriving Inhabited

def Binder.ref (b : Binder) : Expr := .fvar ⟨b.key⟩

private structure Scope where
  locals : Array Expr := #[]
  refs : Array Expr := #[]

private def Scope.enter (s : Scope) (x : Expr) (b : Binder) : Scope :=
  ⟨s.locals.push x, s.refs.push b.ref⟩

private def Scope.store (s : Scope) (e : Expr) : Expr :=
  if e.hasFVar then e.replaceFVars s.locals s.refs else e

def Op.leanName : Op → Name
  | .conj => ``And | .disj => ``Or | .iff => ``Iff
  | .neg => ``Not | .top => ``True | .bot => ``False

def Op.arity : Op → Nat
  | .neg => 1 | .top | .bot => 0 | _ => 2

def Op.label : Op → String
  | .conj => "and" | .disj => "or" | .iff => "iff" | .neg => "not"
  | .top => "true" | .bot => "false"

private def recognized (e : Expr) : Option Op :=
  match e.getAppFn with
  | .const n [] =>
    if n == ``And then some .conj else if n == ``Or then some .disj else
    if n == ``Iff then some .iff else if n == ``Not then some .neg else
    if n == ``True then some .top else if n == ``False then some .bot else none
  | _ => none

/-- Metadata can wrap a partially applied connective as well as a complete
formula. Inspect the full application spine without unfolding definitions. -/
private partial def viewSpine (e : Expr) : Expr :=
  match e with
  | .mdata _ e => viewSpine e
  | .app f a => e.updateApp! (viewSpine f) a
  | _ => e

private partial def readClause (s : Scope) (path : Name) (original : Expr) : MetaM Clause := do
  let e := viewSpine original
  match e with
  | .mdata _ inner => readClause s path inner
  | .forallE n t body bi =>
    let b := Binder.mk path n bi
    let isAssumption ← isProp t
    let rest ← withLocalDecl n bi t fun x =>
      readClause (s.enter x b) (path.num 1) (body.instantiate1 x)
    if isAssumption then
      return .imp b (← readClause s (path.num 0) t) rest
    return .all b (s.store t) rest
  | .letE n t v body nd =>
    let b := Binder.mk path n .default
    let rest ← withLetDecl n t v (fun x =>
      readClause (s.enter x b) (path.num 1) (body.instantiate1 x)) (nondep := nd)
    return .letE b (s.store t) (s.store v) nd rest
  | .app (.app (.const ``Exists us) t) pred =>
    let pred := pred.consumeMData
    let (n, dom, bi, short) := match pred with
      | .lam n d _ bi => (n,d,bi,false)
      | _ => (`w,t,BinderInfo.default,true)
    let b := Binder.mk path n bi
    let body ← withLocalDecl n bi dom fun x => do
      let prop := match pred with
        | .lam _ _ f _ => f.instantiate1 x
        | _ => mkApp pred x
      readClause (s.enter x b) (path.num 1) prop
    return .ex b (s.store t) body us (s.store dom) short
  | _ =>
    if let some op := recognized e then
      let args := e.getAppArgs
      if args.size == op.arity then
        let mut cs := #[]
        for i in [:args.size] do
          cs := cs.push (← readClause s (path.num i) args[i]!)
        return .comp op cs
    return .atom (s.store original)

private partial def split (c : Clause) (limit : Option Nat) (ctx : Array Frame := #[]) :
    MetaM Interface := do
  if limit == some ctx.size then return ⟨ctx,c⟩
  match c with
  | .all b t body => split body limit (ctx.push (.bind b t))
  | .imp b p body => split body limit (ctx.push (.assume b p))
  | .letE b t v nd body => split body limit (ctx.push (.define b t v nd))
  | _ =>
    if limit.isSome then throwError "context crosses a target constructor"
    return ⟨ctx,c⟩

private def readStatement (e : Expr) : MetaM Clause := do
  if e.hasMVar || e.hasFVar || e.hasLooseBVars then
    throwError "statement requires a closed expression without metavariables"
  if e.hasSorry then throwError "statement contains a placeholder (sorry)"
  checkWithKernel e
  unless ← isProp e do throwError "statement must have type Prop"
  readClause {} `dsl e

/-- Take the maximal prefix of universal binders, implications, and local definitions. -/
def extract (e : Expr) : MetaM Interface := do split (← readStatement e) none

/-- Keep the split chosen by the author, including a target beginning with a universal. -/
def extractPrefix (e : Expr) (count : Nat) : MetaM Interface := do
  split (← readStatement e) (some count)

partial def Clause.shape : Clause → String
  | .atom _ => "atom"
  | .all _ _ c => "forall(" ++ c.shape ++ ")"
  | .ex _ _ c .. => "exists(" ++ c.shape ++ ")"
  | .imp _ p c => "implies(" ++ p.shape ++ "," ++ c.shape ++ ")"
  | .letE _ _ _ _ c => "let(" ++ c.shape ++ ")"
  | .comp op cs =>
    if cs.isEmpty then op.label else
      op.label ++ "(" ++ String.intercalate "," (cs.toList.map Clause.shape) ++ ")"

def shape (g : Interface) : String :=
  let frames := g.ctx.toList.map fun
    | .bind .. => "bind"
    | .define .. => "define"
    | .assume _ p => "assume(" ++ p.shape ++ ")"
  "ctx[" ++ String.intercalate "," frames ++ "] => " ++ g.target.shape

private abbrev BuildM := StateT NameSet MetaM

private def claim (b : Binder) : BuildM Unit := do
  if (← get).contains b.key then throwError "duplicate binder ID {b.key}"
  modify (·.insert b.key)

private def payload (visible : Array Expr) (e : Expr) : BuildM Expr := do
  if e.hasMVar || e.hasLooseBVars then throwError "unresolved variable in graph payload"
  if e.hasFVar && (e.abstract visible).hasFVar then
    throwError "out-of-scope binder reference in {e.dbgToString}"
  return e

private partial def lower (c : Clause) (visible : Array Expr) : BuildM Expr := do
  match c with
  | .atom e => payload visible e
  | .comp op cs =>
    unless op.arity == cs.size do throwError "wrong arity for {op.label}"
    return mkAppN (mkConst op.leanName) (← cs.mapM (lower · visible))
  | .all b t body =>
    claim b
    let dom ← payload visible t
    let rest ← lower body (visible.push b.ref)
    return .forallE b.name dom (rest.abstract #[b.ref]) b.info
  | .imp b p body =>
    claim b
    let premise ← lower p visible
    let rest ← lower body (visible.push b.ref)
    return .forallE b.name premise (rest.abstract #[b.ref]) b.info
  | .letE b t v nd body =>
    claim b
    let dom ← payload visible t
    let value ← payload visible v
    let rest ← lower body (visible.push b.ref)
    return .letE b.name dom value (rest.abstract #[b.ref]) nd
  | .ex b t body us pd short =>
    claim b
    let dom ← payload visible t
    let predDom ← payload visible pd
    let rest ← lower body (visible.push b.ref)
    let lam := Expr.lam b.name predDom (rest.abstract #[b.ref]) b.info
    if short then
      -- Preserve an eta-short predicate only while the witness still occurs as its last argument.
      if let .app f arg := rest then
        if arg == b.ref && !(f.abstract #[b.ref]).hasLooseBVars && dom == predDom then
          return mkApp2 (.const ``Exists us) dom f
    return mkApp2 (.const ``Exists us) dom lam

private def reassemble (g : Interface) : Clause :=
  g.ctx.foldr (init := g.target) fun f c => match f with
    | .bind b t => .all b t c
    | .assume b p => .imp b p c
    | .define b t v nd => .letE b t v nd c

/-- Compare the logical constructors without allocating expanded shape strings.
Payload identity is already fixed by lowering from the graph being checked. -/
private partial def sameRoles : Clause → Clause → Bool
  | .atom _, .atom _ => true
  | .all _ _ a, .all _ _ b | .ex _ _ a .., .ex _ _ b ..
  | .letE _ _ _ _ a, .letE _ _ _ _ b => sameRoles a b
  | .imp _ a b, .imp _ x y => sameRoles a x && sameRoles b y
  | .comp f as, .comp h bs =>
    f == h && as.size == bs.size && (List.range as.size).all (fun i => sameRoles as[i]! bs[i]!)
  | _, _ => false

/-- Export the edited graph itself. Reject ill-typed output and tags that conceal
a recognized logical constructor or give a proposition binder the wrong role. -/
def compile (g : Interface) : MetaM Expr := do
  let e ← (lower (reassemble g) #[]).run' {}
  let actual ← extractPrefix e g.ctx.size
  unless sameRoles (reassemble actual) (reassemble g) do
    throwError "invalid clause roles: expected {shape actual}, supplied {shape g}"
  return e

end StatementDSL
