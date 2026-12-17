import TripleRecord

/-! Independent interval reconstruction of the two integer strips. The
four Hessian tests use only the congruence for the untilted problem.
One symmetric polynomial step recentres each transformed matrix. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Grid
open UHM.Triples.Enclosure

def counts : Vector Int 12 :=
  #v[1026555973,2479789907,6038791952,10822018514,11364992597,14556049688,
     10736302645,8314154594,6355127996,31336563911,20090024835,9138977750]

def denom : Int := 10^11
def limit : Int := 12
def trial : Int := 4994368923149319209^2 * (unit*10^6) / 10^44
def shift (i : Fin 12) : Int := unit*counts[i] - denom*read Witness.centre 0 i
def size (i : Fin 12) : Int :=
  (absI (shift i) + limit*unit + denom - 1) / denom

def covered (i : Fin 12) : Bool :=
  absI (shift i) + denom*(radius+extent) < (limit+1)*unit &&
  2*(absI (shift i) + denom*radius) < unit &&
  absI (shift i) + limit*unit ≤ size i*denom

theorem counts_covered : all 12 covered = true := by decide +kernel

theorem trial_level :
    trial*10^44 ≤ 4994368923149319209^2*(unit*10^6) ∧
    4994368923149319209^2*(unit*10^6) < (trial+1)*10^44 := by decide +kernel

def point (i : Fin 15) : B :=
  ⟨if i.val = 12 then trial else read Witness.centre 0 i,0⟩

def tilt (k : Nat) (sg : Int) : Vector B 15 :=
  Vector.ofFn fun i : Fin 15 =>
    ⟨(point i).m + (if i.val = k then sg*(unit/8) else 0),
     if h : i.val < 12 then size ⟨i.val,h⟩ else 0⟩

def tiltedOK (w : Mat 35 28) (k : Nat) (sg : Int) : Bool :=
  let s := system w (tilt k sg) 4
  let u := input Witness.transform 12 12
  let g := times (mul (mul u s.hessian) (tr u)) (-1)
  let raw := minus (times (eye 12) 3) g
  let c : Mat 12 12 := make fun i j => ⟨raw[i][j].m,0⟩
  s.ok && pd (mul (mul c g) (tr c))

structure Affine where
  normal : Vector Int 12
  intercept : Int
  error : Int

def sum12 (f : Fin 12 → Int) := Fin.foldl 12 (fun x i => x+f i) (0 : Int)

def tangent (x : B) (df : Fin 12 → B) : Affine :=
  ⟨Vector.ofFn fun i => unit*(df i).m,
   denom*unit*x.m + sum12 (fun i => shift i*(df i).m),
   denom*unit*x.r + sum12 (fun i => (absI (shift i) + limit*unit)*(df i).r)⟩

/-- Round the normal and intercept down. Pay for one rounding unit
per free count and one for the intercept, even at a closed endpoint. -/
def strip (upper : Int) (v : Affine) : List Int :=
  let round := fun x : Int => x*10^14 / (unit*unit)
  v.normal.toList.map round ++
    [round v.intercept, -(round (-(8*upper+v.error)))+12*limit+1]

def replay (_ : Unit) : Bool × List (List Int) :=
  let w := input Witness.frame 35 28
  let res := system w (Vector.ofFn point) 0
  let a := res.residual[0][0]
  let b := res.residual[1][0]
  let c := res.residual[2][0]
  let da := fun i : Fin 12 => res.jac[0][i.val]
  let db := fun i : Fin 12 => res.jac[1][i.val]
  let dc := fun i : Fin 12 => res.jac[2][i.val]
  let t := point 13*a + (point 14*b).times 2 + (1-point 13)*c
  let v := t - (a*a + (b*b).times 2 + c*c).times 2
  let f := tangent v fun i =>
    res.residual[i.val+3][0] - (a*da i + (b*db i).times 2 + c*dc i).times 4
  let upper := f.intercept + f.error + limit*sum12 (fun i => absI f.normal[i])
  (res.ok && upper > 0 && [13,14].all (fun k => tiltedOK w k 1 && tiltedOK w k (-1)),
   [strip upper (tangent (a-c) fun i => da i-dc i),
    strip upper (tangent (b.times 2) fun i => (db i).times 2)])

end UHM.Triples.Enclosure.Grid
