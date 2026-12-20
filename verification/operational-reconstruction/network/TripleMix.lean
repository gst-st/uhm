import TripleStability

/-! Common blind directions along a line of preparations. The invariant
coordinate of a direction z is u = z / (D_p D_q), where D_p multiplies
each triple by its mass. In this coordinate both kernel tests are linear
in the preparation. Only the passage to and from the observed response
uses positivity. -/
set_option autoImplicit false
namespace UHM.Triples

open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind

variable {F : Type} [Field F]

def mix {n : Nat} (a b : F) (p q : Fin n → F) (i : Fin n) : F :=
  a * p i + b * q i

def massAction (p : Fin 7 → F) (u : Fin 35 → F) (t : Fin 35) : F :=
  mass p t * u t

theorem mass_mix (a b : F) (p q : Fin 7 → F) (t : Fin 35) :
    mass (mix a b p q) t = a * mass p t + b * mass q t := by
  unfold mass mix
  blind_ring

/-- Alternating identity for arbitrary coefficients and triple vectors,
including singular changes of preparation. -/
theorem mixture_determinant (a b c d : F) (p q : Fin 7 → F) (v w : Fin 35 → F)
    (t : Fin 35) :
    massAction (mix a b p q) (mix d c v w) t - massAction (mix c d p q) (mix b a v w) t =
      (a*d - b*c) * (massAction p v t - massAction q w t) := by
  simp only [massAction, mass_mix]
  unfold mix
  blind_ring

theorem pair_mass_mix (a b : F) (p q : Fin 7 → F) (u : Fin 35 → F) (e : Fin 21) :
    pairSum (massAction (mix a b p q) u) e =
      a * pairSum (massAction p u) e + b * pairSum (massAction q u) e := by
  unfold pairSum massAction
  rw [← sum_mul, ← sum_mul, ← sum_add]
  apply sum_eq
  intro t
  cases hits e t <;> simp only [Bool.false_eq_true, ↓reduceIte, mass_mix] <;> blind_ring

/-- Contract the completed second incidence moment with the preparation.
Thus balance of the transported direction is a consequence, not an input. -/
theorem node_mass_kernel [IsCharP F 0] (p : Fin 7 → F) {u : Fin 35 → F}
    (hu : ∀ e, pairSum u e = 0) (i : Fin 7) : nodeSum (massAction p u) i = 0 := by
  have h : (total fun j => p j * joint u i j) = 0 := by
    simp only [complete_pairs hu, mul_zero, sum_zero]
  refine Eq.trans ?_ h
  unfold joint
  simp only [← sum_mul]
  rw [sum_swap]
  apply sum_eq
  intro t
  unfold massAction
  rw [← gate_sum]
  cases has t i
  · simp only [Bool.false_eq_true, ↓reduceIte, mul_zero, sum_zero]
  · simp only [↓reduceIte]
    rw [mul_comm, ← sum_mul]
    apply sum_eq
    intro j
    cases has t j <;> simp [mul_zero, mul_comm]

variable {p q : Fin 7 → F} {z u : Fin 35 → F}

/-- The same nonzero u witnesses the two linear equations throughout
the preparation span. -/
def PencilBlind (p q : Fin 7 → F) : Prop :=
  ∃ u, (∃ t, u t ≠ 0) ∧ (∀ e, pairSum (massAction p u) e = 0) ∧
    (∀ e, pairSum (massAction q u) e = 0)

theorem PencilBlind.mix_pair (h : PencilBlind p q) (a b c d : F) :
    PencilBlind (mix a b p q) (mix c d p q) := by
  obtain ⟨u, hn, hp, hq⟩ := h
  have both (x y : F) (e : Fin 21) : pairSum (massAction (mix x y p q) u) e = 0 := by
    rw [pair_mass_mix, hp, hq, mul_zero, mul_zero, add_zero]
  exact ⟨u, hn, both a b, both c d⟩

