import ActicaOwnGoalConflict
import ActicaOwnGoalClock
import ActicaOwnGoalClaims
set_option autoImplicit false

namespace UHM.OwnGoal
open IndividuationBus IndividuationWorld IndividuationLinear InternalValue NecessityBirth

/-- The difference is detectable by a common deadline, without
comparing labels on the two phase dials. -/
theorem distinctTests (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    let p := pairAt d x
    More (budgets p.2 x x) (budgets p.1 x x) ↔ 1 < d := by
  have h := startValid d x pd px
  constructor
  · intro strict
    apply Nat.lt_of_le_of_ne pd
    rintro rfl
    rw [calibrated,(expanded 1 x).1,(expanded 1 x).2] at strict
    exact (InternalValue.strict strict) strict
  intro gt
  obtain ⟨_,lt⟩ := lengths d x gt px
  refine ⟨fun n k => (threshold _ _ _ h.2).mpr
    (Nat.le_trans (Nat.le_of_lt lt) ((threshold _ _ _ h.1).mp k)),?_⟩
  refine ⟨span (pairAt d x).1 - 2,(threshold _ _ _ h.2).mpr ?_,?_⟩
  · omega
  rw [threshold _ _ _ h.1]
  omega

/-- An intervention, not a claim that this pair of identical
readings occurs on the unperturbed trajectory. Each start is in
its respective reachable class. -/
theorem identicalReading (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    let p := pairAt d x
    let v := back p.2 x
    valid p (v,v) ∧ Oppose p x (v,v) := by
  have init := startValid d x (Nat.zero_lt_of_lt pd) px
  let p := pairAt d x
  let v := back p.2 x
  have hv : v < p.2.period := below _ _ (Nat.zero_lt_of_lt init.2)
  have hu : v < p.1.period := Nat.lt_trans hv (ordered d x pd px)
  have right : ready p.2 x v := (preimage _ _ _ init.2 hv).mpr rfl
  have eq := (writes _ _ _).mp right
  have apart : back p.1 x ≠ v := by
    unfold v p
    rw [calibrated]
    exact (separation d x (Nat.zero_lt_of_lt pd) px).mpr pd
  have fresh : v ≠ x := by
    unfold v p
    rw [calibrated]
    exact (displaced d x pd px).2
  have same : divisor p.1 = divisor p.2 := by
    unfold p
    rw [calibrated]
    exact Nat.gcd_comm (older d x) (younger d x)
  have pos : 0 < p.1.gain := by
    unfold p
    rw [calibrated]
    exact Nat.zero_lt_of_lt init.2
  refine ⟨⟨hu,hv⟩,(advance _ (ready p.1 x) v).mpr ⟨?_,?_⟩,
    (retreat _ (ready p.2 x) v).mpr ⟨right,?_⟩⟩
  · intro hit
    exact apart ((preimage p.1 x v init.1 hu).mp hit).symm
  · apply (accessible p.1 x v init.1 hu pos).mpr
    rw [same]
    exact (conserved p.2 v 1).symm.trans (congrArg (· % divisor p.2) eq)
  · rw [eq,preimage p.2 x x init.2 init.2]
    exact Ne.symm fresh

/-- No phase-only policy, however large its lookup table, can
attain every feasible deadline on both local systems. -/
theorem blind (d x : Nat) (pd : 1 < d) (px : 0 < x) :
    let p := pairAt d x
    ¬ ∃ go : Nat → Bool,
        Realizes (pulse p.1) (ready p.1 x) (choose (pulse p.1) go) ∧
        Realizes (pulse p.2) (ready p.2 x) (choose (pulse p.2) go) := by
  obtain ⟨_,l,r⟩ := identicalReading d x pd px
  intro p
  rintro ⟨go,a,b⟩
  have u := ((optimal (pulse p.1) (ready p.1 x) go).mp a (back p.2 x)).1 l
  have v := ((optimal (pulse p.2) (ready p.2 x) go).mp b (back p.2 x)).2 r
  exact Bool.false_ne_true (v.symm.trans u)

/-- A common binary preparation program loses a real joint birth
opportunity exactly when the two goal windows differ. -/
theorem advantage (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    let p := pairAt d x
    (∃ t, together p.1 p.2 x x x x 4 t ∧ ¬ synchronous p x t) ↔ 1 < d := by
  have init := startValid d x pd px
  have same := comparison (older d x) (younger d x) x
  have good (t : Nat) := (same t init.1 init.2).1
  constructor
  · rintro ⟨t,a,b⟩
    apply Nat.lt_of_le_of_ne pd
    rintro rfl
    apply b
    apply (good t).mpr
    have unit : span (pairAt 1 x).1 = 1 ∧ span (pairAt 1 x).2 = 1 := by
      have h : 0 < older 1 x := Nat.zero_lt_of_lt init.1
      have eq : younger 1 x = older 1 x := by rw [(expanded 1 x).1,(expanded 1 x).2]
      rw [calibrated,eq]
      simp only [span,divisor,Nat.gcd_self,Nat.div_self h,and_self]
    change span (pairAt 1 x).1 * span (pairAt 1 x).2 ≤ _
    rw [unit.1,unit.2]
    exact Nat.succ_pos _
  intro gt
  obtain ⟨pos,lt⟩ := lengths d x gt px
  let p := pairAt d x
  have big : span p.1 < span p.1 * span p.2 := by
    simpa only [Nat.mul_one] using Nat.mul_lt_mul_of_pos_left pos
      (Nat.zero_lt_of_lt (Nat.lt_trans pos lt))
  have k : span p.1 - 1 + 1 = span p.1 :=
    Nat.sub_add_cancel (Nat.le_of_lt (Nat.lt_trans pos lt))
  refine ⟨span p.1 - 1,(togetherIff _ _ _ _ _ _ _ _).mpr
    ⟨Nat.le_refl _,(threshold _ _ _ init.1).mpr (Nat.le_of_eq k.symm),
      (threshold _ _ _ init.2).mpr (Nat.le_trans (Nat.le_of_lt lt) (Nat.le_of_eq k.symm))⟩,?_⟩
  intro w
  have impossible := (good _).mp w
  rw [k] at impossible
  exact Nat.not_le_of_gt big impossible

end UHM.OwnGoal
