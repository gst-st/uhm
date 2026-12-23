import ActicaExperimentControls
set_option autoImplicit false

/-! The auditor records the outgoing triple, next reply and the reply
when the old middle participant is restored. Only the table reaches the
physical renewal. The examiner does not supply triples or labels. -/
open UHM.SelfExperiment

def auditTable (line : List Nat) : IO String := do
  let n :: data := line | throw (IO.userError "missing size")
  unless n > 0 && data.length == n*n && data.all (· < n) do
    throw (IO.userError "bad contact table")
  let table := data.toArray
  let op := fun x y => table[x*n+y]!
  let mut rows := #[]
  for r in [:n] do
    for x in [:n] do
      for z in [:n] do
        let q := sweep op (r,x,z)
        let reply := (left op q).2.1
        let frozen := op x q.1
        let pulse := (sample op (r,x,z) 1).2.1
        rows := rows.push (String.intercalate "," ([q.1,q.2.1,q.2.2,reply,frozen,pulse].map toString))
  return String.intercalate " " rows.toList

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let some data := (line.trimAscii.toString.splitOn " ").mapM String.toNat?
      | throw (IO.userError "invalid field")
    IO.println (← auditTable data)
