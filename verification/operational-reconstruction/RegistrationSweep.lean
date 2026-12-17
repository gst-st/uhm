import ActicaEcho
import ActicaBirth
import BellForkSharp
set_option autoImplicit false

/-! Finite controls independent of the symbolic proofs. No observed
period, minimum catalogue or menu count is given to the transitions. -/
namespace UHM.RegistrationSweep
open OperationalNetwork Bell ActicaBell

def check (ok : Bool) (msg : String) : IO Unit :=
  unless ok do throw (IO.userError msg)

def bit (v i : Nat) : Bool := (v / 2^i) % 2 == 1

def machines : IO Unit := do
  let states := List.range 3
  let mut safe := 0
  for d in [:27] do
    let step := fun x => (d / 3^x) % 3
    for o in [:8] do
      let seq := fun x i => bit o (orbit step i x)
      -- Nine joint positions suffice for two three-state executions.
      let same := fun x y => Clock.block (seq x) 0 9 == Clock.block (seq y) 0 9
      let keep := states.all fun x => states.all fun y => !(same (step x) (step y)) || same x y
      let echo := states.all fun x => states.any fun i =>
        Clock.block (seq x) 0 3 == Clock.block (seq x) (i+1) 3
      check (keep == echo) "finite registration"
      if keep then safe := safe + 1
  check (safe > 0 && safe < 216) "empty comparison"
  IO.println s!"three-state unary machines=216 preserve={safe} erase={216-safe}"

def branches : IO Unit := do
  let mut tested := 0
  for v in [:1024] do
    for n in [1:6] do
      let seq := bit v
      let words := (List.range (11-n)).map fun i => Clock.block seq i n
      let initial := Clock.block seq 0 (n-1)
      if words.contains (false :: initial) && words.contains (true :: initial) then
        check (words.eraseDups.length > n) "finite cut"
        tested := tested + 1
  check (tested > 0) "no observed fork"
  for n in [:9] do
    for k in [:7] do
      let words := (List.range (n*k+1)).map fun i => Clock.block (Fork.pulses n k) i n
      check (words.eraseDups.length == n*k+1) "tightness"
  IO.println s!"binary tapes=1024 active forks={tested} sharp cases=63"

def privateCounter : IO Unit := do
  let seq := fun b => Registration.stream Unbounded.clock () Unbounded.output (Unbounded.start b)
  check (seq false 0 != seq true 0) "private bit"
  for n in [1:33] do
    let h := Clock.block (seq false) 1 n
    check (h == Clock.block (seq true) 1 n) "collision"
    for b in [true,false] do
      let want := Clock.block (seq b) 0 n
      let seen := (List.range (4*n+1)).any fun i => Clock.block (seq false) (i+1) n == want
      check seen "missing pulse"
  IO.println "merged counter: both starts replay depths 1..32"

def signedMenus : IO Unit := do
  let mut tested := 0
  for a in [:3] do
    for b in [:3] do
      for n in [:8] do
        for v in [:2^n] do
          let w := (List.range n).map (bit v)
          let plus := w.count true
          let z := (plus : Int) - (n-plus : Nat)
          let k := z.natAbs
          let menu := Growing.register a b w
          let expected := (List.range k).flatMap fun i =>
            (List.range k).flatMap fun j =>
              let cap := if (decide (i ≤ j)) == (decide (0 ≤ z)) then a else b
              (List.range cap).map fun c => (i,j,c)
          check (menu.length == expected.length && expected.all menu.contains) "signed addresses"
          check ((Growing.register a b (w ++ w.reverse.map Bool.not)).isEmpty) "undo"
          tested := tested + 1
  IO.println s!"signed executions={tested} with exact address and undo checks"

def subprograms : IO Unit := do
  let mut stable := 0
  let mut signed := 0
  for a in [:3] do
    for b in [:3] do
      let count := volume (Growing.count a b)
      for v in [:8] do
        let plan := (List.range 3).map fun i => (i,[bit v i])
        let bill := Support.expansion count plan
        for m in [:8] do
          let actions := ((List.range 3).filter (bit m)).map (bit v)
          check (Support.mass (bit m) bill == count actions) "subprogram count"
        let feasible := bill.all fun x => decide (0 ≤ x.2)
        let expected := (a+b == 0) || v == 0 || v == 7
        check (feasible == expected) "mixed signs"
        if feasible then stable := stable + 1 else signed := signed + 1
  let third := Support.retain 0 1 2 [([0,1,2],1)]
  check (Support.mass (fun _ => true) third == 1) "triple positive control"
  IO.println s!"three occurrences: stable={stable} signed only={signed} masks=576"

#eval subprograms
#eval machines
#eval branches
#eval privateCounter
#eval signedMenus
end UHM.RegistrationSweep
