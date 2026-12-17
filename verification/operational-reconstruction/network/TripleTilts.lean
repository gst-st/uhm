import TripleInstrument

/-! Controlled recovery from a prescribed interior point. A tilt fixes every
scaled weight on its axis. After two tilts the remaining triples are isolated
by excluding a pair of labels, using only the base pair sums. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)

variable {F : Type} [Field F]

def tilt (p : Fin 7 → F) (a : Fin 7) (t : F) (i : Fin 7) : F :=
  (1 - t) * p i + if i = a then t else 0

theorem mass_tilt (p : Fin 7 → F) (a : Fin 7) (t : F) (b : Fin 35) :
    mass (tilt p a t) b = (1 - t) * mass p b + if has b a then t else 0 := by
  rw [← gate_sum, ← gate_sum p, ← sum_mul,
    ← sum_delta (fun i => if has b i then t else 0) a, ← sum_add]
  apply sum_eq
  intro i
  by_cases eq : i = a
  · subst i
    cases has b a <;> simp [tilt, mul_zero, add_zero]
  · cases has b i <;> simp [tilt, eq, mul_zero, add_zero]

/- An axis in a triple leaves one pair identifying that triple among
all triples on the axis. -/
set_option maxHeartbeats 2000000 in
private theorem axisPair : ∀ (b : Fin 35) (a : Fin 7), has b a = true →
    ∃ e, hits e b = true ∧ (pair e).1 ≠ a ∧ (pair e).2 ≠ a ∧
      ∀ d, hits e d = true → has d a = true → d = b := by
  decide +kernel

/- Outside the two axes, exactly one triple avoids its complementary pair. -/
set_option maxHeartbeats 10000000 in
private theorem excludedPair : ∀ (b : Fin 35) (a c : Fin 7), a ≠ c →
    has b a = false → has b c = false →
    ∃ i j, i < j ∧ i ≠ a ∧ i ≠ c ∧ j ≠ a ∧ j ≠ c ∧
      has b i = false ∧ has b j = false ∧ ∀ d,
      has d a = false → has d c = false → has d i = false → has d j = false → d = b := by
  decide +kernel

private theorem total_zero [IsCharP F 0] {z : Fin 35 → F} (h : ∀ e, pairSum z e = 0) :
    total z = 0 := by
  have eq : total (nodeSum z) = 0 := (sum_eq (pair_zero h)).trans (sum_zero 7)
  unfold nodeSum at eq
  rw [sum_swap] at eq
  have count (b : Fin 35) : (total fun i => if has b i then z b else 0) = z b + z b + z b :=
    gate_sum (fun _ => z b) b
  simp only [count, sum_add] at eq
  apply vanishes (char_nz 3 (by decide))
  rw [natCast_succ, natCast_succ, natCast_one, right_distrib, right_distrib, one_mul, eq]

private theorem avoiding_zero [IsCharP F 0] {z : Fin 35 → F} (h : ∀ e, pairSum z e = 0)
    (i j : Fin 7) :
    (total fun b => if has b i then 0 else if has b j then 0 else z b) = 0 := by
  have eq : total z - nodeSum z i - nodeSum z j + joint z i j = 0 := by
    rw [total_zero h, pair_zero h i, pair_zero h j, complete_pairs h, sub_self, sub_self, add_zero]
  refine Eq.trans ?_ eq
  unfold nodeSum joint
  rw [← sum_sub, ← sum_sub, ← sum_add]
  apply sum_eq
  intro b
  have sz (x : F) : x - 0 = x := by rw [sub_eq_add_neg, neg_zero, add_zero]
  cases has b i <;> cases has b j <;> simp [sub_add_cancel, sub_self, sz, add_zero]

private theorem residual_zero [IsCharP F 0] {z : Fin 35 → F} {a c : Fin 7} (hac : a ≠ c)
    (h : ∀ e, pairSum z e = 0)
    (ha : ∀ b, has b a = true → z b = 0) (hc : ∀ b, has b c = true → z b = 0)
    (b : Fin 35) : z b = 0 := by
  cases ba : has b a with
  | true => exact ha b ba
  | false =>
    cases bc : has b c with
    | true => exact hc b bc
    | false =>
      obtain ⟨i, j, _, _, _, _, _, bi, bj, isolate⟩ := excludedPair b a c hac ba bc
      have eq := avoiding_zero h i j
      rw [sum_only _ b, bi, bj] at eq
      · exact eq
      intro d hd
      cases di : has d i <;> cases dj : has d j <;> simp only [Bool.false_eq_true, ↓reduceIte]
      cases da : has d a with
      | true => exact ha d da
      | false =>
        cases dc : has d c with
        | true => exact hc d dc
        | false => exact False.elim (hd (isolate d da dc di dj))

variable {p : Fin 7 → F} {w v : Fin 35 → F} {a c : Fin 7} {t u r : F}
variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

