import ActicaReturnTest
set_option autoImplicit false

/-! Consequences of a *local* meeting of the two return actions.
The alphabet, seed and actions are free. A change counts only when it
survives the stable depth kernel, not merely when the symbol changes. -/
namespace UHM.ReturnSelection

open ReturnQueue ReturnOrbit ReturnCriterion ReturnTest DepthKernel ReachableMemory
variable {X : Type} {l r : X → X} {s : X} {E : X → X → Prop}

theorem generated (P : X → Prop) (seed : P s)
    (more : ∀ x, P x → P (l x) ∧ P (r x)) (n : Nat) : P (q l r s n) := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases zero : n = 0
    · rwa [zero,q_zero]
    by_cases odd : n%2=1
    · rw [show n = 2*(n/2)+1 by omega,q_left]
      exact (more _ (ih _ (show n/2 < n by omega))).1
    rw [show n = 2*((n-2)/2)+2 by omega,q_right]
    exact (more _ (ih _ (show (n-2)/2 < n by omega))).2

def Rest (l r : X → X) (E : X → X → Prop) (s : X) :=
  E s (l s) ∧ E s (r s)

def Meeting (l r : X → X) (E : X → X → Prop) (s : X) :=
  ∃ i, E (r (l (q l r s i))) (l (r (q l r s i)))

variable {w : Nat → X} (H : Returns l r E w) (f : Follows E w)
include H f in
theorem pull {i p : Nat} (h : E (w i) (w (i+p))) : ∀ j, E (w j) (w (j+p)) := by
  apply pure H (t := i)
  intro j ge
  induction ge with
  | refl => exact h
  | step _ ih => rw [Nat.succ_add]; exact f _ _ ih

variable (A : Returns l r E (q l r s))
include A in
theorem constant (h : Rest l r E s) : ∀ i, E s (q l r s i) := by
  apply generated (E s) (A.eqv.refl s)
  intro x e
  have p := (A.stable _ _).mp e
  exact ⟨A.eqv.trans h.1 p.1,A.eqv.trans h.2 p.2⟩

include A in
theorem meeting (m : Meeting l r E s) : Follows E (q l r s) ↔ Rest l r E s := by
  constructor
  · intro follow
    obtain ⟨i,e⟩ := m
    have adjacent : E (q l r s (2*(2*i+1)+2)) (q l r s (2*(2*i+1)+2+1)) := by
      rw [show 2*(2*i+1)+2+1=2*(2*i+2)+1 by omega,
        q_right,q_left,q_left,q_right]
      exact e
    have one := pull A follow (p:=1) adjacent
    have h := one 0
    have k := A.eqv.trans h (one 1)
    exact ⟨by rw [← q_zero l r s,← q_left l r s 0]; exact h,
           by rw [← q_zero l r s,← q_right l r s 0]; exact k⟩
  intro h i j _
  exact A.eqv.trans (A.eqv.symm (constant A h _)) (constant A h _)

variable [DecidableEq X] (l r : X → X) (s : X) (xs : List X) (full : ∀ x, x ∈ xs)
include full
theorem selects (m : Meeting l r (Same l r (xs.length-1)) s) :
    (∀ n, Growth (plant l r s) n) ↔ ¬ Rest l r (Same l r (xs.length-1)) s := by
  rw [← grows l r s xs full,
    ← meeting (fixed l r _ (q_left l r s) (q_right l r s) xs full) m,
    ← check l r s xs full]
  cases closes l r s xs <;> simp

theorem split (m : ∃ i, r (l (q l r s i)) = l (r (q l r s i)))
    (lossless : Function.Injective (fun x => (l x,r x))) :
    (∀ n, Growth (plant l r s) n) ↔ ¬ (s = l s ∧ s = r s) := by
  have eq (k : Nat) (x y : X) : Same l r k x y ↔ x=y := by
    induction k generalizing x y with
    | zero => exact Iff.rfl
    | succ k ih =>
      rw [Same,ih,ih]
      exact ⟨fun h => lossless (Prod.ext h.1 h.2),by rintro rfl; exact ⟨rfl,rfl⟩⟩
  obtain ⟨i,he⟩ := m
  rw [selects l r s xs full ⟨i,(eq _ _ _).mpr he⟩, Rest, eq, eq]

end UHM.ReturnSelection
