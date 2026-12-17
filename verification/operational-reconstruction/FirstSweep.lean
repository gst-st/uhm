import ActicaProduction
import ActicaHeight
set_option autoImplicit false

/-! Check the evaluation and production ports, then vary the binary
operation independently of the infinite models. -/
namespace UHM.FirstSweep
open OperationalNetwork.Inquiry
open Threshold Point
open FirstSource ActicaProduction

def check (p : Bool) (label : String) : IO Unit :=
  unless p do throw (IO.userError label)

def ports : IO Unit := do
  let mut pairs := 0
  let mut orbits := 0
  let mut differences := 0
  for u in [:9] do
    let k := Int.ofNat u - 4
    for v in [:19] do
      let i := Int.ofNat v - 9
      let x := cell i
      for w in [:19] do
        let j := Int.ofNat w - 9
        let b := cell j
        let expected := cell (if i - j < k then i+1 else i)
        check ((plant k).ev b x == some expected) "evaluation"
        check ((plant k).prod x b 0 == none) "resource"
        check ((plant k).prod x b 1 == some expected) "production"
        let changed := (model 0).act b x != (model 1).act b x
        check (changed == (i == j)) "off diagonal"
        check ((Iteration.refusal j x != Iteration.refusal j (cell (i-1))) == (i == j)) "edge"
        pairs := pairs + 1
      let mut y := x
      for t in [:17] do
        let pos := i + (if k > 0 then Int.ofNat t else 0)
        check (y == cell pos) "trajectory"
        let earlier := (plant k).obs y
        let some z := ActicaProduction.next k y | throw (IO.userError "missing successor")
        if earlier != (plant k).obs z then differences := differences + 1
        check ((plant k).sem y == (plant k).sem z) "organization"
        y := z
        orbits := orbits + 1
    for x in [low,high] do
      check (ActicaProduction.next k x == some x) "boundary"
  IO.println s!"{pairs} pairs, {orbits} production steps, {differences} changes, 18 boundaries"

def tables : IO Unit := do
  let mut square := 0
  let mut outside := 0
  let mut without := 0
  let mut downward := 0
  for table in [:3^9] do
    let m := fun (b x : Nat) => table / (3^(3*b+x)) % 3
    for b in [:3] do
      let y := m b b
      let ordered := m b 0 ≤ m b 1 && m b 1 ≤ m b 2
      for x in [:3] do
        let p := m b x
        let q := m b p
        if p != q then
          if m y x == q then
            check (y != b) "local square"
            square := square + 1
          else if y != b then without := without + 1
        if ordered && x ≤ b && (b < p || b < q) then
          check (b < y) "interval"
          outside := outside + 1
        if !ordered && x ≤ b && (b < p || b < q) && y ≤ b then
          downward := downward + 1
  check (square > 0 && outside > 0 && without > 0 && downward > 0) "empty controls"
  IO.println s!"19683 tables × 9 preparations, square {square}, escape {outside}, change without square {without}, unordered counterexamples {downward}"

#eval ports
#eval tables
end UHM.FirstSweep
