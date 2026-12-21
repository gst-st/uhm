import ActicaNeedEpisode
set_option autoImplicit false

/-! Two copies are driven together. The first ready signal stops both
and leaves the orientation of the comparison on the actual ports. -/
namespace UHM.NeedOrder
open Recontact

def race (p : Pair × Pair) : Pair × Pair :=
  if p.1.awake || p.2.awake then p else (rearm p.1,rearm p.2)

theorem progress (x y : Episode) (t : Nat) (a : t ≤ depth x) (b : t ≤ depth y) :
    Nat.repeat race t (x.val,y.val) =
      (Nat.repeat rearm t x.val,Nat.repeat rearm t y.val) := by
  induction t with
  | zero => rfl
  | succ n ih =>
    change race (Nat.repeat race n _) = _
    rw [ih (by omega) (by omega)]
    have leftOff := Bool.eq_false_iff.mpr (mt (reading x n).mp (Nat.not_le_of_gt a))
    have rightOff := Bool.eq_false_iff.mpr (mt (reading y n).mp (Nat.not_le_of_gt b))
    simp only [race,leftOff,rightOff,Bool.or_false,Bool.false_eq_true,ite_false]
    rfl

theorem latched (x y : Episode) (k : Nat) :
    let p := Nat.repeat race (min (depth x) (depth y)+k) (x.val,y.val)
    (p.1.awake = true ↔ depth x ≤ depth y) ∧
    (p.2.awake = true ↔ depth y ≤ depth x) := by
  induction k with
  | zero =>
    dsimp only [Nat.add_zero]
    rw [progress x y _ (Nat.min_le_left ..) (Nat.min_le_right ..)]
    simp only [reading]
    exact ⟨⟨fun _ => by omega,fun _ => by omega⟩,⟨fun _ => by omega,fun _ => by omega⟩⟩
  | succ k ih =>
    let q := Nat.repeat race (min (depth x) (depth y)+k) (x.val,y.val)
    have frozen : race q = q := by
      rcases Nat.le_total (depth x) (depth y) with le|ge
      · have on : q.1.awake = true := ih.1.mpr le
        simp only [race,on,Bool.true_or,ite_true]
      have on : q.2.awake = true := ih.2.mpr ge
      simp only [race,on,Bool.or_true,ite_true]
    change ((race q).1.awake = true ↔ _) ∧ ((race q).2.awake = true ↔ _)
    rw [frozen]
    exact ih

/-- This is an empirical restriction on independently obtained reports.
It predicts ties as well as strict comparisons in either direction. -/
theorem match_report (L : Episode → Episode → Prop) (ok : Coherent recover depth L)
    (up : L (level 0) (level 1)) (down : ¬ L (level 1) (level 0))
    (x y : Episode) (k : Nat) :
    let p := Nat.repeat race (min (depth x) (depth y)+k) (x.val,y.val)
    (p.1.awake = true ↔ L x y) ∧ (p.2.awake = true ↔ L y x) :=
  ⟨(latched x y k).1.trans (prediction L ok up down x y).symm,
    (latched x y k).2.trans (prediction L ok up down y x).symm⟩

/-- With unequal exposure counts the slower side can signal first. -/
theorem skew (n : Nat) :
    let x := level (n+2)
    let y := level (n+1)
    depth y < depth x ∧ (Nat.repeat rearm (n+2) x.val).awake = true ∧
      (Nat.repeat rearm n y.val).awake = false := by
  refine ⟨?_,(reading _ _).mpr (Nat.le_of_eq (calibration _)),Bool.eq_false_iff.mpr ?_⟩
  · rw [calibration,calibration]
    exact Nat.lt_succ_self _
  intro on
  have le := (reading _ _).mp on
  rw [calibration] at le
  exact Nat.not_succ_le_self _ le

end UHM.NeedOrder
