import ActicaPriorityChoice
import ActicaPrincipleContact
set_option autoImplicit false

namespace UHM.Aim
open Recontact InternalValue

/-- Every actual transition of this one autonomous wiring changes the
pair. There is no existential choice of later controls in this test. -/
def live (g : Nat → Nat) (s : Pair) :=
  ∀ n, Nat.repeat (coupled g) (n+1) s ≠ Nat.repeat (coupled g) n s

/-- A single read of the peer after d updates sets the mode of a fresh
pair. There is no return edge from this pair to the original one. -/
def receiver (g : Nat → Nat) (m d t : Nat) (i : Bool) :=
  Criterion.gate (Nat.repeat (coupled g) d (Priority.outcome g m i)).peer t

variable {g : Nat → Nat}

theorem live_iff (low : ∀ k, g k ≤ k) (s : Pair) :
    live g s ↔ Future g s 2 := by
  constructor
  · intro h
    have next {z : Pair} {n : Nat} (ne : coupled g z ≠ z) (tail : Future g (coupled g z) n) :
        Future g z (n+1) := by
      rw [← implements] at ne tail
      exact .step _ ne tail
    exact next (z:=s) (h 0) (next (z:=coupled g s) (h 1) (.stop _))
  intro two n
  have invariant (k : Nat) : Normal (Nat.repeat (coupled g) k s) := by
    induction k with
    | zero => exact short two
    | succ k ih => exact (continues low ih).2
  exact (continues low (invariant n)).1

/-- An outward shift overshoots the original pair's directed port.
It remains stationary for every delay, even with no retention bound. -/
theorem rest (g : Nat → Nat) (m d : Nat) :
    Nat.repeat (coupled g) d (Priority.outcome g m false) = Priority.outcome g m false := by
  induction d with
  | zero => rfl
  | succ d ih =>
    change coupled g (Nat.repeat (coupled g) d _) = _
    rw [ih,(Priority.alternatives g m).2]
    simp only [coupled,rearm,Bool.false_eq_true,ite_false,Bool.false_or,
      (LearningLoop.bit m (m+1)).mpr (Nat.lt_succ_self _),ite_true]

theorem own_live (low : ∀ k, g k ≤ k) (m : Nat) (i : Bool) :
    live g (Priority.outcome g m i) ↔ i = true := by
  cases i
  · exact ⟨fun h => False.elim (h 0 (rest g m 1)),fun h => False.elim (Bool.false_ne_true h)⟩
  rw [(Priority.alternatives g m).1,live_iff low,spent,(polarity low (m+1) (g m)).2]
  exact ⟨fun _ => rfl,fun _ => Nat.lt_succ_of_le (low m)⟩

/-- The reading includes the first return. Afterwards a fresh engagement
may reset the peer, so the linear formula no longer applies. -/
theorem reading (low : ∀ k, g k ≤ k) (m d : Nat) (i : Bool) (within : d ≤ m+1-g m) :
    (Nat.repeat (coupled g) d (Priority.outcome g m i)).peer =
      if i then g m+d else m+1 := by
  cases i
  · rw [rest,(Priority.alternatives g m).2]
    rfl
  rw [(Priority.alternatives g m).1,ite_eq_left (rfl : true = true)]
  have approach' (k : Nat) (h : g m + k ≤ m+1) :
      Nat.repeat (coupled g) k (spent m (g m)) = Nat.repeat rearm k (spent m (g m)) := by
    induction k with
    | zero => rfl
    | succ k ih =>
      change coupled g (Nat.repeat (coupled g) k _) = rearm (Nat.repeat rearm k _)
      rw [ih (by omega),approach _ _ _ (by omega)]
      rfl
  have le := low m
  rw [approach' _ (by omega)]
  by_cases lt : g m+d ≤ m
  · rw [approach _ _ _ lt]
    rfl
  rw [show d = m-g m+1 by omega,complete m (g m) le]
  change m+1 = _
  omega

theorem relay_live (low : ∀ k, g k ≤ k) (m d t : Nat) (i : Bool) (within : d ≤ m+1-g m) :
    live g (receiver g m d t i) ↔ t ≤ (if i then g m+d else m+1) := by
  rw [receiver,live_iff low,Criterion.one_gate low,reading low m d i within]

theorem conflict (low : ∀ k, g k ≤ k) (m d t : Nat) (within : d ≤ m+1-g m) :
    (live g (receiver g m d t false) ∧ ¬ live g (receiver g m d t true)) ↔
      g m+d < t ∧ t ≤ m+1 := by
  rw [relay_live low _ _ _ false within,relay_live low _ _ _ true within,
    ite_eq_left (rfl : true = true),ite_eq_right Bool.false_ne_true]
  exact ⟨fun h => ⟨Nat.lt_of_not_ge h.2,h.1⟩,fun h => ⟨h.2,Nat.not_le_of_gt h.1⟩⟩

end UHM.Aim
