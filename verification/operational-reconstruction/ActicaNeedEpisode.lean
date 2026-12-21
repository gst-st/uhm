import ActicaContactFactor
import ActicaNeedOrder
set_option autoImplicit false

namespace UHM.NeedOrder
open ContactCuts Recontact

abbrev Episode := {z : Pair // ∃ x y, view x y = z}

def depth (x : Episode) := x.val.main - x.val.peer

theorem valid (x : Episode) :
    (∃ i, x.val = ready i) ∨ (∃ i r, r ≤ i ∧ x.val = spent i r) :=
  (image _).mp x.property

theorem sensed (x : Episode) : x.val.awake = true ↔ depth x = 0 := by
  unfold depth
  rcases valid x with ⟨i,e⟩|⟨i,r,h,e⟩
  · rw [e]
    exact ⟨fun _ => Nat.sub_self _,fun _ => rfl⟩
  rw [e]
  change false = true ↔ i+1-r = 0
  exact ⟨fun b => False.elim (Bool.false_ne_true b),fun _ => by omega⟩

/-- Hold a ready pair when probing time to the first return. -/
def recover (x : Episode) : Episode := by
  refine ⟨rearm x.val,?_⟩
  rcases valid x with ⟨i,e⟩|⟨i,r,h,e⟩
  · rw [e]
    exact ⟨_,_,tied i⟩
  rw [e]
  exact ⟨r+1,i+1,(ordered (Nat.succ_le_succ h)).trans (reach _ _ (by omega)).symm⟩

theorem clock : Countdown recover depth := by
  intro x
  change (rearm x.val).main - (rearm x.val).peer = x.val.main - x.val.peer - 1
  rcases valid x with ⟨i,e⟩|⟨i,r,h,e⟩
  · rw [e]
    change i-i = i-i-1
    omega
  rw [e]
  unfold spent
  rw [reach _ _ (by omega)]
  change i+1-(r+1) = i+1-r-1
  omega

theorem reading (x : Episode) (k : Nat) :
    (Nat.repeat rearm k x.val).awake = true ↔ depth x ≤ k := by
  have liftEq : (Nat.repeat recover k x).val = Nat.repeat rearm k x.val := by
    induction k with
    | zero => rfl
    | succ k ih => exact congrArg rearm ih
  have dec : depth (Nat.repeat recover k x) = depth x - k := by
    clear liftEq
    induction k with
    | zero => rfl
    | succ k ih =>
      change depth (recover _) = _
      rw [clock _,ih]
      omega
  rw [← liftEq,sensed,dec,Nat.sub_eq_zero_iff_le]

theorem resolution (x y : Episode) (H : Nat) :
    (∀ k, k ≤ H → ((Nat.repeat rearm k x.val).awake = true ↔
      (Nat.repeat rearm k y.val).awake = true)) ↔
    min (depth x) (H+1) = min (depth y) (H+1) := by
  constructor
  · intro eq
    have test (a b : Episode) (h : ∀ k, k ≤ H → ((Nat.repeat rearm k a.val).awake = true ↔
        (Nat.repeat rearm k b.val).awake = true)) :
        min (depth b) (H+1) ≤ min (depth a) (H+1) := by
      by_cases le : depth a ≤ H
      · have e := h _ le
        rw [reading,reading] at e
        have := e.mp (Nat.le_refl _)
        omega
      omega
    exact Nat.le_antisymm (test y x (fun k l => (eq k l).symm)) (test x y eq)
  intro e k le
  rw [reading,reading]
  exact ⟨fun _ => by omega,fun _ => by omega⟩

def level (k : Nat) : Episode := ⟨view 0 k,0,k,rfl⟩

theorem calibration (k : Nat) : depth (level k) = k := by
  change (view 0 k).main - (view 0 k).peer = _
  rw [ordered (Nat.zero_le _)]
  rfl

theorem prediction (L : Episode → Episode → Prop) (ok : Coherent recover depth L)
    (up : L (level 0) (level 1)) (down : ¬ L (level 1) (level 0)) (x y : Episode) :
    L x y ↔ depth x ≤ depth y :=
  orient clock ok (calibration 0) (calibration 1) up down x y

/-- A report of need versus no need passes the anchor but loses
information on distinct unfinished trials. -/
def binary (x y : Episode) := (depth y = 0 → depth x = 0)

theorem saturation :
    binary (level 0) (level 1) ∧ ¬ binary (level 1) (level 0) ∧
    ¬ Coherent recover depth binary := by
  have h : binary (level 0) (level 1) := fun _ => calibration 0
  have n : ¬ binary (level 1) (level 0) :=
    fun f => Nat.one_ne_zero ((calibration 1).symm.trans (f (calibration 0)))
  refine ⟨h,n,fun law => ?_⟩
  have cmp := (prediction _ law h n (level 2) (level 1)).mp
    (fun e => False.elim (Nat.one_ne_zero ((calibration 1).symm.trans e)))
  rw [calibration,calibration] at cmp
  exact Nat.not_succ_le_self _ cmp

end UHM.NeedOrder
