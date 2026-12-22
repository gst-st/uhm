import Std

/-! A four-bit product with one real coefficient per address. Integer
coefficients suffice for the exact tests on pairs with signs ±1.
Every nonzero binary line has its own magnitude. Finite checks cover pairs
of addresses. The proof for four addresses is symbolic. -/
set_option autoImplicit false
namespace UHM.WeightedLines

abbrev Grade := BitVec 4

/-- Bits at the three points of a line. -/
def mask (i j : Grade) : Nat :=
  2^i.toNat ||| 2^j.toNat ||| 2^(i ^^^ j).toNat

/-- All masks in lexicographic order of the increasing triples. -/
def lines : List Nat :=
  [14, 50, 194, 770, 3074, 12290, 49154,
   84, 164, 1284, 2564, 20484, 40964, 152,
   104, 2312, 1544, 36872, 24584, 4368, 8720,
   17424, 34832, 8480, 4640, 33824, 18464, 16704,
   33344, 5184, 10304, 33152, 17024, 9344, 6272]

private theorem incidence : ∀ i j : Grade, i ≠ 0#4 → j ≠ 0#4 → i ≠ j →
    lines.idxOf (mask i j) < lines.length := by decide

def weight (i j : Grade) : Nat :=
  if i = 0#4 ∨ j = 0#4 ∨ i = j then 1 else 2 + lines.idxOf (mask i j)

def orientation (i j : Grade) : Bool :=
  let k := i ^^^ j
  decide ((i < j ∧ j < k) ∨ (j < k ∧ k < i) ∨ (k < i ∧ i < j))

/-- Unit at zero, square −1 elsewhere, positive on cyclic orders of
the increasing triple. -/
def coeff (i j : Grade) : Int :=
  if i = 0#4 ∨ j = 0#4 then 1 else if i = j then -1 else
    if orientation i j then weight i j else -(weight i j : Int)

theorem magnitude (i j : Grade) : (coeff i j).natAbs = weight i j := by
  by_cases e : i = 0#4 ∨ j = 0#4 ∨ i = j
  · rcases e with rfl | rfl | rfl <;> simp [coeff, weight] <;> split <;> simp
  obtain ⟨hi, hj, he⟩ := (show i ≠ 0#4 ∧ j ≠ 0#4 ∧ i ≠ j by
    exact ⟨fun a => e (.inl a), fun b => e (.inr (.inl b)), fun c => e (.inr (.inr c))⟩)
  simp only [coeff, hi, hj, he, or_self, ite_false]
  split <;> simp

private theorem nz (i j : Grade) : coeff i j ≠ 0 := by
  have h : 0 < weight i j := by unfold weight; split <;> omega
  intro e
  rw [← magnitude, e] at h
  exact Nat.lt_irrefl 0 h

private theorem mask_mem (i j k : Grade) :
    (mask i j).testBit k.toNat = true ↔ i = k ∨ j = k ∨ i ^^^ j = k := by
  simp only [mask, Nat.testBit_or, Nat.testBit_two_pow, Bool.or_eq_true,
    decide_eq_true_eq, BitVec.toNat_inj, or_assoc]

