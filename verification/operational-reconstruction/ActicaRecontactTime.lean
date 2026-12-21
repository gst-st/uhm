import ActicaRecontact
set_option autoImplicit false

/-! Permit repeated restoration instead of committing on the first
successful probe. A reciprocal test on the result is a new physical port.
H bounds attempts. The machine never sees H. -/
namespace UHM.Recontact
open LearningLoop

def reciprocal (x y : Nat) := !(refused x y || refused y x)

theorem same_level (x y : Nat) : reciprocal x y = true ↔ x = y := by
  unfold reciprocal
  cases a : refused x y <;> cases b : refused y x
  · have lo : y ≤ x := Nat.le_of_not_gt fun h =>
      Bool.false_ne_true (a.symm.trans ((bit _ _).mpr h))
    have hi : x ≤ y := Nat.le_of_not_gt fun h =>
      Bool.false_ne_true (b.symm.trans ((bit _ _).mpr h))
    exact ⟨fun _ => Nat.le_antisymm hi lo, fun _ => rfl⟩
  · exact ⟨by intro h; contradiction,fun e => False.elim (Nat.ne_of_lt ((bit _ _).mp b) e.symm)⟩
  · exact ⟨by intro h; contradiction,fun e => False.elim (Nat.ne_of_lt ((bit _ _).mp a) e)⟩
  exact ⟨by intro h; contradiction,fun e => False.elim (Nat.ne_of_lt ((bit _ _).mp a) e)⟩

def rearm (z : Pair) : Pair :=
  if z.awake || refused z.main z.peer then z
  else
    let y := hit z.main z.peer
    ⟨z.main,y,reciprocal z.main y⟩

def coupled (g : Nat → Nat) (z : Pair) :=
  if z.awake then tick g z else rearm z

theorem reach (b r : Nat) (le : r ≤ b) :
    rearm ⟨b,r,false⟩ = ⟨b,r+1,reciprocal b (r+1)⟩ := by
  have no : refused b r = false :=
    Bool.eq_false_iff.mpr fun h => Nat.not_lt_of_ge le ((bit b r).mp h)
  simp only [rearm,no,Bool.false_or,Bool.false_eq_true,ite_false]
  rw [show hit b r = r+1 from ite_eq_left le]

theorem approach (i r k : Nat) (lower : r+k ≤ i) :
    Nat.repeat rearm k (spent i r) = spent i (r+k) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    change rearm (Nat.repeat rearm k (spent i r)) = _
    rw [ih (by omega)]
    have no : reciprocal (i+1) (r+k+1) = false :=
      Bool.eq_false_iff.mpr (fun h => by have := (same_level _ _).mp h; omega)
    unfold spent
    rw [reach _ _ (by omega),no]
    rfl

theorem complete (i r : Nat) (le : r ≤ i) :
    Nat.repeat rearm (i-r+1) (spent i r) = ready (i+1) := by
  change rearm (Nat.repeat rearm (i-r) (spent i r)) = _
  rw [approach _ _ _ (by omega),Nat.add_sub_of_le le]
  unfold spent
  rw [reach _ _ (by omega),(same_level _ _).mpr rfl]
  rfl

theorem above (i r k : Nat) (lt : i < r) :
    ∃ y, i < y ∧ Nat.repeat rearm k (spent i r) = spent i y := by
  induction k with
  | zero => exact ⟨r,lt,rfl⟩
  | succ k ih =>
    obtain ⟨y,l,e⟩ := ih
    change ∃ z, i < z ∧ rearm (Nat.repeat rearm k (spent i r)) = spent i z
    rw [e]
    by_cases le : y ≤ i+1
    · refine ⟨y+1,Nat.lt_succ_of_lt l,?_⟩
      have no : reciprocal (i+1) (y+1) = false :=
        Bool.eq_false_iff.mpr (fun h => by have := (same_level _ _).mp h; omega)
      unfold spent
      rw [reach _ _ le,no]
    refine ⟨y,l,?_⟩
    simp only [rearm,spent,(bit (i+1) y).mpr (Nat.lt_of_not_ge le),Bool.false_or,ite_true]

def Restores (H i r : Nat) :=
  ∃ k, k ≤ H ∧ Nat.repeat rearm k (spent i r) = ready (i+1)

theorem window (H i r : Nat) : Restores H i r ↔ r ≤ i ∧ i < r + H := by
  constructor
  · rintro ⟨k,le,h⟩
    constructor
    · apply Nat.le_of_not_gt
      intro gt
      obtain ⟨_,_,eq⟩ := above i r k gt
      exact Bool.false_ne_true (congrArg Pair.awake (eq.symm.trans h))
    apply Nat.lt_of_not_ge
    intro late
    rw [approach i r k (by omega)] at h
    exact Bool.false_ne_true (congrArg Pair.awake h)
  exact fun h => ⟨i-r+1,by omega,complete i r h.1⟩

/-- No triggered intervention between rounds. The same autonomous map
performs the merge and however many attempts are needed to recover. -/
theorem automatic (g : Nat → Nat) (i : Nat) (le : g i ≤ i) :
    Nat.repeat (coupled g) (i-g i+1+1) (ready i) = ready (i+1) := by
  have before (k : Nat) (lo : g i + k ≤ i) :
      Nat.repeat (coupled g) (k+1) (ready i) = spent i (g i+k) := by
    induction k with
    | zero => exact engage g i
    | succ k ih =>
      change coupled g (Nat.repeat (coupled g) (k+1) (ready i)) = _
      rw [ih (by omega)]
      change rearm (spent i (g i+k)) = _
      rw [← approach i (g i) k (by omega)]
      exact approach i (g i) (k+1) lo
  change coupled g (Nat.repeat (coupled g) (i-g i+1) (ready i)) = _
  rw [before _ (by omega)]
  change rearm (spent i (g i+(i-g i))) = _
  rw [← approach i (g i) (i-g i) (by omega)]
  exact complete i (g i) le

end UHM.Recontact
