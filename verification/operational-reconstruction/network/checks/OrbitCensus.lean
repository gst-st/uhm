import OrbitReturn
set_option autoImplicit false

/-! Use the proved joint step for every table on up to three states.
The second stream enumerates the faithful laws through four states.
The external comparison uses independent orbit and transport tests. -/
namespace UHM.OrbitCensus
open OrbitImage

variable {X : Type} [DecidableEq X]

def expand (xs : List X) (L : X → X → X) (ys : List X) :=
  xs.foldl (fun seen s => (ys.map (L s) ++ seen).eraseDups) ys

def reaches (xs : List X) (L : X → X → X) (a : X) (actors : List X) : Bool :=
  (Nat.repeat (expand actors L) xs.length [a]).length == xs.length

def law (xs : List X) (L : X → X → X) : Bool :=
  xs.all fun s =>
    (xs.map (L s)).eraseDups.length == xs.length &&
    xs.all fun z => xs.all fun x => L (L s z) (L s x) == L s (L z x)

def returnsTo {Y : Type} [DecidableEq Y] (f : Y → Y) (x : Y) (n : Nat) : Bool := Id.run do
  let mut y := x
  for _ in List.range n do
    y := f y
    if y == x then return true
  return false

def motion (k : Nat) : IO Unit := do
  let n := k+1
  let xs := List.finRange n
  let ps := pairs xs
  for code in List.range (n^(n*n)) do
    let data := (List.range (n*n)).map (fun i => Fin.ofNat n (code / n^(n*n-i-1)))
    let L := fun x y : Fin n => data[x.val*n+y.val]!
    let active := xs.all (fun a => reaches xs L a xs)
    let order := ps.any fun (s,z) => xs.any (fun x => L z (L s x) != L s (L z x))
    let mut closed := true
    let mut cyclic := true
    for (z,s) in ps do
      let next := joint L z s
      if closed then
        let image := ps.map next
        closed := image.all fun (d,x) => xs.all (fun t => image.contains (L t d,L t x))
      if cyclic then cyclic := ps.all fun w => returnsTo next w ps.length
      if !closed && !cyclic then break
    IO.println s!"{n} {code} {active.toNat} {order.toNat} {closed.toNat} {cyclic.toNat} {(law xs L).toNat}"

def permutations : Nat → List X → List (List X)
  | 0,_ => [[]]
  | n+1,xs => xs.flatMap fun x => (permutations n (xs.erase x)).map (x :: ·)

def edges (k : Nat) : IO Unit := do
  let n := k+1
  let xs := List.finRange n
  let rows := permutations n xs
  -- Idempotence follows from transport and distinct rows.
  let tables := xs.foldr (fun a ts =>
    (rows.filter fun row => row[a.val]! == a).flatMap fun row => ts.map (row :: ·)) [[]]
  for table in tables do
    let L := fun x y : Fin n => table[x.val]![y.val]!
    if table.eraseDups.length == n && law xs L then
      let code := table.flatten.foldl (fun c v => c*n + v.val) 0
      let twice := fun z => xs.all fun y => L z (L z y) == y
      for (a,b) in pairs xs do
        if a < b then
          let ok := twice a && twice b && reaches xs L a [a,b]
          IO.println s!"{n} {code} {a} {b} {ok.toNat}"

end UHM.OrbitCensus

def main (args : List String) : IO Unit := do
  match args with
  | [] => for k in [1,2,3] do UHM.OrbitCensus.edges k
  | ["motion"] => for k in [0,1,2] do UHM.OrbitCensus.motion k
  | _ => throw (IO.userError "expected no argument or motion")
