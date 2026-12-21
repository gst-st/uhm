import ActicaCriterionGeometry
import ActicaCriterionEpisode
set_option autoImplicit false

namespace UHM.Criterion
open LearningLoop

/-- Repair one failed substitution while retaining something that
only the preceding trace could do. These are two separate conditions. -/
theorem local_rule (x y u v : Nat) (mass : u+v = (x+1+y)+1) :
    (x ≤ u ∧ y+1 ≤ v ∧ ¬ (x+1 ≤ u ∧ y ≤ v)) ↔ u = x ∧ v = y+2 := by
  constructor
  · rintro ⟨a,b,c⟩
    have no : ¬ x+1 ≤ u := fun l => c ⟨l,by omega⟩
    exact ⟨by omega,by omega⟩
  rintro ⟨rfl,rfl⟩
  exact ⟨Nat.le_refl _,Nat.le_succ _,fun c => Nat.not_succ_le_self _ c.1⟩

/-- On an interior row that was reached by one such repair, an immediate
change of direction would subsume the penultimate record. -/
theorem backtrack (x y : Nat) :
    (x+2 ≤ x+1+2 ∧ y ≤ y+1) ∧ ¬ (x+2 ≤ x ∧ y ≤ y+2+2) :=
  ⟨⟨by omega,by omega⟩,fun h => False.elim (by have := h.1; omega)⟩

def view (d : Bool) (r : Book) := if d then r else mirror r

theorem view_valid (d : Bool) {r : Book} (h : valid r) : valid (view d r) := by
  cases d
  · exact mirrored h
  exact h

theorem exchange (d : Bool) (r : Book) : view d r = view (!d) (mirror r) := by
  cases d
  · rfl
  exact (twice r).symm

/-- This bit is read from two actual records. A strict interior
increase of the retained component continues the same exchange.
At an axis there is only one possible direction of repair. -/
def up (x y : Nat) (r : Book) :=
  decide (0 < x) && (decide (y = 0) || decide ((r.headD (0,0)).2 < y))

def residue (x y : Nat) (r : Book) :=
  if up x y r then hit (hit y y) (hit y y) else y-1

/-- The common level is the number of completed episodes from zero.
No target horizon or comparison weights are read by the controller. -/
def step : Book → Book
  | [] => [record 0 0]
  | (x,y)::r => record (r.length+1) (residue x y r) :: (x,y)::r

theorem rise (y : Nat) : hit (hit y y) (hit y y) = y+2 := by
  rw [show hit y y = y+1 from ite_eq_left (Nat.le_refl _)]
  exact ite_eq_left (Nat.le_refl _)

theorem supply {r : Book} (ok : valid r) :
    ∃ a ≤ r.length, step r = record r.length a :: r := by
  cases r with
  | nil => exact ⟨0,Nat.le_refl _,rfl⟩
  | cons e t =>
    rcases e with ⟨x,y⟩
    have size : x+y = t.length := ok.1
    refine ⟨residue x y t,?_,rfl⟩
    rw [List.length_cons,residue,rise]
    split
    · rename_i h
      have pos := of_decide_eq_true (Bool.and_eq_true_iff.mp h).1
      omega
    omega

def directed (d : Bool) (x y : Nat) (r : Book) :=
  if d then up x y r = true else up y x (mirror r) = false

theorem axis (d : Bool) (x : Nat) (r : Book) : directed d (x+1) 0 r := by
  cases d <;> simp [directed,up]

theorem same_direction (d : Bool) (x y : Nat) (r : Book) :
    directed d (x+1) (y+2) ((x+2,y)::r) := by
  cases d <;> simp [directed,up,mirror,Nat.lt_succ_of_lt (Nat.lt_succ_self y)]

theorem advances {x y : Nat} {r : Book} {d : Bool}
    (good : valid ((x+1,y)::r)) (dir : directed d (x+1) y r) :
    step (view d ((x+1,y)::r)) = view d ((x,y+2)::(x+1,y)::r) := by
  have size : x+1+y = r.length := good.1
  cases d
  · change up y (x+1) (mirror r) = false at dir
    change record ((mirror r).length+1) (residue y (x+1) (mirror r)) :: _ = (y+2,x) :: _
    have n : (mirror r).length = r.length := by rw [mirror,List.length_map]
    rw [residue,dir,ite_eq_right Bool.false_ne_true,n,measured (by omega)]
    rw [show r.length+1-(x+1-1) = y+2 by omega]
    rfl
  change up (x+1) y r = true at dir
  change record (r.length+1) (residue (x+1) y r) :: _ = (x,y+2) :: _
  rw [residue,ite_eq_left dir,rise,measured (by omega),show r.length+1-(y+2) = x by omega]

end UHM.Criterion
