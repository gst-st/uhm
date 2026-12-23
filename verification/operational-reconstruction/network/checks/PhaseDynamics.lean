import ActicaPhaseExperiment
set_option autoImplicit false
open UHM BornChannel PhaseMeter PhaseWord ContactAlgebra
open OperationalNetwork.SevenReadout (G sq)

/- Exhaust all tables with a distinguished blank 0. Only the unit
laws, feed and diagonal echo fix entries. In particular the right
column responses to a blank first input are free. -/
abbrev Table := Nat → Nat → Nat

def pool (n k : Nat) : Table := fun x y =>
  if x == 0 then y else if y == 0 then x else k / n ^ ((x-1)*(n-1)+(y-1)) % n

def gate (n k : Nat) (diag : Nat → Nat) : Table := fun x y =>
  if y == 0 then x else if x == y then diag x
  else k / n ^ ((y-1)*(n-1)+(if x < y then x else x-1)) % n

def routes (s : List Nat) (o f : Table) : Bool :=
  s.all fun a => s.all fun b => s.all fun c => s.all fun d =>
    f (o a c) (o b d) == o (f a b) (f c d)

def census (n : Nat) : IO Unit := do
  let s := List.range n
  let keys := List.range (n ^ ((n-1)*(n-1)))
  let mut count := 0
  for k in keys do
    let o := pool n k
    let hs := keys.map fun j => gate n j (fun x => o x x)
    let fs := keys.map fun j => gate n j (fun _ => 0)
    let highs := hs.filter (routes s o)
    let lows := fs.filter (routes s o)
    for h in highs do
      for f in lows do
        count := count + 1
        for a in s do
          for b in s do
            unless h a b == o a b && f a b == o a (f 0 b) &&
                f (o a b) a == b && o a b == o b a do
              throw (IO.userError "unclassified contact")
            for c in s do
              unless o (o a b) c == o a (o b c) do
                throw (IO.userError "nonassociative contact")
  unless count == 1 do throw (IO.userError "unexpected number of contacts")
  let mut one := 0
  for k in keys do
    let d := gate n k (fun _ => 0)
    if routes s d d then
      one := one + 1
      -- Recover the full contact with no supplied addition.
      let add := fun x y => d x (d 0 y)
      unless routes s add add && routes s add d &&
          s.all (fun x => add 0 x == x && add x 0 == x) do
        throw (IO.userError "comparison did not compile")
  unless one == count do throw (IO.userError "presentation count mismatch")
  IO.println s!"{n} signals, {keys.length ^ 3} triples, {keys.length} comparisons, {count} contact"

/-- Drive the embedded A-4 lab through a register and a side input.
Only comparison commands are used, including for the two additions. -/
def compareAt (left : Bool) (x y : Int) : Int :=
  let A := PhaseExperiment.source
  let result := A.actual.step (left,y) (ContactObservation.put A.lab x)
  A.actual.read () result

def trial (z : G) (w : G → Int) : IO (Nat × Nat) := do
  let a := compareAt true z.re z.im
  let b := compareAt true z.im (compareAt false a 0)
  let other : G := ⟨compareAt true a b,b⟩
  unless other.re == -z.im && other.im == z.re do
    throw (IO.userError "three-stage turn failed")
  let u := (w z).toNat
  let v := (w other).toNat
  let D := BornSource.drum u v
  let mut x := 0
  let mut k := 0
  for _ in [:u+v] do
    if D.report x then k := k+1
    x := D.step x
  unless x == 0 && k == v do throw (IO.userError "recorder mismatch")
  return (u+v-k,k)

def main : IO Unit := do
  for n in [1,2,3] do census n
  let C := Contact.ofGroup 0 Int.add Int.neg Int.zero_add Int.add_comm
    Int.add_assoc Int.add_right_neg
  for i in [false,true] do
    for j in [false,true] do
      let w := omitRoute i j
      for u in [false,true] do
        for v in [false,true] do
          let fails := decide (2*w (axis u) < w (pair v))
          unless fails == (i == u && j == v) do
            throw (IO.userError "undetected missing route")
      for a in [:33] do
        for b in [:33] do
          let z : G := ⟨(a : Int)-16,(b : Int)-16⟩
          let x := send C 1 z
          let d := PhaseEcho.control i j
          for leg in [(false,false),(false,true),(true,false),(true,true)] do
            let active := decide (0 < PhaseEcho.leg d leg.1 leg.2 z.re)
            unless active == (leg == (i,j) && z.re != 0) do
              throw (IO.userError "unresolved feedback failure")
          unless x == (z.re,z.im) && C.spin x.1 x.2 == (-z.im,z.re) &&
              C.mix (C.mix x) == (2*z.re,2*z.im) &&
              size (w z - w (turn z)) ≤ deficit w * sq z do
            throw (IO.userError "contact or sensitivity error")
  let reference ← trial ⟨2,1⟩ sq
  let biased ← trial ⟨2,1⟩ (diagonal 1 2)
  unless reference == (5,5) && biased == (6,9) do throw (IO.userError "trial failed")
  IO.println s!"Meter counts {reference}, directional control {biased}"
  for k in [(-1 : Int),0,1] do
    let counts ← trial ⟨2,1⟩ (form 1 1 k)
    unless counts.1 + counts.2 == 10 && (counts.1 : Int) == 5+2*k do
      throw (IO.userError "fixed total trial failed")
    IO.println s!"Cross term {k}, equal-axis counts {counts}"
  IO.println "4 missing routes, 4 feedback failures isolated, 4356 signed checks"
