import ActicaInquirySelection
set_option autoImplicit false

/-! Exhaustive controls. Compare the nested iteration against a separate
enumeration of policies and reachable cycles on a two-mode graph. -/
namespace UHM.InquiryLawSweep
open OperationalNetwork.Inquiry
open InquirySource Phase

def requireTest (ok : Bool) (msg : String) : IO Unit :=
  unless ok do throw (IO.userError msg)

def bits := [false,true]
def kind (n : Nat) (x a y : Bool) :=
  (n / 4^(4*x.toNat + 2*a.toNat + y.toNat)) % 4

def build (n : Nat) : Arena Bool Bool where
  modes := bits
  full := by intro x; cases x <;> decide
  menu _ := bits
  replies x a := bits.filter fun y => kind n x a y != 0
  keeps x a y := kind n x a y != 3
  splits x a y := kind n x a y == 2

/-- A bad path reaches an empty menu, a destructive reply, a quiet
self-loop or a quiet two-cycle. No other simple cycle is possible. -/
def cycleFree (n : Nat) (choose : Bool → Bool) (start : Bool) : Bool :=
  let tag := fun x y => kind n x (choose x) y
  bits.all fun x =>
    (x != start && tag start x == 0) ||
    (bits.any (fun y => tag x y != 0) &&
     bits.all (fun y => tag x y != 3 && !(tag x y == 1 && tag y x == 1)))

def compare : IO Unit := do
  let mut good := 0
  for n in [:4^8] do
    let g := build n
    let win := g.selected
    let a0 := g.ask false
    let a1 := g.ask true
    let policy := fun x : Bool => (if x then a1 else a0).getD false
    for start in bits do
      let witness := bits.any fun a => bits.any fun b =>
        cycleFree n (fun x => if x then b else a) start
      requireTest (win start == witness) s!"region {n}/{start}"
      if win start then
        requireTest ((if start then a1 else a0).isSome && cycleFree n policy start) s!"policy {n}/{start}"
        good := good + 1
      else
        for a in bits do
          let y := g.answer start a
          if !(g.replies start a).isEmpty then
            requireTest (kind n start a y != 0 && (kind n start a y == 3 ||
              (!win y && g.reserve y ≤ g.reserve start &&
                (kind n start a y != 2 || g.reserve y < g.reserve start)))) s!"answer {n}/{start}"
  IO.println s!"65536 graphs, 131072 starts, {good} winning"

def instrument : IO Unit := do
  let table := arena.modes.map fun x => (x,arena.ask x)
  for w in [:21] do
    let mut t := seed resting w
    let mut u := seed resting w
    for i in [:21] do
      let first := t.2.2.stored
      let second := u.2.2.stored
      requireTest (first == min (i/2) w) s!"reset policy {i}/{w}"
      requireTest (second == min 1 (min i w)) s!"immediate policy {i}/{w}"
      requireTest (Self.read true i w == first) s!"linked self-action {i}/{w}"
      requireTest (Self.read false i w == second) s!"unlinked self-action {i}/{w}"
      let some (some a) := table.lookup t.2.2.phase
        | throw (IO.userError "no selected command")
      t := fire a t
      u := fire true u
  IO.println "882 controlled readings and 882 independent readings under self-action"

#eval compare
#eval instrument
end UHM.InquiryLawSweep
