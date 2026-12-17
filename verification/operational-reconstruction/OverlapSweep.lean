import PhaseComposition
set_option autoImplicit false

/-! Independent check of the wiring criterion. Use bit masks for actual
configurations and enumerate arbitrary joint readings, including
nonlinear ones. The empty configuration never changes, so fix it at zero. -/
namespace UHM.OverlapSweep
open OperationalNetwork.PhaseComposition OperationalNetwork.ActionCharge.Controls

abbrev Edge := Nat × Nat

def edgeList (n : Nat) : List Edge :=
  (List.range n).flatMap fun i => ((List.range n).filter (· != i)).map (i,·)

def evolve (m : Nat) (e : Edge) : Nat :=
  let a := (m.testBit e.1, m.testBit e.2)
  let b := cycle.run a
  let slots (x : Bool × Bool) :=
    x.1.toNat * 2^e.1 + x.2.toNat * 2^e.2
  m - slots a + slots b

def trials (n : Nat) (w : List Edge) : List (Nat × Nat) :=
  (List.range (2^n)).flatMap fun m =>
    ((w.map (evolve m)).filter (· != m)).map (m,·)

def test (t : List (Nat × Nat)) (value : Nat → Nat) :=
  t.all fun (a,b) => (value a + 1) % 3 == (value b) % 3

def admissible (w : List Edge) :=
  w.all fun e => w.all fun g => e.2 != g.1

def main : IO Unit := do
  let mut count := 0
  let mut allowed := 0
  for n in [3,4] do
    let es := edgeList n
    for mask in List.range (2 ^ es.length) do
      let w := (es.zipIdx.filter fun row => mask.testBit row.2).map Prod.fst
      let t := trials n w
      let know := admissible w
      let actual := test t (fun m => reading w ((List.range n).filter m.testBit))
      unless actual == know do
        throw <| IO.userError s!"construction disagrees for {w}"
      if n == 3 then
        let existsDial := (List.range (3 ^ (2^n - 1))).any fun code =>
          test t (fun m => if m == 0 then 0 else (code / 3^(m-1)) % 3)
        unless existsDial == know do
          throw <| IO.userError s!"exhaustive search disagrees for {w}"
      count := count + 1
      if know then allowed := allowed + 1
    IO.println s!"{n} sites, {count} wirings, {allowed} admit a three-phase reading (including idle)"
    count := 0
    allowed := 0

#eval main
end UHM.OverlapSweep
