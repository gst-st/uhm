import BellClock
import SevenGap
set_option autoImplicit false

/-! Distinct first readings followed by the same future. Require only
that each resulting prefix occurs somewhere on that future. A finite
cut is allowed: all windows and all witnesses start within the cut. -/
namespace OperationalNetwork.Bell.Fork
open Clock
variable {R : Type} {t : Nat → R} {D : Nat → Prop} {h : List R} {n : Nat}

def Echo (D : Nat → Prop) (t : Nat → R) (h : List R) (n : Nat) :=
  ∀ y ∈ h, ∀ j, j < n → ∃ i, D i ∧ block t i (j+1) = y :: block t 0 j

def Covers (D : Nat → Prop) (t : Nat → R) (n : Nat) (c : List (List R)) :=
  ∀ i, D i → block t i n ∈ c

private def clip : Nat → List R → List R
  | 0,_ => []
  | _+1,[] => []
  | k+1,a :: l => a :: clip k l

private theorem shorten (t : Nat → R) (i k n : Nat) (le : k ≤ n) :
    clip k (block t i n) = block t i k := by
  induction k generalizing i n with
  | zero => rfl
  | succ k ih =>
    cases n with
    | zero => exact False.elim (Nat.not_succ_le_zero _ le)
    | succ n =>
      simp only [block,clip,ih (i+1) n (by omega)]

theorem ofFull (e : ∀ y ∈ h, ∃ i, D i ∧ block t i (n+1) = y :: block t 0 n) :
    Echo D t h (n+1) := by
  intro y a k l
  obtain ⟨i,b,v⟩ := e y a
  refine ⟨i,b,?_⟩
  rw [← shorten t i (k+1) (n+1) (by omega),v,clip,shorten _ _ _ _ (by omega)]

private theorem distinct (one : h.Nodup) (v : List R) :
    (h.map (fun y => y :: v)).Nodup := by
  induction h with
  | nil => exact .nil
  | cons x xs ih =>
    rw [List.nodup_cons] at one
    refine List.nodup_cons.mpr ⟨?_,ih one.2⟩
    intro e
    obtain ⟨y,a,b⟩ := List.mem_map.mp e
    exact one.1 ((List.cons.inj b).1 ▸ a)

variable [DecidableEq R]

/-- Charge one block per possible predecessor of the common prefix.
Every other shorter block is the tail of a longer block outside this
charge. Unused and duplicate entries are allowed in the catalogue. -/
theorem budget (origin : D 0) (prior : ∀ i, D (i+1) → D i)
    (one : h.Nodup) (pos : 0 < h.length) (e : Echo D t h n)
    {c : List (List R)} (all : Covers D t n c) :
    1 + n*(h.length-1) ≤ c.length := by
  induction n generalizing c with
  | zero =>
    have a := List.length_pos_of_mem (all 0 origin)
    rw [Nat.zero_mul,Nat.add_zero]
    exact a
  | succ n ih =>
    let v := block t 0 n
    let p := fun w : List R => decide (w.tail = v)
    let paid := c.filter p
    let other := c.filter (fun w => !p w)
    have eq : paid.length + other.length = c.length := by
      simpa only [List.length_append] using (List.filter_append_perm p c).length_eq
    have add : h.length ≤ paid.length := by
      have sub : h.map (fun y => y :: v) ⊆ paid := by
        intro z hz
        obtain ⟨y,a,rfl⟩ := List.mem_map.mp hz
        obtain ⟨i,d,u⟩ := e y a n (by omega)
        exact List.mem_filter.mpr ⟨u ▸ all i d,by simp [p]⟩
      simpa only [List.length_map] using ChangeSpectrum.Gap.subsetLength (distinct one v) sub
    have cover : Covers D t n (v :: other.map List.tail) := by
      intro i d
      cases i with
      | zero => exact .head _
      | succ i =>
        by_cases same : block t (i+1) n = v
        · rw [same]; exact .head _
        exact List.mem_cons_of_mem v (List.mem_map.mpr
          ⟨block t i (n+1),List.mem_filter.mpr
            ⟨all i (prior i d),by simp [p,block,same]⟩,rfl⟩)
    have small := ih (fun y a k l => e y a k (by omega)) cover
    rw [List.length_cons,List.length_map] at small
    rw [Nat.succ_mul]
    omega

#print axioms shorten
#print axioms distinct
#print axioms ofFull
#print axioms budget
end OperationalNetwork.Bell.Fork
