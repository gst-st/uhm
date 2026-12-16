import ActicaInitiation
import ActicaPhase
set_option autoImplicit false

/-! Drive the source through its own evaluator. The independent checks
use raw coincidences on the ring, and physical contents before naming. -/
namespace UHM.InitiationSweep
open OperationalNetwork.Actica Wire Temporal SquareMotion Autonomy
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine

def pin : Line Letter State → Ring
  | .inl i => Fin.ofNat 11 (i.val+1)
  | .inr (.inl (i,b)) => Fin.ofNat 11 (2*i.val + b.toNat)
  | .inr (.inr (b,i)) => Fin.ofNat 11 (2*i.val + b.toNat)

def contents (i : Site) : State := (i == 1,Fin.ofNat 4 (3-i.val))

def compare {I : Type} [DecidableEq I] (pool : List I) (h : I → Nat) (pos : I → Ring)
    (path : List Ring) : IO Unit := do
  let mut unique := true
  for i in pool do
    let flipped := fun n => decide (path[n]? ≠ some (pos i))
    unless code flipped path.length == h i do throw (IO.userError "sensitive to local polarity")
    for j in pool do
      let same := path.all fun a => path.all fun b =>
        ((a == pos i) == (b == pos i)) == ((a == pos j) == (b == pos j))
      unless (h i == h j) == same do throw (IO.userError "incorrect temporal partition")
      if i != j && same then unique := false
  unless (publish pool h).isSome == unique &&
      publish pool.reverse h == publish pool h do throw (IO.userError "inventory used as priority")

def u := laboratory skew 4

/-- Collapse just one pair at a time, leaving the other families intact. -/
def collisions (x : Ring) : IO Unit := do
  let pairs : List (Line Letter State × Line Letter State) :=
    [(.inl 0,.inl 1),
     (.inr (.inl (0,false)),.inr (.inl (0,true))),
     (.inr (.inr (false,0)),.inr (.inr (true,0)))]
  for (a,b) in pairs do
    let layout := fun i => if i = a then pin b else pin i
    let r := grades ((beacon advance layout).sample x 11).2
    if r.check u G then throw (IO.userError "issued an order despite a tied pair")

def inventory : IO Unit := do
  let mut times := []
  for x in List.finRange 11 do
    let mut path := []
    let mut y := x
    let mut first := none
    for n in [:12] do
      let r := grades ((beacon advance pin).sample x n).2
      compare slots r.site (fun i => pin (.inl i)) path
      compare u.letters r.pulse (fun p => pin (.inr (.inl p))) path
      compare G.names r.action (fun a => pin (.inr (.inr a))) path
      if r.check u G && first.isNone then first := some n
      path := path ++ [y]
      y := Fin.ofNat 11 (2*y.val)
    unless first.isSome == (x != 0) do throw (IO.userError "incorrect start criterion")
    let some shifted := path[5]? | throw (IO.userError "missing sample")
    collisions x
    if x != 0 then
      for i in List.finRange 11 do
        let fixed := (List.finRange 11).all fun y => y == 0 || ringTag 11 x i == ringTag 11 y i
        unless fixed == (i == 0) && ringTag 11 x i == ringTag 11 shifted (0-i) do
          throw (IO.userError "phase comparison failed")
    times := first :: times
  IO.println s!"first clear prefixes for seeds 0..10: {times.reverse}"

def exercise (x : Ring) : IO Unit := do
  let O := beacon advance pin
  let mut s : Nat × Option (Genesis Letter State (Fin 4) Ring Bool) :=
    (0,some (rootState x contents))
  for k in [:(if x == 0 then 12 else 12+u.widthTime+3+15)] do
    let some now := s.2 | throw (IO.userError "source stopped")
    let next := ActicaInitiation.fire (evolve O u G Prod.snd) s
    match now with
    | .watch (_,t) _ =>
      unless t.length == k do throw (IO.userError "missing observation")
    | .usingKeys r a =>
      if x == 0 then throw (IO.userError "false launch")
      let goal := contents (role r.site 0)
      match a with
      | .grow z _ depth =>
        for j in slots do
          let expected := if depth > 0 && j == 1 then G.e else contents (role r.site j)
          unless z j == expected do throw (IO.userError s!"bad cell {j} at step {k}, depth {depth}")
      | .active d p =>
        let some (.usingKeys _ (.active _ q)) := next.2 | throw (IO.userError "lost control")
        unless (view p).bank == contents (role r.site 2) &&
            G.names.all (fun y => d.read y == y.2) do throw (IO.userError "damaged record or bad sensor")
        if let some trace := ((r.bus u).react (r.cell G) Prod.snd a).1 then
          let fit := G.names.filter fun y => SingleRun.answer G Prod.snd d.plan y == trace
          unless fit == [goal] && (view q).subject == goal && (view q).bank == goal do
            throw (IO.userError "wrong decoded state or failed restoration")
          IO.println s!"seed {x}, first report at step {k+1}, subject at {role r.site 0}, recovered {goal}"
          return
    s := next
  unless x == 0 do throw (IO.userError "missing report")

#eval inventory
#eval (List.finRange 11).forM exercise
end UHM.InitiationSweep
