import ActicaOwnGoalSource
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus IndividuationWorld IndividuationLinear InternalValue NecessityBirth FreeLaw

/-- Compare preparing for one additional tick against holding, in
the same order on both sides. The interventions are implemented by
the same packet with counts (1,1), respectively (0,0). -/
def Oppose (p : Pair) (x : Nat) (z : Phases) :=
  More (budgets p.1 x (pulse p.1 z.1)) (budgets p.1 x z.1) ∧
  More (budgets p.2 x z.2) (budgets p.2 x (pulse p.2 z.2))

theorem overlap (p : Pair) (x t : Nat) (start : valid p (x,x)) :
    Oppose p x (phasesAt p x t) ↔
      t+1 < span p.1 ∧ span p.2 ≤ t+1 ∧ 1 < span p.2 := by
  exact and_congr (helps p.1 x t start.1) (hurts p.2 x t start.2)

theorem startValid (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    valid (pairAt d x) (x,x) := by
  change x < older d x ∧ x < younger d x
  rw [(expanded d x).1,(expanded d x).2]
  have h (c : Nat) (hc : 1 < c) : x < c*x := by
    simpa only [Nat.one_mul] using Nat.mul_lt_mul_of_pos_right hc px
  exact ⟨h _ (by omega),h _ (by omega)⟩

theorem ordered (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    younger d x < older d x := by
  rw [(expanded d x).1,(expanded d x).2]
  have big := Nat.mul_lt_mul_of_pos_left pd (Nat.zero_lt_of_lt pd)
  rw [Nat.mul_one] at big
  exact Nat.mul_lt_mul_of_pos_right (by omega) px

theorem calibrated (d x : Nat) :
    pairAt d x = (⟨older d x,younger d x⟩,⟨younger d x,older d x⟩) :=
  residual _ _

theorem lengths (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    let p := pairAt d x
    1 < span p.2 ∧ span p.2 < span p.1 := by
  have init := startValid d x (Nat.zero_lt_of_lt pd) px
  let p := pairAt d x
  have same : divisor p.1 = divisor p.2 := by
    rw [show p = _ from calibrated d x]
    exact Nat.gcd_comm (older d x) (younger d x)
  have e : divisor p.2 * span p.2 = younger d x := lengthEq p.2
  have lt : span p.2 < span p.1 := by
    apply Nat.lt_of_not_ge
    intro backwards
    have le := Nat.mul_le_mul_left (divisor p.1) backwards
    rw [lengthEq,same,e] at le
    exact Nat.not_le_of_gt (ordered d x pd px) le
  refine ⟨Nat.lt_of_not_ge ?_,lt⟩
  intro le
  change span p.2 ≤ 1 at le
  have pos : 0 < span p.2 := lengthPos p.2 (Nat.zero_lt_of_lt init.2)
  have eq : span p.2 = 1 := Nat.le_antisymm le pos
  rw [eq,Nat.mul_one] at e
  apply (displaced d x pd px).2
  apply (fixed ⟨younger d x,older d x⟩ x init.2).mpr
  rw [show p = _ from calibrated d x] at e
  change Nat.gcd (younger d x) (older d x) = younger d x at e
  exact e ▸ Nat.gcd_dvd_right (younger d x) (older d x)

theorem emergence (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    (∃ t, Oppose (pairAt d x) x (phasesAt (pairAt d x) x t)) ↔ 1 < d := by
  have init := startValid d x pd px
  constructor
  · rintro ⟨t,c⟩
    obtain ⟨a,b,_⟩ := (overlap _ x t init).mp c
    apply Nat.lt_of_le_of_ne pd
    rintro rfl
    have same : span (pairAt 1 x).1 = span (pairAt 1 x).2 := by
      rw [calibrated,(expanded 1 x).1,(expanded 1 x).2]
    rw [same] at a
    exact Nat.not_le_of_gt a b
  intro gt
  obtain ⟨pos,lt⟩ := lengths d x gt px
  refine ⟨span (pairAt d x).2 - 1,(overlap _ x _ init).mpr ?_⟩
  rw [Nat.sub_add_cancel (Nat.le_of_lt pos)]
  exact ⟨lt,Nat.le_refl _,pos⟩

/-- The two signs occur on the actual orbit from a single paid
birth. The second party stays still while the first still emits. -/
theorem realizedConflict (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    let p := pairAt d x
    ∃ z, unfoldSource (act d) (.seed (initial x) 2) (span p.2) =
       embed (State.running (filled x) p z) ∧ Oppose p x z ∧
       signal p.1 x z.1 = 1 ∧ signal p.2 x z.2 = 0 := by
  let p := pairAt d x
  have init := startValid d x (Nat.zero_lt_of_lt pd) px
  obtain ⟨pos,lt⟩ := lengths d x pd px
  let t := span p.2 - 1
  have eq : t+1 = span p.2 := Nat.sub_add_cancel (Nat.le_of_lt pos)
  have run := (source (act d) x p rfl init).2.2 t
  rw [eq] at run
  have l : ¬ ready p.1 x (track p.1 x t) := by
    rw [prepared _ _ _ init.1,eq]
    exact Nat.not_le_of_gt lt
  have r := (prepared _ x t init.2).mpr (Nat.le_of_eq eq.symm)
  refine ⟨phasesAt p x t,run,(overlap p x t init).mpr ?_,ite_eq_right l,ite_eq_left r⟩
  rw [eq]
  exact ⟨lt,Nat.le_refl _,pos⟩

end UHM.OwnGoal
