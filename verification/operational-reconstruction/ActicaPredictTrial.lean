import ActicaPredictFusion
set_option autoImplicit false

/-! Withhold the first contact and both post-contact interventions.
The displacement r is arbitrary. No sample of r is used in the proof. -/
namespace UHM.PredictPair
open MathFoundations.Autogeny.ActionObservation
open ExistenceLaw (state)

theorem approachTrial (r n : Nat) (b : n ≤ r) :
    state source (r,r+2) n = (r-n,r-n+2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change act (state source (r,r+2) n) (state source (r,r+2) n) = _
    rw [ih (Nat.le_of_succ_le b)]
    have u : r-n = r-(n+1)+1 := by omega
    rw [u]
    have a (k : Nat) : (!together (k,k+2)) = true := by
      simp only [together,decide_eq_false (show k ≠ k+2 from by omega),Bool.not_false]
    rw [act,a]
    rfl

theorem firstContact (r : Nat) :
    (∀ n, n ≤ r → together (state source (r,r+2) n) = false) ∧
    state source (r,r+2) (r+1) = (1,1) := by
  constructor
  · intro n b
    rw [approachTrial _ _ b]
    exact decide_eq_false (show r-n ≠ r-n+2 from by omega)
  change act (state source (r,r+2) r) (state source (r,r+2) r) = _
  rw [approachTrial _ _ (Nat.le_refl _),Nat.sub_self]
  rfl

theorem locked (i : Nat) (w : List Bool) :
    together (run lab w (i,i)) = true := by
  induction w generalizing i with
  | nil => exact decide_eq_true rfl
  | cons a w ih => exact ih (localStep a i)

theorem escape (i n : Nat) : state source (i,i) n = (i+n,i+n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change act (state source (i,i) n) (state source (i,i) n) = _
    rw [ih,act]
    have a (k : Nat) : (!together (k,k)) = false := by simp [together]
    rw [a]
    rfl

end UHM.PredictPair
