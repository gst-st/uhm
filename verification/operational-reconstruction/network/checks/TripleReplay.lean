import TripleGrid

/-! Run with lake env lean --run checks/TripleReplay.lean.
This is deliberately a separate, failing executable check. Its result
is never injected into a proof term. -/
open UHM.Triples UHM.Triples.Enclosure

def matchesRecord (s : Summary) : Bool :=
  s.frameOK == recorded.frameOK && s.systemsOK == recorded.systemsOK &&
  s.curvature == recorded.curvature && s.centreError == recorded.centreError &&
  s.defect == recorded.defect && s.reverse == recorded.reverse &&
  s.level == recorded.level

def main : IO Unit := do
  let s := actual ()
  unless s.pass && matchesRecord s do
    throw (IO.userError s!"Schur certificate mismatch: {repr s}")
  -- Catch dropped rows and accidental reliance on a precomputed 'true'.
  for i in [:15] do
    let bad := {s with reverse := s.reverse.set! i unit}
    if bad.pass || matchesRecord bad then throw (IO.userError "ignored reverse defect")
  let w := input Witness.frame 35 28
  let point := (input Witness.centre 1 15)[0]
  let r := input Witness.preconditioner 15 15
  let u := input Witness.transform 12 12
  let bad := (compute w point (r.set 0 (Vector.replicate 15 0)) (u.set 0 (Vector.replicate 12 0))).summary
  unless !bad.pass && bad.defect[0] ≥ unit && bad.curvature[0] ≤ 0 do
    throw (IO.userError "singular preconditioner / null curvature accepted")
  IO.println "Full integer Schur replay matches. Defect and curvature mutations rejected."
  let (valid, bands) := Grid.replay ()
  unless valid do throw (IO.userError "tilted Schur certificate failed")
  IO.println s!"strips {bands}"
