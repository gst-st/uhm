import ActicaCarrierNeed
set_option autoImplicit false

/-! Only the receiver changes. Two directions are available for testing.
Index paths by successful changes, with no scheduler, reset or phase bit. -/
namespace UHM.ContactCuts
open CarrierNeed

inductive Path (F : Table) (a b : Nat) : Nat → Nat → Nat → Prop
  | start : Path F a b 0 a b
  | left {t x y} : Path F a b t x y → F y x → Path F a b (t+1) (x+1) y
  | right {t x y} : Path F a b t x y → F x y → Path F a b (t+1) x (y+1)

def ClosedAt (F : Table) (a K : Nat) := ∀ i, a ≤ i → i < K → ¬ F i K

variable {F : Table} {a b t x y : Nat}

theorem count (h : Path F a b t x y) :
    a ≤ x ∧ b ≤ y ∧ x+y = a+b+t := by
  induction h with
  | start => exact ⟨Nat.le_refl _, Nat.le_refl _, rfl⟩
  | left _ _ ih | right _ _ ih => obtain ⟨_,_,_⟩ := ih; exact ⟨by omega,by omega,by omega⟩

theorem exchange (h : Path F a b t x y) : Path F b a t y x := by
  induction h with
  | start => exact .start
  | left _ ok ih => exact .right ih ok
  | right _ ok ih => exact .left ih ok

theorem inside {K : Nat} (ab : a ≤ b) (bk : b ≤ K)
    (cut : ClosedAt F a K) (h : Path F a b t x y) (budget : a+b+t ≤ 2*K) :
    x ≤ K ∧ y ≤ K := by
  induction h with
  | start => exact ⟨Nat.le_trans ab bk,bk⟩
  | @left t x y prev ok ih =>
    obtain ⟨_,_⟩ := ih (by omega)
    obtain ⟨_,_,_⟩ := count prev
    by_cases eq : x = K
    · subst K
      exact False.elim (cut _ (by omega) (by omega) ok)
    exact ⟨by omega,by omega⟩
  | @right t x y prev ok ih =>
    obtain ⟨_,_⟩ := ih (by omega)
    obtain ⟨_,_,_⟩ := count prev
    by_cases eq : y = K
    · subst K
      exact False.elim (cut _ (by omega) (by omega) ok)
    exact ⟨by omega,by omega⟩

theorem chase (live : ∀ i j, j ≤ i → F i j)
    (h : Path F a b t x y) {z : Nat} (xz : x ≤ z) (zy : z ≤ y) :
    Path F a b (t+(z-x)) z y := by
  induction z with
  | zero =>
    obtain rfl : x = 0 := by omega
    exact h
  | succ z ih =>
    rcases Nat.eq_or_lt_of_le xz with eq|lt
    · rw [← eq,Nat.sub_self,Nat.add_zero]
      exact h
    rw [show t+(z+1-x) = t+(z-x)+1 by omega]
    exact .left (ih (by omega) (by omega)) (live _ _ (by omega))

theorem diagonal (live : ∀ i j, j ≤ i → F i j)
    (h : Path F a b t x x) {z : Nat} (xz : x ≤ z) :
    Path F a b (t+2*(z-x)) z z := by
  induction z with
  | zero =>
    obtain rfl : x = 0 := by omega
    exact h
  | succ z ih =>
    rcases Nat.eq_or_lt_of_le xz with eq|lt
    · rw [← eq,Nat.sub_self,Nat.mul_zero,Nat.add_zero]
      exact h
    rw [show t+2*(z+1-x) = t+2*(z-x)+1+1 by omega]
    exact .right (.left (ih (by omega)) (live _ _ (Nat.le_refl _)))
      (live _ _ (Nat.le_succ _))

theorem bypass (lower : ∀ i j k, F i j → k ≤ j → F i k)
    (h : Path F a b t x y) {K : Nat} (yk : y ≤ K) (openRow : F x K) :
    Path F a b (t+(K-y)+1) x (K+1) := by
  suffices up : ∀ z, y ≤ z → z ≤ K → Path F a b (t+(z-y)) x z from
    .right (up K yk (Nat.le_refl _)) openRow
  intro z lo hi
  induction z with
  | zero =>
    obtain rfl : y = 0 := by omega
    exact h
  | succ z ih =>
    rcases Nat.eq_or_lt_of_le lo with eq|lt
    · rw [← eq,Nat.sub_self,Nat.add_zero]
      exact h
    rw [show t+(z+1-y) = t+(z-y)+1 by omega]
    exact .right (ih (by omega) (by omega)) (lower _ _ _ openRow (by omega))

/-- For every admissible start there really is a path to the proposed
meeting. This also rules out a vacuous universal quantifier. -/
theorem meet (live : ∀ i j, j ≤ i → F i j) {K : Nat} (ab : a ≤ b) (bk : b ≤ K) :
    Path F a b (2*K-a-b) K K := by
  rw [show 2*K-a-b = 0+(b-a)+2*(K-b) by omega]
  exact diagonal live (chase live .start ab (Nat.le_refl _)) bk

theorem barrier (live : ∀ x y, y ≤ x → F x y)
    (lower : ∀ x y z, F x y → z ≤ y → F x z)
    {a b K : Nat} (ab : a ≤ b) (bk : b ≤ K) :
    (∀ x y, Path F a b (2*K-a-b) x y → x = K ∧ y = K) ↔ ClosedAt F a K := by
  constructor
  · intro all i ai ik over
    have stage : ∃ t y, Path F a b t i y ∧ y ≤ K := by
      rcases Nat.le_total i b with lo|hi
      · exact ⟨_,_,chase live .start ai lo,bk⟩
      exact ⟨_,_,meet live ab hi,Nat.le_of_lt ik⟩
    obtain ⟨s,z,h,zk⟩ := stage
    have p := bypass lower h zk over
    have c := count p
    have endPath := chase live p (show i ≤ K-1 by omega) (by omega)
    rw [show s+(K-z)+1+(K-1-i) = 2*K-a-b by omega] at endPath
    exact Nat.succ_ne_self K (all _ _ endPath).2
  intro cut x y path
  obtain ⟨_,_⟩ := inside ab bk cut path (by omega)
  obtain ⟨_,_,_⟩ := count path
  exact ⟨by omega,by omega⟩

end UHM.ContactCuts