theorem prepared_tilt (hp : Prepared p) (a : Fin 7) (ht : 0 < t) (ht1 : t < 1) :
    Prepared (tilt p a t) := by
  constructor
  · intro i
    have h := OrderedRing.mul_pos (OrderedAdd.sub_pos_iff.mpr ht1) (hp.1 i)
    unfold tilt
    split
    · exact pos_sum h ht
    · rw [add_zero]; exact h
  · unfold tilt
    rw [sum_add, sum_mul, hp.2, mul_one, sum_delta (fun _ => t) a, sub_add_cancel]

/-- Clearing the tilted denominator makes the contribution of every
triple missing the axis vanish. -/
private theorem contrast (hp : Prepared p) (a : Fin 7) (ht : 0 < t) (ht1 : t < 1)
    (w : Fin 35 → F) (d : Fin 35) :
    mass (tilt p a t) d * (w d / mass p d - (1 - t) * (w d / mass (tilt p a t) d)) =
      (if has d a then t else 0) * (w d / mass p d) := by
  rw [mul_sub, CommSemiring.mul_left_comm _ (1 - t), div_out _ (nz (mass_pos (prepared_tilt hp a ht ht1) d)),
    mass_tilt, right_distrib, mul_assoc, div_out _ (nz (mass_pos hp d)),
    add_comm, add_sub_cancel]

/-- Recover each scaled weight on a tilted axis with one pair-table
difference. The formula is stated without division by the tilt size. -/
theorem axis_readout (hp : Prepared p) (a : Fin 7) (ht : 0 < t) (ht1 : t < 1)
    (b : Fin 35) (hb : has b a = true) :
    ∃ e, hits e b = true ∧ (pair e).1 ≠ a ∧ (pair e).2 ≠ a ∧
      ∀ w : Fin 35 → F,
      mass (tilt p a t) b * (table p w e - (1 - t) * table (tilt p a t) w e) =
        t * (w b / mass p b) := by
  obtain ⟨e, he, fi, se, unique⟩ := axisPair b a hb
  refine ⟨e, he, fi, se, fun w => ?_⟩
  rw [table, table, ← pair_scale, ← pair_sub, pairSum, sum_only _ b]
  · rw [ite_eq_left he, contrast hp a ht ht1, ite_eq_left hb]
  intro d hd
  split
  · next h =>
    have miss : has d a ≠ true := fun hm => hd (unique d h hm)
    apply vanishes (nz (mass_pos (prepared_tilt hp a ht ht1) d))
    rw [contrast hp a ht ht1, ite_eq_right miss, zero_mul]
  · rfl

theorem controlled_injective [IsCharP F 0] (hp : Prepared p) (hac : a ≠ c)
    (ht : 0 < t) (ht1 : t < 1) (hu : 0 < u) (hu1 : u < 1)
    (h0 : table p w = table p v)
    (ha : table (tilt p a t) w = table (tilt p a t) v)
    (hc : table (tilt p c u) w = table (tilt p c u) v) : w = v := by
  let z := fun b => w b / mass p b - v b / mass p b
  have hz (e : Fin 21) : pairSum z e = 0 := by
    unfold z
    rw [pair_sub, sub_eq_zero_iff]
    exact congrFun h0 e
  have axis (l : Fin 7) (k : F) (hk : 0 < k) (hk1 : k < 1)
      (h : table (tilt p l k) w = table (tilt p l k) v)
      (b : Fin 35) (hb : has b l = true) : z b = 0 := by
    obtain ⟨e, _, _, _, eq⟩ := axis_readout hp l hk hk1 b hb
    apply sub_eq_zero_iff.mpr
    apply cancel (nz hk)
    rw [← eq w, ← eq v, h0, h]
  funext b
  have eq := sub_eq_zero_iff.mp
    (residual_zero hac hz (axis a t ht ht1 ha) (axis c u hu hu1 hc) b)
  have hn := nz (mass_pos hp b)
  exact (div_out (w b) hn).symm.trans ((congrArg (mass p b * ·) eq).trans (div_out (v b) hn))

theorem controlled_covariance [IsCharP F 0] (hr : 0 < r) (hp : Prepared p)
    (hw : Cover w) (hv : Cover v) (hac : a ≠ c)
    (ht : 0 < t) (ht1 : t < 1) (hu : 0 < u) (hu1 : u < 1)
    (h0 : covariance r p w = covariance r p v)
    (ha : covariance r (tilt p a t) w = covariance r (tilt p a t) v)
    (hc : covariance r (tilt p c u) w = covariance r (tilt p c u) v) : w = v :=
  controlled_injective hp hac ht ht1 hu hu1 ((observable hr hp hw hv).mp h0)
    ((observable hr (prepared_tilt hp a ht ht1) hw hv).mp ha)
    ((observable hr (prepared_tilt hp c hu hu1) hw hv).mp hc)

end UHM.Triples
