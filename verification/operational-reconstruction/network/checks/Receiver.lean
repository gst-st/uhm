import ActicaReceiverOverlap
import ActicaReceiverBirth
import ActicaReceiverRights
set_option autoImplicit false

/-! Finite controls on the executable transfer, birth and draw operations.
The reachable cuts come from actual one-way moves. Compute additive
generation separately, before comparing output sets and orientations. -/
namespace ReceiverChecks
open UHM

def words {A : Type} (alphabet : List A) : Nat → List (List A)
  | 0 => [[]]
  | n+1 => [] :: (alphabet.flatMap fun a => (words alphabet n).map (a :: ·))

def generated (menu : List Nat) (cap : Nat) : List Nat := Id.run do
  let mut values := [0]
  for k in [1:cap+1] do
    if menu.any (fun d => d ≤ k && values.contains (k-d)) then values := k::values
  return values

def transfers (menu : List Nat) (total : Nat) : List Nat := Id.run do
  let mut seen := [0]
  for y in [:total+1] do
    if !seen.contains y then continue
    for d in menu do
      let t := DivisionAccess.act (false,d,total-y-d) (false,total-y,y)
      if !t.1 && !seen.contains t.2.2 then seen := t.2.2::seen
  return seen

/-- Enumerate each positive composition by the positions of the cuts. -/
def calibrations (menu : List Nat) (c : Nat) : List (List Nat) := Id.run do
  let mut ws := []
  for mask in [:2^(c-1)] do
    let mut prev := 0
    let mut w := []
    for i in [1:c+1] do
      if i == c || mask.testBit (i-1) then
        w := (i-prev)::w
        prev := i
    if w.all menu.contains then ws := w::ws
  return ws

def signals : IO Unit := do
  let mut accessible := 0
  let mut singles := 0
  let mut both := 0
  let mut sparse := 0
  let mut pairs := 0
  let mut overlaps := 0
  let mut releases := 0
  for mask in [:64] do
    let menu := ((List.range 6).map (·+1)).filter fun u => mask.testBit (u-1)
    let sums := generated menu 14
    let mut seen : List (Nat × List Nat) := []
    for c in [1:8] do
      let ws := calibrations menu c
      let ys := transfers menu (2*c)
      unless ys.mergeSort (· ≥ ·) == sums.filter (· ≤ 2*c) &&
          (!ws.isEmpty) == sums.contains c do
        throw <| IO.userError s!"transfer or calibration {menu} {c}"
      if ws.isEmpty then continue
      accessible := accessible + 1
      let mut outputs := []
      let mut complete := false
      for w in ws do
        let mut receipts : List (Nat × Nat) := []
        for y in ys do
          let x := 2*c-y
          let some z := DivisionDevice.release DivisionDevice.natural w x y
            | throw <| IO.userError s!"missing release {menu} {w} {x} {y}"
          unless z == (if x == y then 2*c else max x y) do
            throw <| IO.userError s!"incorrect release {menu} {w} {x} {y} {z}"
          receipts := (y,z)::receipts
          if !outputs.contains z then outputs := z::outputs
          releases := releases + 1
        -- One and the same calibration word must work on both orientations.
        if (List.range c).all (fun r =>
            let z := 2*c-r
            receipts.contains (r,z) && receipts.contains (z,z)) then complete := true
      let singleton := outputs == [2*c]
      unless singleton == (sums.all fun u => u == 0 || u == c || u ≥ 2*c) do
        throw <| IO.userError s!"singleton {menu} {c} {outputs}"
      unless complete == (List.range c).all sums.contains do
        throw <| IO.userError s!"orientation {menu} {c} {outputs}"
      if singleton then singles := singles + 1
      if complete then both := both + 1
      if outputs.length < c then sparse := sparse + 1
      if menu == [2,3] && c == 2 then
        unless outputs.contains 3 && outputs.contains 4 && !complete do
          throw <| IO.userError "full output without both orientations"
      for (d,earlier) in seen do
        let meet := outputs.any earlier.contains
        unless meet == decide (c < 2*d) &&
            (!meet || (outputs.contains (2*d) && earlier.contains (2*d))) do
          throw <| IO.userError s!"overlap {menu} {d} {c} {earlier} {outputs}"
        pairs := pairs + 1
        if meet then overlaps := overlaps + 1
      seen := (c,outputs)::seen
  unless accessible == 344 && releases == 25443 && sparse == 35 && singles == 45 &&
      both == 224 && overlaps == 422 && pairs == 890 do
    throw <| IO.userError "unexpected calibration census"
  IO.println s!"64 menus, {accessible}/448 available calibrations, {releases} releases, {sparse} incomplete ranges, {singles} singletons, {both} with both orientations, {overlaps}/{pairs} overlapping pairs"

