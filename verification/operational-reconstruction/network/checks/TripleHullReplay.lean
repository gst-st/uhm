import TripleBase

/-! Replay the joint secant certificates from triple_hull.py --stream.
Only a support and a rectangular array of trials are supplied. Reconstruct
the two hulls and enclose their signed errors here, outside the kernel. -/
set_option autoImplicit false
open UHM.Triples
namespace HullReplay

abbrev Row := Vector Int 7
abbrev Dir := Vector Int 35
def blocks := Vector.ofFn fun e : Fin 21 => (List.finRange 35).filter (hits e)

structure Vertex where
  p : Row
  m : Dir
  z : Dir

structure Interval where
  lo : Int
  hi : Int

def point (a d : Int) : Interval := ⟨a/d,-((-a)/d)⟩

/-- The part of the interpolated trial supported on positive masses,
divided by the interpolated mass, is a convex combination of active z/m
values. If all masses vanish, the ratio is unused. -/
def ratios {n : Nat} (vs : Vector Vertex n) (t : Fin 35) : Rat × Rat := Id.run do
  let mut range : Option (Rat × Rat) := none
  for v in vs do
    if v.m[t] > 0 then
      let r := Rat.divInt v.z[t] v.m[t]
      let (lo,hi) := range.getD (r,r)
      range := some (min lo r,max hi r)
  return range.getD (0,0)

def base (v : Vertex) (a b : Fin 7) (t : Fin 35) : Interval :=
  if v.m[t] == 0 then ⟨0,0⟩ else point (v.p[a]*v.p[b]*v.z[t]) v.m[t]

/-- For one zero mass the missing trial contributes through a coefficient
between 0 and 1/4. The sign of that trial determines which end is lower. -/
def boundary (x : Vertex) (z : Int) (a b : Fin 7) (t : Fin 35) : Interval :=
  let m := x.m[t]
  let c := -4*x.p[a]*x.p[b]*x.z[t]
  let d := m*m*z
  ⟨(c+min 0 d)/(4*m),-((-(c+max 0 d))/(4*m))⟩

def correction (x y : Vertex) (range : Rat × Rat) (a b : Fin 7) (t : Fin 35) : Interval :=
  let u := x.m[t]
  let v := y.m[t]
  if u == 0 then
    if v == 0 then ⟨0,0⟩ else boundary y x.z[t] a b t
  else if v == 0 then boundary x y.z[t] a b t
  else
    -- Clear u*v. The mixed coefficient factors into two differences.
    let c := (x.p[a]*x.p[b]*v-y.p[a]*y.p[b]*u)*(y.z[t]-x.z[t])
    let d := (x.p[a]*v-y.p[a]*u)*(y.p[b]*u-x.p[b]*v)
    let eval (r : Rat) := point (c*r.den+d*r.num) (u*v*r.den)
    let l := eval range.1
    let r := eval range.2
    ⟨min l.lo r.lo,max l.hi r.hi⟩

/-- Sum all five signed contributions before any absolute value. -/
def response (f : Fin 7 → Fin 7 → Fin 35 → Interval) : Vector Interval 21 :=
  Vector.ofFn fun e =>
    let (a,b) := pair e
    blocks[e].foldl (fun s t =>
      let w := f a b t
      ⟨s.lo+w.lo,s.hi+w.hi⟩) ⟨0,0⟩

/-- Keep a single vertex pair across all edges, including the option of
zero correction. Each energy has implicit denominator (2n)^2. -/
def energies {n : Nat} (ps : Vector Row n) (zs : Vector Dir n) : Vector Int n := Id.run do
  let vs := ps.zipWith (fun p z => Vertex.mk p (Vector.ofFn (mass fun i => p[i])) z) zs
  let ranges := Vector.ofFn (ratios vs)
  let mut cs := #[Vector.replicate 21 (Interval.mk 0 0)]
  for k in List.finRange n do
    for l in List.finRange n do
      if k < l then
        cs := cs.push (response fun a b t => correction vs[k] vs[l] ranges[t] a b t)
  let den : Int := 2*n
  let mul : Int := n-1
  return vs.map fun v =>
    let y := response (base v)
    cs.foldl (fun peak c =>
      let energy := total fun e : Fin 21 =>
        let lo := den*y[e].lo + mul*c[e].lo
        let hi := den*y[e].hi + mul*c[e].hi
        (max (-lo) hi)^2
      max peak energy) 0

def read : IO Dir := do
  let line ← (← IO.getStdin).getLine
  let some xs := (line.trimAscii.toString.splitOn " ").mapM String.toInt? |
    throw (IO.userError "invalid integer")
  if h : xs.toArray.size = 35 then return ⟨xs.toArray,h⟩
  throw (IO.userError "expected 35 entries")

def trial : IO Dir := do
  let z ← read
  for i in List.finRange 7 do
    unless total (fun t : Fin 35 => if has t i then z[t] else 0) == 0 do
      throw (IO.userError "unbalanced trial")
  return z

/-- The threshold is in millionths. The trial rows are left-major. -/
def replay {m n : Nat} (xs : Vector Row m) (ys : Vector Row n) (scale target : Int) : IO Nat := do
  unless m > 0 && n > 0 && scale > 0 && target > 0 do throw (IO.userError "invalid parameters")
  for p in xs.toList ++ ys.toList do
    unless p.all (· ≥ 0) && p.foldl (·+·) 0 == scale do throw (IO.userError "invalid vertex")
  let h ← read
  let field ← Vector.ofFnM fun _ : Fin m => Vector.ofFnM fun _ : Fin n => trial
  let left := Vector.ofFn fun j : Fin n => energies xs (field.map fun row => row[j])
  let right := field.map (energies ys)
  let a : Int := (2*m)^2
  let b : Int := (2*n)^2
  for i in List.finRange m do
    for j in List.finRange n do
      let tangent := total fun t : Fin 35 => h[t]*(2*field[i][j][t]-h[t])
      unless tangent > 0 do throw (IO.userError s!"nonpositive tangent at {i},{j}")
      let lhs : Int := (left[j][i]*b+right[i][j]*a)*10^12
      let rhs : Int := 2*a*b*(scale*target)^2*tangent
      unless lhs < rhs do
        throw (IO.userError s!"failed energy bound at {i},{j}")
  return m*n

def mixture (p : Row) (size den : Int) : Vector Row 7 :=
  Vector.ofFn fun i => Vector.ofFn fun j => (den-1)*p[j] + if i == j then size else 0

def paired (p q : Row) (size den target : Int) : IO Nat :=
  replay (mixture p size den) (mixture q size den) (den*size) target

end HullReplay
open HullReplay

def main : IO Unit := do
  let primary ← paired
    #v[1026555970,2479789908,6038791953,10822018521,11364992600,14556049703,53711801345]
    #v[10736302640,8314154595,6355127990,31336563897,20090024829,9138977754,14028848295]
    (10^11) 7500 500
  let secondary ← paired
    #v[1825347286,3598624524,4028909914,6254039353,10019491141,11755831943,62517755839]
    #v[10039721437,2688068183,7272652647,31679568553,19612970988,14612272404,14094745788]
    (10^11) 300 499
  let sparse ← paired #v[0,0,0,1,2,3,4] #v[4,3,2,1,0,0,0] 10 50 499
  unless (← (← IO.getStdin).getLine).isEmpty do throw (IO.userError "trailing data")
  IO.println s!"Joint secant bounds verified at {primary+secondary+sparse} corners"
