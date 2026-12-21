import ActicaPriorityTransfer
set_option autoImplicit false

namespace UHM.Priority
open LearningLoop Recontact InternalValue

/-- One crossed write per successful recovery step, using the levels
before that step. A ready or stalled pair leaves both traces alone. -/
def windowStep (p : Pair × Nat × Nat) : Pair × Nat × Nat :=
  let z := p.1
  (rearm z, if z.awake || refused z.main z.peer then p.2
            else (hit z.peer p.2.1, hit z.main p.2.2))

theorem window_prefix (m a x y j : Nat) (limit : a+j ≤ m+1) :
    Nat.repeat windowStep j (spent m a,x,y) =
      (Nat.repeat rearm j (spent m a), min (x+j) (max x (a+j)),
        min (y+j) (max y (m+2))) := by
  induction j with
  | zero =>
    simp [Nat.min_eq_left (Nat.le_max_left _ _)]
    rfl
  | succ j ih =>
    change windowStep (Nat.repeat windowStep j _) = (rearm (Nat.repeat rearm j _),_,_)
    have before : a+j ≤ m := by omega
    rw [ih (by omega),approach m a j before]
    have ok : refused (m+1) (a+j) = false :=
      Bool.eq_false_iff.mpr (fun h => by have := (bit _ _).mp h; omega)
    simp only [windowStep,spent,ok,Bool.false_or,Bool.false_eq_true,ite_false,
      Prod.mk.injEq,true_and]
    constructor <;> unfold hit <;> split <;> omega

/-- The iteration count is the time to the first return. Neither trace
receives this count as input. The engagement itself uses the old pair. -/
def windowRun (g : Nat → Nat) (m x y : Nat) :=
  Nat.repeat windowStep (m-g m+1) (Recontact.tick g (ready m),x,y)

variable {g : Nat → Nat} {m x y : Nat}

theorem window_return (retain : g m ≤ m) (x y : Nat) :
    windowRun g m x y =
      (ready (m+1), min (x+(m-g m+1)) (max x (m+1)),
        min (y+(m-g m+1)) (max y (m+2))) := by
  rw [windowRun,engage,window_prefix _ _ _ _ _ (by omega),complete _ _ retain,
    show g m + (m-g m+1) = m+1 by omega]

private theorem window_order (retain : g m ≤ m) (le : y ≤ x) :
    let p := windowRun g m x y
    beats p.2.2 p.2.1 ↔ g m < y ∧ x ≤ m+1 := by
  rw [window_return retain]
  simp only [contact]
  constructor
  · intro win
    exact ⟨by omega,by omega⟩
  rintro ⟨lo,hi⟩
  omega

/-- A read on separate copies leaves the initial traces intact. -/
theorem window_readonly (retain : g m ≤ m) (old : y < x) :
    let p := windowRun g m x y
    beats p.2.2 p.2.1 ↔ g m < y ∧ x ≤ m+1 :=
  window_order retain (Nat.le_of_lt old)

/-- The two simultaneous probe contacts use the original levels.
Only the losing trace moves, so equality at the lower boundary suffices. -/
theorem window_probe (retain : g m ≤ m) (old : y < x) :
    let p := windowRun g m (hit y x) (hit x y)
    beats p.2.2 p.2.1 ↔ g m ≤ y ∧ x ≤ m+1 := by
  rw [show hit y x = x from ite_eq_right (Nat.not_le_of_gt old),
      show hit x y = y+1 from ite_eq_left (Nat.le_of_lt old)]
  exact (window_order retain (Nat.succ_le_of_lt old)).trans
    (and_congr Nat.lt_succ_iff Iff.rfl)

end UHM.Priority
