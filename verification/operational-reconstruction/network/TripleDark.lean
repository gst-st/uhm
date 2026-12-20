import TripleNested

/-! Scalar estimates for the two least populated sites and the packing
bound at gain 7/500. The two trace inequalities, the cut estimate and
the geometric packing argument are separate inputs. -/
set_option autoImplicit false
namespace UHM.Triples.Dark
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast

variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
variable [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

open OrderedAdd (add_le_add sub_nonneg_iff)

omit [DecidableEq F] in
private theorem np (n : Nat) (h : 0 < n) : (0:F) < OfNat.ofNat n := by
  rw [← natCast_eq_ofNat n]
  exact OrderedRing.pos_natCast_of_pos n h

/-- Projection onto the node kernel costs one tenth of this expression. -/
theorem dark_projection (f : Fin 5 → F) (m : F)
    (lo : ∀ i, 0 ≤ f i) (hi : ∀ i, f i ≤ m) :
    9*sqNorm f - total f * total f ≤ 20*(m*m) := by
  let z := fun i => m - f i
  have hz (i) : 0 ≤ z i := sub_nonneg_iff.mpr (hi i)
  have sum : total z = 5*m - total f := by
    unfold z
    rw [sum_sub, sum_const]
    exact congrArg (fun x => x*m-total f) (natCast_eq_ofNat 5)
  -- The second factor is 8 fᵢ plus the sum of the other four gaps.
  have factor (i) : 0 ≤ 9*f i + (4*m - total f) := by
    have le : z i ≤ total z := by
      rw [← sum_delta z i]
      apply sum_mono
      intro j
      by_cases h : j = i
      · rw [ite_eq_left h]
        exact Std.IsPreorder.le_refl _
      · rw [ite_eq_right h]
        exact hz j
    have p := add_le_add (scale_ineq (np 8 (by decide)) (lo i)) (sub_nonneg_iff.mpr le)
    rw [mul_zero, add_zero, sum] at p
    refine Eq.mp (congrArg (fun x => 0 ≤ x) ?_) p
    unfold z
    rw [show (9:F)=8+1 from ofNat_add 8 1, show (5:F)=4+1 from ofNat_add 4 1]
    blind_ring
  have slack := total_nonneg (fun i => nonneg_prod (hz i) (factor i))
  have split (a : F) : (m-a)*(9*a + (4*m - total f)) =
      9*(m*a-a*a) + (4*m-total f)*(m-a) := by blind_ring
  unfold z at slack
  simp only [split, sum_add, sum_mul] at slack
  rw [sum, sum_sub, sum_mul] at slack
  apply sub_nonneg_iff.mp
  refine Eq.mp (congrArg (fun x => 0 ≤ x) ?_) slack
  unfold sqNorm
  rw [show (9:F)=4+5 from ofNat_add 4 5, show (20:F)=4*5 from ofNat_mul 4 5]
  blind_ring

/-- For an individual coefficient f = xy/(s+h), the other
population h is at least s/2 and xy = u s². -/
theorem dark_entry {f s h u : F} (pos : 0 < s) (bright : s ≤ 2*h)
    (lo : 0 ≤ f) (entry : f*(s+h) = u*(s*s)) :
    3*f ≤ 2*s*u := by
  have scaled : s*(3*f) ≤ s*(2*s*u) := by
    apply sub_nonneg_iff.mp
    rw [show s*(2*s*u) = 2*(u*(s*s)) by ac_rfl, ← entry,
        show 2*(f*(s+h))-s*(3*f) = f*(2*h-s) by
          rw [show (3:F)=2+1 from ofNat_add 2 1]
          blind_ring]
    exact nonneg_prod lo (sub_nonneg_iff.mpr bright)
  simpa only [←mul_assoc, Field.inv_mul_cancel (nz pos), one_mul]
    using scale_ineq (pos_inv pos) scaled

/-- The squared norm of the projected dark edge is at most
8(su)²/9 when each coefficient is at most 2su/3. -/
theorem dark_norm (f : Fin 5 → F) {s u : F}
    (lo : ∀ i, 0 ≤ f i) (hi : ∀ i, 3*f i ≤ 2*s*u) :
    9*(9*sqNorm f - total f * total f) ≤ 80*(s*s)*(u*u) := by
  have h := dark_projection (fun i => 3*f i) (2*s*u)
    (fun i => nonneg_prod (Preorder.le_of_lt (np 3 (by decide))) (lo i)) hi
  rw [sqNorm_scale, sum_mul,
      show (3*total f)*(3*total f) = (3*3)*(total f*total f) by ac_rfl,
      ← ofNat_mul 3 3, ← mul_sub,
      show 20*(2*s*u*(2*s*u)) = (20*(2*2))*(s*s)*(u*u) by ac_rfl,
      ← ofNat_mul 2 2, ← ofNat_mul 20 4] at h
  exact h

/-- The two trace estimates use the same cut costs as `Nested.nested`.
Here the dark edge contributes at most 16/9 times u² after rescaling. -/
theorem nested {s u g b c : F} (hu : 4*u ≤ 1)
    (two : 36*g ≤ s*s*(16*(u*u)+9*(1-2*u)*b))
    (three : 72*g ≤ s*s*(16*(u*u)+9*(1-2*u)*c))
    (cuts : 4*(4*b+3*c) ≤ 45) :
    1440*g ≤ s*s*(405*(1-2*u)+448*(u*u)) := by
  have half : 2*u ≤ 1 := by
    have p := add_le_add hu OrderedRing.zero_le_one
    rw [add_zero, ← ofNat_add 1 1, show (4:F)=2*2 from ofNat_mul 2 2, mul_assoc] at p
    have h : (0:F) < 2 := np 2 (by decide)
    simpa only [← mul_assoc, Field.inv_mul_cancel (nz h), one_mul]
      using scale_ineq (pos_inv h) p
  have h := add_le_add (scale_ineq (np 16 (by decide)) two)
    (scale_ineq (np 12 (by decide)) three)
  rw [← mul_assoc 16 36, ← mul_assoc 12 72, ← right_distrib,
      ← ofNat_mul 16 36, ← ofNat_mul 12 72, ← ofNat_add 576 864] at h
  have cut := Chord.scale cuts (nonneg_prod (show (0:F) ≤ 9 from Preorder.le_of_lt (np 9 (by decide)))
    (sub_nonneg_iff.mpr half))
  have bound := Chord.scale (add_le_add cut (Std.IsPreorder.le_refl (448*(u*u))))
    (square_nonneg s)
  rw [show 9*(1-2*u)*45 = 405*(1-2*u) by
        rw [show (405:F)=9*45 from ofNat_mul 9 45]
        ac_rfl] at bound
  refine Std.IsPreorder.le_trans _ _ _ h (Std.IsPreorder.le_trans _ _ _ (Std.le_of_eq ?_) bound)
  rw [show (448:F)=28*16 from ofNat_mul 28 16, show (28:F)=16+12 from ofNat_add 16 12,
      show (16:F)=4*4 from ofNat_mul 4 4, show (12:F)=4*3 from ofNat_mul 4 3]
  blind_ring

/-- Here g is squared gain, s = x+y and u = xy/s². -/
theorem weighted_square {x y u g : F} (hx : 0 ≤ x) (hxy : x ≤ y)
    (hu : 0 ≤ u) (hu4 : 4*u ≤ 1)
    (rel : u*((x+y)*(x+y)) = x*y)
    (cap : 1440*g ≤ (x+y)*(x+y)*(405*(1-2*u) + 448*(u*u))) :
    625*g ≤ 49*(x+2*y)*(x+2*y) := by
  have nge (i j : Nat) (h : i ≤ j) : (OfNat.ofNat i : F) ≤ OfNat.ofNat j := by
    rw [← natCast_eq_ofNat, ← natCast_eq_ofNat]
    exact OrderedRing.natCast_le_natCast_of_le i j h
  have q := scale_ineq (np 112 (by decide)) (Chord.scale hu4 hu)
  rw [mul_one, mul_comm u (4*u), mul_assoc, ← mul_assoc 112, ← ofNat_mul 112 4] at q
  have h := Std.le_trans cap (Chord.scale (OrderedAdd.add_le_right _ q) (square_nonneg (x+y)))
  have e : (x+y)*(x+y)*(1-2*u) = x*x+y*y := by
    rw [mul_sub, mul_one, mul_comm 2 u, ← mul_assoc, mul_comm _ u, rel,
        show (2:F) = 1+1 from ofNat_add 1 1]
    blind_ring
  rw [left_distrib, ← mul_assoc _ 405, mul_comm _ 405, mul_assoc 405, e,
    ← mul_assoc _ 112, mul_comm _ 112, mul_assoc 112, mul_comm _ u, rel] at h
  have s : 0 ≤ x*x+y*y := by
    simpa only [add_zero] using add_le_add (square_nonneg x) (square_nonneg y)
  have a := Chord.scale (nge 405 448 (by decide)) s
  rw [mul_comm _ 405, mul_comm _ 448, show (448:F) = 112*4 from ofNat_mul 112 4,
      mul_assoc] at a
  have w : 4*(x*x+y*y)+x*y ≤ (x+2*y)*(x+2*y) := by
    apply sub_nonneg_iff.mp
    rw [show (x+2*y)*(x+2*y)-(4*(x*x+y*y)+x*y) = 3*x*(y-x) by
      rw [show (4:F) = 2*2 from ofNat_mul 2 2, show (3:F) = 2+1 from ofNat_add 2 1,
          show (2:F) = 1+1 from ofNat_add 1 1]
      blind_ring]
    exact nonneg_prod (nonneg_prod (OrderedRing.ofNat_nonneg 3) hx) (sub_nonneg_iff.mpr hxy)
  have m := Std.le_trans h (OrderedAdd.add_le_left a _)
  rw [← left_distrib] at m
  have k := scale_ineq (np 625 (by decide))
    (Std.le_trans m (scale_ineq (np 112 (by decide)) w))
  rw [← mul_assoc 625 112, ← ofNat_mul 625 112] at k
  have r := Chord.scale (nge 70000 70560 (by decide)) (square_nonneg (x+2*y))
  rw [mul_comm _ 70000, mul_comm _ 70560, show (70560:F) = 1440*49 from ofNat_mul 1440 49,
      mul_assoc 1440, ← mul_assoc 49] at r
  have p : (0 : F) < 1440 := np 1440 (by decide)
  have t := Std.le_trans k r
  rw [← mul_assoc 625, mul_comm (625:F), mul_assoc 1440] at t
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz p), one_mul] using scale_ineq (pos_inv p) t

