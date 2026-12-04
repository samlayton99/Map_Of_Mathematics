import StatementDSL

/-! Real-library evaluation. Imports the installed mathlib environment at runtime,
selects declarations independently of graph construction, and emits one record
per attempt. See evaluation/run_corpus.py. -/
open Lean Meta StatementDSL

namespace Corpus

/-- Deliberately chosen familiar results. Expected target constructors were read
from their statements (including library predicates that hide useful logic). -/
def examples : List (Name × String) := [
  (`Matrix.det_mul, "atom"), (`LinearMap.finrank_range_add_finrank_ker, "atom"),
  (`TensorProduct.ext, "atom"), (`intermediate_value_Icc, "atom"),
  (`ContractingWith.exists_fixedPoint, "exists"),
  (`CompactSpace.uniformContinuous_of_continuous, "atom"),
  (`MeasureTheory.integral_add, "atom"), (`MeasureTheory.measure_iUnion, "atom"),
  (`Cardinal.cantor, "atom"), (`zorn_le, "exists"),
  (`Subgroup.card_subgroup_dvd_card, "atom"), (`Nat.exists_prime_and_dvd, "exists"),
  (`Complex.exists_root, "exists"), (`Set.exists_max_image, "exists"),
  (`isCompact_iff_compactSpace, "iff"), (`sq_nonneg, "atom"),
  (`norm_add_le, "atom"), (`div_lt_iff₀, "iff"),
  (`Matrix.IsHermitian.spectral_theorem, "atom"), (`Matrix.IsHermitian.exists_eigenvector_of_ne_zero, "exists"),
  (`TensorProduct.lift.unique, "atom"), (`PiTensorProduct.lift.unique, "atom"),
  (`exists_extension_norm_eq, "exists"), (`geometric_hahn_banach_open, "exists"),
  (`MeasureTheory.tendsto_integral_of_dominated_convergence, "atom"),
  (`Sylow.nonempty, "atom"), (`Sylow.card_eq_multiplicity, "atom"),
  (`riesz_lemma, "exists"), (`existsUnique_eq, "atom"), (`existsUnique_false, "not"),
  (`Fintype.exists_ne_map_eq_of_card_lt, "exists"), (`EuclideanDomain.gcd_dvd, "and"),
  (`norm_inner_le_norm, "atom"), (`Finset.sum_range_succ, "atom"),
  (`continuous_iff_continuousAt, "iff"), (`IsNoetherian.wf, "atom")]

def rootKind : Clause → String
  | .atom _ => "atom"
  | .ex .. => "exists"
  | .all .. => "forall"
  | .imp .. => "implies"
  | .letE .. => "let"
  | .comp op _ => match op with
    | .conj => "and" | .disj => "or" | .iff => "iff"
    | .top => "true" | .bot => "false" | .neg => "not"

structure Counts where
  nodes : Nat := 0
  atoms : Nat := 0
  witnesses : Nat := 0
  evidence : Nat := 0
  instanceBinders : Nat := 0
  restrictedDomains : Nat := 0
  deriving Inhabited, ToJson

def countBinder (s : Counts) (b : Binder) (domain : Expr) : Counts :=
  { s with instanceBinders := s.instanceBinders + (if b.info.isInstImplicit then 1 else 0)
           restrictedDomains := s.restrictedDomains +
             (if domain.isAppOf ``Fin || domain.isAppOf ``Subtype then 1 else 0) }

partial def visit (s : Counts) (c : Clause) : Counts := Id.run do
  let s := { s with nodes := s.nodes + 1 }
  match c with
  | .atom _ => return { s with atoms := s.atoms + 1 }
  | .all b t body => return visit (countBinder s b t) body
  | .ex b t body .. => return visit (countBinder {s with witnesses := s.witnesses + 1} b t) body
  | .imp b premise body =>
    let s := {s with evidence := s.evidence + 1, instanceBinders := s.instanceBinders + (if b.info.isInstImplicit then 1 else 0)}
    return visit (visit s premise) body
  | .letE _ _ _ _ body => return visit s body
  | .comp _ cs => return cs.foldl visit s

