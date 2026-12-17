import ActionTime
set_option autoImplicit false

/-! Compare the constructive procedures with assignments of values to
points. Include silent commands, unreachable pairs and multiple roots.
No distance or phase is supplied to the assignment search. -/
namespace UHM.OriginsSweep
open OperationalNetwork.ActionTime

abbrev P := Fin 3
def points : List P := [0,1,2]
def source (mask : Nat) : Source P :=
  fun i => points.filter (fun j => mask.testBit (3*i.val+j.val))

def maps (count : Nat) : List (P → Nat) :=
  (List.range count).flatMap fun a =>
  (List.range count).flatMap fun b =>
  (List.range count).map fun c i => if i = 0 then a else if i = 1 then b else c

def edges (s : Source P) (test : P → P → Bool) :=
  points.all fun i => (s i).all fun j => i == j || test i j

-- A root reaches every vertex in at most two effective steps.
-- For exact time, translating the root to zero then bounds values by two.
def clockSearch (s : Source P) (p : Nat) :=
  (maps (if p == 0 then 3 else p)).any fun f =>
    edges s fun i j => (f i + 1) % p == f j % p

def main : IO Unit := do
  let mut clocks := 0
  let mut balls := 0
  for mask in List.range 512 do
    let s := source mask
    -- A capped separator at k + 1 for k ≤ 2 takes values in 0..3.
    let potentials := (maps 4).filter fun f => edges s fun i j => decide (f j ≤ f i + 1)
    for x in points do
      for y in points do
        for k in List.range 3 do
          let agree := potentials.all fun f => decide (f y ≤ f x + k)
          unless within s x y k == agree do
            throw <| IO.userError s!"ball: {mask} {x} {y} {k}"
          balls := balls + 1
      if h : ∀ y : P, within s x y 2 = true then
        let cover : Cover s x := ⟨fun _ => 2, fun y => (withinIff s).mp (h y)⟩
        let d := modulus s cover points
        for p in List.range 5 do
          unless (d % p == 0) == clockSearch s p do
            throw <| IO.userError s!"clock: {mask} {x} {p} {d}"
          clocks := clocks + 1
  IO.println s!"512 sources, {balls} directed balls, {clocks} rooted clock tests matched"

#eval main
end UHM.OriginsSweep