private theorem unsquare {x y γ : F} (hx : 0 ≤ x) (hxy : x ≤ y)
    (cap : 625*(γ*γ) ≤ 49*(x+2*y)*(x+2*y)) :
    25*γ ≤ 7*(x+2*y) := by
  rcases Std.IsLinearPreorder.le_total (25*γ) (7*(x+2*y)) with h | h
  · exact h
  by_cases e : 25*γ = 7*(x+2*y)
  · exact Std.le_of_eq e
  have p : 7*(x+2*y) < 25*γ := Std.lt_iff_le_and_not_ge.mpr
    ⟨h, fun le => e (Std.IsPartialOrder.le_antisymm _ _ le h)⟩
  have s : 0 ≤ x+2*y := by
    simpa only [add_zero] using add_le_add hx (nonneg_prod (OrderedRing.ofNat_nonneg 2)
      (Std.le_trans hx hxy))
  have t := nonneg_prod (OrderedRing.ofNat_nonneg 7) s
  have q : 0 < 25*γ + 7*(x+2*y) :=
    Preorder.lt_of_lt_of_le (Preorder.lt_of_le_of_lt t p)
      (by simpa only [add_zero] using OrderedAdd.add_le_right (25*γ) t)
  have v := OrderedRing.mul_pos (OrderedAdd.sub_pos_iff.mpr p) q
  rw [show (25*γ-7*(x+2*y))*(25*γ+7*(x+2*y)) =
        625*(γ*γ) - 49*(x+2*y)*(x+2*y) by
      rw [show (625:F) = 25*25 from ofNat_mul 25 25, show (49:F) = 7*7 from ofNat_mul 7 7]
      blind_ring] at v
  exact False.elim (Preorder.not_ge_of_lt (OrderedAdd.sub_pos_iff.mp v) cap)

