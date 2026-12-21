import ActicaCarrierCycle
set_option autoImplicit false

/-! A missed intermediate response hides a four-event cycle from
every two-event experiment of the specified form. -/
namespace UHM.CarrierNeed
open Port

private theorem fill_only {F : Table} {x c d : Slot} (h : Contact F Eq x none c d) :
    c = x ∧ d = x := by
  cases h with
  | write eq => exact ⟨rfl,congrArg some eq.symm⟩

private theorem join_only {F : Table} {x y z : Nat}
    (h : Contact F Eq (some x) (some y) (some z) none) : z = y+1 ∧ F y x := by
  cases h with
  | join a b => exact ⟨rfl,b⟩

theorem adjacent {F : Table} (i : Nat) (h : Walk link F Eq (row i none) 2 (row i none)) :
    F i (i+1) := by
  cases h with
  | @next _ q _ path last =>
    have first : Step link F Eq (row i none) q := by
      cases path with
      | next zero e =>
        cases zero
        exact e
    obtain ⟨a,_,_,⟨loc,rfl⟩,on,fixed⟩ := first
    obtain ⟨same,copy⟩ := fill_only on
    have keep (v : Port) (hv : v ≠ middle) : q v = row i none v := by
      by_cases eq : v = a
      · subst v
        exact same
      exact fixed v eq hv
    obtain ⟨z,hz⟩ : ∃ z, q middle = some z := by
      rcases loc with e|e
      · exact ⟨i,copy.trans (congrArg (row i none) e)⟩
      exact ⟨i+1,copy.trans (congrArg (row i none) e)⟩
    obtain ⟨v,_,_,⟨pos,rfl⟩,act,_⟩ := last
    rw [hz,keep v (by rcases pos with rfl|rfl <;> decide)] at act
    have small : i ≤ z := by
      rw [hz] at copy
      rcases loc with rfl|rfl <;> simp only [row,Option.some.injEq] at copy <;> omega
    rcases pos with rfl|rfl
    · have h := (join_only act).1
      exact False.elim (by omega)
    have eq := join_only act
    obtain rfl : i = z := Nat.succ.inj eq.1
    exact eq.2

def gap (i j : Nat) := j ≤ i ∨ (i = 0 ∧ j = 2)

def triple (a : Nat) (s : Slot) : Port → Slot
  | left => some a
  | middle => s
  | right => some 0

theorem missed :
    (∀ i, gap i i) ∧ ¬ ReciprocalChoice.Lower gap ∧ NoShuttle gap ∧
      Walk link gap Eq (triple 2 (some 0)) 4 (triple 2 (some 0)) := by
  have absent (i) : ¬ gap i (i+1) := by unfold gap; intro h; omega
  refine ⟨fun i => .inl (Nat.le_refl i),fun low => absent 0
    (low 0 1 2 (by decide) (.inr ⟨rfl,rfl⟩)),fun i h => absent i (adjacent i h),?_⟩
  have a : Step link gap Eq (triple 2 (some 0)) (triple 1 none) := by
    refine ⟨left,middle,by decide,⟨.inr rfl,rfl⟩,
      .join (x := 2) (y := 0) (.inl (by decide)) (.inr ⟨rfl,rfl⟩),?_⟩
    intro k _ _
    cases k <;> first | contradiction | rfl
  have b : Step link gap Eq (triple 1 none) (triple 1 (some 1)) := by
    refine ⟨left,middle,by decide,⟨.inr rfl,rfl⟩,.write rfl,?_⟩
    intro k _ _
    cases k <;> first | contradiction | rfl
  have c : Step link gap Eq (triple 1 (some 1)) (triple 2 none) := by
    refine ⟨left,middle,by decide,⟨.inr rfl,rfl⟩,
      .join (x := 1) (y := 1) (.inl (by decide)) (.inl (by decide)),?_⟩
    intro k _ _
    cases k <;> first | contradiction | rfl
  have d : Step link gap Eq (triple 2 none) (triple 2 (some 0)) := by
    refine ⟨right,middle,by decide,⟨.inl rfl,rfl⟩,.write rfl,?_⟩
    intro k _ _
    cases k <;> first | contradiction | rfl
  exact .next (.next (.next (.next .nil a) b) c) d

end UHM.CarrierNeed
