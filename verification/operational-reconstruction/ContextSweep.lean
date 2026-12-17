import ActicaSearch
import ActicaSeparation
set_option autoImplicit false

/-! Compare two short products with actual forward reachability and
the return spectrum. The independent controls have no chart lookup. -/
namespace UHM.ContextSweep
open OperationalNetwork OperationalNetwork.Actica

variable {A : Type} [DecidableEq A]

def reachable (G : Arena A) (a b : A) : Nat → List A
  | 0 => [G.e]
  | n+1 =>
    let seen := reachable G a b n
    (seen ++ seen.map (G.mul a) ++ seen.map (G.mul b)).eraseDups

def check (name : String) (G : Arena A) (expected : Bool) : IO Unit := do
  unless G.names.eraseDups == G.names do throw (IO.userError s!"{name} repeated labels")
  let found := localPairs G
  let mut order := 0
  let mut global := false
  for x in G.names do
    for y in G.names do
      let differs := G.mul x y != G.mul y x
      if differs then order := order + 1
      let orbit := reachable G x y G.names.length
      unless reachable G x y (G.names.length + 1) == orbit do
        throw (IO.userError s!"{name} failed to saturate")
      let returns := orbit.filter (fun t => t != G.e && G.mul t t == G.e)
      let localTest := differs && orbit.length == 8 && returns.length == 1
      unless found.contains (x,y) == localTest do
        throw (IO.userError s!"{name} short test disagrees with the orbit")
      if localTest && orbit.length == G.names.length then global := true
  unless selected G == global && global == expected do
    throw (IO.userError s!"{name} full-source test disagrees with the orbit")
  IO.println s!"{name}  states={G.names.length} order={order} local={found.length} global={global}"

def trial (w : List Parallel.State) :=
  (Split.meter (w.map Prod.fst),Split.meter (w.map ContextCases.twist))

def compare : IO Unit := do
  let xs := Parallel.H.names
  let mut same := 0
  let mut different := 0
  for x in xs do
    let r := trial [x]
    unless r.1 == r.2 do throw (IO.userError "single test sees a calibration")
    for y in xs do
      let t := trial [x,y]
      if t.1 == t.2 then same := same + 1 else different := different + 1
  let a := Parallel.first
  let y := Parallel.H.mul Parallel.extra a
  unless trial [a] == (4,4) && trial [y] == (4,4) && trial [a,y] == (16,0) && different > 0 do
    throw (IO.userError "paired contrast failed")
  IO.println s!"{xs.length} equal singles, {same} equal pairs, {different} unequal pairs, fixed contrast={trial [a,y]}"

def sweep : IO Unit := do
  check "commuting" Witness.H false
  check "triangle" Triangle.G false
  check "quaternion" Witness.G true
  check "extra switch" Parallel.H false
  check "long cycle" Refinement.G false
  compare

#eval sweep
end UHM.ContextSweep
