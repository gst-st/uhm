import ActicaWitness
import ActicaQuestions
import ActicaFusion
set_option autoImplicit false

/-! Independent finite comparison. Generate the partitions before inspecting
either multiplication table, then test left stability on the raw labels. -/
namespace UHM.ActicaSweep
open OperationalNetwork.Actica
open OperationalNetwork.EchoGroup (A)

/-- Restricted growth strings name blocks by first occurrence. With k
blocks already present, only label k can start a new one. -/
def partitions : Nat → Nat → List (List Nat)
  | 0, _ => [[]]
  | n + 1, k => (List.range (k + 1)).flatMap fun i =>
    (partitions n (max k (i + 1))).map (i :: ·)

/-- A partition is determined by all ordered collisions of distinct inputs. -/
abbrev Collisions := List (A × A)

def collisions {B : Type} [BEq B] (rows : List (A × B)) : Collisions :=
  rows.flatMap fun (x,u) => rows.filterMap fun (y,v) =>
    if x != y && u == v then some (x,y) else none

def stable (K : Arena A) (r : Collisions) : Bool :=
  r.all fun (x,y) => K.names.all fun a =>
    let u := K.mul a x
    let v := K.mul a y
    u == v || r.contains (u,v)

def recover (r s : Collisions) : Bool :=
  r.all fun p => !s.contains p

def checkModel (name : String) (K : Arena A) (V : View K (Fin 4))
    (expectedLosses expectedPairs expectedBits expectedPoints : Nat) : IO Unit := do
  let xs := K.names
  unless xs.length == 8 && xs.eraseDups.length == 8 do
    throw <| IO.userError s!"{name} needs eight distinct states"
  let all := (partitions xs.length 0).map fun p => (p, collisions (xs.zip p))
  unless all.length == 4140 && all.all (fun (p,_) => p.length == xs.length) &&
      (Std.HashSet.ofList (all.map Prod.snd)).size == 4140 do
    throw <| IO.userError s!"{name} partition enumeration failed"
  let kept := all.filter fun (_,r) => stable K r
  let losses := (kept.map Prod.snd).filter fun r => !r.isEmpty
  let pairs := losses.foldl (fun n r => n + losses.countP (recover r)) 0
  unless losses.length == expectedLosses && pairs == expectedPairs do
    throw <| IO.userError s!"{name} found {losses.length} losses and {pairs} ordered repairs"

  -- A one- or two-block partition gives precisely two complementary bits.
  let binary := (kept.filter fun (p,_) => p.all (· < 2)).map Prod.snd
  let bits := K.questions.map fun f => collisions (xs.map fun x => (x,f x))
  let codes := xs.map K.code
  let points := codes.eraseDups.length
  unless bits.length == expectedBits && points == expectedPoints &&
      bits.length == 2 * binary.length && binary.all (fun r => bits.count r == 2) do
    throw <| IO.userError s!"{name} found {bits.length} stable bits and {points} code points"
  let joint := collisions (xs.zip codes)
  unless xs.all (fun x => xs.all fun y => x == y ||
      joint.contains (x,y) == binary.all (fun s => s.contains (x,y))) do
    throw <| IO.userError s!"{name} code disagrees with the binary partitions"

  -- Compare the short tests on the original four-port view in both cases.
  let view := collisions (xs.map fun x => (x,V.atPort x))
  let finest := losses.all fun r => view.all r.contains
  let repairs := losses.filter (recover view)
  let result := decideLoss K V
  let split := splitTest K V
  unless losses.contains view && result == finest && result == (pairs == 0) &&
      split.isNone == repairs.isEmpty && split.isNone == result do
    throw <| IO.userError s!"{name} short tests disagree with exhaustive search"
  if let some a := split then
    let blend := xs.map fun x => (x,K.mul x a)
    unless repairs.contains blend do
      throw <| IO.userError s!"{name} split witness does not repair the view"
  IO.println s!"{name}: {all.length} partitions, {losses.length} stable losses, {pairs} ordered recovering pairs, {bits.length} stable bits, {points} code points, decideLoss={result}, splitTest={repr split}"

def check : IO Unit := do
  checkModel "G" Witness.G Witness.V 5 0 8 4
  checkModel "H" Witness.H Witness.U 15 98 16 8

#eval check
end UHM.ActicaSweep
