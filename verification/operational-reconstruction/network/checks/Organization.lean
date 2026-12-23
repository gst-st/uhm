import ActicaOrganizationCapacity
import ActicaTourLamp
set_option autoImplicit false

/-! The table width is for the codec, bounds checks and the silence
symbol only. A return of the internal probe ends a recording round.
Only the scoring harness keeps the raw return cues past collection. -/
open UHM.ContactTransport UHM.SelfExperiment UHM.ContactLearning
open UHM.Organization UHM.ContactTrace.Panel.Echo

-- A finite negative control, separate from the instrument. Each route
-- has i occurrences of the first move and j of the second, i+j ≤ 3.
private def outputs (a b : Fin 9) : List Nat :=
  (List.range 4).flatMap fun i =>
    (List.range (4-i)).map fun j => (i*a.val + j*b.val) % 9

example : room 2 3 = 10 := by simp [room]

example : ∀ a b : Fin 9, ∃ z : Fin 9, z.val ∉ outputs a b := by decide

private def session (width a b t u v : Nat) (table data : Array Nat) : IO Unit := do
  let L := fun x y => table[x*width+y]!
  let lamp := fun x => x == t
  let c := setting L (t,a,b) 1
  let d := (a,c)
  let r := store L (a,b) u v 2
  let spare := (b,t)
  let mut ps : Path Nat := []
  let mut phase := empty t
  let mut cues : List Nat := []
  for k in [:data.size/2] do
    let y := data[2*k]!
    let z := data[2*k+1]!
    let event := if y == width then none else some (y,z)
    unless (y < width && z < width) || (y == width && z == width) do
      throw (IO.userError "invalid signal")
    if event.isSome then cues := y::cues
    phase := tick L d r spare phase event
    if lamp phase.probe then
      let some (qs,q) := close L lamp t d spare ps phase
        | throw (IO.userError "no admissible bank")
      let some n := bell L lamp t q phase.count
        | throw (IO.userError "scan did not return")
      let mut row := #[c,phase.count,n,qs.length,effect L q t]
      for p in qs do row := row.push (effect L p t)
      unless cues.length == phase.demands.length do
        throw (IO.userError "window count")
      for (anchor,request) in (cues.zip phase.demands).reverse do
        let old := answer L lamp t ps r anchor request
        -- Freeze the old memory and give the identical cue a longer allowance.
        let patient := answer L lamp t ps r anchor (request.1,phase.count-1)
        let revised := answer L lamp t qs r anchor request
        row := row ++ #[request.2,old.getD width,patient.getD width,revised.getD width]
      -- This count selects a display window only. relay sees no counters.
      let mut state := ((a,u),t)
      for _ in [:phase.count*n] do
        row := row ++ #[state.1.1,state.1.2]
        state := JointTour.relay L lamp d r q state
      unless state == ((a,u),t) do throw (IO.userError "open tour")
      row := row ++ #[state.1.1,state.1.2]
      IO.println (String.intercalate " " (row.toList.map toString))
      ps := qs
      phase := empty t
      cues := []
  unless phase.count == 0 do throw (IO.userError "incomplete round")

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let some (m::a::b::t::u::v::data) :=
      (line.trimAscii.toString.splitOn " ").mapM String.toNat?
      | throw (IO.userError "invalid input")
    unless m > 0 && data.length > m*m && (data.length-m*m)%2 == 0 &&
        ([a,b,t,u,v] ++ data.take (m*m)).all (· < m) do
      throw (IO.userError "invalid table")
    session m a b t u v (data.take (m*m)).toArray (data.drop (m*m)).toArray
