import TripleGram
import TripleOctads

/-! A single scalar controls the upper bound for every experiment. The 105
tests have the same norm. Summing them removes all cross terms except
those between incident triples, with coefficient -6 on a common row. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]
open scoped UHM.Triples.Blind
variable {n : Nat}

/-- Sum of squared differences within the five nonzero positions per pair.
Writing the expression as moments also works for vanishing coefficients. -/
def spread (p : Fin 7 → F) : F :=
  total fun e => 5 * sqNorm (rawCoeff p e) - total (rawCoeff p e) * total (rawCoeff p e)

private theorem expand_square (f : Fin n → F) :
    total f * total f = total (fun i => total (fun j => f i * f j)) := by
  simp only [sum_mul]
  simp only [mul_comm (f _) (total f), sum_mul]

private theorem dot_cell (p : Fin 7 → F) (e : Fin 21) (b c : Fin 35) :
    total (fun j => octad j b * rawCoeff p e b * (octad j c * rawCoeff p e c)) =
      6 * ((if c = b then 5 * (rawCoeff p e b * rawCoeff p e b) else 0) -
             rawCoeff p e b * rawCoeff p e c) := by
  rw [sum_eq (g := fun j => (rawCoeff p e b * rawCoeff p e c) * (octad j b * octad j c))
    (fun _ => by ac_rfl), sum_mul]
  by_cases hb : hits e b = true
  · by_cases hc : hits e c = true
    · rw [octad_inner b c e hb hc]
      by_cases h : b = c
      · subst c
        have ar : (24 : F) = 6 * 5 - 6 := by
          rw [Eq.comm, sub_eq_iff, Eq.comm]
          exact (ofNat_add 24 6).symm.trans (ofNat_mul 6 5)
        rw [ite_eq_left rfl, ite_eq_left rfl, ar]
        blind_ring
      · rw [ite_eq_right h, ite_eq_right (Ne.symm h)]
        blind_ring
    · have h : c ≠ b := fun h => hc (h.symm ▸ hb)
      rw [ite_eq_right h]
      simp [rawCoeff, hc, mul_zero, zero_mul, sub_self]
  · simp [rawCoeff, hb, zero_mul, mul_zero, sub_self]

theorem octad_row (p : Fin 7 → F) (e : Fin 21) :
    total (fun j => response p (octad j) e * response p (octad j) e) =
      6 * (5 * sqNorm (rawCoeff p e) - total (rawCoeff p e) * total (rawCoeff p e)) := by
  simp only [response_dot, expand_square]
  rw [sum_swap]
  unfold sqNorm
  rw [← sum_mul, ← sum_sub, ← sum_mul]
  apply sum_eq
  intro b
  rw [sum_swap]
  simp only [dot_cell, sum_mul, sum_sub]
  rw [sum_only _ b (fun c h => ite_eq_right h), ite_eq_left rfl]

theorem octad_energy (d : Fin n → Fin 7 → F) :
    total (fun j => energy d (octad j)) = 6 * total (fun i => spread (d i)) := by
  unfold energy
  rw [sum_swap, ← sum_mul]
  apply sum_eq
  intro i
  unfold sqNorm
  rw [sum_swap]
  simp only [octad_row, sum_mul, spread]


/-- A design attaining the invariant Gram form already attains the
spread ceiling. This proves optimality without diagonalising a matrix. -/
theorem orbit_attains {g h : F} {d : Fin n → Fin 7 → F} (cert : OrbitGram d g h)
    (j : Fin 105) : energy d (octad j) = g * 8 := by
  rw [orbit_energy cert, octad_norm]
  have zero : pairSum (octad j : Fin 35 → F) = fun _ => 0 := funext (octad_pair j)
  rw [zero]
  simp only [sqNorm, sum_zero, mul_zero, add_zero]

theorem orbit_spread {g h : F} {d : Fin n → Fin 7 → F} (cert : OrbitGram d g h)
    [IsCharP F 0] : total (fun i => spread (d i)) = 140 * g := by
  have eq := octad_energy d
  simp only [orbit_attains cert, sum_const] at eq
  have ar : (Nat.cast 105 : F) * 8 = 6 * 140 := by
    exact (congrArg (· * (8 : F)) (natCast_eq_ofNat 105)).trans
      ((ofNat_mul 105 8).symm.trans (ofNat_mul 6 140))
  apply cancel (a := (6 : F)) (by rw [← natCast_eq_ofNat 6]; exact char_nz 6 (by decide))
  rw [← eq, ← mul_assoc 6, ← ar, mul_assoc, mul_comm (8 : F)]

private def diff (x y : F) : F := (x-y)*(x-y)

