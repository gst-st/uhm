import EndogenousTurn
import EndogenousStock
set_option autoImplicit false

/-! Memory for reversing many controlled steps. The horizon is known.
The counter is side information, not an input to the switch. -/
namespace UHM.EndogenousLedger
open OperationalNetwork.Bell
open EndogenousTurn EndogenousTour
open EffectRetention (plus)
variable {X : Type} (F G : X → X) (b : X → Bool)
local notation "D" => drive F G b

def count : Nat → X → Nat
  | 0, _ => 0
  | t+1, x => count t x + (b (orbit D t x)).toNat

theorem bound (t : Nat) (x : X) : count F G b t x ≤ t := by
  induction t with
  | zero => exact Nat.le_refl _
  | succ t ih =>
    rw [count]
    cases b (orbit D t x) <;> simp only [Bool.toNat_false,Bool.toNat_true] <;> omega

def undo (F G : X → X) (t : Nat) (y : X) (c : Fin (t+1)) :=
  orbit G (2*c.val) (orbit F t y)

variable (gf : ∀ x, G (F x) = x) (fg : ∀ x, F (G x) = x)

include fg in
theorem displacement (t : Nat) (x : X) :
    orbit F t (orbit D t x) = orbit F (2 * count F G b t x) x := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [count,show t+1 = 1+t by omega,← plus F,Nat.add_comm 1 t]
    change orbit F t (F (go F G (b (orbit D t x)) (orbit D t x))) = _
    cases e : b (orbit D t x) with
    | false =>
      change orbit F t (F (G (orbit D t x))) = orbit F (2*(count F G b t x+0)) x
      rw [fg,ih,Nat.add_zero]
    | true =>
      change orbit F t (orbit F 2 (orbit D t x)) = orbit F (2*(count F G b t x+1)) x
      rw [plus,Nat.add_comm 2 t,← plus F t,ih,plus,Nat.mul_add,Nat.mul_one]

include gf fg in
theorem reconstruction (t : Nat) (x : X) :
    undo F G t (orbit D t x) ⟨count F G b t x,Nat.lt_succ_of_le (bound F G b t x)⟩ = x := by
  unfold undo
  rw [displacement F G b fg]
  exact inverse F G gf _ _

/-- A block of occupied readings followed by vacancies. This condition is
on the uncontrolled pass, not on the trajectories to be merged. -/
def Block (t : Nat) (x : X) :=
  ∀ j ≤ 2*t, b (orbit F j x) = decide (j ≤ t)

variable {t : Nat} {x : X} (block : Block F b t x)
include block gf

private theorem funnel (r : Nat) (le : r ≤ t) (i : Nat) (hi : i ≤ r) :
    orbit D r (orbit F (t-r+2*i) x) = orbit F t x := by
  induction r generalizing i with
  | zero =>
    rw [show t-0+2*i=t by omega]
    rfl
  | succ r ih =>
    rw [Nat.add_comm r 1,← plus D]
    let j := t-(1+r)+2*i
    change orbit D r (go F G (b (orbit F j x)) (orbit F j x)) = _
    rw [block j (by unfold j; omega)]
    by_cases a : j ≤ t
    · rw [decide_eq_true a]
      change orbit D r (orbit F (j+1) x) = _
      rw [show j+1=t-r+2*i by unfold j; omega]
      exact ih (by omega) i (by unfold j at a; omega)
    · rw [decide_eq_false a]
      change orbit D r (G (orbit F j x)) = _
      rw [show j=(t-r+2*(i-1))+1 by unfold j at *; omega]
      change orbit D r (G (F (orbit F (t-r+2*(i-1)) x))) = _
      rw [gf]
      exact ih (by omega) _ (by omega)

private theorem distinct {u v : Nat} (lt : u < v) (le : v ≤ 2*t) :
    orbit F u x ≠ orbit F v x := by
  intro eq
  have loop : orbit F (v-u) x = x := by
    have h := inverse F G gf u (orbit F (v-u) x)
    rw [plus,Nat.sub_add_cancel (by omega : u ≤ v),← eq,inverse F G gf] at h
    exact h.symm
  let j := t+1-(v-u)
  have same := congrArg (fun z => b (orbit F j z)) loop
  change b (orbit F j (orbit F (v-u) x)) = b (orbit F j x) at same
  rw [plus,block _ (by unfold j; omega),block _ (by unfold j; omega),
    decide_eq_false (show ¬ v-u+j ≤ t by unfold j; omega),decide_eq_true (show j ≤ t by unfold j; omega)] at same
  cases same

/-- One final state has at least t+1 distinct predecessors at distance t.
Every exact reverse record must separate this entire family. -/
theorem lower :
    (∀ j : Fin (t+1), orbit D t (orbit F (2*j.val) x) = orbit F t x) ∧
    Function.Injective (fun j : Fin (t+1) => orbit F (2*j.val) x) := by
  constructor
  · intro j
    simpa only [Nat.sub_self,Nat.zero_add] using funnel F G b gf block t
      (Nat.le_refl t) j.val (Nat.le_of_lt_succ j.isLt)
  intro u v eq
  apply Fin.ext
  rcases Nat.lt_trichotomy u.val v.val with a|a|a
  · exact False.elim (distinct F G b gf block (by omega : 2*u.val < 2*v.val) (by omega) eq)
  · exact a
  · exact False.elim (distinct F G b gf block (by omega : 2*v.val < 2*u.val) (by omega) eq.symm)

omit block gf in
theorem prepare {I : Type} [DecidableEq I] {T : I → I} {n : Nat}
    (tour : Tour T n) (i : I) (space : 2*t < n) :
    ∃ y, Block (advance T) (sensor i) t y := by
  let s := fun j : Nat => decide (j%n ≤ t)
  have lap : EndogenousCount.Repeats s n := by
    intro j
    simp only [s,Nat.add_mod_right]
  obtain ⟨y,e⟩ := EndogenousStock.realize tour i s lap
  refine ⟨y,fun j le => ?_⟩
  rw [← EndogenousPhase.run_eq,sample]
  change EndogenousStock.signal T i y j = _
  rw [e]
  simp only [s,Nat.mod_eq_of_lt (Nat.lt_of_le_of_lt le space)]

end UHM.EndogenousLedger