/-- The scalar trace estimate implies the weighted mass bound for
the two least populated sites, even if both are dark. -/
theorem weighted_floor {x y u γ : F} (hx : 0 ≤ x) (hxy : x ≤ y)
    (rel : u*((x+y)*(x+y)) = x*y)
    (cap : 1440*(γ*γ) ≤ (x+y)*(x+y)*(405*(1-2*u)+448*(u*u))) :
    25*γ ≤ 7*(x+2*y) := by
  apply unsquare hx hxy
  by_cases z : x+y = 0
  · rw [z, zero_mul, zero_mul] at cap
    have p : (0:F) < 1440 := np 1440 (by decide)
    have q : γ*γ ≤ 0 := by
      simpa only [← mul_assoc, Field.inv_mul_cancel (nz p), one_mul, mul_zero] using
        scale_ineq (pos_inv p) cap
    rw [mul_assoc 49]
    exact Std.le_trans (by simpa only [mul_zero] using scale_ineq (np 625 (by decide)) q)
      (nonneg_prod (OrderedRing.ofNat_nonneg 49) (square_nonneg _))
  have sq := positive_square z
  have hu : 0 ≤ u := by
    have h := nonneg_prod hx (Std.le_trans hx hxy)
    have p := scale_ineq (pos_inv sq) h
    rw [←rel, mul_zero, mul_comm u, ←mul_assoc, Field.inv_mul_cancel (nz sq), one_mul] at p
    exact p
  have hu4 : 4*u ≤ 1 := by
    have h : 4*(x*y) ≤ (x+y)*(x+y) := by
      apply sub_nonneg_iff.mp
      rw [show (x+y)*(x+y)-4*(x*y) = (y-x)*(y-x) by
        rw [show (4:F) = 2*2 from ofNat_mul 2 2, show (2:F) = 1+1 from ofNat_add 1 1]
        blind_ring]
      exact square_nonneg _
    have p := scale_ineq (pos_inv sq) h
    rw [←rel, ←mul_assoc 4, mul_comm (4*u), ←mul_assoc, Field.inv_mul_cancel (nz sq), one_mul] at p
    exact p
  exact weighted_square hx hxy hu hu4 rel cap

