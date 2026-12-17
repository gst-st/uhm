import Std

/-!
Independent exact test of the local degree-11 and global cubic certificates.
The kernel checks integer inequalities (positive/negative mass and
packed digitwise order). No native evaluation, rational approximation or
expanded coefficient tables. See the accompanying mathematical proof for
the reduction from real inputs to these finite comparisons.
-/
set_option autoImplicit false
namespace UHM.Triples.LocalCertificate

/-- Positive and negative parts, with nonnegative coefficients.
The four gaps are after adding back the common top-five tilt u. -/
private def forms (j a b c d : Nat) : Nat × Nat × Nat × Nat :=
  match j with
  | 1 => (a*b + 11*a*c + 11*a*d + 28*b*c + 27*b*d + 44*c*c + 14*d*d,
          31*c*d,
          10*a*c + 14*a*d + 28*b*c + 33*b*d + 44*c*c,
          43*c*d + 16*d*d)
  | 2 => (20*a*c + 13*a*d + 40*b*c + 28*b*d + 30*c*c + 11*d*d,
          19*c*d,
          20*a*c + b*b + 40*b*c + 30*c*c + 20*d*d,
          4*a*a + a*b + 23*b*d + 25*c*d)
  | _ => (3*a*b + 12*a*c + 12*a*d + 6*b*b + 34*b*c + 14*b*d + 35*c*c,
          0,
          11*a*a + 13*a*b + 2*a*c + 14*b*b + 10*b*c + 14*c*c,
          0)

private def sq (a : Nat) := a * a

/-- Cleared quartet inequality, evaluated on nonnegative integers. -/
def sides (j x y z w u extra : Nat) : Nat × Nat :=
  let r := x + 2*y + 3*z + 4*w + extra
  let i := y + (if j = 1 then u else 0)
  let k := z + (if j = 2 then u else 0)
  let d := w + (if j = 3 then u else 0)
  let c := k + d
  let b := i + c
  let a := x + b
  let A := b+c+d
  let B := a+c+d
  let C := a+b+d
  let D := a+b+c
  let (ap, an, bp, bn) := forms j x i k d
  let num := sq (a*b*k*A*B) + sq (a*c*(i+k)*A*C) + sq (a*d*i*A*D) +
    sq (b*c*(x+i+k)*B*C) + sq (b*d*(x+i)*B*D) + sq (c*d*x*C*D)
  let den := sq (A*B*C*D)
  ((r*ap + 5*u*bp)*den, (r*an + 5*u*bn)*den + 360*(r+5*u)*num)

/-- All monomials are homogeneous of degree 11. The exponent of x
is redundant. The next four exponents fit in base 12. The last variable
extra is linear, so two blocks of 12⁴ digits suffice. -/
def unit (i : Nat) : Nat := 1 <<< (64*i)
def high (count : Nat) : Nat := ((unit count - 1) / (unit 1 - 1)) * (unit 1 / 2)

def test (j : Nat) : Bool :=
  let (l,r) := sides j 1 1 1 1 1 1
  let (a,b) := sides j 1 (unit 1) (unit 12) (unit 144) (unit 1728) (unit 20736)
  let mask := high (2*12^4)
  l + r < unit 1 / 2 && ((a + mask - b) &&& mask == mask)

theorem local_one : test 1 = true := by decide +kernel
theorem local_two : test 2 = true := by decide +kernel
theorem local_three : test 3 = true := by decide +kernel

/-- Each row consists of a population and its membership in the
first five positions. Enumerate subsets by taking or skipping each row. -/
private def subsets : Nat → List (Nat × Nat) → List (List (Nat × Nat))
  | 0, _ => [[]]
  | _+1, [] => []
  | n+1, a::as => (subsets n as).map (a :: ·) ++ subsets (n+1) as

private def contribution (r u : Nat) (q : List (Nat × Nat)) : Nat × Nat :=
  match q with
  | [(a,i), (b,j), (c,k), (d,l)] =>
    let (ap, an, bp, bn) := forms (i+j+k+l-1) (a-b) (b-c) (c-d) d
    (r*ap + 5*u*bp, r*an + 5*u*bn)
  | _ => (0,0)

/-- Compare 7 (24 t³ - ∑ H) with 716 t² min p. The subtractions
a-b, b-c, c-d are sums of consecutive gaps. -/
def cubic (x y z w u v g : Nat) : Nat × Nat :=
  let f := v + g
  let e := u + f
  let d := w + e
  let c := z + d
  let b := y + c
  let a := x + b
  let r := x + 2*y + 3*z + 4*w + 6*v + 7*g
  let t := r + 5*u
  let rows := subsets 4 [(a,1),(b,1),(c,1),(d,1),(e,1),(f,0),(g,0)]
  let terms := rows.map (contribution r u)
  (168*t*t*t + 7*(terms.map Prod.snd).sum,
   716*g*t*t + 7*(terms.map Prod.fst).sum)

def cubicTest : Bool :=
  let (l,r) := cubic 1 1 1 1 1 1 1
  let (a,b) := cubic 1 (unit 1) (unit 4) (unit 16) (unit 64) (unit 256) (unit 1024)
  let mask := high (4^6)
  l + r < unit 1 / 2 && ((a + mask - b) &&& mask == mask)

theorem floor_certificate : cubicTest = true := by decide +kernel

end UHM.Triples.LocalCertificate