def inspectGraph (g : Interface) : Counts := Id.run do
  let mut s : Counts := {}
  for frame in g.ctx do
    match frame with
    | .bind b t => s := countBinder {s with nodes := s.nodes + 1} b t
    | .assume b p =>
      s := visit {s with evidence := s.evidence + 1, instanceBinders := s.instanceBinders + (if b.info.isInstImplicit then 1 else 0)} p
    | .define .. => s := {s with nodes := s.nodes + 1}
  return visit s g.target

/-- Independent check of the *boundary*: walk raw outer Π and let nodes without
using the extractor or examining graph nodes. -/
partial def outerLength (e : Expr) : Nat :=
  match e.consumeMData with
  | .forallE _ _ body _ | .letE _ _ _ body _ => 1 + outerLength body
  | _ => 0

def assess (ci : ConstantInfo) : MetaM Json := do
  let g ← extract ci.type
  let e ← StatementDSL.compile g
  let kernelType ← match Kernel.check (← getEnv) {} e with
    | .error ex => throwError "kernel: {ex.toMessageData (← getOptions)}"
    | .ok ty => pure ty
  unless ← isDefEq kernelType (.sort .zero) do throwError "reconstructed type is not a proposition"
  unless ← isDefEq e ci.type do throwError "reconstruction changed the proposition"
  unless g.ctx.size == outerLength ci.type do throwError "incorrect outer telescope length"
  let target := rootKind g.target
  if let some (_, expected) := examples.find? (·.1 == ci.name) then
    unless target == expected do throwError "expected root {expected}, found {target}"
  let leaf := match g.target with
    | .atom j => toString (j.getAppFn.constName?.getD `bound_or_expression)
    | _ => ""
  let j := Json.mkObj [("ok", true), ("exact", toJson (Expr.equal e ci.type)),
    ("ctx", toJson g.ctx.size), ("target", toJson target), ("head", toJson leaf),
    ("counts", toJson (inspectGraph g))]
  return if examples.any (·.1 == ci.name) then j.setObjVal! "shape" (toJson (shape g)) else j

def evaluate (out : System.FilePath) (modulus : Nat) : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules #[{module := `Mathlib}] {}
  let file ← IO.FS.Handle.mk out .write
  let coreCtx : Core.Context := {
    fileName := "<statement-corpus>"
    fileMap := default
    options := ({} : Options).set `maxRecDepth (16384 : Nat) }
  let mut attempted := 0
  let mut eligible := 0
  let mut failed := 0
  let mut namedFound := 0
  for (n, ci) in env.constants.toList do
    unless ci matches .thmInfo .. do continue
    let some idx := env.getModuleIdxFor? n | continue
    let modName := env.header.moduleNames[idx.toNat]!
    let named := examples.any (·.1 == n)
    let population := (`Mathlib).isPrefixOf modName && !n.isInternalOrNum
    if population then eligible := eligible + 1
    let sampled := population && n.hash.toNat % modulus == 0
    unless named || sampled do continue
    if named then namedFound := namedFound + 1
    let result ← try
      let (data, _) ← ((assess ci).run' {} {}).toIO coreCtx {env}
      pure data
    catch err =>
      failed := failed + 1
      pure (Json.mkObj [("ok", false), ("error", toJson err.toString)])
    file.putStrLn (result.setObjVal! "name" (toJson n.toString)
      |>.setObjVal! "module" (toJson modName.toString)
      |>.setObjVal! "sampled" (toJson sampled)
      |>.setObjVal! "named" (toJson named) |>.compress)
    attempted := attempted + 1
    if attempted % 5000 == 0 then IO.println s!"Processed {attempted} declarations ({failed} failures)"
  file.putStrLn <| (Json.mkObj [("eligible", toJson eligible), ("attempted", toJson attempted),
    ("namedFound", toJson namedFound), ("namedExpected", toJson examples.length),
    ("failed", toJson failed), ("modulus", toJson modulus)]).compress
  file.flush
  IO.println s!"{attempted} attempted; {failed} failures; {namedFound}/{examples.length} named declarations"

end Corpus

def main (args : List String) : IO Unit := do
  let [out, modStr] := args | throw (IO.userError "usage: lean --run Corpus.lean OUT.jsonl HASH_MODULUS")
  let some divisor := modStr.toNat? | throw (IO.userError "invalid hash modulus")
  if divisor == 0 then throw (IO.userError "modulus must be positive")
  Corpus.evaluate out divisor
