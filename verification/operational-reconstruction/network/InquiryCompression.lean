import InquiryThreshold
set_option autoImplicit false

/-! Repeated self-application, tested only on the orbit of one action.
No associativity on other arguments and no clock rate are assumed. -/
namespace OperationalNetwork.Inquiry.Iteration

variable {X : Type} (m : X → X → X) (a : X) (c : Nat → X)

def name : Nat → X
  | 0 => a
  | n+1 => m (name n) (name n)

def Square : Prop :=
  ∀ n i, m (name m a (n+1)) (c i) = m (name m a n) (m (name m a n) (c i))

theorem powers (start : ∀ i, m a (c i) = c (i+1)) :
    Square m a c ↔ ∀ n i, m (name m a n) (c i) = c (i + 2^n) := by
  constructor
  · intro sq n
    induction n with
    | zero => exact start
    | succ n ih =>
      intro i
      rw [sq,ih,ih,Nat.add_assoc,Nat.pow_succ,Nat.mul_two]
  · intro run n i
    rw [run,run,run,Nat.add_assoc,Nat.pow_succ,Nat.mul_two]

theorem span_lt {i j : Nat} (lt : i < j) : (2:Nat)^i < 2^j := by
  induction j with
  | zero => omega
  | succ j ih =>
    have pos : 0 < (2:Nat)^j := Nat.pow_pos (by decide)
    rw [Nat.pow_succ]; rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with h|rfl
    · have := ih h; omega
    · omega

theorem distinguished (start : ∀ i, m a (c i) = c (i+1)) (sq : Square m a c)
    (apart : ∀ i j, i < j → c i ≠ c j) {i j : Nat} (lt : i < j) :
    m (name m a i) (c 0) ≠ m (name m a j) (c 0) := by
  have run := (powers m a c start).mp sq
  rw [run,run,Nat.zero_add,Nat.zero_add]
  exact apart _ _ (span_lt lt)

theorem moving (start : ∀ i, m a (c i) = c (i+1)) (sq : Square m a c)
    (apart : ∀ i j, i < j → c i ≠ c j) {i j : Nat} (lt : i < j) :
    name m a i ≠ name m a j :=
  fun eq => distinguished m a c start sq apart lt (congrArg (fun b => m b (c 0)) eq)

/-- One comparison suffices at the first step. -/
theorem first (start : ∀ i, m a (c i) = c (i+1)) (diff : c 1 ≠ c 2)
    (one : m (m a a) (c 0) = m a (m a (c 0))) : m a a ≠ a := by
  intro fixed
  rw [fixed,start,start] at one
  exact diff one

/-- A predecessor obstruction does not require reversibility. -/
theorem earlier {D : X → X} {h : Int → X} (step : ∀ i, D (h i) = h (i+1)) {i : Int}
    (changed : h (i+1) ≠ h i) : h i ≠ h (i-1) := by
  intro eq
  have e := congrArg D eq
  rw [step,step,Int.sub_add_cancel] at e
  exact changed e

open Threshold Point

theorem not_square (k : Int) :
    law k (law k high high) (cell 0) ≠ law k high (law k high (cell 0)) := by
  exact fun e => (by decide : cell 1 ≠ cell 2) e

theorem bilateral (i : Int) : closed 1 (cell i) = cell (i+1) ∧ cell (i+1) ≠ cell i := by
  rw [active]; simp [shift]; omega

/-- A fixed instrument tests refusal at one address. -/
def refusal (b : Int) (s : Point) : Bool := decide (applyAt (cell b) s = s)

theorem reached (b i : Int) : refusal b (cell i) = true ↔ b ≤ i := by
  simp [refusal,applyAt]; omega

theorem edge (b i : Int) :
    refusal b (cell (i-1)) ≠ refusal b (cell i) ↔ i = b := by
  have l := reached b (i-1)
  have r := reached b i
  cases hl : refusal b (cell (i-1)) <;> cases hr : refusal b (cell i) <;>
    simp_all only [Bool.false_eq_true,not_true_eq_false,not_false_eq_true,ne_eq,
      Bool.true_eq_false, true_iff, false_iff] <;> omega

/-- The probe itself merges the two answers. Its *change* bit,
measured against its own input, survives even when its output alone
loses the distinction. -/
theorem merged_readout (i : Int) :
    let probe := applyAt (cell (i+1))
    let x := closed 0 (cell i)
    let y := closed 1 (cell i)
    probe x = probe y ∧ probe x ≠ x ∧ probe y = y := by
  dsimp only
  rw [frozen, active]
  have lt : i < i+1 := Int.lt_add_one_of_le (Int.le_refl i)
  simp [shift,applyAt,lt]; omega

end OperationalNetwork.Inquiry.Iteration
