import ActicaLearningLoop
import ActicaRooted
set_option autoImplicit false

/-! No copy command. A spent carrier retains a remainder. The only
way to re-enable it is the very same unit contact. Time is an analysis
index. Neither a clock nor a viability test occurs in the dynamics. -/
namespace UHM.Recontact
open LearningLoop

structure Pair where
  main : Nat
  peer : Nat
  awake : Bool
  deriving DecidableEq

def ready (i : Nat) : Pair := ⟨i,i,true⟩
def spent (i r : Nat) : Pair := ⟨i+1,r,false⟩

/-- The storage channel g sees only the spent peer. The main carrier
has no route to the dormant one other than a single ordinary probe. -/
def tick (g : Nat → Nat) (z : Pair) : Pair :=
  if z.awake then
    if refused z.peer z.main || refused z.main z.peer then z
    else ⟨hit z.peer z.main,g z.peer,false⟩
  else if refused z.main z.peer then z
  else ⟨z.main,hit z.main z.peer,true⟩

variable (g : Nat → Nat)

def orbit (n : Nat) := Nat.repeat (tick g) n (ready 0)
def Events (n : Nat) := ∀ k, k < n → orbit g (k+1) ≠ orbit g k

theorem engage (i : Nat) : tick g (ready i) = spent i (g i) := by
  simp only [tick,ready,spent,refused,hit,Nat.le_refl,ite_true,
    decide_eq_false (Nat.succ_ne_self _),Bool.or_false,Bool.false_eq_true,ite_false]

theorem stalled (a b : Nat) (ne : a ≠ b) :
    tick g ⟨a,b,true⟩ = ⟨a,b,true⟩ := by
  rcases Nat.lt_or_gt_of_ne ne with h|h
  · simp only [tick,ite_true,(bit _ _).mpr h,Bool.or_true]
  simp only [tick,ite_true,(bit _ _).mpr h,Bool.true_or]

theorem wake (i r : Nat) (h : r ≤ i+1) :
    tick g (spent i r) = ⟨i+1,r+1,true⟩ := by
  have no : ¬ refused (i+1) r = true := fun e => Nat.not_lt_of_ge h ((bit _ _).mp e)
  simp only [tick,spent,Bool.false_eq_true,ite_false,Bool.eq_false_iff.mpr no]
  unfold hit
  rw [ite_eq_left h]

theorem jam (i r : Nat) (h : i+1 < r) :
    tick g (spent i r) = spent i r := by
  simp only [tick,spent,Bool.false_eq_true,ite_false,(bit _ _).mpr h,ite_true]

/-- The original level is forced by two observed changes, without
imposing an equality test between the remainder and its old value. -/
theorem necessary (i r : Nat) (first : tick g (spent i r) ≠ spent i r)
    (second : tick g (tick g (spent i r)) ≠ tick g (spent i r)) : r = i := by
  have h := Nat.le_of_not_gt fun lt => first (jam g i r lt)
  rw [wake g i r h] at second
  by_cases eq : r = i
  · exact eq
  exact False.elim (second (stalled g _ _ (by omega)))

theorem prefix_events {n m : Nat} (h : Events g n) (le : m ≤ n) :
    Events g m := fun k lt => h k (Nat.lt_of_lt_of_le lt le)

theorem more {n : Nat} (h : Events g n) (change : orbit g (n+1) ≠ orbit g n) :
    Events g (n+1) := by
  intro k lt
  rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with e|e
  · exact h k e
  exact e.symm ▸ change

theorem next (n : Nat) : orbit g (n+1) = tick g (orbit g n) := rfl

theorem reconstruct (n : Nat) (h : Events g (2*n+1)) :
    orbit g (2*n) = ready n ∧ ∀ i, i < n → g i = i := by
  induction n with
  | zero => exact ⟨rfl,fun i hi => False.elim (Nat.not_lt_zero _ hi)⟩
  | succ n ih =>
    rw [show 2*(n+1) = 2*n+1+1 by omega] at h ⊢
    obtain ⟨state,old⟩ := ih (prefix_events g h (by omega))
    have a := h (2*n+1) (by omega)
    have b := h (2*n+1+1) (by omega)
    rw [next,next,state,engage] at a
    rw [next,next,next,state,engage] at b
    have eq := necessary g n (g n) a b
    refine ⟨?_,?_⟩
    · rw [next,next,state,engage,eq,wake _ _ _ (Nat.le_succ _)]
      rfl
    intro i hi
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with lt|same
    · exact old i lt
    exact same.symm ▸ eq

theorem works (n : Nat) (good : ∀ i, i < n → g i = i) :
    Events g (2*n) ∧ orbit g (2*n) = ready n := by
  induction n with
  | zero => exact ⟨fun k lt => False.elim (Nat.not_lt_zero k lt),rfl⟩
  | succ n ih =>
    obtain ⟨ok,state⟩ := ih (fun i lt => good i (Nat.lt_succ_of_lt lt))
    have first : orbit g (2*n+1) = spent n n := by
      rw [next,state,engage,good n (Nat.lt_succ_self n)]
    have second : orbit g (2*n+1+1) = ready (n+1) := by
      rw [next,first,wake _ _ _ (Nat.le_succ _)]
      rfl
    rw [show 2*(n+1) = 2*n+1+1 by omega]
    refine ⟨more g (more g ok ?_) ?_,second⟩
    · rw [first,state]
      intro e
      exact Bool.false_ne_true (congrArg Pair.awake e)
    rw [second,first]
    intro e
    exact Bool.false_ne_true (congrArg Pair.awake e.symm)

theorem horizon (n : Nat) : Events g (2*n+1) ↔ ∀ i, i < n → g i = i := by
  refine ⟨fun h => (reconstruct g n h).2,fun good => ?_⟩
  obtain ⟨ok,state⟩ := works g n good
  apply more g ok
  rw [next,state,engage]
  intro e
  exact Bool.false_ne_true (congrArg Pair.awake e)

theorem forever : (∀ n, Events g n) ↔ ∀ i, g i = i := by
  refine ⟨fun live i => (horizon g (i+1)).mp (live _) i (Nat.lt_succ_self i),?_⟩
  exact fun same n => prefix_events g ((horizon g n).mpr (fun i _ => same i)) (by omega)

end UHM.Recontact
