import TripleFamily

/-! Check the stream from triple_family.py --stream. No direction, orbit
cardinality, endpoint, support test, interval or search verdict is trusted.
This is a deterministic program, not a replacement for the field theorem. -/
set_option autoImplicit false
open UHM.Triples
namespace LineReplay

abbrev Row := Vector Int 7
abbrev Dir := Vector Int 35
def limit : Nat := 12
def parts : Int := 1000
def threshold : Int := 4994368923149319267
def absI (x : Int) := (x.natAbs : Int)
def sum (r : Row) := r.foldl (·+·) 0

/-- Number of primitive six-part compositions of all totals up to n. -/
def count : Nat → Nat → Nat → Nat
  | 0, _, g => if g == 1 then 1 else 0
  | k+1, n, g => Id.run do
    let mut v := 0
    for x in [1:n+1] do
      v := v + count k (n-x) (Nat.gcd g x)
    return v

def fact : Nat → Nat
  | 0 => 1
  | n+1 => (n+1)*fact n

def valid (a : Row) : Bool :=
  a.all (· ≥ 0) && sum a ≤ (limit : Int) && a.toList.count 0 == 1 &&
    a.foldl (fun g x => Nat.gcd g x.toNat) 0 == 1

/-- Canonicalize from scratch. Reject two encodings of the same orbit. -/
def orbit (a b : Row) : Option (Nat × Nat) := do
  guard (valid a && valid b)
  let encode (p q : Row) := ((p.zipWith (fun x y => (limit+1)*x.toNat+y.toNat) q).toList).mergeSort
  let pairs := encode a b
  guard (!pairs.contains 0)
  let pack (xs : List Nat) := xs.foldl (fun z i => (limit+1)^2*z+i) 0
  let key := pack pairs
  let rev := pack (encode b a)
  let stab := pairs.eraseDups.foldl (fun k i => k*fact (pairs.count i)) 1
  return (min key rev, (if key == rev then 1 else 2)*fact 7/stab)

def blocks := Array.ofFn fun e : Fin 21 => (List.finRange 35).filter (hits e)
def kernel (z : Dir) : Bool :=
  blocks.all fun bs => bs.foldl (fun s k => s+z[k]) 0 == 0

def act (p : Row) (w : Dir) : Dir := Vector.ofFn fun i => mass (fun j => p[j]) i * w[i]
def dot (x y : Dir) : Int := total fun i : Fin 35 => x[i]*y[i]

/-- For fixed R evaluate the derivative minus the secant at each endpoint.
The weights in p and q have a common denominator. -/
def pad (a b c d u v z : Int) : Int :=
  let n := ((a*d+b*c)*u*v - a*b*v*v - c*d*u*u)*z
  let den := u*v*min u v
  (absI n + den - 1)/den

def peak (p q : Row) (z : Dir) : Int := Id.run do
  let u := act p (Vector.replicate 35 1)
  let v := act q (Vector.replicate 35 1)
  let mut s := 0
  let mut t := 0
  for e in List.finRange 21 do
    let (i,j) := pair e
    let mut left := 0
    let mut right := 0
    let mut error := 0
    for k in blocks[e.val]! do
      left := left + p[i]*p[j]*z[k]/u[k]
      right := right + q[i]*q[j]*z[k]/v[k]
      error := error + pad p[i] p[j] q[i] q[j] u[k] v[k] z[k]
    let h := (error+3)/4
    s := s + (max (-left) (left+5) + h)^2
    t := t + (max (-right) (right+5) + h)^2
  return max s t

/-- No square roots. Check sqrt(A) + sqrt(B) < sqrt(C) after scaling all
three squares by a common denominator. Both strict comparisons matter. -/
def test (a b c : Int) : Bool :=
  decide (a+b < c ∧ 4*a*b < (c-a-b)^2)

def closed (z : Dir) (tangent : Int) : Nat → Row → Row → Bool
  | 0, _, _ => false
  | n+1, p, q =>
    let den := sum p
    -- Each endpoint ranges over a scaled six-vertex face.
    -- Its maximum coordinate distance to the barycentre is 5/(6*parts).
    let h := 6*parts
    let a := peak p q z * (h*10^22)^2
    let b := 15*dot z z * (5*den*10^22)^2
    let c := tangent * (threshold*den*h)^2
    test a b c || (let mid := p.zipWith (·+·) q
                   closed z tangent n (p.map (2*·)) mid && closed z tangent n mid (q.map (2*·)))

def vertices (p : Row) : Array Row := Id.run do
  let mut vs := #[]
  for i in List.finRange 7 do
    if p[i] > 0 then
      vs := vs.push (Vector.ofFn fun j => (parts-1)*p[j]+(if i=j then sum p else 0))
  return vs

def centre (vs : Array Row) : Row :=
  vs.foldl (fun a b => a.zipWith (·+·) b) (Vector.replicate 7 0)

def check (a b : Row) (v w : Dir) : Bool := Id.run do
  if !(kernel v && kernel w) then return false
  let p := a.map (· * sum b)
  let q := b.map (· * sum a)
  let h := (act p v).zipWith (fun i j => parts*(i+j)) (act q w)
  let aa := vertices p
  let bb := vertices q
  let l := centre aa
  let r := centre bb
  for s in aa do
    if dot h (act s w) < 0 then return false
    let x := act s v
    for t in bb do
      if dot h (act t v) < 0 then return false
      let y := act t w
      let support := total fun i : Fin 35 => h[i]*(2*(x[i]+y[i])-h[i])
      if support ≤ 0 || !(closed (x.zipWith (·-·) y) support 7 l r) then return false
  return true

end LineReplay
open LineReplay

def main : IO Unit := do
  let input ← IO.getStdin
  let mut seen : Std.HashSet Nat := {}
  let mut labelled := 0
  repeat
    let record ← input.getLine
    if record.isEmpty then break
    let some ns := (record.trimAscii.toString.splitOn " ").mapM String.toInt? |
      throw (IO.userError "invalid integer")
    let xs := ns.toArray
    unless xs.size == 84 do throw (IO.userError "invalid row length")
    let a : Row := Vector.ofFn fun i => xs[i.val]!
    let b : Row := Vector.ofFn fun i => xs[7+i.val]!
    let some (key,size) := orbit a b | throw (IO.userError "invalid endpoint orbit")
    if seen.contains key then throw (IO.userError "duplicate orbit")
    let v : Dir := Vector.ofFn fun i => xs[14+i.val]!
    let w : Dir := Vector.ofFn fun i => xs[49+i.val]!
    unless check a b v w do throw (IO.userError s!"invalid family {seen.size}")
    seen := seen.insert key
    labelled := labelled+size
  unless labelled == 7*6*(count 6 limit 0)^2 do throw (IO.userError "incomplete family cover")
  IO.println s!"{seen.size} orbits cover {labelled} labelled oriented endpoint families"
