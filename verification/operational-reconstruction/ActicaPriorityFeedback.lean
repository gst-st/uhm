import ActicaPriorityCycle
import ActicaPriorityWindow
set_option autoImplicit false

namespace UHM.Priority
open LearningLoop Recontact

/-- Orient by the actual leading side during recovery only. -/
def orient (i : Bool) (m x y : Nat) : Frame :=
  if i then ⟨m,x,y⟩ else ⟨m,y,x⟩

def residue (g : Nat → Nat) (i : Bool) := if i then g else id

/-- Both outcomes are the starting loads of windowRun, up to exchange.
On the second branch the reverse port is a physical premise. -/
theorem port (g : Nat → Nat) (i : Bool) (m : Nat) :
    let a := outcome g m i
    let p := tick (residue g i) (ready m)
    orient i m p.main p.peer = (⟨m,a.main,a.peer⟩ : Frame) := by
  cases i
  · rw [(alternatives g m).2,engage]; rfl
  rw [(alternatives g m).1,engage]; rfl

def readback (i : Bool) (p : Pair × Nat × Nat) :=
  orient i p.1.main p.2.1 p.2.2

def coupledTurn (g : Nat → Nat) (z : Frame) : Frame :=
  let t := probe z.x z.y
  match choice z with
  | none => ⟨z.level,t.1,t.2⟩
  | some true => readback true (windowRun g z.level t.1 t.2)
  | some false => readback false (windowRun id z.level t.2 t.1)

theorem selects (i : Bool) {m x y : Nat} (old : y < x) :
    choice (orient i m x y) = some i := by
  cases i
  · exact (elected y x false).mpr (fun j ne => by
      cases j
      · exact False.elim (ne rfl)
      exact (contact x y).mpr old)
  exact (elected x y true).mpr (fun j ne => by
    cases j
    · exact (contact x y).mpr old
    exact False.elim (ne rfl))

theorem restore {g : Nat → Nat} {m x y : Nat} (h : g m ≤ m)
    (old : y < x) (cap : x ≤ m+1) :
    windowRun g m (hit y x) (hit x y) =
      (ready (m+1),m+1-(g m-x),m+2-(g m-y)) := by
  rw [window_return h,show hit y x = x from ite_eq_right (Nat.not_le_of_gt old),
      show hit x y = y+1 from ite_eq_left (Nat.le_of_lt old)]
  simp only [Prod.mk.injEq,true_and]
  constructor <;> omega

theorem formula {g : Nat → Nat} {m x y : Nat} (h : g m ≤ m) (i : Bool)
    (old : y < x) (cap : x ≤ m+1) :
    let a := residue g i m
    coupledTurn g (orient i m x y) = orient i (m+1) (m+1-(a-x)) (m+2-(a-y)) := by
  unfold coupledTurn
  rw [selects i old]
  cases i
  · change readback false (windowRun id m (hit y x) (hit x y)) = _
    rw [restore (Nat.le_refl m) old cap]
    rfl
  change readback true (windowRun g m (hit y x) (hit x y)) = _
  rw [restore h old cap]
  rfl

def crest (m : Nat) (i : Bool) := orient i m (m+1) m

theorem trichotomy {g : Nat → Nat} {m x y : Nat} (h : g m ≤ m) (i : Bool)
    (old : y < x) (cap : x ≤ m+1) :
    let u := coupledTurn g (orient i m x y)
    let a := residue g i m
    (a ≤ y ∧ u = crest (m+1) (!i)) ∨
    (y < a ∧ (x = y+1 ∨ a = y+1) ∧ u.x = u.y) ∨
    (y+1 < x ∧ y+1 < a ∧ ∃ X Y, u = orient i (m+1) X Y ∧
        Y < X ∧ X ≤ m+1 ∧ y+2 ≤ Y) := by
  rw [formula h i old cap]
  let a := residue g i m
  have le : a ≤ m := by cases i; exact Nat.le_refl _; exact h
  by_cases b : a ≤ y
  · left
    refine ⟨b,?_⟩
    have ax : residue g i m - x = 0 := Nat.sub_eq_zero_of_le (Nat.le_trans b (Nat.le_of_lt old))
    have ay : residue g i m - y = 0 := Nat.sub_eq_zero_of_le b
    rw [ax,ay]
    cases i <;> rfl
  right
  by_cases e : x = y+1 ∨ a = y+1
  · left
    refine ⟨Nat.lt_of_not_ge b,e,?_⟩
    have eq : m+1-(a-x) = m+2-(a-y) := by omega
    change m+1-(residue g i m-x) = m+2-(residue g i m-y) at eq
    rw [eq]
    cases i <;> rfl
  right
  exact ⟨by omega,show y+1 < a by omega,m+1-(a-x),m+2-(a-y),rfl,by omega,by omega,by omega⟩

end UHM.Priority
