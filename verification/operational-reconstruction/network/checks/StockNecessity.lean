import ActicaStockReconstruction
import ActicaStockWitness
set_option autoImplicit false

namespace StockTrial
open UHM UHM.TransferForest StockScale StockPool StockReturn StockWitness

/-- All nine ordered pairs, including loops. Each cell starts with three
units so all 512 binary tables can be paid before any receipt. -/
def flag (n i j : Nat) := n.testBit (3*i+j)

def endpoints (f : Nat) : Nat := Id.run do
  let mut result := 0
  for i in [:3] do
    let mut value := 3
    for j in [:3] do
      if flag f i j then value := value - 1
      if flag f j i then value := value + 1
    result := 7 * result + value
  return result

def layouts : IO Unit := do
  let endStates := (List.range 512).map endpoints
  let mut unique := 0
  let mut pairs := 0
  for h in [:512] do
    let mut seen : Std.HashSet (Nat × Nat) := {}
    let mut clash := false
    for b in endStates, f in [:512] do
      let key := (f &&& (511 - h), b)
      if seen.contains key then clash := true
      seen := seen.insert key
      pairs := pairs + 1
    let ok := forest (d := 3) (fun i j => flag h i.val j.val)
    unless ok == !clash do throw (IO.userError s!"sensor test disagrees at {h}")
    if ok then unique := unique + 1
  IO.println s!"{pairs} table/layout pairs, {unique} unambiguous layouts"

/-- Condition on the end readings first. Open only 0 → 1 before
predicting the other two. Enumerate even the failed endpoint tests. -/
def triangle : IO Unit := do
  let mut compatible := 0
  for a in [:2] do
    for b in [:2] do
      for c in [:2] do
        if (1-a+c,1-b+a,1-c+b) == (1,1,1) then
          compatible := compatible + 1
          unless a == b && a == c do throw (IO.userError "withheld channel disagreement")
  unless compatible == 2 do throw (IO.userError "missing stationary or moving branch")
  IO.println s!"{compatible} compatible triangular transfers, both withheld predictions correct"

theorem ones : Generates (1:Nat) := by
  refine ⟨by decide, fun x => ⟨x,?_⟩⟩
  induction x with
  | zero => rfl
  | succ n ih => rw [copies,← ih,Nat.add_comm]

def controls : IO Unit := do
  for n in [:65] do
    let v := (StockEncoding.count 1 ones n).val
    unless v == n do throw (IO.userError "stock code drift")
    let w := List.replicate n false
    unless spent oneWay w false 0 == n && made oneWay w false 0 == 0 do
      throw (IO.userError "one-way debt hidden")
    for i in List.finRange 2 do
      let p := shuttle (n+1)
      let x := MathFoundations.Autogeny.ActionObservation.run (lab p) w false
      unless spent p w false i + position (n+1) x i ==
          position (n+1) false i + made p w false i do throw (IO.userError "balance failed")
    let left := ExistenceLaw.state material (false,false) n
    let right := ExistenceLaw.state material (false,true) n
    unless (List.finRange 4).all (fun i => inventory left i == inventory right i) &&
        circulation.send left left 2 3 != circulation.send right right 2 3 do
      throw (IO.userError "lost the hidden circulation")
  let p := StockReconstruction.merger
  unless MathFoundations.Autogeny.ActionObservation.run (lab p) [true] false ==
      MathFoundations.Autogeny.ActionObservation.run (lab p) [false] false &&
      spent p [true] false 0 != spent p [false] false 0 do
    throw (IO.userError "residual at a non-returning merger disappeared")
  IO.println "65 amounts and durations, divergent residuals and hidden circulation checked"

end StockTrial

def main : IO Unit := do
  StockTrial.layouts
  StockTrial.triangle
  StockTrial.controls
