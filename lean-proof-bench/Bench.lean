import Bench.Tasks
import Lean

/-! The only input from a candidate is one term. The harness owns the declaration,
the imports and the target. Only run reviewed terms in this environment. -/
open Lean Elab Command

elab "#check_proof " path:str " against " goal:ident : command => do
  let src ← IO.FS.readFile path.getString
  let raw ← match Parser.runParserCategory (← getEnv) `term src path.getString with
    | .ok stx => pure stx
    | .error msg => throwError m!"Expected exactly one proof term. {msg}"
  let proof : Term := ⟨raw⟩
  let name := mkIdent `candidateProof
  elabCommand (← `(theorem $name : $goal := $proof))
  unless (← getEnv).contains name.getId do
    throwError "Missing theorem"
  let deps ← Lean.collectAxioms name.getId
  let unexpected := deps.filter fun n =>
    !([ `propext, `Classical.choice, `Quot.sound ].contains n)
  unless unexpected.isEmpty do
    throwError m!"Disallowed axioms: {unexpected}"
  logInfo m!"ACCEPTED {goal.getId}"
