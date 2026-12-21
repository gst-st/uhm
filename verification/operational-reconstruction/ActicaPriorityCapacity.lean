import ActicaPriorityIntervention
set_option autoImplicit false

namespace UHM.Priority

/-- Common level and first trace m, second trace y. This family has
full retention. The decoder may even know the number of probes. -/
def answer (m y n : Nat) :=
  choice (Nat.repeat (coupledTurn id) n (orient true m m y))

private theorem append_turns (z : Frame) (a b : Nat) :
    Nat.repeat (coupledTurn id) (a+b) z =
      Nat.repeat (coupledTurn id) b (Nat.repeat (coupledTurn id) a z) := by
  induction b with
  | zero => rfl
  | succ n ih => exact congrArg (coupledTurn id) ih

theorem duration {m y : Nat} (lo : y ≤ m) (n : Nat) :
    answer m y n = if n < m-y then some true else none := by
  unfold answer
  by_cases short : n < m-y
  · rw [ite_eq_left short,sharp (Nat.le_refl _) _ (by omega)]
    exact selects _ (by omega)
  rw [ite_eq_right short]
  have sum : n = m-y+(n-(m-y)) := by omega
  rw [sum,append_turns,sharp (Nat.le_refl _) _ (by omega),
    show y+2*(m-y) = m+(m-y) by omega]
  change choice (Nat.repeat (coupledTurn id) _ ⟨_,_,_⟩) = none
  rw [silent]
  exact (tied _).1

/-- A fixed decoder for this family, with free access to the probe
number and no further history-specific input, must separate all
m+1 preparations. The single decision alphabet is insufficient. -/
theorem capacity {M : Type} (m : Nat) (encode : Fin (m+1) → M)
    (decode : M → Nat → Option Bool)
    (faithful : ∀ y n, decode (encode y) n = answer m y.val n) :
    ∀ a b, encode a = encode b → a = b := by
  intro a b eq
  have collide (n : Nat) : answer m a.val n = answer m b.val n := by
    rw [← faithful,← faithful,eq]
  have separate (x y : Fin (m+1)) (same : ∀ n, answer m x.val n = answer m y.val n)
      (lt : x.val < y.val) : False := by
    have e := same (m-y.val)
    have l := Nat.le_of_lt_succ x.isLt
    have r := Nat.le_of_lt_succ y.isLt
    rw [duration l,duration r,ite_eq_right (Nat.lt_irrefl _),
      ite_eq_left (show m-y.val < m-x.val by omega)] at e
    contradiction
  apply Fin.ext
  rcases Nat.lt_trichotomy a.val b.val with l|e|r
  · exact False.elim (separate a b collide l)
  · exact e
  exact False.elim (separate b a (fun n => (collide n).symm) r)

theorem sufficient (m : Nat) :
    ∃ encode : Fin (m+1) → Fin (m+1), ∃ decode : Fin (m+1) → Nat → Option Bool,
      ∀ y n, decode (encode y) n = answer m y.val n := by
  refine ⟨fun y => ⟨m-y.val,Nat.lt_succ_of_le (Nat.sub_le _ _)⟩,
    fun gap n => if n < gap.val then some true else none,fun y n => ?_⟩
  exact (duration (Nat.le_of_lt_succ y.isLt) n).symm

end UHM.Priority
