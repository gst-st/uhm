import ActicaSeedBoundary
import ActicaFormation
set_option autoImplicit false
open UHM ExistenceLaw SelfSupply StockWord SeedTest

/-- One quantum in one of three locations, or an empty system.
Enumerate every routing including losses, with no return from empty. -/
def dest (table : Nat) (i : Nat) := if i == 3 then 3 else (table / (4^i)) % 4
def register (i : Nat) (a : Fin 3) := if i == a.val then 1 else 0
def machine (table : Nat) : Source Nat 3 :=
  ⟨fun _ x => if x < 3 then dest table x else x,register⟩
def counters (table : Nat) : Meter 3 where
  move s i j := if dest table i == j.val then s i else 0
  leak s i := if dest table i == 3 then s i else 0

def census : IO Unit := do
  let mut kept := 0
  let mut trials := 0
  let mut newStarts := 0
  for code in [:64] do
    let p := machine code
    let m := counters code
    for x in [:4] do
      let mut path := #[]
      let mut i := x
      while !path.contains i do
        path := path.push i
        i := dest code i
      let cut := path.toList.idxOf i
      let period := path.size-cut
      let yes := decide (period > 1)
      unless start p x == cut && span p x == period && selects p x == yes do
        throw (IO.userError "first return disagrees with raw pointer walk")
      if yes then
        kept := kept + 1
        for z in [:4] do
          -- An independent pointer walk stops at entry or repetition.
          let mut seen := #[]
          let mut a := z
          while a != i && !seen.contains a do
            seen := seen.push a
            a := dest code a
          let got := Formation.admits p m x z
          unless got == (a == i) do
            throw (IO.userError "formation decision disagrees with independent orbit")
          trials := trials + 1
          if got && !(path.toList.drop cut).contains z then newStarts := newStarts + 1
      for a in List.finRange 3 do
        let amount := need p m x a
        unless lost p m x a == 0 && amount == register i a do
          throw (IO.userError "spurious recurring loss or wrong minimum")
        for b in List.finRange 3 do
          let expected := if (path.toList.drop cut).contains a.val && dest code a == b.val then 1 else 0
          unless routes p m x a b == expected do throw (IO.userError "incorrect recurrent edge")
  IO.println s!"64 closed routings, 256 starts, {kept} persistent"
  IO.println s!"{trials} formation tests, {newStarts} arrivals from outside the whole cycle"

def execute (w : List Contact) (x : Nat) : Option Nat := do
  let mut z := x
  for c in w do
    if z < c.take then return ← none
    z := z - c.take + c.give
  return z

def prices : IO Unit := do
  let mut cases := 0
  for code in [:9^4] do
    let w := (List.range 4).map fun i =>
      let z := (code / 9^i) % 9
      Contact.mk (z%3) (z/3)
    let a := summary w
    for x in [:9] do
      let got := execute w x
      let spec := if x < a.take then none else some (a.give + (x-a.take))
      unless got == spec do throw (IO.userError "word summary failed replay")
      cases := cases+1
  IO.println s!"6561 contact words, {cases} initial stock checks"

def perturb : IO Unit := do
  for l in [false,true] do
    let p := switch l
    let m := wiring l
    let stockMin := need p m full
    unless selects p full && (List.finRange 3).all (fun i => stockMin i == display reduced i) do
      throw (IO.userError "unperturbed experiment failed")
    let mut same := true
    for t in [:span p full] do
      let a := stock p full (start p full+t)
      let b := stock p reduced t
      for i in List.finRange 3 do
        for j in List.finRange 3 do
          if m.move a i j != m.move b i j then same := false
    unless same == !l && selects p reduced == same && Formation.admits p m full reduced == same &&
        !Formation.admits p m full full do
      throw (IO.userError "mistook a control condition for disposable stock")
    IO.println s!"key required: {l}, same program from minimum: {same}"
  let counter : Source Nat 1 := ⟨fun _ x => x-1,fun x _ => x⟩
  for n in [0,1,17,101] do
    unless start counter n == n && !(selects counter n) do throw (IO.userError "finite reserve admitted")

/-- On entry the third port pays a loss and transfers all remaining
stock to the first. The other two exchange their contents. A larger
successful launch can sustain a different mode from the reference. -/
def preparation (fee : Nat) : Source (Stock 3) 3 where
  read := id
  act _ s i := if i == 0 then s 1 + (s 2 - fee) else if i == 1 then s 0 else 0

def meters (fee : Nat) : Meter 3 where
  move s i j := if i == 2 then (if j == 0 then s 2 - fee else 0)
    else if i.val + j.val == 1 then s i else 0
  leak s i := if i == 2 then min fee (s 2) else 0

def startup : IO Unit := do
  let mut count := 0
  for fee in [:8] do
    let p := preparation fee
    let m := meters fee
    let target := register 0
    for q in [:16] do
      let seed := fun i => q * register 2 i
      unless selects p seed == decide (fee < q) &&
          Formation.admits p m target seed == (q == fee+1) do
        throw (IO.userError "confused survival with formation of a specific mode")
      let cost := StockCircuit.sum (need p m seed) + StockCircuit.sum (waste p m seed 0 (start p seed))
      unless cost == q && waste p m seed 0 (start p seed) 2 == min q fee do
        throw (IO.userError "transient loss missing from start-up balance")
      count := count + 1
  IO.println s!"{count} launch costs with depletion, exact entry and alternative active modes"

def main : IO Unit := do
  census
  prices
  perturb
  startup
