import ActicaResetCounts
set_option autoImplicit false
open UHM DelayPair ResetBoundary ContactObservation

/-- Compare an actual cancellation probe to an independent scan for a
new merger. n ticks suffice to visit every reachable state of n labels. -/
def checkClock (n : Nat) (T : Nat → Nat) (o : Nat) : IO Bool := do
  let A := lab T o
  let z := put A.lab (0,0)
  let d := A.actual.step (true,(1,0)) (put A.lab (1,0))
  let mut merged := false
  let mut dark := true
  for i in [:n] do
    for j in [:n] do
      let x := Nat.repeat T i o
      let y := Nat.repeat T j o
      if T x == T y && x != y then merged := true
      if A.actual.read (i,j) d != A.actual.read (i,j) z then dark := false
  unless dark == !merged do throw (IO.userError "one-step diagnosis disagrees with orbit")
  return dark

def main : IO Unit := do
  let mut cases := 0
  let mut passed := 0
  for n in [1,2,3,4] do
    for table in [:n^n] do
      let T (x : Nat) := (table / n^x) % n
      for o in [:n] do
        cases := cases+1
        if ← checkClock n T o then passed := passed+1
  IO.println s!"{cases} pointed clocks, {passed} pass cancellation, {cases-passed} have a merger"
  let bank := dual (by decide : 1 < 2)
  let mut runs := 0
  for n in [:9] do
    for x in List.finRange (bank.h * 2^n) do
      let input := bank.initial n x
      let output := ResetCircuit.run 0 Int.sub move input
      let result := bank.final n (bank.read n output)
      unless output false == 0 && output true == input false &&
          output false == result false && output true == result true do
        throw (IO.userError "lost a hidden distinction")
      if x.val != 0 && input false == bank.final n (bank.read n input) false then
        throw (IO.userError "idle machine accepted as reset")
      runs := runs+1
  IO.println s!"{runs} reset trials, hidden data recovered, idle control rejected for nonzero data"
