import ActicaReturnQueue
set_option autoImplicit false

namespace UHM.PathAddress

/-- A one-based queue address. The leading one is implicit, and the
last branch taken from the root is stored at the head of the list. -/
def code : List Bool → Nat
  | [] => 1
  | b :: w => 2 * code w + b.toNat

/-- Increment the address by carrying through its low ones. -/
def next : List Bool → List Bool
  | [] => [false]
  | false :: w => true :: w
  | true :: w => false :: next w

theorem code_next (w : List Bool) : code (next w) = code w + 1 := by
  induction w with
  | nil => rfl
  | cons b w ih =>
    cases b
    · rfl
    · rw [next, code, code, ih, Nat.mul_succ]
      rfl

theorem bounds (w : List Bool) :
    2 ^ w.length ≤ code w ∧ code w < 2 ^ (w.length + 1) := by
  induction w with
  | nil => decide
  | cons b w ih =>
    rw [List.length_cons, code, Nat.pow_succ 2 (w.length + 1), Nat.mul_comm _ 2]
    constructor
    · rw [Nat.pow_succ, Nat.mul_comm]
      exact Nat.le_trans (Nat.mul_le_mul_left 2 ih.1) (Nat.le_add_right ..)
    · refine Nat.lt_of_lt_of_le ?_ (Nat.mul_le_mul_left 2 (Nat.succ_le_of_lt ih.2))
      rw [Nat.mul_succ]
      exact Nat.add_lt_add_left (Nat.lt_succ_of_le (Bool.toNat_le b)) _

theorem code_pos (w : List Bool) : 0 < code w :=
  Nat.lt_of_lt_of_le (Nat.two_pow_pos _) (bounds w).1

private theorem code_cons_gt_one (b : Bool) (w : List Bool) :
    1 < code (b :: w) :=
  Nat.le_trans (Nat.le_mul_of_pos_right 2 (code_pos w)) (Nat.le_add_right ..)

theorem code_div_two (b : Bool) (w : List Bool) : code (b :: w) / 2 = code w := by
  rw [code, Nat.add_comm, Nat.add_mul_div_left _ _ Nat.zero_lt_two,
    Nat.div_eq_of_lt (Nat.lt_succ_of_le (Bool.toNat_le b)), Nat.zero_add]

theorem code_injective : Function.Injective code := by
  intro u v h
  induction u generalizing v with
  | nil =>
    cases v with
    | nil => rfl
    | cons b v => exact False.elim (Nat.ne_of_lt (code_cons_gt_one b v) h)
  | cons a u ih =>
    cases v with
    | nil => exact False.elim (Nat.ne_of_gt (code_cons_gt_one a u) h)
    | cons b v =>
      have tails := congrArg (· / 2) h
      rw [code_div_two, code_div_two] at tails
      obtain rfl := ih tails
      rw [code, code] at h
      have heads := Nat.add_left_cancel h
      cases a <;> cases b <;> cases heads <;> rfl

theorem length_next (w : List Bool) :
    w.length ≤ (next w).length ∧ (next w).length ≤ w.length + 1 := by
  induction w with
  | nil => decide
  | cons b w ih =>
    cases b
    · exact ⟨Nat.le_refl _, Nat.le_succ _⟩
    · exact ⟨Nat.succ_le_succ ih.1, Nat.succ_le_succ ih.2⟩

theorem length_next_le (w : List Bool) : (next w).length ≤ w.length + 1 :=
  (length_next w).2

/-- The carry needs another bit exactly when every stored bit is one.
This includes the first step from the empty address. -/
theorem length_next_gt_iff (w : List Bool) :
    w.length < (next w).length ↔ ∀ b ∈ w, b = true := by
  induction w with
  | nil => exact ⟨fun _ _ h => (nomatch h), fun _ => Nat.zero_lt_one⟩
  | cons b w ih =>
    rw [List.forall_mem_cons]
    cases b
    · exact ⟨fun h => False.elim (Nat.lt_irrefl _ h), fun h => nomatch h.1⟩
    · exact ⟨fun h => ⟨rfl, ih.mp (Nat.lt_of_succ_lt_succ h)⟩,
        fun h => Nat.succ_lt_succ (ih.mpr h.2)⟩

theorem length_next_eq_succ_iff (w : List Bool) :
    (next w).length = w.length + 1 ↔ ∀ b ∈ w, b = true := by
  rw [← length_next_gt_iff]
  exact ⟨fun h => Nat.lt_of_succ_le (Nat.le_of_eq h.symm),
    fun h => Nat.le_antisymm (length_next_le w) h⟩

variable {X : Type} (l r : X → X) (s : X)

/-- Start at the seed and follow the branches from high to low. -/
def readout : List Bool → X
  | [] => s
  | false :: w => l (readout w)
  | true :: w => r (readout w)

theorem readout_eq_q (w : List Bool) :
    readout l r s w = ReturnQueue.q l r s (code w - 1) := by
  induction w with
  | nil => rfl
  | cons b w ih =>
    have twice : 2 * code w = 2 * (code w - 1) + 2 := by
      rw [← Nat.mul_succ, Nat.succ_eq_add_one, Nat.sub_add_cancel (code_pos w)]
    cases b
    · rw [readout, ih, code, twice, ← ReturnQueue.q_left l r s]
      rfl
    · rw [readout, ih, code, twice, ← ReturnQueue.q_right l r s]
      rfl

end UHM.PathAddress
