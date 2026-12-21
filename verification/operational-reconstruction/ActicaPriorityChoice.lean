import ActicaPriorityPair
set_option autoImplicit false

namespace UHM.Priority
open LearningLoop Recontact InternalValue

/-- Both receivers sample the same pre-contact state. -/
def probe (x y : Nat) := (hit y x,hit x y)

def pick (x y : Nat) : Option Bool :=
  if (probe x y).1 = x then some true
  else if (probe x y).2 = y then some false else none

theorem tied (x : Nat) : pick x x = none ∧ probe x x = (x+1,x+1) := by
  have eq : hit x x = x+1 := ite_eq_left (Nat.le_refl _)
  have ne := (InternalValue.response x x).mpr (Nat.le_refl _)
  have a : (probe x x).1 ≠ x := ne
  have b : (probe x x).2 ≠ x := ne
  exact ⟨by rw [pick,ite_eq_right a,ite_eq_right b],Prod.ext eq eq⟩

theorem elected (x y : Nat) (i : Bool) :
    pick x y = some i ↔ first (levels x y) i := by
  have right : pick x y = some true ↔ y < x := by
    unfold pick
    constructor
    · intro eq
      apply Nat.lt_of_not_ge
      intro lo
      have ne : (probe x y).1 ≠ x := (InternalValue.response y x).mpr lo
      rw [ite_eq_right ne] at eq
      split at eq <;> contradiction
    intro lt
    exact ite_eq_left (show (probe x y).1 = x from ite_eq_right (Nat.not_le_of_gt lt))
  have left : pick x y = some false ↔ x < y := by
    unfold pick
    constructor
    · intro eq
      apply Nat.lt_of_not_ge
      intro lo
      have ne : (probe x y).2 ≠ y := (InternalValue.response x y).mpr lo
      rw [ite_eq_right ne] at eq
      split at eq <;> contradiction
    intro lt
    have ne : (probe x y).1 ≠ x := (InternalValue.response y x).mpr (Nat.le_of_lt lt)
    rw [ite_eq_right ne]
    exact ite_eq_left (show (probe x y).2 = y from ite_eq_right (Nat.not_le_of_gt lt))
  cases i
  · rw [left]
    exact ⟨fun h j ne => by cases j; exact False.elim (ne rfl); exact (contact y x).mpr h,
      fun h => (contact y x).mp (h true (by decide))⟩
  rw [right]
  exact ⟨fun h j ne => by cases j; exact (contact x y).mpr h; exact False.elim (ne rfl),
    fun h => (contact x y).mp (h false (by decide))⟩

def outcome (g : Nat → Nat) (m : Nat) (i : Bool) := drive g false ⟨m,m,i⟩

theorem alternatives (g : Nat → Nat) (m : Nat) :
    outcome g m true = spent m (g m) ∧ outcome g m false = ⟨m,m+1,false⟩ :=
  ⟨engage g m, push g false (Nat.le_refl _)⟩

theorem conflict {g : Nat → Nat} {m : Nat} (low : g m ≤ m) (i : Bool) :
    let a := outcome g m i
    let s := levels a.main a.peer
    peak s i (m+1) ∧ max a.main a.peer = m+1 := by
  cases i
  · rw [(alternatives g m).2]
    exact ⟨⟨rfl,fun j ne => by cases j; exact False.elim (ne rfl); exact Nat.lt_succ_self m⟩,
      Nat.max_eq_right (Nat.le_succ _)⟩
  rw [(alternatives g m).1]
  exact ⟨⟨rfl,fun j ne => by cases j; exact Nat.lt_succ_of_le low; exact False.elim (ne rfl)⟩,
    Nat.max_eq_left (Nat.le_succ_of_le low)⟩

theorem exclusive {g : Nat → Nat} {m : Nat} (low : g m ≤ m) (i j : Bool) :
    let a := outcome g m i
    scope (levels a.main a.peer j) (m+1) ↔ i = j := by
  intro a
  have h := (conflict low i).1
  rw [scope,response]
  exact ⟨fun le => Decidable.byContradiction fun ne => Nat.not_le_of_gt (h.2 j (Ne.symm ne)) le,
    fun eq => eq ▸ Nat.le_of_eq h.1.symm⟩

/-- An additional return port to the lower carrier is essential. -/
theorem balance (a b : Nat) :
    ContactCuts.Path (fun i j => j ≤ i) a b (2*max a b-a-b) (max a b) (max a b) := by
  rcases Nat.le_total a b with ab|ba
  · rw [Nat.max_eq_right ab]
    exact ContactCuts.meet (fun _ _ h => h) ab (Nat.le_refl _)
  rw [Nat.max_eq_left ba,show 2*a-a-b = 2*a-b-a by omega]
  exact ContactCuts.exchange (ContactCuts.meet (fun _ _ h => h) ba (Nat.le_refl _))

end UHM.Priority