private theorem equal_mask (i j u v : Grade) (hi : i ≠ 0#4) (hu : u ≠ 0#4)
    (hj : j ≠ 0#4) (hv : v ≠ 0#4) (a : i ≠ u) (b : j ≠ v)
    (eq : weight i u = weight j v) : mask i u = mask j v := by
  simp only [weight, hi, hu, hj, hv, a, b, or_self, ite_false, Nat.add_left_cancel_iff] at eq
  have p := List.getElem_idxOf (incidence i u hi hu a)
  have q := List.getElem_idxOf (incidence j v hj hv b)
  simp only [eq] at p
  exact p.symm.trans q

private theorem distinct_weight (i j u v : Grade) (hi : i ≠ j) (hu : u ≠ v)
    (h : i ^^^ u = j ^^^ v) (a : i ≠ u) (b : j ≠ u) :
    weight i u ≠ weight j v := by
  have d : j ≠ v := fun e => a (BitVec.xor_eq_zero_iff.mp (h.trans (BitVec.xor_eq_zero_iff.mpr e)))
  intro eq
  by_cases x : i = 0#4 ∨ u = 0#4
  · have y : j ≠ 0#4 ∧ v ≠ 0#4 := by
      rcases x with rfl | rfl
      · simp only [BitVec.zero_xor] at h
        exact ⟨Ne.symm hi, fun e => b (by simpa [e] using h.symm)⟩
      · exact ⟨b, Ne.symm hu⟩
    rcases x with rfl | rfl <;> simp [weight, y.1, y.2, d] at eq <;> omega
  obtain ⟨i0,u0⟩ := not_or.mp x
  have y : j ≠ 0#4 ∧ v ≠ 0#4 := by
    by_cases z : j = 0#4 ∨ v = 0#4
    · rcases z with rfl | rfl <;> simp [weight, i0, u0, a] at eq <;> omega
    exact not_or.mp z
  have he := equal_mask i j u v i0 u0 y.1 y.2 a d eq
  have mem : (mask i u).testBit j.toNat = true := by
    rw [he]
    exact (mask_mem _ _ _).mpr (.inl rfl)
  rcases (mask_mem i u j).mp mem with e | e | e
  · exact hi e
  · exact b e.symm
  · exact y.2 ((BitVec.xor_right_inj j).mp
      (h.symm.trans (e.trans BitVec.xor_zero.symm)))

private theorem laws : ∀ i j : Grade, i ≠ 0#4 → j ≠ 0#4 → i ≠ j →
    (orientation i j = !orientation j i) := by decide

private theorem shape (i j : Grade) (h : i ≠ j) :
    (coeff i i = coeff j j ∧ coeff i j = -coeff j i) ∨
    (coeff i i = -coeff j j ∧ coeff i j = coeff j i) := by
  by_cases a : i = 0#4
  · subst i
    simp [coeff, Ne.symm h]
  by_cases b : j = 0#4
  · subst j
    simp [coeff, a]
  have e : mask i j = mask j i := by
    unfold mask
    rw [Nat.or_comm (2^i.toNat), BitVec.xor_comm]
  have w : weight i j = weight j i := by simp [weight, a,b,h,Ne.symm h,e]
  left
  simp [coeff, a,b,h,Ne.symm h, laws i j a b h, w]
  cases orientation j i <;> simp

private theorem turn : ∀ i j : Grade, i ≠ 0#4 → j ≠ 0#4 → i ≠ j →
    orientation i j = orientation j (i ^^^ j) := by decide

/-- Each line carries one weight in [2,36]. A cyclic permutation
preserves the coefficient and a transposition reverses its sign. -/
theorem lineLaw (i j : Grade) (a : i ≠ 0#4) (b : j ≠ 0#4) (d : i ≠ j) :
    (2 ≤ weight i j ∧ weight i j ≤ 36) ∧
    coeff i j = coeff j (i ^^^ j) ∧ coeff i j = -coeff j i := by
  have c : i ^^^ j ≠ 0#4 := fun e => d (BitVec.xor_eq_zero_iff.mp e)
  have distinct : j ≠ i ^^^ j := fun e =>
    a ((BitVec.xor_left_inj j).mp (e.symm.trans BitVec.zero_xor.symm))
  have e : j ^^^ (i ^^^ j) = i := by
    rw [BitVec.xor_comm i j, ← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]
  have m : mask j (i ^^^ j) = mask i j := by
    unfold mask
    rw [e, Nat.or_comm _ (2^i.toNat), Nat.or_assoc]
  refine ⟨?_, ?_, ?_⟩
  · have bound := incidence i j a b d
    change lines.idxOf (mask i j) < 35 at bound
    simp only [weight, a, b, d, or_self, ite_false]
    exact ⟨Nat.le_add_right _ _, Nat.add_le_add_left (Nat.le_of_lt_succ bound) 2⟩
  · simp only [coeff, weight, a, b, c, d, distinct, or_self, ite_false, m, turn i j a b d]
  · rcases shape i j d with h | h
    · exact h.2
    · have bad := h.1
      simp only [coeff, a, b, or_self, ite_false, ite_true] at bad
      exact False.elim ((by decide : (-1 : Int) ≠ - -1) bad)

/-- If both outputs cancel, both contributions to the first have
the same magnitude, and the two diagonals obey the same relative sign. -/
private theorem obstruction (a b c d s t : Int) (ha : a ≠ 0) (hc : c ≠ 0)
    (hs : s = 1 ∨ s = -1) (ht : t = 1 ∨ t = -1)
    (h : a + s*t*b = 0) (g : t*c + s*d = 0) :
    a.natAbs = b.natAbs ∧ ¬((a = b ∧ c = -d) ∨ (a = -b ∧ c = d)) := by
  rcases hs with rfl | rfl <;> rcases ht with rfl | rfl <;>
    simp at h g <;> constructor
  all_goals first | exact congrArg Int.natAbs (show a = b by omega)
                  | rw [show a = -b by omega, Int.natAbs_neg]
                  | omega

private theorem cross (i j u v : Grade) (h : i ^^^ u = j ^^^ v) :
    i ^^^ v = j ^^^ u := by
  have e := congrArg (fun r => (r ^^^ u) ^^^ v) h
  simp only [BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor] at e
  rw [BitVec.xor_comm u v, ← BitVec.xor_assoc v, BitVec.xor_self,
    BitVec.zero_xor] at e
  exact e

/-- Coefficient at x of (eᵢ + s eⱼ)(eᵤ + t eᵥ), with all collisions
included by adding the four basis contributions at their XOR addresses. -/
def product (i j u v : Grade) (s t : Int) (x : Grade) : Int :=
  (if i ^^^ u = x then coeff i u else 0) +
  (if j ^^^ v = x then s*t*coeff j v else 0) +
  (if i ^^^ v = x then t*coeff i v else 0) +
  (if j ^^^ u = x then s*coeff j u else 0)

/-- No pair of signed two-term inputs vanishes. The leading signs
are normalized to +1 by factoring out the two overall signs. -/
theorem survives (i j u v : Grade) (hi : i ≠ j) (hu : u ≠ v)
    (s t : Int) (hs : s = 1 ∨ s = -1) (ht : t = 1 ∨ t = -1) :
    product i j u v s t (i ^^^ u) ≠ 0 ∨ product i j u v s t (i ^^^ v) ≠ 0 := by
  have ne : i ^^^ u ≠ i ^^^ v := fun e => hu ((BitVec.xor_right_inj i).mp e)
  have other : i ^^^ u ≠ j ^^^ u := fun e => hi ((BitVec.xor_left_inj u).mp e)
  by_cases hit : i ^^^ u = j ^^^ v
  · have alt := cross i j u v hit
    by_cases ok : product i j u v s t (i ^^^ u) = 0
    · right
      intro bad
      simp only [product, ← hit, ← alt, Ne.symm ne, ne, ite_true, ite_false,
        Int.add_zero, Int.zero_add] at ok bad
      obtain ⟨eq, signs⟩ := obstruction _ _ _ _ s t (nz i u) (nz i v) hs ht ok bad
      by_cases a : i = u
      · subst u
        have e := BitVec.xor_eq_zero_iff.mp (hit.symm.trans BitVec.xor_self)
        subst v
        exact signs (shape i j hi)
      by_cases b : j = u
      · subst u
        have e := BitVec.xor_eq_zero_iff.mp (alt.trans BitVec.xor_self)
        subst v
        rcases shape i j hi with ⟨p,q⟩ | ⟨p,q⟩
        · exact signs (.inr ⟨q,p⟩)
        · exact signs (.inl ⟨q,p⟩)
      rw [magnitude, magnitude] at eq
      exact distinct_weight i j u v hi hu hit a b eq
    · exact .inl ok
  · left
    simpa only [product, Ne.symm hit, Ne.symm ne, Ne.symm other,
      ite_true, ite_false, Int.add_zero] using nz i u

theorem not_normalized : coeff 1 2 = 2 := by decide

/-- All four amplitudes are now free. -/
def expand (i j u v : Grade) (a b c d : Int) (x : Grade) : Int :=
  (if i ^^^ u = x then a*c*coeff i u else 0) +
  (if j ^^^ v = x then b*d*coeff j v else 0) +
  (if i ^^^ v = x then a*d*coeff i v else 0) +
  (if j ^^^ u = x then b*c*coeff j u else 0)

private theorem factor (i j u v : Grade) (a c s t : Int) (x : Grade) :
    expand i j u v a (a*s) c (c*t) x = a*c*product i j u v s t x := by
  simp only [expand, product, Int.mul_add, apply_ite (fun z : Int => a*c*z),
    Int.mul_zero, Int.mul_comm, Int.mul_assoc, Int.mul_left_comm]

def Sign (z : Int) : Prop := z = 1 ∨ z = -1

private theorem relative {a b : Int} (ha : Sign a) (hb : Sign b) :
    Sign (a*b) ∧ a*(a*b) = b := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> unfold Sign <;> decide

/-- A concrete nonzero output coordinate for any four signs. -/
theorem signedPairs (i j u v : Grade) (hi : i ≠ j) (hu : u ≠ v)
    (a b c d : Int) (ha : Sign a) (hb : Sign b) (hc : Sign c) (hd : Sign d) :
    ∃ x, expand i j u v a b c d x ≠ 0 := by
  obtain ⟨hs, eb⟩ := relative ha hb
  obtain ⟨ht, ed⟩ := relative hc hd
  have h (x : Grade) : expand i j u v a b c d x = a*c*product i j u v (a*b) (c*d) x := by
    simpa only [eb, ed] using factor i j u v a c (a*b) (c*d) x
  have nzac : a*c ≠ 0 := by
    rcases (relative ha hc).1 with e | e <;> omega
  rcases survives i j u v hi hu (a*b) (c*d) hs ht with ok | ok
  · exact ⟨i ^^^ u, by rw [h]; exact Int.mul_ne_zero nzac ok⟩
  · exact ⟨i ^^^ v, by rw [h]; exact Int.mul_ne_zero nzac ok⟩

/-- At arbitrary amplitudes cancellation is possible.
(5e₁ − e₈)(5e₄ + 3e₁₃) has coefficients 75 − 75 at 5 and −105 + 105 at 12. -/
theorem cancellation : ∀ x, expand 1 8 4 13 5 (-1) 5 3 x = 0 := by decide

end UHM.WeightedLines
