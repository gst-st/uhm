import ActicaLearningLoop
set_option autoImplicit false

/-! What is required without the local reciprocity criterion? Allow
wasted probes, waits and all schedules, including feedback policies. -/
namespace UHM.LearningLoop

inductive Move where
  | grow | probe | wait

def Often (a : Nat → Move) (m : Move) := ∀ i, ∃ j, i ≤ j ∧ a j = m

structure Run (a : Nat → Move) (b s : Nat → Nat) : Prop where
  handle : ∀ n, b (n+1) = match a n with
    | .grow => hit (b n) (b n)
    | _ => b n
  load : ∀ n, s (n+1) = match a n with
    | .probe => hit (b n) (s n)
    | _ => s n

variable {a : Nat → Move} {b s : Nat → Nat} (r : Run a b s)
include r

theorem monotone {i j : Nat} (le : i ≤ j) : b i ≤ b j ∧ s i ≤ s j := by
  induction le with
  | refl => exact ⟨Nat.le_refl _,Nat.le_refl _⟩
  | @step n _ ih =>
    rw [r.handle,r.load]
    cases a n <;> simp only [hit] <;> first | exact ih | (split <;> constructor <;> omega)

private theorem need (i j : Nat) (later : i ≤ j) :
    ((b j ≤ b i ∧ s j ≤ max (s i) (b i+1)) ∨ ∃ n, i ≤ n ∧ a n = .grow) ∧
    (s j ≤ s i ∨ ∃ n, i ≤ n ∧ a n = .probe) := by
  induction later with
  | refl => exact ⟨.inl ⟨Nat.le_refl _,Nat.le_max_left _ _⟩,.inl (Nat.le_refl _)⟩
  | @step n le ih =>
    rw [r.handle,r.load]
    constructor
    · rcases ih.1 with h|h
      · cases eq : a n with
        | grow => exact .inr ⟨n,le,eq⟩
        | probe => left; simp only [hit]; split <;> constructor <;> omega
        | wait => exact .inl h
      exact .inr h
    rcases ih.2 with h|h
    · cases eq : a n with
      | probe => exact .inr ⟨n,le,eq⟩
      | wait | grow => exact .inl h
    exact .inr h

theorem schedule :
    (∀ k, ∃ n, k ≤ s n) ↔ Often a .grow ∧ Often a .probe := by
  constructor
  · intro large
    have both (i : Nat) :
        (∃ n, i ≤ n ∧ a n = .grow) ∧ (∃ n, i ≤ n ∧ a n = .probe) := by
      obtain ⟨j,h⟩ := large (max (s i) (b i+1)+1)
      have le : i ≤ j := Nat.le_of_not_gt fun lt => by
        have := (monotone r (Nat.le_of_lt lt)).2
        omega
      have pair := need r i j le
      exact ⟨pair.1.resolve_left (fun q => Nat.not_le_of_gt h q.2),
        pair.2.resolve_left (fun q => Nat.not_le_of_gt h (Nat.le_trans q (Nat.le_max_left _ _)))⟩
    exact ⟨fun i => (both i).1,fun i => (both i).2⟩
  rintro ⟨grow,probe⟩
  have handle (k : Nat) : ∃ i, k ≤ b i := by
    induction k with
    | zero => exact ⟨0,Nat.zero_le _⟩
    | succ k ih =>
      obtain ⟨i,h⟩ := ih
      obtain ⟨j,le,eq⟩ := grow i
      refine ⟨j+1,?_⟩
      have := (monotone r le).1
      rw [r.handle,eq]
      change k+1 ≤ hit (b j) (b j)
      unfold hit
      rw [ite_eq_left (Nat.le_refl _)]
      omega
  intro k
  induction k with
  | zero => exact ⟨0,Nat.zero_le _⟩
  | succ k ih =>
    obtain ⟨i,h⟩ := ih
    obtain ⟨l,atLeast⟩ := handle k
    obtain ⟨j,le,eq⟩ := probe (max l i)
    have := (monotone r (show i ≤ j by omega)).2
    have cap := (monotone r (show l ≤ j by omega)).1
    refine ⟨j+1,?_⟩
    rw [r.load,eq]
    simp only [hit]
    split <;> omega

omit r in
theorem feedback (w : Nat) :
    Run (fun i => if refused (after w i).handle (after w i).load then .grow else .probe)
      (fun i => (after w i).handle) (fun i => (after w i).load) := by
  constructor
  · intro n
    simp only [after,tick]
    split <;> rfl
  intro n
  simp only [after,tick]
  cases eq : refused (after w n).handle (after w n).load with
  | true => exact of_decide_eq_true eq
  | false => rfl

omit r in
theorem recurs (w : Nat) :
    let a : Nat → Move := fun i =>
      if refused (after w i).handle (after w i).load then .grow else .probe
    Often a .grow ∧ Often a .probe := by
  apply (schedule (feedback w)).mp
  intro k
  obtain ⟨j,_,_,h,_⟩ := continues w k
  exact ⟨j,h⟩

end UHM.LearningLoop
