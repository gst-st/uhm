import TripleRegroup

/-! Clear the four triple masses in the observed quartet statistic.
Every inverse is cancelled under its own positivity hypothesis. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind

variable {F : Type} [Field F] {a b c d : F}

def qsq (x : F) : F := x*x

def qden (a b c d : F) : F :=
  let A := b+c+d
  let B := a+c+d
  let C := a+b+d
  let D := a+b+c
  (A*B*C*D)*(A*B*C*D)

def qnum (a b c d : F) : F :=
  let A := b+c+d
  let B := a+c+d
  let C := a+b+d
  let D := a+b+c
  qsq (a*b*(c-d)*A*B) + qsq (a*c*(b-d)*A*C) + qsq (a*d*(b-c)*A*D) +
    qsq (b*c*(a-d)*B*C) + qsq (b*d*(a-c)*B*D) + qsq (c*d*(a-b)*C*D)

theorem coeff_cancel (h : a+b+c ≠ 0) :
    qcoeff a b c * (a+b+c) = a*b := by
  rw [qcoeff, mul_assoc, Field.div_mul_cancel h, mul_one]

private theorem clear_one {P X Y : F} (h : P = X*Y*(a+b+d)*(a+b+c))
    (hc : a+b+c ≠ 0) (hd : a+b+d ≠ 0) :
    qdiff a b c d * (P*P) = qsq (a*b*(c-d)*X*Y) := by
  have cleared : (qcoeff a b d - qcoeff a b c) * ((a+b+d)*(a+b+c)) = a*b*(c-d) := by
    rw [sub_mul, ← mul_assoc, coeff_cancel hd,
        mul_comm (a+b+d) (a+b+c), ← mul_assoc (qcoeff a b c), coeff_cancel hc]
    blind_ring
  have flip : qdiff a b c d = qsq (qcoeff a b d - qcoeff a b c) := by
    unfold qdiff qsq
    blind_ring
  rw [flip, ← cleared, h]
  unfold qsq
  ac_rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

theorem qden_pos (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    0 < qden a b c d := by
  have h := OrderedRing.mul_pos (OrderedRing.mul_pos (OrderedRing.mul_pos
    (pos_sum (pos_sum hb hc) hd) (pos_sum (pos_sum ha hc) hd))
    (pos_sum (pos_sum ha hb) hd)) (pos_sum (pos_sum ha hb) hc)
  exact OrderedRing.mul_pos h h

theorem clear_quartet (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) :
    qspread a b c d * qden a b c d = qnum a b c d := by
  let A := b+c+d
  let B := a+c+d
  let C := a+b+d
  let D := a+b+c
  let P := A*B*C*D
  have nonzero : ∀ {x y z : F}, 0 < x → 0 < y → 0 < z → x+y+z ≠ 0 :=
    fun hx hy hz => nz (pos_sum (pos_sum hx hy) hz)
  have ab := clear_one (P := P) (X := A) (Y := B) rfl
    (nonzero ha hb hc) (nonzero ha hb hd)
  have ac := clear_one (P := P) (X := A) (Y := C) (by unfold P A B C D; ac_rfl)
    (nonzero ha hc hb) (nonzero ha hc hd)
  have ad := clear_one (P := P) (X := A) (Y := D) (by unfold P A B C D; ac_rfl)
    (nonzero ha hd hb) (nonzero ha hd hc)
  have bc := clear_one (P := P) (X := B) (Y := C) (by unfold P A B C D; ac_rfl)
    (nonzero hb hc ha) (nonzero hb hc hd)
  have bd := clear_one (P := P) (X := B) (Y := D) (by unfold P A B C D; ac_rfl)
    (nonzero hb hd ha) (nonzero hb hd hc)
  have cd := clear_one (P := P) (X := C) (Y := D) (by unfold P A B C D; ac_rfl)
    (nonzero hc hd ha) (nonzero hc hd hb)
  change qspread a b c d * (P*P) = _
  rw [qspread, right_distrib, right_distrib, right_distrib, right_distrib, right_distrib,
    ab, ac, ad, bc, bd, cd]
  rfl

end UHM.Triples
