import Std
set_option autoImplicit false

/-! An experiment is an ordered word of commands. No addition or
commutation of commands, inner product, or nonnegative reading assumed.
A pair test varies the first and last commands with any word between.
An eraser is calibrated at rest and next to each individual command.
The tests concern the selected response channel only. -/
namespace OperationalNetwork.WordResponse

variable {A : Type} {q : List A → Int}
def effect (q : List A → Int) (x y : List A) := q (x ++ y) - q x - q y

structure PairLaw (q : List A → Int) : Prop where
  zero : q [] = 0
  ends : ∀ (a b : A) w, q (a :: (w ++ [b])) - q (a :: w) - q (w ++ [b]) + q w =
    effect q [a] [b]

def Erases (q : List A → Int) (d : List A) :=
  q d = 0 ∧ (∀ a, q (a :: d) = q [a]) ∧ (∀ b, q (d ++ [b]) = q [b])

structure Experiment (q : List A → Int) : Prop extends PairLaw q where
  bounded : ∃ floor, ∀ w, floor ≤ q w
  cancel : ∀ a, ∃ u, Erases q (a :: u)

theorem PairLaw.suffix (h : PairLaw q) (x y : List A) (b : A) :
    effect q (x ++ y) [b] = effect q x [b] + effect q y [b] := by
  induction x with
  | nil => simp [effect,h.zero]
  | cons a x ih =>
    have l := h.ends a b (x ++ y)
    have r := h.ends a b x
    simp only [effect,List.cons_append] at ih ⊢
    omega

theorem PairLaw.right (h : PairLaw q) (x y z : List A) :
    effect q x (y ++ z) = effect q x y + effect q x z := by
  have last (s : List A) (a : A) : effect q x (s ++ [a]) = effect q x s + effect q x [a] := by
    have k := h.suffix x s a
    simp only [effect,List.append_assoc] at k ⊢
    omega
  suffices rev : ∀ t : List A, effect q x (y ++ t.reverse) = effect q x y + effect q x t.reverse by
    simpa only [List.reverse_reverse] using rev z.reverse
  intro t
  induction t with
  | nil => simp [effect,h.zero]
  | cons a t ih =>
    rw [List.reverse_cons,← List.append_assoc,last,last,ih,Int.add_assoc]

theorem PairLaw.left (h : PairLaw q) (x y z : List A) :
    effect q (x ++ y) z = effect q x z + effect q y z := by
  induction z with
  | nil => simp [effect,h.zero]
  | cons a z ih =>
    change effect q (x ++ y) ([a] ++ z) = effect q x ([a] ++ z) + effect q y ([a] ++ z)
    rw [h.right,h.right,h.right,h.suffix,ih]
    omega

theorem PairLaw.check (h : PairLaw q) (d : List A) :
    Erases q d ↔ ∀ x y, q (x ++ d ++ y) = q (x ++ y) := by
  constructor
  · rintro ⟨zero,pre,post⟩ x y
    have l (u : List A) : effect q u d = 0 := by
      induction u with
      | nil => simp [effect,h.zero]
      | cons a u ih =>
        change effect q ([a] ++ u) d = _
        rw [h.left,ih]
        simp [effect,pre,zero]
    have r (u : List A) : effect q d u = 0 := by
      induction u with
      | nil => simp [effect,h.zero]
      | cons a u ih =>
        change effect q d ([a] ++ u) = _
        rw [h.right,ih]
        simp [effect,post,zero]
    have e := h.left x d y
    have f := l x
    rw [r] at e
    unfold effect at e f
    omega
  intro e
  exact ⟨by simpa [h.zero] using e [] [],fun a => by simpa using e [a] [],
    fun b => by simpa using e [] [b]⟩

theorem Experiment.inverse (h : Experiment q) (x : List A) :
    ∃ u, ∀ l r, q (l ++ (x ++ u) ++ r) = q (l ++ r) := by
  induction x with
  | nil => exact ⟨[], by simp⟩
  | cons a x ih =>
    obtain ⟨v,inv⟩ := ih
    obtain ⟨u,test⟩ := h.cancel a
    refine ⟨v ++ u,fun l r => ?_⟩
    have e := inv (l ++ [a]) (u ++ r)
    have k := (h.check _).mp test l r
    simp only [List.append_assoc,List.cons_append,List.nil_append] at e k ⊢
    exact e.trans k

def Undo (q : List A → Int) (x u : List A) :=
  ∀ l r, q (l ++ (x ++ u) ++ r) = q (l ++ r)

theorem Undo.base {x u : List A} (p : Undo q x u) (h : PairLaw q) : q (x ++ u) = 0 := by
  simpa [h.zero] using p [] []

theorem Undo.first {x u : List A} (p : Undo q x u) (h : PairLaw q) (y : List A) :
    effect q u y = -effect q x y := by
  have k := h.left x u y
  have e := p [] y
  simp only [List.nil_append] at e
  unfold effect at *
  rw [e,p.base h] at k
  omega

theorem Undo.last {x u : List A} (p : Undo q x u) (h : PairLaw q) (y : List A) :
    effect q y u = -effect q y x := by
  have k := h.right y x u
  have e := p y []
  simp only [List.append_nil] at e
  unfold effect at *
  rw [e,p.base h] at k
  omega

