import TripleChord
import TripleEnclosure

/-! Pipe triple_chord.py --stream into this executable. Only trial vectors,
the two rounded endpoints and the shape of the tree cross the boundary.
All masses, interval errors, bisections and signs are recomputed here.
This executable does not add a theorem or an oracle to Lean's kernel. -/
set_option autoImplicit false
open UHM.Triples UHM.Triples.Enclosure

namespace Replay
local instance : Inhabited B := ⟨0⟩
abbrev Row := Vector Int 7
abbrev Dir := Vector Int 35
def resolution : Int := 10^23
def places : Int := 10^30
def padding : Int := 10^14 + 10^8
def point := (input Witness.centre 1 15)[0]
def root (side : Bool) := primal (point.map fun v => v + ⟨0,radius⟩) side
def lower : Int := ((point[12].m-radius)*places^2 / (unit*10^6)).toNat.sqrt

def anchor (a b : Vector B 7) (r : Row) : Bool := Id.run do
  -- The maximum forward step on a+t(a-b) is the first vanishing coordinate.
  let mut lo : Option Rat := none
  let mut hi : Option Rat := none
  for i in [:7] do
    let l := a[i]!.m - a[i]!.r
    let h := a[i]!.m + a[i]!.r
    if l ≤ 0 then return false
    let u := b[i]!.m - b[i]!.r
    let v := b[i]!.m + b[i]!.r
    if v > l then
      let t := (l : Rat) / ((v : Rat)-l)
      lo := some (min t (lo.getD t))
    if u > h then
      let t := (h : Rat) / ((u : Rat)-h)
      hi := some (min t (hi.getD t))
  let some left := lo | return false
  let some right := hi | return false
  if left > right then return false
  for i in [:7] do
    let l := a[i]!.m - a[i]!.r
    let h := a[i]!.m + a[i]!.r
    let u := b[i]!.m - b[i]!.r
    let v := b[i]!.m + b[i]!.r
    for t in [left,right] do
      if (l+t*(l-v))*resolution < ((r[i]!-10)*unit : Int) ||
         (h+t*(h-u))*resolution > ((r[i]!+10)*unit : Int) then return false
  return true

structure Shot where
  p : Row
  q : Row
  scale : Int

def Shot.halves (s : Shot) : Shot × Shot :=
  let m := s.p.zipWith (·+·) s.q
  (⟨s.p.map (2*·), m, 2*s.scale⟩, ⟨m, s.q.map (2*·), 2*s.scale⟩)

def Shot.near (s : Shot) (a : Vector B 7) : Bool := Id.run do
  for p in [s.p,s.q] do
    for i in [:6] do
      let d := absI (unit*p[i]!-s.scale*a[i]!.m) + s.scale*a[i]!.r
      if places*d + unit*padding*s.scale > places*extent*s.scale then return false
  return true

def blocks := Array.ofFn fun e : Fin 21 => (List.finRange 35).filter (hits e)

/-- Alternative computation: differentiate the numerator at the endpoint
and subtract the endpoint secant. Divide by the mass only at the end. -/
def err (a b c d u v z w : Int) : Int :=
  let l := (a*d+b*c)*z*u*v + a*b*w*u*v - a*b*z*(u+v)*v - c*d*w*u*u
  let den := u*u*v
  (absI l + den - 1) / den

def energies (shot : Shot) (z w : Dir) : Int × Int := Id.run do
  let p := shot.p
  let q := shot.q
  let mut left := 0
  let mut right := 0
  for e in List.finRange 21 do
    let (i,j) := pair e
    let mut lp := 0
    let mut lq := 0
    let mut pad := 0
    for k in blocks[e.val]! do
      let u := mass (fun t => p[t]) k
      let v := mass (fun t => q[t]) k
      lp := lp + p[i]*p[j]*z[k]/u
      lq := lq + q[i]*q[j]*w[k]/v
      pad := pad + max (err p[i] p[j] q[i] q[j] u v z[k] w[k])
                      (err q[i] q[j] p[i] p[j] v u w[k] z[k])
    let h := (pad+3)/4
    left := left + (max (-lp) (lp+5) + h)^2
    right := right + (max (-lq) (lq+5) + h)^2
  return (left,right)

def corner (p q : Shot) (r z : Dir) (x y : Int) : Bool :=
  let L := total fun i : Fin 35 => r[i]*(2*z[i]-r[i])
  (List.finRange 7).all (fun i => total (fun k : Fin 35 => if has k i then z[k] else 0) == 0) &&
    decide ((x*q.scale^2+y*p.scale^2)*places^2 <
      2*(lower-4*padding)^2*p.scale^2*q.scale^2*L)

def exclude (p q : Shot) (vs : Array Int) : Bool := Id.run do
  if vs.size != 175 then return false
  let field := fun (j : Nat) => Vector.ofFn fun i : Fin 35 => vs[35*j+i.val]!
  let r := field 0
  let a := field 1
  let b := field 2
  let c := field 3
  let d := field 4
  let (pa,pc) := energies p a c
  let (pb,pd) := energies p b d
  let (qa,qb) := energies q a b
  let (qc,qd) := energies q c d
  return corner p q r a pa qa && corner p q r b pb qb &&
    corner p q r c pc qc && corner p q r d pd qd

end Replay

open Replay
def ints (line : List String) : IO (Array Int) := do
  let some xs := line.mapM String.toInt? | throw (IO.userError "invalid integer")
  return xs.toArray

def main : IO Unit := do
  let input ← IO.getStdin
  let head ← ints ((← input.getLine).trimAscii.toString.splitOn " ")
  unless head.size == 14 && lower > 4*padding do throw (IO.userError "invalid header")
  let a : Row := Vector.ofFn fun i => head[i.val]!
  let b : Row := Vector.ofFn fun i => head[7+i.val]!
  for r in [a,b] do
    unless r.all (· ≥ 0) && r.foldl (·+·) 0 == resolution &&
        (List.finRange 35).all (fun k => mass (fun i => r[i]) k > 0) do
      throw (IO.userError "invalid endpoint")
  let u := root false
  let v := root true
  unless anchor u v a && anchor v u b do throw (IO.userError "missed end of chord")
  let chord : Replay.Shot := ⟨a,b,resolution⟩
  let mut pending := [(chord,chord)]
  let mut passed := 0
  let mut nearby := 0
  repeat
    let (p,q)::tail := pending | break
    pending := tail
    match (← input.getLine).trimAscii.toString.splitOn " " with
    | ["X"] =>
      let (l,h) := p.halves
      pending := (h,q)::(l,q)::pending
    | ["Y"] =>
      let (l,h) := q.halves
      pending := (p,h)::(p,l)::pending
    | ["L"] =>
      unless (p.near u && q.near v) || (p.near v && q.near u) do
        throw (IO.userError "outside local boxes")
      nearby := nearby + 1
    | "B"::args =>
      unless exclude p q (← ints args) do throw (IO.userError s!"invalid rectangle {passed}")
      passed := passed + 1
    | _ => throw (IO.userError "incomplete or malformed tree")
  unless (← input.getLine).isEmpty do throw (IO.userError "trailing records")
  IO.println s!"Chord cover: {passed} strict exclusions and {nearby} local inclusions"