open ReceiverBirth NecessityBirth FreeLaw MathFoundations.Autogeny.ActionObservation

/-- Independent arithmetic reference for the unfolded reflecting ray. -/
def ray (n : Nat) (w : List Cmd) (broadcast i : Bool) : Nat := Id.run do
  let mut x := n
  for (address,bit) in w do
    if broadcast || address == i then
      x := if x == 0 || bit.toNat == x%2 then x+1 else x-1
  return x

def births : IO Unit := do
  let alphabet : List Cmd := [(false,false),(false,true),(true,false),(true,true)]
  let ws := words alphabet 4
  let mut trials := 0
  let mut probes := 0
  let mut different := 0
  for n in [:6] do
    let born : Option Slots := device.prodStep (initial n) (device.desc (initial n)) (2 : Nat)
    let some out := born
      | throw <| IO.userError s!"birth refused {n}"
    for c in [false,true] do
      let op := (lift (act c)).act
      unless out == filled n && op (embed (initial n)) (embed (initial n)) == embed out &&
          op (embed out) (embed out) == embed (filled (n+1)) do
        throw <| IO.userError s!"birth or self-application {c} {n}"
    for w in ws do
      let l := run (instrument false) w (embed out)
      let r := run (instrument true) w (embed out)
      for (c,z) in [(false,l),(true,r)] do
        let x := ray n w c false
        let y := ray n w c true
        unless z == embed (pair x y) do
          throw <| IO.userError s!"registers {c} {n} {w}"
        for (i,value) in [(false,x),(true,y)] do
          unless (instrument c).read (i,0) z == some (value%2 == 1) &&
              (instrument c).read (i,1) z == some (value == 0) do
            throw <| IO.userError s!"readout {c} {n} {w} {i}"
      if let [a] := w then
        for k in List.finRange 2 do
          unless (instrument false).read (a.1,k) l == (instrument true).read (a.1,k) r do
            throw <| IO.userError s!"addressed place {n} {a}"
        unless (instrument false).read (!a.1,0) l != (instrument true).read (!a.1,0) r do
          throw <| IO.userError s!"unaddressed place {n} {a}"
        probes := probes + 1
      if l != r then different := different + 1
      trials := trials + 1
  unless trials == 2046 && different == 1770 && probes == 24 do
    throw <| IO.userError "unexpected paired history census"
  IO.println s!"6 births, {trials} paired histories, {different} differing endpoints, {probes} single-command probes"

/-- Enumerate successors of the actual pool relation. Each authorized
draw leaves at most the current stock, so the search is exhaustive. -/
local instance (x t y : Nat) : Decidable (ReceiverRights.pool.draw x t y) := by
  change Decidable (x = (t+y)+0)
  infer_instance

def payouts : IO Unit := do
  let mut orders := 0
  let mut overbooked := 0
  for w in words (List.range 5) 4 do
    for b in [:17] do
      let mut stock := some b
      for t in w do
        let some x := stock | break
        let ys := (List.range (x+1)).filter fun y => decide (ReceiverRights.pool.draw x t y)
        unless ys.length ≤ 1 do throw <| IO.userError s!"ambiguous remainder {x} {t}"
        stock := ys.head?
      unless stock == (if w.sum ≤ b then some (b-w.sum) else none) do
        throw <| IO.userError s!"joint budget {b} {w} {stock}"
      if stock.isNone && w.all (· ≤ b) then overbooked := overbooked + 1
      orders := orders + 1
  unless orders == 13277 && overbooked == 3234 do
    throw <| IO.userError "unexpected joint budget census"
  IO.println s!"{orders} ordered budget tests, {overbooked} failures despite all singleton claims fitting"

end ReceiverChecks

def main : IO Unit := do
  ReceiverChecks.signals
  ReceiverChecks.births
  ReceiverChecks.payouts
