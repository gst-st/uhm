import ActicaAccumulationCompact
set_option autoImplicit false

/-! A stream of *pairs of returns*, without context IDs, slopes,
expected actions or held-out targets. Only the examiner sees the maps.
The line retains its carriers across successive presentations. -/
open UHM.ContactTransport UHM.SelfExperiment UHM.ContactLearning
open UHM.Accumulation UHM.ContactTrace.Panel.Echo

private def depth (L : Nat → Nat → Nat) (lamp : Nat → Bool) (t m : Nat)
    (ps : Path Nat) : IO Nat := do
  for n in [:m+1] do
    if closed L lamp t ps (layer L lamp t ps n) then return n
  throw (IO.userError "unclosed set of reachable effects")

private def session (m a b t u v : Nat) (table : Array Nat) (answers : Array Nat) :
    IO Unit := do
  let L := fun x y => table[x*m+y]!
  let lamp := fun x => x == t
  let c := setting L (t,a,b) 1
  let d := store L (t,a) a c 1
  let r := store L (a,b) u v 2
  let mut ps : Path Nat := []
  let mut short : Path Nat := []
  let mut before := 0
  let mut span := 0
  for k in [:answers.size / 2] do
    let y := answers[2*k]!
    let z := answers[2*k+1]!
    let err := residual L r (b,t) y z k
    let early := acquire L lamp t ps 0 r (b,t) y z k
    -- Freeze writing. Use the observed transition as a cue on all
    -- copies. The temporary error pair is never an instruction here.
    let predict := fun (bank : Path Nat) (n : Nat) =>
      match lookup L lamp t bank n err with
      | none => m
      | some v => policy L r v y
    let intact := predict ps before
    let erased := predict [] 0
    let recoded := predict short span
    -- Operate the second instrument independently. Never read the
    -- uncompressed line to refresh its compressed counterpart.
    let some next := acquire L lamp t short span r (b,t) y z k
      | throw (IO.userError "incomplete compact admission")
    if next.length > short.length then
      let n ← depth L lamp t m next
      let some p := compact L lamp t next n d (t,b) k m
        | throw (IO.userError "missing recoding")
      short := [p]
      span ← depth L lamp t m short
    let some v := lookup L lamp t short span err
      | throw (IO.userError "missing after recoding")
    let some qs := acquire L lamp t ps before r (b,t) y z k
      | throw (IO.userError "closed admission refused")
    if qs.length > ps.length then
      before ← depth L lamp t m qs
    -- One physical lap and unrelated post-write renewal ages.
    ps := (advance L qs.length qs).zipIdx.map fun z =>
      UHM.ContactTrace.wait L z.1 (k+z.2+1)
    let n := before
    let some w := lookup L lamp t ps n err
      | throw (IO.userError "missing after acquisition")
    let stage := survey L lamp t (fun _ => ps) (fun _ => n) d r a u k
    let mut row := #[c,twice L d a,early.isSome.toNat,intact,erased,ps.length,
      w.length,policy L r w y,stage.1,recoded,policy L r v y,v.length]
    -- Replay a whole orbit with both input ports shut.
    let mut left := y
    let mut right := y
    for _ in [:m] do
      left := policy L r w left
      right := policy L r v right
      row := row ++ #[left,right]
    for p in ps do row := row.push (effect L p t)
    for entry in stage.2 do row := row ++ #[entry.1,entry.2]
    IO.println (String.intercalate " " (row.toList.map toString))

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let some (m::a::b::t::u::v::data) :=
      (line.trimAscii.toString.splitOn " ").mapM String.toNat?
      | throw (IO.userError "invalid session")
    unless m > 0 && data.length ≥ m*m+2 && (data.length-m*m)%2 == 0 &&
        ([a,b,t,u,v] ++ data).all (· < m) do
      throw (IO.userError "bad table or sequence of replies")
    session m a b t u v (data.take (m*m)).toArray (data.drop (m*m)).toArray
