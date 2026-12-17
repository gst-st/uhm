import SignalAccess
import ComparisonCost
set_option autoImplicit false

/-! Regression tests only. Independent finite planning uses raw observations,
no use of Orbit, the learner, or the formula for the number of classes. -/
namespace PrivateSweep
open UHM UHM.EndogenousExamples UHM.OrderOrganization UHM.SafeLearning

abbrev X := Point 4
def f : X → Bool := agree step 0 1
def xs := (census 4).states
def outside := xs.filter f

/-- An output of false after a move identifies the disagreement line.
Check directly that the stop condition holds there before omitting it
from the finite game. -/
def readyNow (b : List X) : Bool :=
  xs.all fun u =>
    let outcomes := (b.filter (· != u)).map fun x => f (step u x)
    outcomes.all id || outcomes.all (!·)

def mask (b : List X) : Nat :=
  b.foldl (fun v x => v ||| (1 <<< (x.val - 3))) 0

def successors (b : List X) : List Nat :=
  (xs.filter fun u => !b.contains u).map fun u => mask ((b.map (step u)).filter f)

def runPlan : Plan X → X → Bool
  | .ready answer, x => xs.all fun u => u == x || answer u == f (step u x)
  | .probe u next, x => u != x && runPlan (next (f (step u x))) (step u x)

/-- Least fixed point of finite winning decision trees. A safe move
can only help if ALL its nonempty branches already admit a plan. -/
def game : IO Unit := do
  unless outside == (xs.filter fun x => x.val ≥ 3) && readyNow (xs.filter (!f ·)) do
    throw <| IO.userError "invalid lamp or unresolved negative branch"
  let size := 2 ^ outside.length
  let beliefs := (Array.range size).map fun i => outside.filter fun x => i.testBit (x.val - 3)
  let next := beliefs.map successors
  let mut win := beliefs.map readyNow
  let mut depth := 0
  for _ in [:size] do
    let more := (Array.range size).map fun i => win[i]! || next[i]!.any (fun j => win[j]!)
    if more == win then break
    win := more
    depth := depth + 1
  let mut solved := 0
  let mut two := 0
  let mut starts := 0
  for i in [:size] do
    let b := beliefs[i]!
    let full := outside.filter fun x => (OrbitCount.block (census 4) step [0,1,2] x).all b.contains
    let test := full.all fun x => full.all fun y => x == y || !f (step x y)
    if mask b != i || test != win[i]! then throw <| IO.userError s!"private game {i}"
    if test then
      solved := solved + 1
      if b.length == outside.length - 2 then
        two := two + 1
        let strategy := learn (census 4) step [0,1,2] b 0
        for x in b do
          unless runPlan strategy x do throw <| IO.userError s!"unsafe or wrong {i} {x.val}"
          starts := starts + 1
  let mut useful := 0
  let mut additive := 0
  -- All one-bit questions restricted to the 12 possible positions.
  for i in [:size] do
    let a := beliefs[i]!
    let b := outside.filter (!a.contains ·)
    let uniform := fun (w : List X) =>
      w.filter fun x => (OrbitCount.block (census 4) step [0,1,2] x).all w.contains
    let enough := win[i]! && win[mask b]!
    let ok := fun (s : List X) => s.all fun x => s.all fun y => x == y || !f (step x y)
    if enough != (ok (uniform a) && ok (uniform b)) then throw <| IO.userError "initial bit"
    if enough then useful := useful + 1
  for i in [:16] do
    let question := fun (x : X) => (List.range 4).foldl
      (fun b j => b ^^ (i.testBit j && (x.val + 1).testBit j)) false
    unless xs.all (fun u => xs.all (fun x => u == x ||
        (question (step u x) == (question u ^^ question x)))) do
      throw <| IO.userError "invalid signal"
    let enough := win[mask (outside.filter question)]! && win[mask (outside.filter (!question ·))]!
    if enough != ([0,1,2] : List X).any question then throw <| IO.userError "signal mismatch"
    if enough then additive := additive + 1
  IO.println s!"one reading: {useful}/{size} questions, {additive}/16 additive signals"
  IO.println s!"private game: {size} beliefs, {solved} won, depth {depth}, {two} winning pairs of exclusions, {starts} starts"

def rows (k : Nat) : IO Unit := do
  let c := census k
  let mut attempts := 0
  let mut needFlag := 0
  for x in c.states do
    for p in c.states do
      let row := ComparisonAccess.board step x p
      for u in c.states do
        let y := step u x
        for q in c.states do
          let actual := agree step p q y
          if SparseComparison.report step p u (y != x) row q != actual then
            throw <| IO.userError "report mismatch"
          let wrong := SparseComparison.stepRow step p u row q != actual
          if wrong != (p != q && u == x && agree step p q u) then
            throw <| IO.userError "refusal mismatch"
          if wrong then needFlag := needFlag + 1
          attempts := attempts + 1
  IO.println s!"N={c.states.length}, {attempts} row tests, {needFlag} unguarded errors"

def scheduleTest : IO Unit := do
  let c := census 4
  let commands := PrivateObservation.schedule c
  for x in xs do
    let samples := PrivateObservation.trace step f commands x
    if PrivateObservation.identify c step f samples != some x ||
        commands.foldl (fun y u => step u y) x != x then throw <| IO.userError "recovery failed"
  IO.println s!"single sensor: {commands.length} attempts, {xs.length} successful recoveries"

#eval game
#eval scheduleTest
#eval rows 2
#eval rows 3
#eval rows 4
#eval rows 5
end PrivateSweep
