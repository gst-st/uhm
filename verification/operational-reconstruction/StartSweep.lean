import ActicaWheel
import InquirySelfMotion
import InquiryResolution
import InquiryOrderTest
set_option autoImplicit false

/-! Independent enumeration of labelled tables. The program evaluates
addresses through Actica. No cycle order is supplied to the classifier. -/
namespace UHM.StartSweep
open OperationalNetwork.Inquiry
open UHM.InquirySource
open Wheel WheelSource

def requireOk (ok : Bool) (name : String) : IO Unit :=
  unless ok do throw (IO.userError name)

abbrev Edge := Nat × Nat
abbrev Table := List Edge

def arrangements (edges : Table) : Nat → List Table
  | 0 => [[]]
  | n+1 => edges.flatMap fun e => (arrangements (edges.erase e) n).map (e :: ·)

def law (edges : Table) (a x : Nat) :=
  let e := edges[a]!
  Routes.swap e.1 e.2 x

/-- Test connectivity by saturation and self-motion by trajectory.
For n>0 seeing n different points alone would allow a transient. -/
def measure (n : Nat) (op : Nat → Nat → Nat) : List Bool × Bool := Id.run do
  let xs := List.range n
  let f := Loom.eval op
  let d := Start.step op
  let mut reached := [0]
  let mut seen := []
  let mut z := 0
  for _ in xs do
    let mut expanded := reached
    for x in reached do
      for a in xs do
        let y := f a x
        if !expanded.contains y then expanded := y :: expanded
    reached := expanded
    if !seen.contains z then seen := z :: seen
    z := d z
  let still := xs.filter fun x => d x == x
  let closed := still.all fun a => still.all fun x => still.contains (f a x)
  return ([reached.length == n,(xs.map d).eraseDups.length == n,closed,d 0 != 0],
          seen.length == n && z == 0)

def inspect (n : Nat) (t : Table) := measure n (law t)

/-- Allow a second exchange away from the acting address. The graph
connects the two diagonal cycles, but neither cycle can escape. -/
def remote (a x : Nat) :=
  let y := law [(0,1),(1,2),(2,0),(3,4),(3,4)] a x
  if a == 0 then Routes.swap 2 3 y else
  if a == 4 then Routes.swap 0 1 y else y

def sample : IO Unit := do
  requireOk (measure 5 remote == ([true,true,true,true],false)) "locality control"
  for (n,total,count) in [(3,6,2),(4,360,6),(5,30240,24)] do
    let xs := List.range n
    let pool := xs.flatMap fun i => (xs.filter fun j => i < j).map (i,·)
    let tables := arrangements pool n
    requireOk (tables.length == total) "missing tables"
    let mut passed := 0
    for t in tables do
      let (tests,ring) := inspect n t
      if tests.head! then
        let op := law t
        let d := Start.step op
        let f := Loom.eval op
        let commute := xs.all fun a => xs.all fun x => d (f a x) == f a (d x)
        requireOk (commute == (xs.all fun x => d x == x)) "wrong order response"
      requireOk (tests.all id == ring) "criterion disagrees with traversal"
      if ring then passed := passed + 1
    requireOk (passed == count) "wrong number of complete traversals"
    IO.println s!"{passed} complete traversals among {total} tables of size {n}"
  -- Each row drops exactly one premise. The test address is 0.
  for (t,missing) in [
    ([(0,1),(1,2),(2,0),(3,4),(4,5),(5,3)],0),
    ([(0,2),(1,2),(0,1)],1),
    ([(0,1),(1,2),(2,0),(4,0),(3,1)],2),
    ([(1,2),(2,0),(0,1)],3)] do
    let (tests,ring) := inspect t.length t
    requireOk (!ring && tests == ((List.range 4).map fun i => i != missing)) "missing control"

def play {r : Bool} (x : Layer r) : IO Nat := do
  let mut z := x
  let mut wait := 35
  for n in [:35] do
    if z.val == entry r then wait := min wait n
    requireOk (Start.step (Start.shifted next) z == z) "silent relabelling moved"
    requireOk ((Start.step (Start.direct next) z).val == tick z.val) "wrong diagonal"
    z := Start.step (Start.direct next) z
    requireOk ((z == x) == (n == 34)) "wrong first return"
  requireOk (wait < 35) "failed to start"
  return wait

def layers : IO Unit := do
  requireOk (bodies.length == 128 && bodies.eraseDups.length == 128) "cube coverage"
  for r in [false,true] do
    let mut times := []
    for z in bodies do
      if h : load z = sector r then
        let t ← play (r := r) ⟨z,h⟩
        times := t :: times
      else
        requireOk ((List.range 35).all fun n => run n z != entry r) "spurious hit"
    requireOk (times.mergeSort == List.range 35) "latencies must occur once each"
  IO.println "128 raw inputs, two complete layers, delays 0..34, 70 silent controls"

/-- Compare observed successors with one intervened experiment.
A non-periodic modulus fails at the wrap-around of the physical orbit. -/
def resolution (r : Bool) : IO Unit := do
  let x : Layer r := ⟨entry r,calibrated r⟩
  let ids := List.range 35
  let phase := fun n => Nat.repeat (Start.step (Start.direct next)) n x
  let positions := ids.map phase
  let mut clocks := []
  let mut robust := []
  for d in [1:36] do
    let consistent := ids.all fun i => ids.all fun j =>
      i % d != j % d || (i+1) % 35 % d == (j+1) % 35 % d
    if !consistent then continue
    clocks := d :: clocks
    let mut respects := true
    for a in positions do
      let mut outputs := #[]
      for u in positions do
        let y := Loom.eval (Start.direct next) a u
        let other := Loom.eval (Start.shifted next) (prev a) u
        requireOk (y == other) "relabelled command mismatch"
        let index := positions.idxOf y
        requireOk (index < 35) "intervention escaped the layer"
        outputs := outputs.push (index % d)
      if !(ids.all fun i => ids.all fun j => i % d != j % d || outputs[i]! == outputs[j]!) then
        respects := false
    if respects then robust := d :: robust
  requireOk (clocks.reverse == [1,5,7,35] && robust.reverse == [1,35]) "wrong resolutions"
  IO.println s!"reference {r}, clocks {clocks.reverse}, all commands {robust.reverse}"

#eval resolution false
#eval resolution true
#eval sample
#eval layers
end UHM.StartSweep