private theorem five (a b c d e : F) :
    5 * (a*a + b*b + c*c + d*d + e*e) - (a+b+c+d+e)*(a+b+c+d+e) =
    diff a b + diff a c + diff a d + diff a e + diff b c + diff b d +
    diff b e + diff c d + diff c e + diff d e := by
  have h : (5 : F) = 1+1+1+1+1 := by
    have a : (5 : F) = 4 + 1 := ofNat_add 4 1
    have b : (4 : F) = 3 + 1 := ofNat_add 3 1
    have c : (3 : F) = 2 + 1 := ofNat_add 2 1
    have d : (2 : F) = 1 + 1 := ofNat_add 1 1
    rw [a,b,c,d]
  rw [h]
  unfold diff
  blind_ring

/-- A row has five possible choices of the third label. -/
def rowDifferences (p : Fin 7 → F) (e : Fin 21) : F :=
  let a := rawCoeff p e (Blind.incident e).1
  let b := rawCoeff p e (Blind.incident e).2.1
  let c := rawCoeff p e (Blind.incident e).2.2.1
  let d := rawCoeff p e (Blind.incident e).2.2.2.1
  let f := rawCoeff p e (Blind.incident e).2.2.2.2
  diff a b + diff a c + diff a d + diff a f + diff b c + diff b d +
    diff b f + diff c d + diff c f + diff d f

theorem spread_differences (p : Fin 7 → F) :
    spread p = total (rowDifferences p) := by
  unfold spread
  apply sum_eq
  intro e
  have a : total (rawCoeff p e) = pairSum (rawCoeff p e) e := by
    apply sum_eq
    intro b
    unfold rawCoeff
    cases hits e b <;> rfl
  have b : sqNorm (rawCoeff p e) = pairSum (fun j => rawCoeff p e j * rawCoeff p e j) e := by
    apply sum_eq
    intro j
    unfold rawCoeff
    cases hh : hits e j <;> simp only [hh, ↓reduceIte, Bool.false_eq_true, zero_mul]
  rw [a, b, Blind.expand, Blind.expand, five]
  rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

variable [DecidableEq F]

private theorem cancel_order {a x y : F} (ha : 0 < a) (h : a*x ≤ a*y) : x ≤ y := by
  rcases Std.IsLinearPreorder.le_total x y with hxy | hyx
  · exact hxy
  · by_cases he : y = x
    · rw [he]; exact Std.IsPreorder.le_refl _
    have lt : y < x := Std.lt_iff_le_and_not_ge.mpr
      ⟨hyx, fun hl => he (Std.IsPartialOrder.le_antisymm _ _ hyx hl)⟩
    exact False.elim ((Std.lt_iff_le_and_not_ge.mp
      (OrderedRing.mul_lt_mul_of_pos_left lt ha)).2 h)

/-- Summed-energy convention. Divide by the number of preparations
to compare designs with a fixed total exposure. -/
theorem gain_ceiling {d : Fin n → Fin 7 → F} {g : F} (h : Gain d g) :
    140 * g ≤ total (fun i => spread (d i)) := by
  have le := sum_mono (fun j => h (octad j) (octad_node j))
  simp only [octad_norm, sum_const, octad_energy] at le
  have ar : (Nat.cast 105 : F) * 8 = 6 * 140 := by
    exact (congrArg (· * (8 : F)) (natCast_eq_ofNat 105)).trans
      ((ofNat_mul 105 8).symm.trans (ofNat_mul 6 140))
  apply cancel_order (a := (6 : F)) (by
    rw [← natCast_eq_ofNat 6]; exact OrderedRing.pos_natCast_of_pos _ (by decide))
  rw [← mul_assoc, ← ar, mul_assoc, mul_comm (8 : F)]
  exact le


/-- Bridge to the integer polynomial certificate in triple_ceiling.py.
The per-input estimate is a separate premise, visible in the statement. -/
theorem certified_ceiling {d : Fin n → Fin 7 → F} {g : F} (h : Gain d g)
    (certificate : ∀ i, 15 * spread (d i) ≤ 1) : 2100 * g ≤ (n : F) := by
  have le := sum_mono certificate
  rw [sum_mul, sum_const, mul_one] at le
  have scaled := scale_ineq (a := (15 : F)) (by
    rw [← natCast_eq_ofNat 15]; exact OrderedRing.pos_natCast_of_pos _ (by decide)) (gain_ceiling h)
  have ar : (2100 : F) = 15 * 140 := ofNat_mul 15 140
  rw [ar, mul_assoc]
  exact Std.IsPreorder.le_trans _ _ _ scaled le

end UHM.Triples
