import ActicaSelective
import ActicaProduction
set_option autoImplicit false

/-! Selection from an unknown contact table. The two wirings may
increment exactly one site, subject to the same firing relation F. -/
namespace UHM.ReciprocalChoice
open OperationalNetwork.Inquiry Threshold Point

variable (F : Nat → Nat → Prop)

/-- The higher the load, the harder it is to trigger. -/
def Lower := ∀ b s v, s ≤ v → F b v → F b s

/-- Each branch must move and leave the new load able to act on the handle. -/
def Probe (b s : Nat) := F b s ∧ F (s+1) b
def Grow (b s : Nat) := F b b ∧ F s (b+1)

inductive Path : Nat → Nat → Prop
  | start (w : Nat) : Path 0 w
  | probe {b s} : Path b s → Probe F b s → Path b (s+1)
  | grow {b s} : Path b s → Grow F b s → Path (b+1) s

def Determined :=
  (∀ w, F w 0) ∧ ∀ b s, Path F b s →
    (Probe F b s ∧ ¬ Grow F b s) ∨ (Grow F b s ∧ ¬ Probe F b s)

/-- Propagate accessibility and reverse availability together. No
assumption that the two sites already visit every ordered pair. -/
theorem row (low : Lower F) (rule : Determined F) (b : Nat) :
    ∀ s, b ≤ s → Path F b s ∧ F s b := by
  induction b with
  | zero => exact fun s _ => ⟨.start s,rule.1 s⟩
  | succ i ih =>
    have here := ih i (Nat.le_refl _)
    have ok : Probe F i i := ⟨here.2,(ih (i+1) (Nat.le_succ i)).2⟩
    have no : ¬ F i (i+1) := fun h => by
      rcases rule.2 i i here.1 with a|a
      · exact a.2 ⟨here.2,h⟩
      · exact a.2 ok
    intro s le
    have hit := (ih s (Nat.le_of_succ_le le)).1
    rcases rule.2 i s hit with a|a
    · exact False.elim (no (low _ _ _ le a.1.1))
    exact ⟨.grow hit a.1,a.1.2⟩

theorem selects (low : Lower F) :
    Determined F ↔ ∀ b s, F b s ↔ s ≤ b := by
  constructor
  · intro rule b s
    have reach := row F low rule
    refine ⟨fun h => Nat.le_of_not_gt fun lt => ?_,fun le => (reach s b le).2⟩
    have here := reach b b (Nat.le_refl _)
    rcases rule.2 b b here.1 with a|a
    · exact a.2 ⟨here.2,low _ _ _ lt h⟩
    exact a.2 ⟨here.2,(reach b (b+1) (Nat.le_succ b)).2⟩
  intro cut
  refine ⟨fun w => (cut _ _).mpr (Nat.zero_le w),?_⟩
  intro b s path
  have back : b ≤ s := by
    cases path with
    | start => exact Nat.zero_le _
    | probe _ h => exact (cut _ _).mp h.2
    | grow _ h => exact (cut _ _).mp h.2
  simp only [Probe,Grow,cut]
  rcases Nat.eq_or_lt_of_le back with rfl|lt
  · exact .inl ⟨⟨Nat.le_refl _,Nat.le_succ _⟩,fun h => Nat.not_succ_le_self _ h.2⟩
  exact .inr ⟨⟨Nat.le_refl _,lt⟩,fun h => Nat.not_le_of_gt lt h.1⟩

/-- The firing predicate is read from actual evaluation on the cells.
Thresholds may be negative and need not be monotone in the command. -/
def Fires (p : Int → Int) (b s : Nat) :=
  (Selective.system p).act (cell b) (cell s) ≠ cell s

theorem lookup (p : Int → Int) (b s : Nat) : Fires p b s ↔ (s : Int) < p b := by
  change cell (if (s:Int) < p b then (s:Int)+1 else (s:Int)) ≠ cell s ↔ _
  split <;> simp_all <;> omega

theorem selection (p : Int → Int) :
    Determined (Fires p) ↔ ∀ b : Nat, p b = (b : Int)+1 := by
  have low : Lower (Fires p) := by
    intro b s v le
    rw [lookup,lookup]
    omega
  rw [selects _ low]
  simp only [lookup]
  constructor
  · intro h b
    have left := (h b b).mpr (Nat.le_refl _)
    have right := mt (h b (b+1)).mp (Nat.not_succ_le_self _)
    omega
  intro e b s
  rw [e b]
  constructor <;> intro h <;> omega

/-- Determinacy is additional. Positive offsets greater than one keep
reverse contact and allow both branches even at the seed. -/
theorem ambiguity :
    let f := Fires (fun i => i+2)
    (∀ w, f w 0) ∧ Probe f 0 0 ∧ Grow f 0 0 := by
  simp only [Probe,Grow,lookup]
  exact ⟨fun w => by omega,by decide,by decide⟩

end UHM.ReciprocalChoice