theorem PencilBlind.unmix {a b c d : F} (h : PencilBlind (mix a b p q) (mix c d p q))
    (hdet : a*d - b*c ≠ 0) : PencilBlind p q := by
  obtain ⟨u, hn, hr, hs⟩ := h
  have both (e : Fin 21) :
      pairSum (massAction p u) e = 0 ∧ pairSum (massAction q u) e = 0 := by
    let x := pairSum (massAction p u) e
    let y := pairSum (massAction q u) e
    have r : a*x + b*y = 0 := (pair_mass_mix a b p q u e).symm.trans (hr e)
    have s : c*x + d*y = 0 := (pair_mass_mix c d p q u e).symm.trans (hs e)
    have detX : (a*d - b*c)*x = d*(a*x + b*y) - b*(c*x + d*y) := by blind_ring
    have detY : (a*d - b*c)*y = a*(c*x + d*y) - c*(a*x + b*y) := by blind_ring
    rw [r, s, mul_zero, mul_zero, sub_self] at detX detY
    exact ⟨vanishes hdet detX, vanishes hdet detY⟩
  exact ⟨u, hn, fun e => (both e).1, fun e => (both e).2⟩

variable {a b c d : F}

/-- Normalized mixtures cannot differ when their coefficient rows
are dependent. This identity requires no order or positivity. -/
theorem mixture_difference (hp : total p = 1) (hq : total q = 1)
    (hr : total (mix a b p q) = 1) (hs : total (mix c d p q) = 1) (i : Fin 7) :
    mix a b p q i - mix c d p q i = (a*d - b*c) * (p i - q i) := by
  unfold mix at hr hs
  simp only [sum_add, sum_mul, hp, hq, mul_one] at hr hs
  calc
    _ = (a*p i + b*q i)*(c+d) - (c*p i + d*q i)*(a+b) := by
      rw [hr, hs, mul_one, mul_one]
      rfl
    _ = _ := by blind_ring

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

private theorem kernel_out (hp : Prepared p) (h : ∀ e, response p z e = 0)
    (hu : ∀ t, mass p t * u t = z t) (e : Fin 21) : pairSum u e = 0 := by
  have eq : (fun t => z t / mass p t) = u := by
    funext t
    apply cancel (nz (mass_pos hp t))
    rw [div_out _ (nz (mass_pos hp t)), hu]
  have htab : table p z e = 0 := vanishes (nzprod (nz (hp.1 _)) (nz (hp.1 _))) (h e)
  unfold table at htab
  rwa [eq] at htab

private theorem kernel_in (hp : Prepared p) (hu : ∀ e, pairSum u e = 0)
    (e : Fin 21) : response p (massAction p u) e = 0 := by
  have eq : (fun t => massAction p u t / mass p t) = u := by
    funext t
    apply cancel (nz (mass_pos hp t))
    rw [div_out _ (nz (mass_pos hp t))]
    rfl
  unfold response table
  rw [eq, hu, mul_zero]

theorem pencil_of_responses (hp : Prepared p) (hq : Prepared q) (hn : ∃ t, z t ≠ 0)
    (hzp : ∀ e, response p z e = 0) (hzq : ∀ e, response q z e = 0) :
    PencilBlind p q := by
  let u := fun t => z t / (mass p t * mass q t)
  have eq (t) : mass p t * mass q t * u t = z t :=
    div_out _ (nzprod (nz (mass_pos hp t)) (nz (mass_pos hq t)))
  obtain ⟨t, ht⟩ := hn
  refine ⟨u, ⟨t, fun h => ht ?_⟩, kernel_out hq hzq ?_, kernel_out hp hzp ?_⟩
  · rw [← eq t, h, mul_zero]
  · intro k
    rw [massAction, ← mul_assoc, mul_comm (mass q k), eq]
  · intro k
    rw [massAction, ← mul_assoc, eq]

