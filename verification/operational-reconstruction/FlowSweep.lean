import ActicaBias
import BellRotor
import BellCapacity
set_option autoImplicit false

/-! Compare direct trajectories with the local criterion. Read the
menus before exposure and sum actual displays over a complete period. -/
namespace UHM.FlowSweep
open OperationalNetwork Bell Plane WordResponse ActicaBell Exposure

def check (ok : Bool) (what : String) : IO Unit :=
  unless ok do throw (IO.userError what)

def clocks : IO Unit := do
  let mut cycles := 0
  let cards := List.range 4
  for code in [:256] do
    let next := fun x : Nat => code / (4^x) % 4
    for start in [:4] do
      let run := fun t => Nat.rec (motive := fun _ => Nat) start (fun _ x => next x) t
      let hits := (List.range 8).all fun i =>
        cards.all fun x => (List.range 8).any fun j => run (i+j) == x
      let full := (List.range 8).all fun i => (Clock.block run i 4).mergeSort == cards
      check (full == hits) "clock criterion"
      if full then cycles := cycles + 1
  check (cycles == 24) "cycle count"
  IO.println s!"clocks=256 starts=1024 complete={cycles}"

def natSum : Phase.Accum Nat :=
  ⟨0,(· + ·),Nat.zero_add,Nat.add_zero,by intros; omega⟩

def phases : IO Unit := do
  let s := scan [0,1,2,3] 0
  for w in [:81] do
    let l := (List.range 4).map fun i => (i, w / (3^i) % 3)
    for mask in [:16] do
      let event := fun i => mask / (2^i) % 2 == 1
      let m := Phase.mass natSum s event l
      let visits := ((List.range 4).map m).sum
      let n := (List.range 4).countP event
      check (visits == n * (l.map Prod.snd).sum) "integrated event"
      if (List.range 4).all fun t => m t == m 0 then
        check (4 * m 0 == visits) "stable event"
  check (Phase.mass natSum s (· == 0) [(0,1)] 0 != Phase.mass natSum s (· == 0) [(0,1)] 1)
    "phase sensitivity"
  IO.println "phase laws=81 events=16"

def menu (i j : Bool) : Counts :=
  let x := Bias.a i
  let y := Bias.b j
  ⟨Marks.capacity (x.up ++ y.up),Marks.capacity (x.up ++ y.down),
    Marks.capacity (x.down ++ y.up),Marks.capacity (x.down ++ y.down),
    Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _⟩

def displays : IO Unit := do
  for k in [:2] do
    let d := if k == 0 then 12 else 52
    let n := if k == 0 then 32 else 192
    for offset in [:d] do
      let c : Box := fun i j => cycle (menu i j) k offset
      for i in [true,false] do
        for j in [true,false] do
          check ((schedule (menu i j) k).length == d && (c i j).size == d &&
            (c i j).left * 2 == d && (c i j).right * 2 == d) "display margins"
      check (score c == n) "observed CHSH"
    IO.println s!"dwell power={k} phases={d} score={n}/{d}"

def saturation : IO Unit := do
  let x : List V := [(1,0)]
  let u : List V := [(-1,0)]
  for cap in [:17] do
    let q := fun w => (min (Marks.capacity w) cap : Nat)
    let read := fun w => (q w : Int)
    for n in [:10] do
      let a := (q (Drift.train x n) : Int)
      let loss := Capacity.loss read x u
      let weighted := ((List.range n).map fun i => ((n-i-1 : Nat) : Int) * loss i).sum
      let goal := (n:Int)*n*read x
      check (goal == a + weighted) "capacity accounting"
      if a < goal then
        check ((List.range (n-1)).any fun i =>
          Capacity.extra read x u i > 0 || Capacity.missing read x u i > 0) "missing witness"
  IO.println "capacities=17 repetition lengths=10"

#eval saturation
#eval clocks
#eval phases
#eval displays
end UHM.FlowSweep
