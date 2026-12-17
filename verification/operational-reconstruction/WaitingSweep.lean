import ActicaActionRecord
import ActicaWaitingCycle
set_option autoImplicit false

/-! Compare two calculations. One grows paths of the issued commands
and pads dead ends. The other sees only reachability, the observation
partition and the presence of null commands in the initial fiber. -/
namespace UHM.WaitingSweep
open OperationalNetwork.Inquiry
open WaitingTrial
open ActionRecord (isSelf)
open Threshold Point

def requireOk (ok : Bool) (label : String) : IO Unit :=
  unless ok do throw (IO.userError label)

abbrev Graph := Nat → Nat → Bool

def members (nodes : List Nat) (g : Graph) (xs : List Nat) :=
  nodes.filter fun j => xs.any fun i => g i j

def close (nodes : List Nat) (g : Graph) (s : Nat) :=
  Nat.repeat (fun xs => members nodes (fun i j => i == j || g i j) xs) nodes.length [s]

def criterion : IO Unit := do
  let nodes := [0,1,2]
  let mut matched := 0
  let mut outside := 0
  let mut gap := 0
  let mut forced := 0
  for mask in [:512] do
    let g : Graph := fun i j => mask.testBit (3*i+j)
    let rows := nodes.map (close nodes g)
    let r : Graph := fun i j => rows[i]!.contains j
    let padded : Graph := fun i j => g i j || ((i == j) && !(nodes.any (g i)))
    for colors in [:8] do
      let same : Graph := fun i j => colors.testBit i == colors.testBit j
      let convex := nodes.all fun i => nodes.all fun j => nodes.all fun k =>
        !(r i j && r j k && same i k) || same i j
      let strict : Graph := fun i j => r i j && !(r j i) && same i j
      for s in nodes do
        let zone := nodes.filter fun j => r s j && same s j
        let live := zone.all fun i => nodes.any fun j => r i j && !(same i j)
        let thin := zone.all fun i => nodes.all fun j =>
          !(r i j && r j i && same i j) || i == j
        let proper := zone.all fun i => !(g i i)
        let mut raw := [s]
        let mut ranked := [s]
        for _ in [:3] do
          raw := members nodes (fun i j => padded i j && same i j) raw
          ranked := members nodes strict ranked
          let predicted := live && thin && proper && ranked.isEmpty
          requireOk (!predicted || raw.isEmpty) "unsound deadline"
          if convex then
            requireOk (predicted == raw.isEmpty) "missing deadline"
            matched := matched + 1
            if predicted then forced := forced + 1
          else
            outside := outside + 1
            if raw.isEmpty && !predicted then gap := gap + 1
  requireOk (matched + outside == 512*8*3*3 && forced > 0 && gap > 0) "empty graph test"
  IO.println s!"convex {matched} ({forced} forced), nonconvex {outside} ({gap} missed)"

def display (b i : Nat) : Bool := (machine b).obs i
def emit (b : Nat) (a : Option Nat) (i : Nat) : Option Nat := (machine b).ev a i
def produce (b i : Nat) (a : Option Nat) (r : Nat) : Option Nat := (machine b).prod i a r

def instruments : IO Unit := do
  let mut tests := 0
  let mut histories := 0
  for b in [:16] do
    for i in [:17] do
      let raw := display b i
      requireOk (raw == Iteration.refusal (↑b+1) (cell i)) "sensor"
      let names := none :: (List.range 17).map some
      for a in names do
        let some j := produce b i a 1 | throw (IO.userError "lost command")
        let expected := (FirstSource.model 1).act (address a) (cell i)
        requireOk (cell j == (expected : Point)) "wrong action"
        requireOk (emit b a i == some j) "evaluation"
        requireOk (produce b i a 0 == none) "empty resource"
        tests := tests + 1
    for mask in [:256] do
      let mut x := 0
      let mut marked := false
      for i in [:8] do
        let cmd := if mask.testBit i then some x else some (x+1)
        let some y := produce b x cmd 1 | throw (IO.userError "missing output")
        marked := marked || isSelf x cmd y
        requireOk (y == i+1 && marked == (mask % 2^(i+1) != 0)) "record"
        x := y
      histories := histories + 1
  IO.println s!"production port {tests}, eight-command records {histories}"

#eval criterion
#eval instruments
end UHM.WaitingSweep
