import ActicaNecessityReturn
import ActicaNecessityMeeting
set_option autoImplicit false

/-! The resource law and the interaction law can be tested independently.
Exact composition of the two, including the sender's own dynamics. -/
namespace UHM.NecessityMeeting
open StockScale PredictPair NecessityReturn
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord push)
open ExistenceLaw (state)
variable {Q : Type} [Zero Q] [Add Q] {a b : Q} {x : Nat × Nat}

theorem uniqueLevels (s : Scale Q) {m n : Nat} (p : Levels a b m) (q : Levels a b n) : m = n :=
  Nat.le_antisymm
    (Nat.le_of_not_gt fun lt => q.2 (s.trans (mono s a lt) p.1))
    (Nat.le_of_not_gt fun lt => p.2 (s.trans (mono s a lt) q.1))

theorem returnPhase (h : Simple x) (p : List Bool) :
    ∃ w, atWord lab x (p++w) = atWord lab x [] := by
  have cover := (two h).2 p
  rw [List.mem_cons,List.mem_singleton] at cover
  rcases cover with e|e
  · exact ⟨[],by rw [List.append_nil,e]⟩
  refine ⟨[true],(congrArg (push lab x true) e).trans ?_⟩
  change atWord lab x [true,true] = atWord lab x []
  rw [AccessProfile.same]
  have y := (after true h).1
  apply faithful (after true y).1 h
  rw [(after true y).2,(after true h).2]
  apply Prod.ext
  · change 1 - (1 - x.1 % 2) = x.1 % 2
    omega
  · rfl

private theorem atLeastTwo {n : Nat} (h : Necessity.Size lab x n) : 2 ≤ n ∧ Simple x := by
  obtain ⟨xs,rfl,cov⟩ := h
  have ok := (classification x).mp ⟨xs,cov⟩
  refine ⟨?_,ok⟩
  have l := cov []
  have r := cov [true]
  cases xs with
  | nil => exact False.elim (List.not_mem_nil l)
  | cons y ys =>
    cases ys with
    | nil => exact False.elim ((two ok).1
        ((List.mem_singleton.mp l).trans (List.mem_singleton.mp r).symm))
    | cons => exact Nat.succ_le_succ (Nat.succ_le_succ (Nat.zero_le _))

variable (s : Scale Q) (pa : a ≠ 0)
include s pa

theorem restorative (x : Nat × Nat) :
    Restores lab x a b ↔ Fits (tier a 2) b ∧ Simple x := by
  have menu : ∀ c : Bool, c ∈ [false,true] := by intro c; cases c <;> simp
  constructor
  · intro h
    have room : Fits a b := by
      obtain ⟨c,e,top,_⟩ := h
      rw [← e]
      exact s.trans (s.left _ _) (top [])
    obtain ⟨n,lim⟩ := levels s pa room
    have k := atLeastTwo (necessary s lim h _ menu).1
    exact ⟨s.trans (mono s a k.1) lim.1,k.2⟩
  rintro ⟨fit,ok⟩
  exact sufficient s pa fit _ menu [()] (by intro i; cases i; simp)
    ⟨_,rfl,(two ok).2⟩ (returnPhase ok)

omit pa in
private theorem units (a : Q) : copies (a+a) 2 = tier a 2 := by
  rw [copies,copies,copies,s.rightEmpty]
  rfl

/-- On this two-class regime the two physical tests have the same threshold
after calibration. This equivalence is specific to the pair. -/
theorem bridge (x : Nat × Nat) :
    Restores lab x a b ↔ Necessity.Admits lab x (a+a) b := by
  rw [restorative s pa,admissible s (s.positive pa a),units s]

theorem select (room : Fits (tier a 2) b) (h : Aligned x) (w : List Bool) :
    Restores lab (run lab w x) a b ↔ debt x ≤ peak w := by
  rw [bridge s pa]
  exact handoff s (s.positive pa a) (by rw [units s]; exact room) h w

theorem selfReturn (room : Fits (tier a 2) b) (h : Aligned x) (n : Nat) :
    Restores lab (state source x n) a b ↔ debt x ≤ n := by
  rw [bridge s pa]
  exact selfApplication s (s.positive pa a) (by rw [units s]; exact room) h n

end UHM.NecessityMeeting