/-- A strictly better gain than 7/500 requires x+2y > 1/20. -/
theorem dark_floor {x y u γ : F} (hx : 0 ≤ x) (hxy : x ≤ y)
    (rel : u*((x+y)*(x+y)) = x*y)
    (cap : 1440*(γ*γ) ≤ (x+y)*(x+y)*(405*(1-2*u)+448*(u*u)))
    (gain : 7 < 500*γ) : 1 < 20*(x+2*y) := by
  have v := scale_ineq (np 20 (by decide)) (weighted_floor hx hxy rel cap)
  rw [← mul_assoc 20 25, ← ofNat_mul 20 25, ← mul_assoc 20 7, mul_comm (20:F), mul_assoc 7] at v
  have p : (0:F) < 7 := np 7 (by decide)
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz p), one_mul] using
    OrderedRing.mul_lt_mul_of_pos_left (Preorder.lt_of_lt_of_le gain v) (pos_inv p)

omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem sum_nonnegative {x y : F} (hx : 0 ≤ x) (hy : 0 ≤ y) : 0 ≤ x+y := by
  simpa only [add_zero] using add_le_add hx hy

theorem residual_floor {a b r : F} (ha : 0 ≤ a) (hab : a ≤ b)
    (hb : b ≤ 1-r) (lo : r ≤ a+2*b) (hr : 0 ≤ r) :
    r*(2-r) ≤ 2*(Nested.residual a+2*Nested.residual b) := by
  have bp := Std.IsPreorder.le_trans _ _ _ ha hab
  have hb' := sub_nonneg_iff.mpr hb
  have b1 := sum_nonnegative hb' hr
  rw [show 1-r-b+r = 1-b by blind_ring] at b1
  have two : (2:F) = 1+1 := ofNat_add 1 1
  apply sub_nonneg_iff.mp
  rcases Std.IsLinearPreorder.le_total r (2*b) with high | low
  · have a1 := sum_nonnegative b1 (sub_nonneg_iff.mpr hab)
    have q := sum_nonnegative hb' b1
    rw [show 1-b+(b-a) = 1-a by blind_ring] at a1
    rw [show 1-r-b+(1-b) = 2-2*b-r by rw [two]; blind_ring] at q
    have u := nonneg_prod (sub_nonneg_iff.mpr high) q
    have v := nonneg_prod ha a1
    have e := sum_nonnegative (sum_nonnegative v v) u
    apply Eq.mp (congrArg (fun x : F => 0 ≤ x) ?_) e
    unfold Nested.residual
    rw [two]
    blind_ring
  · have a2 := Std.IsPreorder.le_trans _ _ _ (scale_ineq (np 2 (by decide)) hab) low
    have u := nonneg_prod ha (sub_nonneg_iff.mpr a2)
    have v := nonneg_prod bp (sub_nonneg_iff.mpr low)
    have q := sum_nonnegative (sum_nonnegative hb' bp) OrderedRing.zero_le_one
    rw [show 1-r-b+b+1 = 2-r by rw [two]; blind_ring] at q
    have t := nonneg_prod (sub_nonneg_iff.mpr lo) q
    have e := sum_nonnegative (sum_nonnegative u (sum_nonnegative v v)) t
    apply Eq.mp (congrArg (fun x : F => 0 ≤ x) ?_) e
    unfold Nested.residual
    rw [two]
    blind_ring

/-- A weighted mass floor of 1/19 after rescaling transfers to
the packing coordinates 22800 φ(t) with outward rounding. -/
theorem axis_floor {a b : F} (ha : 0 ≤ a) (hab : a ≤ b)
    (hb : 19*b ≤ 18) (lo : 1 ≤ 19*(a+2*b)) :
    37 ≤ 722*(Nested.residual a+2*Nested.residual b) ∧
    1168 ≤ 22800*(Nested.residual a+2*Nested.residual b) := by
  have cancel {x y k : F} (pos : 0 < k) (h : k*x ≤ k*y) : x ≤ y := by
    simpa only [← mul_assoc, Field.inv_mul_cancel (nz pos), one_mul]
      using scale_ineq (pos_inv pos) h
  have pos : (0 : F) < 19 := np 19 (by decide)
  let r := (19 : F)⁻¹
  have hr : 19*r = 1 := by rw [mul_comm]; exact Field.inv_mul_cancel (nz pos)
  have top : b ≤ 1-r := by
    apply cancel pos
    rw [Blind.mulSub, mul_one, hr, show (19:F) = 18+1 from ofNat_add 18 1,
      show (18:F)+1-1 = 18 by blind_ring]
    rw [← ofNat_add 18 1]
    exact hb
  have bot : r ≤ a+2*b := by
    apply cancel pos
    rw [hr]
    exact lo
  have h := scale_ineq (np 361 (by decide))
    (residual_floor ha hab top bot (Preorder.le_of_lt (pos_inv pos)))
  have e : 361*(r*(2-r)) = 37 := by
    rw [show (361:F) = 19*19 from ofNat_mul 19 19,
      show 19*19*(r*(2-r)) = 19*r*(19*(2-r)) by ac_rfl,
      Blind.mulSub, hr, one_mul, ← ofNat_mul 19 2,
      show (38:F) = 37+1 from ofNat_add 37 1]
    blind_ring
  rw [e, ← mul_assoc, ← ofNat_mul 361 2] at h
  refine ⟨h, ?_⟩
  apply cancel (np 722 (by decide))
  have k := scale_ineq (np 22800 (by decide)) h
  rw [← ofNat_mul 22800 37, ← mul_assoc, mul_comm (22800:F) 722, mul_assoc] at k
  rw [← ofNat_mul 722 1168]
  apply Std.IsPreorder.le_trans _ _ _ _ k
  have le (i j : Nat) (h : i ≤ j) : (OfNat.ofNat i : F) ≤ OfNat.ofNat j := by
    rw [← natCast_eq_ofNat, ← natCast_eq_ofNat]
    exact OrderedRing.natCast_le_natCast_of_le i j h
  exact le 843296 843600 (by decide)

end UHM.Triples.Dark
