import TripleSound
/-!
One positive circuit is used for the integer certificate and its ordered-field
conclusion. Signs are separated into two nonnegative polynomials of the
same degree. Zeros in homogeneous circuits are typed by their monomials.
-/
set_option autoImplicit false
namespace UHM.Triples.LocalCertificate
open Lean.Grind Poly
/-- Positive and negative parts, with nonnegative coefficients.
The four gaps are after adding back the common top-five tilt u. -/
def forms (j : Nat) (a b c d : P) : P × P × P × P :=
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
          0*a*a,
          11*a*a + 13*a*b + 2*a*c + 14*b*b + 10*b*c + 14*c*c,
          0*a*a)


def x := P.var .a
def y := P.var .b
def z := P.var .c
def w := P.var .d
def u := P.var .e
def extra := P.var .f
def tilt (j k : Nat) : P := if j = k then u else 0*u
def i (j : Nat) := y + tilt j 1
def k (j : Nat) := z + tilt j 2
def d (j : Nat) := w + tilt j 3
def c (j : Nat) := k j + d j
def b (j : Nat) := i j + c j
def a (j : Nat) := x + b j
def r := x + 2*y + 3*z + 4*w + extra
def t := r + 5*u

def major (j : Nat) : P × P :=
  let (ap,an,bp,bn) := forms j x (i j) (k j) (d j)
  (r*ap + 5*u*bp, r*an + 5*u*bn)

def sq (v : P) := v*v
def den (j : Nat) : P :=
  let a := a j
  let b := b j
  let c := c j
  let d := d j
  sq ((b+c+d)*(a+c+d)*(a+b+d)*(a+b+c))

def num (j : Nat) : P :=
  let a := a j
  let b := b j
  let c := c j
  let d := d j
  let i := i j
  let k := k j
  let A := b+c+d
  let B := a+c+d
  let C := a+b+d
  let D := a+b+c
  sq (a*b*k*A*B) + sq (a*c*(i+k)*A*C) + sq (a*d*i*A*D) +
    sq (b*c*(x+i+k)*B*C) + sq (b*d*(x+i)*B*D) + sq (c*d*x*C*D)

def test (j : Nat) :=
  check localKey 11 (2*12^4) ((major j).1 * den j)
    ((major j).2 * den j + 360*t*num j)

theorem local_one : test 1 = true := by decide +kernel
theorem local_two : test 2 = true := by decide +kernel
theorem local_three : test 3 = true := by decide +kernel

variable {F : Type} [Field F]
attribute [local instance] Semiring.natCast

@[simp] theorem eval_add (v : Vec F) (p q : P) :
    (p+q).eval v = p.eval v + q.eval v := rfl
@[simp] theorem eval_mul (v : Vec F) (p q : P) :
    (p*q).eval v = p.eval v * q.eval v := rfl
@[simp] theorem eval_num (v : Vec F) (n : Nat) :
    (OfNat.ofNat n : P).eval v = (OfNat.ofNat n : F) :=
  Semiring.natCast_eq_ofNat n

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

theorem cleared (j : Nat) (hj : j = 1 ∨ j = 2 ∨ j = 3)
    (v : Vec F) (hv : ∀ i, 0 ≤ v i) :
    (major j).2.eval v * (den j).eval v +
      360*t.eval v*(num j).eval v ≤ (major j).1.eval v * (den j).eval v := by
  have cert : test j = true := by
    rcases hj with rfl | rfl | rfl
    · exact local_one
    · exact local_two
    · exact local_three
  unfold test at cert
  simpa only [eval_add,eval_mul,eval_num v 360] using sound local_injective cert v hv

end UHM.Triples.LocalCertificate
