import ActicaDivisionDevice
import ActicaDivisionSource
import ActicaDivisionCycle
set_option autoImplicit false

/-! Finite controls using the actual two-account action. Enumerate all
positive compositions of the equal-share probe, physically undo each
successful prefix and compare with the independently computed range.
Also exhaust reserve trajectories in an open stream and contrast them
with a closed autonomous cycle using the same signal levels. -/
namespace DivisionChecks
open UHM

abbrev State := Bool × Nat × Nat

def probe (w : List Nat) (x : Nat) : Bool × Bool := Id.run do
  let mut state : State := (false,x,0)
  let mut paid : List Nat := []
  for u in w do
    let step := DivisionAccess.act (false,u,state.2.1-u) state
    if step.1 then break
    paid := u :: paid
    state := step
  for u in paid do
    state := DivisionAccess.act (true,u,state.2.2-u) state
  return (paid.length == w.length,state == (false,x,0))

def cuts (c flags : Nat) : List Nat := Id.run do
  let mut w := []
  let mut prev := 0
  for i in [1:c+1] do
    if i == c || flags.testBit (i-1) then
      w := (i-prev)::w
      prev := i
  return w

def available (b : Nat) (back : Bool) : List Nat := Id.run do
  let mut seen := [0]
  for _ in [:b] do
    for y in seen do
      for u in [2,3] do
        for reverse in [false,true] do
          if reverse && !back then continue
          let payer := if reverse then y else b-y
          let z := DivisionAccess.act (reverse,u,payer-u) (false,b-y,y)
          if !z.1 && !seen.contains z.2.2 then seen := z.2.2 :: seen
  return seen

def deliveries (a z : Nat) (stock : List Nat) : List Nat :=
  (stock.flatMap fun r => ((List.range a).map (· + (a+1))).filterMap fun y =>
    if y ≤ z+r then some (z+r-y) else none).eraseDups

end DivisionChecks
open DivisionChecks UHM

def main : IO Unit := do
  let mut words := 0
  let mut splits := 0
  let mut budgets := 0
  let mut cycles := 0
  for c in [1:10] do
    let ws := (List.range (2^(c-1))).map (cuts c)
    unless ws.eraseDups.length == ws.length do throw <| IO.userError "duplicate words"
    for w in ws do
      unless w.sum == c && w.all (· > 0) do throw <| IO.userError "bad probe"
      words := words + 1
      let mut records := []
      for x in [:2*c+1] do
        let y := 2*c-x
        let (l,k) := probe w x
        let (r,j) := probe w y
        unless k && j && (l || r) do throw <| IO.userError s!"rollback {x} {y} {w}"
        let z := if l && r then x+y else if l then x else y
        let d := DivisionDevice.natural
        unless DivisionDevice.test d w x 0 == some (l,x,0) &&
            DivisionDevice.test d w y 0 == some (r,y,0) &&
            DivisionDevice.release d w x y == some z do
          throw <| IO.userError s!"receiver {x} {y} {w}"
        unless z == (if x == y then 2*c else max x y) do
          throw <| IO.userError s!"signal {x} {y} {w}"
        if !records.contains z then records := z::records
        splits := splits + 1
      unless records.length == c && records.all (fun z => c < z && z ≤ c+c) do
        throw <| IO.userError s!"record coverage {c} {w}"
  for b in [:33] do
    for back in [false,true] do
      let ys := available b back
      unless (ys.length == b+1) == (b == 0 || (back && b ≥ 3)) do
        throw <| IO.userError s!"direction {b} {back} {ys}"
  for a in [1:9] do
    for r in [:11] do
      for z in [1:2*a+1] do
        let mut stock := [r]
        for n in [1:13] do
          stock := deliveries a z stock
          unless (!stock.isEmpty) == decide (n*(a+1) ≤ r+n*z) do
            throw <| IO.userError s!"reserve {a} {r} {z} {n}"
          budgets := budgets + 1
    for c in [1:a/2+1] do
      let mut x := DivisionCycle.start a
      for _ in [:16] do
        let y := DivisionCycle.act a c x x
        let t := DivisionCycle.act a c y y
        unless y.1+y.2 == a+a && x == t && y.1 < t.1 do
          throw <| IO.userError s!"amplification {a} {c}"
        x := t
        cycles := cycles + 1
  IO.println s!"Division: {words} distinct probe words, {splits} splits, 66 direction tests, {budgets} open batch tests, {cycles} closed cycles"
