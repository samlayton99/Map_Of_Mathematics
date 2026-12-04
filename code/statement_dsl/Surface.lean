import StatementDSL

/-!
Structural authoring for the theorem interface. The two braces choose the
boundary explicitly. Payloads use Lean's ordinary typed mathematical language.
The elaborator extracts the clause graph at that boundary and returns its checked
readback as a proposition, so a declaration needs no proof or new axiom.
-/
namespace StatementDSL.Surface

open Lean Meta Elab Term

declare_syntax_cat statementFrame (behavior := symbol)
declare_syntax_cat statementClause (behavior := symbol)

syntax &"bind " ident " : " term ";" : statementFrame
syntax &"assume " ident " : " term ";" : statementFrame
syntax &"define " ident " : " term " := " term ";" : statementFrame

syntax &"assert " term : statementClause
syntax "forall " ident " : " term ", " statementClause : statementClause
syntax "exists " ident " : " term ", " statementClause : statementClause
syntax &"define " ident " : " term " := " term ", " statementClause : statementClause
syntax "if " ident " : " term " then " statementClause : statementClause
syntax &"all " "{" statementClause ";" statementClause "}" : statementClause
syntax &"any " "{" statementClause ";" statementClause "}" : statementClause
syntax &"iff " "{" statementClause ";" statementClause "}" : statementClause
syntax &"not " "{" statementClause "}" : statementClause

syntax (name := statementTerm) "statement% " &"requires " "{" statementFrame* "}"
  &"results " "{" statementClause "}" : term

private partial def lowerTarget (s : TSyntax `statementClause) : TermElabM (TSyntax `term) := do
  match s with
  | `(statementClause| assert $p:term) => pure p
  | `(statementClause| forall $x:ident : $t:term, $c:statementClause) =>
    `(∀ ($x : $t), $(← lowerTarget c))
  | `(statementClause| exists $x:ident : $t:term, $c:statementClause) =>
    `(Exists (fun ($x : $t) => $(← lowerTarget c)))
  | `(statementClause| define $x:ident : $t:term := $v:term, $c:statementClause) =>
    `(let $x : $t := $v; $(← lowerTarget c))
  | `(statementClause| if $h:ident : $p:term then $c:statementClause) =>
    `(∀ ($h : $p), $(← lowerTarget c))
  | `(statementClause| all { $a:statementClause; $b:statementClause }) =>
    `($(← lowerTarget a) ∧ $(← lowerTarget b))
  | `(statementClause| any { $a:statementClause; $b:statementClause }) =>
    `($(← lowerTarget a) ∨ $(← lowerTarget b))
  | `(statementClause| iff { $a:statementClause; $b:statementClause }) =>
    `($(← lowerTarget a) ↔ $(← lowerTarget b))
  | `(statementClause| not { $a:statementClause }) => `(¬ $(← lowerTarget a))
  | _ => throwErrorAt s "unknown target clause"

private def wrapFrame (s : TSyntax `statementFrame) (body : TSyntax `term) :
    TermElabM (TSyntax `term) := do
  match s with
  | `(statementFrame| bind $x:ident : $t:term;) => `(∀ ($x : $t), $body)
  | `(statementFrame| assume $h:ident : $p:term;) => `(∀ ($h : $p), $body)
  | `(statementFrame| define $x:ident : $t:term := $v:term;) => `(let $x : $t := $v; $body)
  | _ => throwErrorAt s "unknown requirement"