variable [IsCharP F 0]

def CommonBlind (p q : Fin 7 → F) : Prop :=
  ∃ z, (∃ t, z t ≠ 0) ∧ (∀ i, nodeSum z i = 0) ∧
    (∀ e, response p z e = 0) ∧ (∀ e, response q z e = 0)

theorem PencilBlind.realize (h : PencilBlind p q) (hp : Prepared p) (hq : Prepared q) :
    CommonBlind p q := by
  obtain ⟨u, ⟨t, ht⟩, hpu, hqu⟩ := h
  have commute : massAction p (massAction q u) = massAction q (massAction p u) := by
    funext k
    unfold massAction
    ac_rfl
  refine ⟨massAction p (massAction q u),
    ⟨t, nzprod (nz (mass_pos hp t)) (nzprod (nz (mass_pos hq t)) ht)⟩,
    node_mass_kernel p hqu, kernel_in hp hqu, ?_⟩
  rw [commute]
  exact kernel_in hq hpu

/-- No determinant condition is needed in the forward direction.
The mixtures need only be prepared, even if they coincide. -/
theorem mixture_blind (hp : Prepared p) (hq : Prepared q)
    (hr : Prepared (mix a b p q)) (hs : Prepared (mix c d p q))
    (hn : ∃ t, z t ≠ 0) (hzp : ∀ e, response p z e = 0) (hzq : ∀ e, response q z e = 0) :
    CommonBlind (mix a b p q) (mix c d p q) :=
  ((pencil_of_responses hp hq hn hzp hzq).mix_pair a b c d).realize hr hs

theorem mixture_blind_iff (hp : Prepared p) (hq : Prepared q)
    (hr : Prepared (mix a b p q)) (hs : Prepared (mix c d p q)) (hdet : a*d - b*c ≠ 0) :
    CommonBlind p q ↔ CommonBlind (mix a b p q) (mix c d p q) := by
  constructor
  · rintro ⟨z, hn, _, hzp, hzq⟩
    exact mixture_blind hp hq hr hs hn hzp hzq
  · rintro ⟨z, hn, _, hzr, hzs⟩
    exact ((pencil_of_responses hr hs hn hzr hzs).unmix hdet).realize hp hq

variable [DecidableEq F]

theorem singular_mixture_blind (hp : Prepared p) (hq : Prepared q)
    (hr : Prepared (mix a b p q)) (hs : Prepared (mix c d p q)) (hdet : a*d - b*c = 0) :
    mix a b p q = mix c d p q ∧ CommonBlind (mix a b p q) (mix c d p q) := by
  have eq : mix a b p q = mix c d p q := by
    funext i
    rw [← sub_eq_zero_iff, mixture_difference hp.2 hq.2 hr.2 hs.2, hdet, zero_mul]
  obtain ⟨u, hn, hu⟩ := blind (mix a b p q)
  have h : PencilBlind (mix a b p q) (mix a b p q) :=
    ⟨u, hn, fun e => (hu e).2, fun e => (hu e).2⟩
  refine ⟨eq, ?_⟩
  rw [← eq]
  exact h.realize hr hr

/-- A singular change always loses identifiability. Every other change
preserves it in both directions, with no assumption that p and q differ. -/
theorem mixture_classification (hp : Prepared p) (hq : Prepared q)
    (hr : Prepared (mix a b p q)) (hs : Prepared (mix c d p q)) :
    CommonBlind (mix a b p q) (mix c d p q) ↔ a*d - b*c = 0 ∨ CommonBlind p q := by
  by_cases hdet : a*d - b*c = 0
  · exact ⟨fun _ => Or.inl hdet, fun _ => (singular_mixture_blind hp hq hr hs hdet).2⟩
  · rw [← mixture_blind_iff hp hq hr hs hdet]
    exact ⟨Or.inr, fun h => h.resolve_left hdet⟩

end UHM.Triples
