import ActicaNeedEpisode
import PhenomenalAccess
set_option autoImplicit false

namespace UHM.NeedOrder
open Recontact

abbrev Trial (D : Nat) := {x : Episode // depth x ≤ D}

def sameProbe (D H : Nat) (x y : Trial D) :=
  ∀ k, k ≤ H → ((Nat.repeat rearm k x.val.val).awake = true ↔
    (Nat.repeat rearm k y.val.val).awake = true)

/-- The input is the entire accessible equivalence class, with neither
a carrier label nor a counter supplied as a second input. -/
def Readable (D H : Nat) (L : Episode → Episode → Prop) :=
  ∃ compare : Quot (sameProbe D H) → Quot (sameProbe D H) → Prop,
    ∀ x y : Trial D, compare (Quot.mk _ x) (Quot.mk _ y) ↔ L x.val y.val

theorem access (L : Episode → Episode → Prop) (ok : Coherent recover depth L)
    (up : L (level 0) (level 1)) (down : ¬ L (level 1) (level 0)) (D H : Nat) :
    Readable D H L ↔ D ≤ H+1 := by
  have order := prediction L ok up down
  constructor
  · rintro ⟨cmp,eq⟩
    apply Nat.le_of_not_gt
    intro lt
    let a : Trial D := ⟨level (H+1),by rw [calibration]; omega⟩
    let b : Trial D := ⟨level (H+2),by rw [calibration]; omega⟩
    have indist : sameProbe D H a b := by
      apply (resolution _ _ _).mpr
      change min (depth (level _)) _ = min (depth (level _)) _
      rw [calibration,calibration]
      omega
    have sameKey := Quot.sound indist
    have aa := (eq a a).mpr ((order _ _).mpr (Nat.le_refl _))
    have ba := (order _ _).mp ((eq b a).mp
      (show cmp (Quot.mk _ b) (Quot.mk _ a) by rw [← sameKey]; exact aa))
    change depth (level (H+2)) ≤ depth (level (H+1)) at ba
    rw [calibration,calibration] at ba
    omega
  intro bound
  obtain ⟨read,e⟩ := (PhenomenalAccess.descendsExactly (sameProbe D H)
    (fun x => depth x.val)).mpr (by
      intro x y h
      have eq := (resolution x.val y.val H).mp h
      rwa [Nat.min_eq_left (Nat.le_trans x.property bound),
        Nat.min_eq_left (Nat.le_trans y.property bound)] at eq)
  exact ⟨fun a b => read a ≤ read b,fun x y => by simp only [e,order]⟩

/-- Even an indefinitely long ordered record fixes no cardinal
intensity. Two scales can agree throughout a calibration range. -/
def stretch (B u : Nat) := u + (u-B)

theorem scale_gap (B : Nat) :
    (∀ x y, stretch B (depth x) ≤ stretch B (depth y) ↔ depth x ≤ depth y) ∧
    (∀ x, depth x ≤ B → stretch B (depth x) = depth x) ∧
    stretch B (depth (level (B+1))) ≠ depth (level (B+1)) := by
  refine ⟨fun x y => ?_,fun x le => ?_,?_⟩
  · unfold stretch
    exact ⟨fun _ => by omega,fun _ => by omega⟩
  · unfold stretch
    omega
  rw [calibration]
  unfold stretch
  omega

end UHM.NeedOrder
