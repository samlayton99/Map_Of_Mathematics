import Visual

open Lean Meta StatementDSL StatementDSL.Visual

namespace StatementDSL.Visual.Tests

math_statement shadow requires { bind x : Nat; }
  results { all { assert x =  0; exists x : Bool, assert x = true } }

math_statement withEvidence requires { bind n : Nat; assume h : 0 < n; }
  results { assert (⟨0, h⟩ : Fin n).val = 0 }

math_statement cut requires {}
  results { forall x : Nat, assert x = x }

math_statement dependentIf requires { bind n : Nat; }
  results { if h : 0 < n then assert (⟨0, h⟩ : Fin n).val = 0 }

math_statement withDefinition requires { bind a : Nat; define b : Nat := a + 1; }
  results { assert b > a }

private def fields (j : Json) : MetaM (Array Node × Array Edge) := do
  return (← ofExcept (j.getObjValAs? (Array Node) "nodes"),
          ← ofExcept (j.getObjValAs? (Array Edge) "edges"))

private def authored (name : Name) : MetaM (Array Node × Array Edge) := do
  fields (← toGraphJson name.toString (← Surface.load name)
    (((Surface.sources.getState (← getEnv)).find? name).getD {}))

private def ensure (ok : Bool) (msg : String) : MetaM Unit := unless ok do throwError msg

private def hasEdge (edges : Array Edge) (a b kind : String) :=
  edges.any fun e => e.source == a && e.target == b && e.kind == kind

run_meta do
  let (ns,es) ← authored ``shadow
  ensure (ns.map (·.id) == #["H1","T1","T2","T3","T4"]) "node order"
  ensure (ns.all (·.authored)) "lost authored node"
  ensure (ns[2]!.dsl == "assert x =  0") "exact authored whitespace"
  ensure (ns[1]!.fullDsl == "all { assert x =  0; exists x : Bool, assert x = true }") "source subtree"
  ensure (ns[3]!.dsl == "exists x : Bool,") "bad clause header"
  ensure (hasEdge es "H1" "T2" "reference" && hasEdge es "T3" "T4" "reference"
    && !hasEdge es "H1" "T4" "reference") "shadowing confused binder references"
  ensure (hasEdge es "T1" "T3" "scope" && hasEdge es "T3" "T4" "scope") "missing containment"
  let (ns,es) ← authored ``withEvidence
  ensure (ns.size == 3 && hasEdge es "H2" "T1" "reference" &&
          hasEdge es "H1" "T1" "reference") "term or evidence dependency missing"
  ensure (!hasEdge es "H1" "T1" "scope") "invented a context–target containment edge"
  let (ns,es) ← authored ``dependentIf
  ensure (ns[2]!.tag == "ASSERT" && hasEdge es "T2" "T3" "reference")
    "local assumption does not supply its evidence to consequent"
  let (ns,es) ← authored ``withDefinition
  ensure (ns[1]!.tag == "DEF" && hasEdge es "H1" "H2" "reference" &&
          hasEdge es "H2" "T1" "reference") "definition links missing"
  let (ns,_) ← authored ``cut
  ensure (ns.all (·.side == "target")) "authored boundary lost"
  let .defnInfo d ← getConstInfo ``cut | throwError "fixture missing"
  let (imported,_) ← fields (← toGraphJson "imported" (← extract d.value))
  ensure (imported[0]!.side == "context" && imported.all (!·.authored)) "generated source mislabeled"

end StatementDSL.Visual.Tests
