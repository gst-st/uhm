import ActicaAimTrace
set_option autoImplicit false

namespace UHM.Aim
open LearningLoop Recontact InternalValue

/-- One physical operation. A read on the two post-shift outputs writes
one pulse on a separate register. Refused steps never issue a pulse. -/
def micro (g : Nat → Nat) (w : Nat → Bool) (s : Pair × Nat) : Pair × Nat :=
  let z := s.1
  if z.awake then
    (drive g false ⟨z.main,z.peer,localPort z.main s.2⟩,s.2)
  else
    let v := rearm z
    (v, if !refused z.main z.peer && missed w v.main v.peer then hit s.2 s.2 else s.2)

def start : Pair × Nat := (ready 0,0)

def path (g : Nat → Nat) (w : Nat → Bool) (i : Nat) :=
  Nat.repeat (micro g w) i start

theorem depart (g : Nat → Nat) (w : Nat → Bool) (m x : Nat) :
    micro g w (ready m,x) = (Priority.outcome g m (localPort m x),x) := rfl

theorem self (x : Nat) : hit x x = x+1 := ite_eq_left (Nat.le_refl _)

theorem middle (g : Nat → Nat) (w : Nat → Bool) (m p x : Nat) (h : p < m) :
    micro g w (spent m p,x) =
      (spent m (p+1),x + (if w (p+2) then 1 else 0)) := by
  have asleep : reciprocal (m+1) (p+1) = false :=
    Bool.eq_false_iff.mpr (fun eq => Nat.ne_of_lt (Nat.succ_lt_succ h) ((same_level _ _).mp eq).symm)
  have ok : refused (m+1) p = false := Bool.eq_false_iff.mpr
    (fun no => Nat.not_lt_of_ge (Nat.le_succ_of_le (Nat.le_of_lt h)) ((bit _ _).mp no))
  simp only [micro,spent,Bool.false_eq_true,ite_false,reach _ _ (show p ≤ m+1 by omega),
    asleep,ok,Bool.not_false,Bool.true_and,logged,Nat.succ_lt_succ h,and_true,self]
  split <;> rfl

theorem closing (g : Nat → Nat) (w : Nat → Bool) (m x : Nat) :
    micro g w (spent m m,x) = (ready (m+1),x) := by
  have clear : missed w (m+1) (m+1) = false := Bool.eq_false_iff.mpr
    (fun eq => Nat.lt_irrefl _ ((logged _ _ _).mp eq).2)
  simp only [micro,spent,Bool.false_eq_true,ite_false,reach _ _ (Nat.le_succ _),
    (same_level _ _).mpr rfl,clear,Bool.and_false,ready]

theorem halt (g : Nat → Nat) (w : Nat → Bool) (m x : Nat) :
    micro g w (Priority.outcome g m false,x) = (Priority.outcome g m false,x) := by
  rw [(Priority.alternatives g m).2]
  simp only [micro,rearm,Bool.false_eq_true,ite_false,
    (bit m (m+1)).mpr (Nat.lt_succ_self _),Bool.false_or,
    Bool.not_true,Bool.false_and,ite_true]

end UHM.Aim
