import SelectionControls
open UHM.EndogenousExamples UHM.OrderOrganization UHM.ActionGate UHM.ComparisonAccess
open UHM.OrbitCount UHM.GeneratedClosure

set_option autoImplicit false

/-! Finite regression run, independent of the kernel proofs. All ordered
distinct pairs and all witnesses of a first agreement are exercised.
The no-agreement sector is a negative control for unique decoding. -/
def censusTest (k : Nat) : IO Unit := do
  let c := census k
  let xs := c.states
  let mut pairs := 0
  let mut ok := 0
  let mut total := 0
  let mut errors := 0
  for a in xs do
    let panel := board step a
    let unique := xs.any fun i => xs.any fun j => i != j && panel i j
    let expected := if unique then some a else none
    if UHM.ComparisonAccess.decode c panel != expected then errors := errors + 1
    for b in xs do
      if a == b then continue
      pairs := pairs + 1
      let l := history c step [a,b]
      let f := agree step a b
      let r := select c step l xs
      if 4 * r.length != xs.length + 1 then errors := errors + 1
      if !(xs.all (testReturn step f l)) then errors := errors + 1
      if xs.all (testReturn step f xs) then ok := ok + 1
      for z in xs do
        if f z then
          total := total + 1
          let got := accept step a b [a,z]
          if got.length != 7 || !xs.all (fun u => testReturn step f got u == got.contains u) then
            errors := errors + 1
  IO.println s!"positions {xs.length}, pairs {pairs}, autonomous {ok}, first agreements {total}, mismatches {errors}"
  if pairs != xs.length * (xs.length - 1) || total != pairs * (xs.length - 3) ||
      ok != (if total == 0 || xs.length == 7 then pairs else 0) || errors != 0 then
    throw <| IO.userError "comparison sweep failed"

#eval censusTest 2
#eval censusTest 3
#eval censusTest 4
#eval censusTest 5
