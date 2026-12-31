import PathOpt

/-- Each input line is a path. A blank line is the empty path. -/
def main : IO UInt32 := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let fields := (line.trim.splitOn " ").filter (· != "")
    let some ws := fields.mapM String.toInt? | do
      IO.eprintln "Expected space-separated signed integers"
      return 2
    let plan := PathOpt.solve ws
    let bits := String.mk (plan.bits.map fun b => if b then '1' else '0')
    IO.println s!"{plan.score}|{bits}"
  return 0
