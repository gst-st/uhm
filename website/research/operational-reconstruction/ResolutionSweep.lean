import ActicaResolutionCases
set_option autoImplicit false

/-! Independent control. For each subset M containing the start and
another point, form every translated row xM. Check that the rows are
blocks of a stable partition before testing which orders they erase.
No bound from the classification is used to enumerate the memories. -/
namespace UHM.ResolutionSweep
open OperationalNetwork.Actica
variable {A : Type} [DecidableEq A]

def subsets : List A → List (List A)
  | [] => [[]]
  | x::l =>
    let s := subsets l
    s ++ s.map (x :: ·)

def run (name : String) (G : Arena A) : IO Unit := do
  let xs := G.names
  unless xs.eraseDups == xs do throw (IO.userError "duplicate names in census")
  let n := xs.length
  let prod := G.mul
  let nonempty := (subsets (xs.erase G.e)).filter fun s => !s.isEmpty
  unless nonempty.length + 1 == 2 ^ (n - 1) do throw (IO.userError "missing subsets")
  let mut records := #[]
  for s in nonempty do
    let m := G.e::s
    if m.all (fun u => m.all (fun v => m.contains (prod u v))) then
      let row := fun x => m.map (prod x)
      let same := fun x y => (row x).contains y
      unless xs.all (fun x => (same x x) && xs.all fun y =>
        !(same x y) || xs.all fun t =>
          (same x t == same y t) && same (prod t x) (prod t y)) do
        throw (IO.userError "invalid stable partition")
      records := records.push same
  let mut orders := 0
  let mut lost := 0
  for a in xs do
    for b in xs do
      let x := prod a b
      let y := prod b a
      let erased := records.all (fun same => same x y)
      let ans := compression G x y
      unless ans.isNone == erased do throw (IO.userError "cyclic test disagrees")
      if let some t := ans then
        let code := inCycle G t
        unless t != G.e && code t G.e && !(code x y) do throw (IO.userError "invalid witness")
      if x != y then
        orders := orders + 1
        if erased then lost := lost + 1
  let doubles := xs.map fun t => prod t t
  let count := doubles.count G.e
  let common := decide ((doubles.eraseDups.erase G.e).length ≤ 1)
  let moves := xs.all fun a => xs.all fun b =>
    prod a b == prod b a || prod (prod a b) a == b
  let pass := inventoryFrom xs G.e fun x => prod x x
  let peak := (xs.erase G.e).foldl (fun k j => max k (doubles.count j)) 0
  unless 4*peak ≤ 3*n && ((moves && orders > 0) == (4*peak == 3*n)) do
    throw (IO.userError s!"{name}: incorrect peak")
  unless count == returnCount G && (!common || n ≤ 4*count) &&
      ((moves && orders > 0) == (common && n == 4*count)) &&
      pass == (orders > 0 && orders == lost) && pass == selected G do
    throw (IO.userError s!"{name}: inconsistent reconstruction")
  IO.println s!"{name}: n={n}, peak={peak}, distinct squares={doubles.eraseDups.length}, returns={count}, losses={records.size}, erased swaps={lost}/{orders}, transport={moves}, selected={pass}"

def sweep : IO Unit := do
  run "independent bits" Witness.H
  run "triangle" Triangle.G
  run "square" SquareMotion.G
  run "four-cycle" {FourCycle.G with names := List.finRange 4, full := List.mem_finRange}
  run "quaternion" Witness.G
  run "extra switch" Parallel.H
  run "long cycle" Refinement.G

#eval sweep
end UHM.ResolutionSweep