private def checkFrame (s : TSyntax `statementFrame) (f : Frame) : TermElabM Unit := do
  let ok := match s with
    | `(statementFrame| bind $_:ident : $_:term;) => (f matches .bind ..)
    | `(statementFrame| assume $_:ident : $_:term;) => (f matches .assume ..)
    | `(statementFrame| define $_:ident : $_:term := $_:term;) => (f matches .define ..)
    | _ => false
  unless ok do throwErrorAt s "use 'assume' for evidence of a proposition and 'bind' for a typed input"

/-- `assert` is an expression leaf in the authoring syntax. Its Lean predicate
is itself decomposed when its outer connective is known. -/
private partial def checkTarget (s : TSyntax `statementClause) (c : Clause) : TermElabM Unit := do
  let mismatch {α : Type} : TermElabM α :=
    throwErrorAt s "target clause does not have its declared role (use 'if' for a local hypothesis)"
  let pair (op : Op) (x y : TSyntax `statementClause) : TermElabM Unit := do
    let .comp o #[a,b] := c | mismatch
    unless op == o do mismatch
    checkTarget x a
    checkTarget y b
  match s with
  | `(statementClause| assert $_:term) => pure ()
  | `(statementClause| forall $_:ident : $_:term, $rest:statementClause) =>
    let .all _ _ body := c | mismatch
    checkTarget rest body
  | `(statementClause| exists $_:ident : $_:term, $rest:statementClause) =>
    let .ex _ _ body .. := c | mismatch
    checkTarget rest body
  | `(statementClause| define $_:ident : $_:term := $_:term, $rest:statementClause) =>
    let .letE _ _ _ _ body := c | mismatch
    checkTarget rest body
  | `(statementClause| if $_:ident : $_:term then $rest:statementClause) =>
    let .imp _ _ body := c | mismatch
    checkTarget rest body
  | `(statementClause| all { $x:statementClause; $y:statementClause }) => pair .conj x y
  | `(statementClause| any { $x:statementClause; $y:statementClause }) => pair .disj x y
  | `(statementClause| iff { $x:statementClause; $y:statementClause }) => pair .iff x y
  | `(statementClause| not { $x:statementClause }) =>
    let .comp .neg #[a] := c | mismatch
    checkTarget x a
  | _ => mismatch

private def elaborate (frames : Array (TSyntax `statementFrame)) (target : TSyntax `statementClause) :
    TermElabM (Interface × Expr) := do
  let mut term ← lowerTarget target
  for frame in frames.reverse do
    term ← wrapFrame frame term
  let original ← elabTermEnsuringType term (mkSort .zero)
  synthesizeSyntheticMVarsNoPostponing
  let original ← instantiateMVars original
  let graph ← extractPrefix original frames.size
  for frame in frames, inferred in graph.ctx do checkFrame frame inferred
  checkTarget target graph.target
  let readback ← compile graph
  unless ← isDefEq original readback do
    throwError "the graph readback changed the authored proposition"
  return (graph, readback)

elab_rules : term
  | `(statement% requires { $frames:statementFrame* } results { $target:statementClause }) => do
    return (← elaborate frames target).2

syntax "#statement_shape " &"requires " "{" statementFrame* "}"
  &"results " "{" statementClause "}" : command

elab_rules : command
  | `(#statement_shape requires { $frames:statementFrame* } results { $target:statementClause }) =>
    Command.liftTermElabM do
      let (graph, _) ← elaborate frames target
      logInfo m!"{shape graph}"

/-- A Lean proposition alone cannot recover a deliberately shorter outer prefix.
Store the chosen cut with the name of each authored declaration, including in
imported modules. All structure below it is reconstructed from its checked body. -/
initialize cuts : SimplePersistentEnvExtension (Name × Nat) (NameMap Nat) ←
  registerSimplePersistentEnvExtension {
    addImportedFn := mkStateFromImportedEntries (fun s p => s.insert p.1 p.2) {}
    addEntryFn := fun s p => s.insert p.1 p.2
  }

/-- Authored spelling of one clause. The header stops before its first DSL body;
the complete source includes all nested clauses. -/
structure ClauseSource where
  header : String
  full : String
  deriving Inhabited

abbrev ClauseSources := Std.TreeMap String ClauseSource

private def recordSource (m : ClauseSources) (path : String) (stx : Syntax)
    (firstBody : Option Syntax := none) : ClauseSources := Id.run do
  let some span := stx.getSubstring? false false | return m
  let mut header := span
  if let some child := firstBody then
    if let some pos := child.getPos? then
      if span.startPos ≤ pos && pos ≤ span.stopPos then header := { span with stopPos := pos }
  return m.insert path ⟨header.toString.trimAscii.copy, span.toString⟩

private partial def targetSources (m : ClauseSources) (path : String)
    (s : TSyntax `statementClause) : ClauseSources := Id.run do
  let children : List (Nat × TSyntax `statementClause) := match s with
    | `(statementClause| forall $_:ident : $_:term, $r:statementClause)
    | `(statementClause| exists $_:ident : $_:term, $r:statementClause)
    | `(statementClause| define $_:ident : $_:term := $_:term, $r:statementClause)
    | `(statementClause| not { $r:statementClause }) => [(0,r)]
    | `(statementClause| if $_:ident : $_:term then $r:statementClause) => [(1,r)]
    | `(statementClause| all { $a:statementClause; $b:statementClause })
    | `(statementClause| any { $a:statementClause; $b:statementClause })
    | `(statementClause| iff { $a:statementClause; $b:statementClause }) => [(0,a),(1,b)]
    | _ => []
  let mut src := recordSource m path s (children.head?.map (fun (_,child) => child.raw))
  for (i, child) in children do
    src := targetSources src (path ++ "/" ++ toString i) child
  return src

def captureSources (frames : Array (TSyntax `statementFrame)) (target : TSyntax `statementClause) :
    ClauseSources := Id.run do
  let mut m := targetSources {} "t" target
  for i in [:frames.size] do
    m := recordSource m ("h" ++ toString i) frames[i]!.raw
  return m

initialize sources : SimplePersistentEnvExtension (Name × ClauseSources) (NameMap ClauseSources) ←
  registerSimplePersistentEnvExtension {
    addImportedFn := mkStateFromImportedEntries (fun s p => s.insert p.1 p.2) {}
    addEntryFn := fun s p => s.insert p.1 p.2
  }

syntax "math_statement " ident &"requires " "{" statementFrame* "}"
  &"results " "{" statementClause "}" : command

elab_rules : command
  | `(math_statement $n:ident requires { $frames:statementFrame* } results { $target:statementClause }) => do
    Command.elabCommand (← `(def $n : Prop :=
        statement% requires { $frames:statementFrame* } results { $target:statementClause }))
    let decl ← Command.liftCoreM (realizeGlobalConstNoOverloadWithInfo n)
    modifyEnv fun env => sources.addEntry (cuts.addEntry env (decl, frames.size))
      (decl, captureSources frames target)

/-- Open an authored statement, retaining its chosen context/target boundary. -/
def load (decl : Name) : MetaM Interface := do
  let some cut := (cuts.getState (← getEnv)).find? decl
    | throwError "{decl} is not a registered math_statement"
  let .defnInfo info ← getConstInfo decl | throwError "invalid math_statement declaration {decl}"
  extractPrefix info.value cut

elab "#statement_shape " n:ident : command => Command.liftTermElabM do
  let g ← load (← realizeGlobalConstNoOverloadWithInfo n)
  logInfo m!"{shape g}"

end StatementDSL.Surface
