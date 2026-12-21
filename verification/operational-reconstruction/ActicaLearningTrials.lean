import ActicaLearningLoop
set_option autoImplicit false

/-! Decision trees may remember every reply and arbitrarily change
their continuation. The bound is only on commands before first success. -/
namespace UHM.LearningLoop

inductive Trial : Nat → Type
  | done : Trial 0
  | ask {t : Nat} (b : Nat) (k : Bool → Trial t) : Trial (t+1)

variable {t : Nat}

/-- The signal may change during a probe. -/
def replies : {t : Nat} → Trial t → Nat → List Bool
  | _, .done, _ => []
  | _, .ask b k, s => refused b s :: replies (k (refused b s)) (hit b s)

def frontier : {t : Nat} → Trial t → Nat
  | _, .done => 0
  | _, .ask b k => max (b+1) (frontier (k true))

/-- No skipping on the refusal path. The next unused address is i.
Nothing is required of the subtree after the first success. -/
def Serial : {t : Nat} → Trial t → Nat → Prop
  | _, .done, _ => True
  | _, .ask b k, i => b ≤ i ∧ Serial (k true) (max i (b+1))

theorem distance (q : Trial t) (i : Nat) (h : Serial q i) : frontier q ≤ i+t := by
  induction q generalizing i with
  | done => exact Nat.zero_le _
  | ask b k ih =>
    obtain ⟨le,rest⟩ := h
    have := ih true _ rest
    rw [frontier]
    omega

theorem classification (q : Trial t) (i w v : Nat) (h : Serial q i)
    (x : i ≤ w) (y : i ≤ v) :
    replies q w = replies q v ↔ w = v ∨ (frontier q ≤ w ∧ frontier q ≤ v) := by
  induction q generalizing i with
  | done => simp [replies,frontier]
  | ask b k ih =>
    obtain ⟨le,rest⟩ := h
    rw [replies,replies,frontier,List.cons.injEq]
    by_cases a : b < w
    · by_cases c : b < v
      · rw [(bit _ _).mpr a,(bit _ _).mpr c,
          show hit b w = w by simp [hit,Nat.not_le_of_gt a],
          show hit b v = v by simp [hit,Nat.not_le_of_gt c],
          ih true _ rest (by omega) (by omega)]
        simp [Nat.max_le, Nat.succ_le_of_lt a, Nat.succ_le_of_lt c]
      have diff : refused b w ≠ refused b v :=
        fun eq => c ((bit _ _).mp (eq ▸ (bit _ _).mpr a))
      exact ⟨fun p => False.elim (diff p.1),fun p => by omega⟩
    by_cases c : b < v
    · have diff : refused b w ≠ refused b v :=
        fun eq => a ((bit _ _).mp (eq.symm ▸ (bit _ _).mpr c))
      exact ⟨fun p => False.elim (diff p.1),fun p => by omega⟩
    obtain rfl : w = v := by omega
    simp

theorem optimal (q : Trial t) (h : Serial q 0) (w v : Nat)
    (same : (after w t).count = (after v t).count) : replies q w = replies q v := by
  rw [classification q 0 w v h (Nat.zero_le _) (Nat.zero_le _)]
  rw [partition] at same
  have := distance q 0 h
  rcases same with e|e
  · exact .inl e
  exact .inr ⟨by omega,by omega⟩

/-- The weaker restriction b < t everywhere on the refusal path
already bounds discrimination at t, even with gaps in the commands. -/
theorem blind (q : Trial t) (w v : Nat) (hw : frontier q ≤ w) (hv : frontier q ≤ v) :
    replies q w = replies q v := by
  induction q with
  | done => rfl
  | ask b k ih =>
    rw [frontier] at hw hv
    have a : b < w := by omega
    have c : b < v := by omega
    rw [replies,replies,(bit _ _).mpr a,(bit _ _).mpr c,
      show hit b w = w by simp [hit,Nat.not_le_of_gt a],
      show hit b v = v by simp [hit,Nat.not_le_of_gt c],ih true (by omega) (by omega)]

/-- Every record that retains at least these distinctions contains
an injection of t+1 states. -/
theorem storage {Y : Type} (save : Nat → Y)
    (enough : ∀ w v, save w = save v → (after w t).count = (after v t).count) :
    Function.Injective (fun i : Fin (t+1) => save i.val) := by
  intro i j h
  have eq := (partition _ _ _).mp (enough i.val j.val h)
  exact Fin.ext (by omega)

end UHM.LearningLoop
