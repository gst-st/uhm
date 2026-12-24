import ActicaNecessityBirth
import ActicaNecessityMeeting
import ActicaNecessitySplit
import ActicaNecessityReturn
import ActicaNecessityRelative
set_option autoImplicit false

/-! Independent controls. Compare the actual child readings under every word,
run the two actuators directly and pack integer signals by exhaustive search
through the graph of conflicting physical outputs. -/
namespace NecessityChecks
open UHM UHM.NecessityBirth
open MathFoundations.Autogeny.ActionObservation

def report (m : Option Nat) (x : Nat) (w : List Bool) :=
  let y := run (child m) w (filled x)
  ((child m).read 0 y,(child m).read 1 y)

def trial (x y : Nat) (w : List Bool) : Bool :=
  let z := run PredictPair.lab w (x,y)
  let hit := PredictPair.together z
  let d := max x y - 1
  let net := (List.range (w.length+1)).any fun i =>
    let p := w.take i
    decide (d + p.count false ≤ p.count true)
  let expected := x == y || (x%2 == y%2 && net)
  let fastest := x == y || x%2 != y%2 || w.length > d ||
    hit == (w == List.replicate d true)
  hit == expected && fastest

def pack : List (List Nat) → Nat
  | [] => 0
  | r::rs => max (pack rs) (1 + pack (rs.filter fun t => !(t.any r.contains)))
termination_by l => l.length
decreasing_by
  · exact Nat.lt_succ_self _
  · apply Nat.lt_succ_of_le
    rw [List.length_unattach]
    apply Nat.le_trans (List.length_filter_le _ _)
    simp

def sizes (b u : Nat) : Nat × Nat :=
  let inputs := (List.range (b+1)).filter (· ≥ u)
  let parts := fun (x : Nat) => (List.range u).map (fun r => (x-r,r))
  (pack (inputs.map fun x => (parts x).map Prod.fst),
   pack (inputs.map fun x => (parts x).map fun v => v.1*(b+1)+v.2))

/-- Independent integer packing. Each nominal amount is even. Keep those
with a possible return to the reference band at no net gain. Reserve the
reference response itself and search all disjoint additional responses. -/
def relative (a b : Nat) :=
  let rem := fun (c : Nat) => (List.range (2*c+1)).filter fun z => 2*c-z < z
  let first := rem a
  let live := ((List.range (b/2+1)).map rem).filter fun r =>
    r.any (fun z => first.any (· ≤ z)) && !(r.any first.contains)
  1 + pack live

end NecessityChecks

open NecessityChecks UHM.AccessDecision

def main : IO Unit := do
  let mut reports := 0
  let mut meetings := 0
  let mut budgets := 0
  let mut returns := 0
  for k in [:9] do
    let mut differs := false
    for w in words [false,true] (k+3) do
      for x in [:k+7] do
        reports := reports + 1
        if report none x w != report (some k) x w then
          if w.length ≤ k+1 then throw <| IO.userError s!"early divergence {k} {x} {w}"
          if x == k+4 then differs := true
    unless differs do throw <| IO.userError s!"missing separation {k}"
  for w in words [false,true] 10 do
    for x in [:11] do
      for y in [:11] do
        meetings := meetings + 1
        unless trial x y w do throw <| IO.userError s!"contact {x} {y} {w}"
  for b in [:13] do
    for u in [1:b+2] do
      let found := sizes b u
      unless found == (b/u,b+1-u) do throw <| IO.userError s!"packing {b} {u} {found}"
      budgets := budgets + 1
  for b in [2:25] do
    for a in [1:b/2+1] do
      let found := relative a b
      unless a * 2^found ≤ b && b < a * 2^(found+1) do
        throw <| IO.userError s!"relative packing {a} {b} {found}"
      returns := returns + 1
  IO.println s!"Necessity: {reports} child comparisons, {meetings} contact trials, {budgets} budgets on both ports, {returns} reference returns"
