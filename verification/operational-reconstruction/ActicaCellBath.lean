import Std
set_option autoImplicit false

/-! A bath has N distinguishable cells with two levels each. The cell
at each list position is excited exactly when its entry is true. All
configurations with r excitations contribute one state each. -/
namespace UHM.CellBath

/-- Pascal recursion by the level of the first cell. -/
def g : Nat → Nat → Nat
  | 0, 0 => 1
  | 0, _+1 => 0
  | N+1, 0 => g N 0
  | N+1, r+1 => g N (r+1) + g N r

def states : Nat → Nat → List (List Bool)
  | 0, 0 => [[]]
  | 0, _+1 => []
  | N+1, 0 => (states N 0).map (false :: ·)
  | N+1, r+1 => (states N (r+1)).map (false :: ·) ++ (states N r).map (true :: ·)

theorem member {N r : Nat} {w : List Bool} :
    w ∈ states N r ↔ w.length = N ∧ w.count true = r := by
  -- Avoid the choice-dependent simp lemma Nat.right_eq_add.
  have empty (n : Nat) : 0 ≠ n+1 := Ne.symm (Nat.succ_ne_zero n)
  induction N generalizing r w with
  | zero => cases r <;> cases w <;> simp [states,empty,-Nat.right_eq_add]
  | succ N ih =>
    cases r <;> cases w with
    | nil => simp [states,empty,-Nat.right_eq_add]
    | cons b w => cases b <;> simp [states,ih]

theorem distinct (N r : Nat) : (states N r).Nodup := by
  have prepend (b : Bool) {xs : List (List Bool)} (nd : xs.Nodup) :
      (xs.map (b :: ·)).Nodup :=
    List.Pairwise.map _ (fun _ _ ne eq => ne (List.cons.inj eq).2) nd
  induction N generalizing r with
  | zero => cases r <;> simp [states]
  | succ N ih =>
    cases r with
    | zero => exact prepend false (ih 0)
    | succ r =>
      refine List.nodup_append.mpr ⟨prepend false (ih (r+1)),prepend true (ih r),?_⟩
      intro x hx y hy
      obtain ⟨_,_,rfl⟩ := List.mem_map.mp hx
      obtain ⟨_,_,rfl⟩ := List.mem_map.mp hy
      simp

theorem count (N r : Nat) : (states N r).length = g N r := by
  induction N generalizing r with
  | zero => cases r <;> rfl
  | succ N ih => cases r <;> simp only [states,List.length_append,List.length_map,ih,g]

theorem ground (N : Nat) : g N 0 = 1 := by
  induction N with
  | zero => rfl
  | succ N ih => exact ih

theorem pascal (N r : Nat) : g (N+1) (r+1) = g N (r+1) + g N r := rfl

theorem positive {N r : Nat} (hr : r ≤ N) : 0 < g N r := by
  induction N generalizing r with
  | zero =>
    rw [Nat.eq_zero_of_le_zero hr]
    exact Nat.zero_lt_one
  | succ N ih =>
    cases r with
    | zero => exact ih (Nat.zero_le _)
    | succ r => exact Nat.lt_of_lt_of_le (ih (Nat.le_of_succ_le_succ hr)) (Nat.le_add_left _ _)

/-- Flipping a ground cell up and flipping an excited cell down count
the same pairs of configurations in adjacent levels. -/
theorem adjacent (N r : Nat) : g N (r+1)*(r+1) = g N r*(N-r) := by
  have edges (n k : Nat) : g n (k+1)*(k+1) + g n k*k = g n k*n := by
    induction n generalizing k with
    | zero => cases k <;> simp [g]
    | succ n ih =>
      cases k with
      | zero =>
        have a := ih 0
        simp only [g,Nat.mul_zero,Nat.mul_succ] at a ⊢
        omega
      | succ k =>
        have a := ih k
        have b := ih (k+1)
        simp only [g,Nat.add_mul,Nat.mul_succ] at a b ⊢
        omega
  rw [Nat.mul_sub]
  exact (Nat.sub_eq_of_eq_add (edges N r).symm).symm

/-- The next level holds two records per initial state exactly up to
this excitation threshold. -/
theorem oneBit {N r : Nat} (hr : r ≤ N) : 2*g N r ≤ g N (r+1) ↔ 3*r+2 ≤ N := by
  have scale : 2*g N r*(r+1) = g N r*(2*(r+1)) := by rw [Nat.mul_comm 2,Nat.mul_assoc]
  constructor
  · intro fits
    have h := Nat.mul_le_mul_right (r+1) fits
    rw [scale,adjacent] at h
    have := Nat.le_of_mul_le_mul_left h (positive hr)
    omega
  intro bound
  apply Nat.le_of_mul_le_mul_right _ (Nat.zero_lt_succ r)
  rw [scale,adjacent]
  exact Nat.mul_le_mul_left _ (by omega)

end UHM.CellBath
