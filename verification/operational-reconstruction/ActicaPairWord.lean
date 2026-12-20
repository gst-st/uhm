import ActicaMultiplet
set_option autoImplicit false

/-! Two possible marks, no signed scale in the transition table.
Histories permit local exchanges and a reversible replacement of two
vacancies. There is no rule selecting which histories occur. -/
namespace UHM.PairWord
open OperationalNetwork.ActionCharge

inductive Letter where
  | v | a | b
  deriving DecidableEq

open Letter
abbrev Word := List Letter

inductive Move : Letter × Letter → Letter × Letter → Prop
  | swap (x y : Letter) : Move (x,y) (y,x)
  | birth : Move (v,v) (a,b)
  | erase : Move (a,b) (v,v)

abbrev Reach := History Move

theorem reverse {u w : Word} (p : Reach u w) : Reach w u := by
  induction p with
  | stay => exact .stay _
  | step e l r =>
    cases e with
    | swap => exact .step (.swap _ _) l r
    | birth => exact .step .erase l r
    | erase => exact .step .birth l r
  | trans _ _ p q => exact q.trans p

theorem otherOrder : Reach [v,v] [b,a] :=
  (History.pair Move.birth).trans (.pair (.swap a b))

theorem reorder {u w : Word} (p : u.Perm w) : Reach u w := by
  induction p with
  | nil => exact .stay _
  | cons x _ ih => simpa using ih.context [x] []
  | swap x y t => exact .step (.swap y x) [] t
  | trans _ _ p q => exact p.trans q

def unit : Letter → Int
  | v => 0
  | a => 1
  | b => -1

def bal : Word → Int := total unit

theorem invariant : Conserved Move unit := by
  apply balanceIff.mpr
  intro x y z t h
  cases h with
  | swap => exact Int.add_comm _ _
  | birth | erase => rfl

theorem bal_eq (w : Word) : bal w = (w.count a : Int) - w.count b := by
  unfold bal
  induction w with
  | nil => rfl
  | cons x t ih =>
    cases x <;> simp [total,unit,ih] <;> omega

theorem census (w : Word) : w.count a + w.count b + w.count v = w.length := by
  induction w with
  | nil => rfl
  | cons x t ih => cases x <;> simp <;> omega

/-- Move a mixed pair to the front and erase it. The number of a's
strictly decreases until at most one kind of mark remains. -/
theorem normalize (u : Word) :
    ∃ w, Reach u w ∧ (w.count a = 0 ∨ w.count b = 0) := by
  by_cases done : u.count a = 0 ∨ u.count b = 0
  · exact ⟨u,.stay _,done⟩
  obtain ⟨r,h⟩ := Multiplet.front (x := a) (u := u) (by omega)
  have pos : 0 < r.count b := by
    have := h.count_eq b
    simp at this
    omega
  obtain ⟨t,k⟩ := Multiplet.front pos
  have p : u.Perm (a :: b :: t) := h.trans (.cons a k)
  have drop : (v :: v :: t).count a < u.count a := by rw [p.count_eq a]; simp
  obtain ⟨w,q,hw⟩ := normalize (v :: v :: t)
  exact ⟨w,(reorder p).trans ((History.step Move.erase [] t).trans q),hw⟩
termination_by u.count a

/-- The two readings classify the entire set of reachable words. -/
theorem reachIff (u w : Word) :
    Reach u w ↔ u.length = w.length ∧ bal u = bal w := by
  refine ⟨fun p => ⟨p.length,invariant p⟩,?_⟩
  rintro ⟨len,eq⟩
  obtain ⟨s,p,hs⟩ := normalize u
  obtain ⟨t,q,ht⟩ := normalize w
  have size := p.length.symm.trans (len.trans q.length)
  have same : bal s = bal t := (invariant p).symm.trans (eq.trans (invariant q))
  rw [bal_eq,bal_eq] at same
  have := census s
  have := census t
  refine p.trans ((reorder (Multiplet.matching ?_)).trans (reverse q))
  intro x
  cases x <;> omega

theorem vacuumIff (w : Word) : Reach (List.replicate w.length v) w ↔ bal w = 0 := by
  rw [reachIff, List.length_replicate, bal_eq]
  simp [List.count_replicate]
  exact eq_comm

end UHM.PairWord
