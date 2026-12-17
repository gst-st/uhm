import InquiryRoutes
set_option autoImplicit false

/-! On a cyclic repertoire of edge exchanges, address separation and
lossless self-application turn one local displacement into global motion.
No assumption of activity at unobserved states is made. -/
namespace OperationalNetwork.Inquiry.Orientation
open Routes
variable {X : Type} {F G D p : X → X}

def Circuit (f : X → X) := ∀ x y, ∃ n, Nat.repeat f n x = y

private theorem advance (f : X → X) (x : X) (n : Nat) :
    Nat.repeat f n (f x) = f (Nat.repeat f n x) := by
  induction n with
  | zero => rfl
  | succ n h => exact congrArg f h

theorem Circuit.injective (all : Circuit F) : Function.Injective F := by
  intro x y eq
  obtain ⟨n,hn⟩ := all (F x) x
  obtain ⟨m,hm⟩ := all x y
  have fix (k : Nat) : Nat.repeat F n (F (Nat.repeat F k x)) = Nat.repeat F k x := by
    induction k with
    | zero => exact hn
    | succ k ih => rw [Nat.repeat.eq_2 F x k,advance F (F _),ih]
  have hy := fix m
  rw [hm,← eq,hn] at hy
  exact hy

theorem Circuit.reverse (all : Circuit F) (left : ∀ x, G (F x) = x) : Circuit G := by
  intro x y
  obtain ⟨n,rfl⟩ := all y x
  refine ⟨n,?_⟩
  induction n with
  | zero => rfl
  | succ n ih => rw [Nat.repeat.eq_2 F,Nat.repeat.eq_2 G,← advance G,left,ih]

variable [DecidableEq X]

def Uses (F p D : X → X) := ∀ x, D x = swap (p x) (F (p x)) x

theorem propagate (all : Circuit F) (labels : Function.Injective p)
    (lossless : Function.Injective D) (exec : Uses F p D)
    {a : X} (marked : p a = a) : D = F := by
  have next (x : X) (h : p x = x) : p (F x) = F x := by
    by_cases same : F x = x
    · rw [same,h]
    have step : D x = F x := by rw [exec,h,swap_left]
    by_cases e : F x = p (F x)
    · exact e.symm
    have away : F x ≠ F (p (F x)) := by
      intro k
      have equal := all.injective k
      exact same (labels ((equal.symm).trans h.symm))
    have still : D (F x) = F x := (exec _).trans (swap_away e away)
    exact False.elim (same (lossless (still.trans step.symm)))
  have follows (n : Nat) : p (Nat.repeat F n a) = Nat.repeat F n a := by
    induction n with
    | zero => exact marked
    | succ n ih => exact next _ ih
  funext x
  obtain ⟨n,rfl⟩ := all a x
  rw [exec,follows,swap_left]

/-- A single calibrated movement determines every closed step.
Reversing the edge coordinates exchanges the two orientations. -/
theorem alternatives (all : Circuit F) (left : ∀ x, G (F x) = x)
    (labels : Function.Injective p) (lossless : Function.Injective D)
    (exec : Uses F p D) {a : X} (moves : D a ≠ a) : D = F ∨ D = G := by
  by_cases h : a = p a
  · exact .inl (propagate all labels lossless exec h.symm)
  have hit : a = F (p a) := by
    by_cases e : a = F (p a)
    · exact e
    exact False.elim (moves ((exec a).trans (swap_away h e)))
  have rev : Uses G (F ∘ p) D := by
    intro x
    simp only [Function.comp_apply,left]
    exact (exec x).trans (swap_symm _ _ _)
  exact .inr (propagate (all.reverse left) (all.injective.comp labels) lossless rev
    (a := a) hit.symm)

theorem trichotomy (all : Circuit F) (left : ∀ x, G (F x) = x)
    (labels : Function.Injective p) (lossless : Function.Injective D)
    (exec : Uses F p D) (a : X) : D = id ∨ D = F ∨ D = G := by
  by_cases test : D a = a
  · left
    funext x
    by_cases h : D x = x
    · exact h
    have fixed (f : X → X) (full : Circuit f) (e : D = f) : D x = x := by
      obtain ⟨n,hx⟩ := full a x
      rw [← hx,← e]
      clear hx
      induction n with
      | zero => exact test
      | succ n ih => exact congrArg D ih
    exact (alternatives all left labels lossless exec h).elim
      (fixed F all) (fixed G (all.reverse left))
  exact .inr (alternatives all left labels lossless exec test)

theorem autonomous_iff (all : Circuit F) (left : ∀ x, G (F x) = x)
    (labels : Function.Injective p) (exec : Uses F p D)
    (a : X) (active : F a ≠ a) :
    Circuit D ↔ Function.Injective D ∧ D a ≠ a := by
  constructor
  · intro full
    refine ⟨full.injective,fun still => active ?_⟩
    obtain ⟨n,reach⟩ := full a (F a)
    have fix : Nat.repeat D n a = a := by
      clear reach
      induction n with
      | zero => rfl
      | succ n ih => exact (congrArg D ih).trans still
    exact reach.symm.trans fix
  · rintro ⟨inj,moved⟩
    rcases alternatives all left labels inj exec moved with h|h
    · rw [h]; exact all
    · rw [h]; exact all.reverse left

end OperationalNetwork.Inquiry.Orientation