/-- The lower bound rules out a negative constant gain on any orbit.
Only the diagonal of the correction for the repeated word must vanish. -/
theorem Experiment.noFall (h : Experiment q) (x : List A) (flat : effect q x x = 0)
    (z : List A) : q z ≤ q (x ++ z) := by
  obtain ⟨floor,safe⟩ := h.bounded
  suffices all : ∀ n : Nat, ∀ t, q t - floor ≤ n → q t ≤ q (x ++ t) from
    all (q z - floor).toNat z (by omega)
  intro n
  induction n with
  | zero =>
    intro t le
    have := safe (x ++ t)
    omega
  | succ n ih =>
    intro t le
    by_cases a : q t ≤ q (x ++ t)
    · exact a
    have more := ih (x ++ t) (by omega)
    have e := h.right x x t
    rw [flat] at e
    unfold effect at e
    omega

theorem Experiment.diagonal (h : Experiment q) {x u : List A} (p : Undo q x u) :
    effect q x x = q x + q u := by
  have k := p.last h.toPairLaw x
  unfold effect at *
  rw [p.base h.toPairLaw] at k
  omega

theorem Experiment.oppositeSum (h : Experiment q) {x u : List A} (p : Undo q x u) (z : List A) :
    q (x ++ z) + q (u ++ z) = effect q x x + 2 * q z := by
  have k := p.first h.toPairLaw z
  rw [h.diagonal p]
  unfold effect at k
  omega

/-- No lower bound on individual coefficients is assumed. A negative
diagonal would give a strict descent from every attainable reading. -/
theorem Experiment.positive (h : Experiment q) (x : List A) : 0 ≤ effect q x x := by
  obtain ⟨u,undo⟩ := h.inverse x
  obtain ⟨floor,safe⟩ := h.bounded
  suffices all : ∀ n : Nat, ∀ z, q z - floor ≤ n → 0 ≤ effect q x x from
    all (q [] - floor).toNat [] (by omega)
  intro n
  induction n with
  | zero =>
    intro z le
    have := h.oppositeSum (u := u) (x := x) undo z
    have := safe (x ++ z)
    have := safe (u ++ z)
    omega
  | succ n ih =>
    intro z le
    have k := h.oppositeSum (u := u) (x := x) undo z
    by_cases go : q (x ++ z) < q z
    · exact ih (x ++ z) (by omega)
    by_cases back : q (u ++ z) < q z
    · exact ih (u ++ z) (by omega)
    omega

/-- Distinct words inducing the same increments against all future
probes have equal absolute readings. Otherwise one order followed by
the eraser of the other would give an indefinitely falling orbit. -/
theorem Experiment.dominated (h : Experiment q) {x y : List A}
    (same : ∀ t, effect q x t = effect q y t) : q y ≤ q x := by
  obtain ⟨u,p⟩ := h.inverse y
  have undo : Undo q y u := p
  have flat : effect q (x ++ u) (x ++ u) = 0 := by
    rw [h.left,same,undo.first h.toPairLaw,Int.add_right_neg]
  have lo := h.noFall _ flat []
  rw [List.append_nil,h.zero] at lo
  have e := same u
  unfold effect at e
  rw [undo.base h.toPairLaw] at e
  omega

theorem Experiment.sameRows (h : Experiment q) (x y : List A) :
    (∀ t, effect q x t = effect q y t) ↔ ∀ t, q (x ++ t) = q (y ++ t) := by
  constructor
  · intro a t
    have k := h.dominated a
    have l := h.dominated (fun s => (a s).symm)
    have := a t
    unfold effect at this
    omega
  intro a t
  have k := a []
  simp only [List.append_nil] at k
  rw [effect,effect,a t,k]

theorem Experiment.commute (h : Experiment q) (x y t : List A) :
    q ((x ++ y) ++ t) = q ((y ++ x) ++ t) := by
  apply (h.sameRows _ _).mp _ t
  intro z
  rw [h.left,h.left,Int.add_comm]

theorem Experiment.symm (h : Experiment q) (x y : List A) : effect q x y = effect q y x := by
  have e := h.commute x y []
  simp only [List.append_nil] at e
  unfold effect
  omega

theorem Experiment.flat (h : Experiment q) (x : List A) :
    effect q x x = 0 ↔ ∀ z, q (x ++ z) = q z := by
  constructor
  · intro e z
    obtain ⟨u,p⟩ := h.inverse x
    have undo : Undo q x u := p
    have eq : effect q u u = 0 := by
      rw [undo.first h.toPairLaw,undo.last h.toPairLaw,e]
      rfl
    have := h.noFall x e z
    have := h.noFall u eq z
    have := h.oppositeSum undo z
    omega
  intro same
  have a := same []
  rw [List.append_nil,h.zero] at a
  rw [effect,same x,a]
  rfl

theorem Experiment.separate (h : Experiment q) (x : List A) {y u : List A} (p : Undo q y u) :
    (∀ t, q (x ++ t) = q (y ++ t)) ↔ effect q (x ++ u) (x ++ u) = 0 := by
  rw [h.flat]
  constructor
  · intro same t
    rw [List.append_assoc,same,← List.append_assoc]
    simpa only [List.nil_append] using p [] t
  intro eq
  apply (h.sameRows x y).mp
  intro t
  have zero := eq []
  rw [List.append_nil] at zero
  have k := h.left x u t
  rw [p.first h.toPairLaw] at k
  have z : effect q (x ++ u) t = 0 := by rw [effect,eq,zero,h.zero];omega
  omega

#print axioms Experiment.positive
#print axioms Experiment.commute
#print axioms Experiment.separate
end OperationalNetwork.WordResponse
