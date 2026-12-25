import ActicaIndividuationOutcome
set_option autoImplicit false

/-! The general birth axiom distinguishes validity before production.
It only rules out a blank valid region on the copy side. Avoid
assuming a stronger global blank/valid dichotomy or a built-in sensor. -/
namespace UHM.IndividuationRole
open MathFoundations.Autogeny.Autopoiema
open IndividuationLinear IndividuationBus IndividuationWorld

theorem history {I : Type} (s : RegionSlotSystem I) (a b : DecRegion I)
    (u : s.State) (r : s.Res) (h : AutopoiemaBirthCriterion s a b u r) :
    s.localValid u a ∧ ¬s.localValid u b ∧
    ∃ v, s.prodStep u (s.desc u) r = some v ∧
      s.localValid v a ∧ s.localValid v b ∧ s.localSem v a = s.localSem v b ∧
      ∀ (Y : Type) (sense : s.Org → Y), sense (s.localSem v a) = sense (s.localSem v b) := by
  obtain ⟨v,step,l,p,_,copy,keep⟩ := h.born
  have same := keep.trans copy.symm
  exact ⟨h.src_valid_init,h.empty_not_valid _ h.copy_slot_initially_empty,
    v,step,l,p,same,fun _ f => congrArg f same⟩

/-- If a validity sensor is available, one saved bit suffices to
distinguish the two histories at this birth. Any distinguishing
record with decidable equality can recover that bit on this pair. -/
theorem bit {I : Type} (s : RegionSlotSystem I) (a b : DecRegion I)
    (u : s.State) (r : s.Res) (h : AutopoiemaBirthCriterion s a b u r)
    (sense : DecRegion I → Bool) (faithful : ∀ i, sense i = true ↔ s.localValid u i)
    {Y : Type} [DecidableEq Y] (write : DecRegion I → Y) :
    write a ≠ write b ↔ ∃ decode : Y → Bool,
      decode (write a) = sense a ∧ decode (write b) = sense b := by
  have ha := (faithful a).mpr h.src_valid_init
  have hb : sense b = false := Bool.eq_false_iff.mpr
    (fun e => (history s a b u r h).2.1 ((faithful b).mp e))
  rw [ha,hb]
  constructor
  · intro diff
    exact ⟨fun v => decide (write a = v),decide_eq_true rfl,decide_eq_false diff⟩
  rintro ⟨decode,x,y⟩ eq
  exact (Ne.symm Bool.false_ne_true) (x.symm.trans ((congrArg decode eq).trans y))

/-- Even if the operation is known, an isolated period can come
from either role, on different seeds. -/
theorem ambiguous (d : Nat) :
    ¬∃ f : Nat → Bool, ∀ x, 0 < x → f (older d x) = true ∧ f (younger d x) = false := by
  rintro ⟨f,h⟩
  have a := (h (2*d+1) (Nat.succ_pos _)).1
  have b := (h (d*d+d+1) (Nat.succ_pos _)).2
  rw [(expanded _ _).1,Nat.mul_comm] at a
  rw [(expanded _ _).2] at b
  exact (Ne.symm Bool.false_ne_true) (a.symm.trans b)

def senior (a : Cell) := decide (a.gain < a.period)

/-- One comparison per side after calibration recovers its role.
The same decoder works for all positive seeds and all d greater than
one, including the cases where both controllers remain active forever. -/
theorem relational (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    senior (pairAt d x).1 = true ∧ senior (pairAt d x).2 = false := by
  have big : younger d x < older d x := by
    rw [(expanded _ _).1,(expanded _ _).2]
    have lt := Nat.mul_lt_mul_of_pos_left pd (Nat.zero_lt_of_lt pd)
    rw [Nat.mul_one] at lt
    exact Nat.mul_lt_mul_of_pos_right (by omega) px
  rw [pairAt,residual]
  exact ⟨decide_eq_true big,decide_eq_false (Nat.not_lt_of_ge (Nat.le_of_lt big))⟩

end UHM.IndividuationRole
