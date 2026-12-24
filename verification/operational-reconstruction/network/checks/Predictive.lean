import ActicaPredictGate
import ActicaPredictFusion
set_option autoImplicit false

/-! Exhaust all directed three-site tables, including loops and coincident
input and read ports. Explore from blank, refine pairs by actual successors,
then search backwards through preimages of the initial response class.
The graph formula enters only at the final comparison. -/
namespace PredictiveCensus
open UHM.PredictWire

def sites := List.range 3
def encode (z : State Nat) : Nat :=
  sites.foldl (fun n i => n + (z i).toNat * 2^i) 0

def commands (g : Nat → Nat → Bool) : List (Cmd g) :=
  [.write false,.write true] ++ sites.flatMap fun i => sites.filterMap fun j =>
    if e : g i j then some (.copy i j e) else none

abbrev Move := Array Nat

def explore (g : Nat → Nat → Bool) (s : Nat) :
    List (Nat × List (Cmd g)) × List Move := Id.run do
  let cs := commands g
  let ts := cs.map fun a => ((List.range 8).map fun x =>
    encode (step g s a x.testBit)).toArray
  let mut found : List (Nat × List (Cmd g)) := [(0,[])]
  let mut front := found
  while !front.isEmpty do
    let mut next := []
    for (x,p) in front do
      for a in cs, t in ts do
        let y := t[x]!
        unless found.any (·.1 == y) do
          found := (y,p++[a]) :: found
          next := (y,p++[a]) :: next
    front := next
  return (found,ts)

def refinePairs (xs : List Nat) (ts : List Move) (d : Nat) : List (Nat × Nat) := Id.run do
  let mut eq := xs.flatMap fun x => xs.filterMap fun y =>
    if x.testBit d == y.testBit d then some (x,y) else none
  repeat
    let next := eq.filter fun (x,y) => ts.all fun t => eq.contains (t[x]!,t[y]!)
    if eq.length == next.length then return eq
    eq := next
  return eq

def resetDepth (xs : List Nat) (ts : List Move) (target : List Nat) : Option Nat := Id.run do
  let mut layer := [target]
  let mut seen := layer
  let mut n := 0
  while !layer.isEmpty do
    if layer.contains xs then return some n
    let mut next := []
    for ys in layer do
      for t in ts do
        let prev := xs.filter fun x => ys.contains t[x]!
        unless seen.contains prev do
          seen := prev :: seen
          next := prev :: next
    layer := next
    n := n+1
  return none

def check (mask s : Nat) : IO Nat := do
  let g := fun (i j : Nat) => mask.testBit (3*i+j)
  let (paths,ts) := explore g s
  let xs := paths.map Prod.fst
  for (x,p) in paths do
    let w := sweep g s blank p
    unless w.length ≤ p.length && encode (fire g s 0 w x.testBit) == 0 do
      throw (IO.userError s!"sweep failed at {mask}/{s}/{x}")
  for d in sites do
    let eq := refinePairs xs ts d
    let answers := fun x => xs.filter fun y => eq.contains (x,y)
    let count := (xs.map answers).eraseDups.length
    let length := resetDepth xs ts (answers 0)
    let core := sites.filter (active g s d sites)
    unless count == 2 ^ core.length && length == some core.length &&
        xs.all (fun x => xs.all fun y => eq.contains (x,y) ==
          core.all fun i => x.testBit i == y.testBit i) do
      throw (IO.userError s!"graph {mask}, ports {s}/{d}, core {core}, count {count}, reset {length}")
  return xs.length

open UHM.PredictPair in
def checkPair (i j : Nat) : IO Unit := do
  let t := max i j
  let z := UHM.ExistenceLaw.state source (i,j) t
  let agree := i % 2 == j % 2
  unless together z == agree do
    throw (IO.userError s!"contact failed at {i}/{j}")
  -- Test a shared displacement before letting self-application resume.
  for b in [false,true] do
    let v := act (sender b) z
    unless read v == (1 - z.1 % 2,agree) && read (act v v) == read z do
      throw (IO.userError s!"response failed at {i}/{j}/{b}")

end PredictiveCensus

def main : IO Unit := do
  let mut n := 0
  let mut r := 0
  for m in [:512] do
    for s in PredictiveCensus.sites do
      r := r + (← PredictiveCensus.check m s)
      n := n + 3
  IO.println s!"Predictive: {n} networks with ports, {r} reachable preparations swept"
  let mut pairs := 0
  for i in [:32] do
    for j in [:32] do
      PredictiveCensus.checkPair i j
      pairs := pairs+1
  IO.println s!"Predictive: {pairs} reflecting pairs and both interventions"
