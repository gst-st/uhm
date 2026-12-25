import ActicaYardstickBound
set_option autoImplicit false

/-! Exhaust every three-state table with two total actions and one
Boolean question. Compare synchronous deletion of ordered pairs,
breadth-first exploration and the verified word search. -/
namespace YardstickOrderChecks
open MathFoundations.Autogeny.ActionObservation
open UHM.YardstickOrder

abbrev X := Fin 3
abbrev Machine := System X Bool Unit Bool
def states := List.finRange 3
def moves := [false,true]
def pairs := states.flatMap fun u => states.map (u,·)

def row (code : Nat) : X → X :=
  let a := Fin.ofNat 3 code
  let b := Fin.ofNat 3 (code/3)
  let c := Fin.ofNat 3 (code/9)
  fun x => if x.val == 0 then a else if x.val == 1 then b else c

def machine (l r mask : Nat) : Machine :=
  let left := row l
  let right := row r
  ⟨fun a => if a then right else left,fun _ x => mask.testBit x.val⟩

/-- Repeated pairs need no further exploration. There are at most
nine vertices, independently of the tested stabilization bound. -/
def firstLoss (S : Machine) (u v : X) : Option Nat := Id.run do
  let mut seen := [(u,v)]
  let mut frontier := seen
  for n in [:pairs.length] do
    if frontier.isEmpty then break
    let mut next := []
    for (x,y) in frontier do
      if S.read () y && !S.read () x then return some n
      for a in moves do
        let target := (S.step a x,S.step a y)
        if !seen.contains target then
          next := target :: next
          seen := target :: seen
    frontier := next
  return none

def audit : IO Unit := do
  let rows := List.range (3^3)
  let readings := List.range (2^3)
  unless (rows.map fun l => states.map (row l)).eraseDups.length == 3^3 &&
      (readings.map fun r => states.map ((machine 0 0 r).read ())).eraseDups.length == 2^3 do
    throw <| IO.userError "incomplete table enumeration"
  let bound := depth states.length
  let mut machines := 0
  let mut starts := 0
  let mut calls := 0
  let mut witnesses := 0
  let mut deleted := 0
  let mut ranks := Array.replicate (bound+1) 0
  for l in rows do
    for r in rows do
      for mask in readings do
        let S := machine l r mask
        let distances := pairs.map fun (u,v) => (u,v,firstLoss S u v)
        let rank := distances.foldl (fun n e => max n (e.2.2.getD 0)) 0
        let mut live := pairs.filter fun (u,v) => !S.read () v || S.read () u
        let mut stopped := none
        for n in [:bound+1] do
          for (u,v,whenLost) in distances do
            let survives := (whenLost.getD (n+1)) > n
            unless live.contains (u,v) == decide survives do
              throw <| IO.userError s!"revision {l} {r} {mask} pair={u},{v} horizon={n}"
            let found := search S [()] moves n u v
            calls := calls + 1
            unless found.isNone == decide survives do
              throw <| IO.userError s!"search {l} {r} {mask} pair={u},{v} horizon={n}"
            if let some (j,w) := found then
              let some k := whenLost
                | throw <| IO.userError "witness outside the pair orbit"
              unless k ≤ w.length && w.length ≤ n &&
                  S.read j (run S w v) && !S.read j (run S w u) do
                throw <| IO.userError s!"witness {l} {r} {mask} pair={u},{v} horizon={n} word={w}"
              witnesses := witnesses + 1
              if n == k && n > 0 then
                unless w.length == n do throw <| IO.userError "incorrect first rejection depth"
                deleted := deleted + 1
          -- Every test in this round sees the same old relation.
          let next := live.filter fun (u,v) =>
            moves.all fun a => live.contains (S.step a u,S.step a v)
          if next == live && stopped.isNone then stopped := some n
          live := next
        unless stopped == some rank && rank ≤ bound do
          throw <| IO.userError s!"stabilization {l} {r} {mask} rank={rank} stop={stopped}"
        ranks := ranks.modify rank (·+1)
        machines := machines + 1
        starts := starts + distances.length
  unless calls == starts * (bound+1) && starts == machines * pairs.length &&
      machines == rows.length^2 * readings.length do
    throw <| IO.userError "incomplete order census"
  IO.println s!"{machines} systems, {starts} ordered pairs, stabilization ranks 0..{bound} {ranks}"
  IO.println s!"{calls} searches, {witnesses} replayed losses, {deleted} newly deleted pairs after depth zero"

end YardstickOrderChecks

def main : IO Unit := YardstickOrderChecks.audit
