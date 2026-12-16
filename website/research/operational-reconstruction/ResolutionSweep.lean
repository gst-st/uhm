import ActicaDepth
import ActicaChains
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
  let sq := fun x => prod x x
  let mut selfCount := 0
  let mut retained := 0
  let mut hidden := 0
  let mut exposed := 0
  for same in records do
    let mut closed := true
    for x in xs do
      for y in xs do
        if same x y then
          let right := xs.all fun z => same (prod x z) (prod y z)
          let feedback := xs.all fun a => same (sq (prod a x)) (sq (prod a y))
          unless right == feedback do throw (IO.userError "wrong feedback closure")
          if !same (sq x) (sq y) then closed := false
          if x != y then
            hidden := hidden + 1
            if !right then exposed := exposed + 1
    if closed then
      selfCount := selfCount + 1
      if xs.any (fun a => xs.any fun b => !(same (prod a b) (prod b a))) then
        retained := retained + 1
  unless Trial.autonomous G == (selfCount == records.size) &&
      Trial.check G == (retained == 0) do throw (IO.userError "partition disagreement")
  let mut codes := 0
  for t in xs.erase G.e do
    let table := Trial.changes G t (Trial.menu G)
    let f := fun x => Trial.color x table
    for a in xs do
      for b in xs do
        let u := prod a b
        let v := prod b a
        if f u != f v then
          let component := xs.filter fun x => f x == f u
          let bit := component.contains
          unless bit u && !(bit v) && xs.all (fun c => xs.all fun d =>
            bit (prod c (prod G.e d)) == bit (prod c (prod t d))) do
            throw (IO.userError "invalid binary counterexample")
          codes := codes + 1
  unless (codes == 0) == (retained == 0) do throw (IO.userError "missing counterexample")
  IO.println s!"{name}: self-stable={selfCount}/{records.size}, order kept by {retained} of those, exposed ties={exposed}/{hidden}, counterexamples={codes}"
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

/-- Compare the computed separator to unrestricted two-slot contexts
on every binary sensor of an eight-state source, including constant sensors. -/
def bits (name : String) (G : Arena A) : IO Unit := do
  let xs := G.names
  let mut sensitive := 0
  let mut single := 0
  let mut needSelf := 0
  let mut checks := 0
  for s in subsets xs do
    let read := fun x => s.contains x
    let sees := xs.any fun a => xs.any fun b => xs.any fun z =>
      read (G.mul a (G.mul b z)) != read (G.mul b (G.mul a z))
    if sees then
      sensitive := sensitive + 1
      let signatures := xs.map fun x => xs.map fun a => read (G.mul a x)
      let count := signatures.eraseDups.length
      if count == xs.length then single := single + 1
      else if 2*count == xs.length then needSelf := needSelf + 1
      else throw (IO.userError "unexpected number of left profiles")
    for x in xs do
      for y in xs do
        let tied := xs.all fun a => xs.all fun b =>
          read (G.mul a (G.mul x b)) == read (G.mul a (G.mul y b))
        let found := Trial.separate G read x y
        unless found.isNone == tied && (!sees || tied == (x == y)) do
          throw (IO.userError "incorrect binary separator")
        if let some w := found then
          unless read (Trial.run G x w) != read (Trial.run G y w) do
            throw (IO.userError "empty witness")
        checks := checks + 1
  unless checks == (2 ^ xs.length) * xs.length * xs.length do
    throw (IO.userError "incomplete sensor census")
  IO.println s!"{name} sensors: {sensitive} order-sensitive, {single} left-complete, {needSelf} double their profiles, {checks} comparisons"

def sweep : IO Unit := do
  bits "square" SquareMotion.G
  bits "quaternion" Witness.G
  run "independent bits" Witness.H
  run "triangle" Triangle.G
  run "square" SquareMotion.G
  run "four-cycle" {FourCycle.G with names := List.finRange 4, full := List.mem_finRange}
  run "quaternion" Witness.G
  run "extra switch" Parallel.H
  run "long cycle" Refinement.G

#eval sweep
end UHM.ResolutionSweep
