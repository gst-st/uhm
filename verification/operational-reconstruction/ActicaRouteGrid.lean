import Std
set_option autoImplicit false

/-! All resolutions of independent, indivisible, two-way contacts.
The common meter must work on every resolution, not a selected sample. -/
namespace UHM.RouteGrid

inductive Routes : List Int → Int → Prop
  | nil : Routes [] 0
  | left {xs d} (g) : Routes xs d → Routes (g :: xs) (g + d)
  | right {xs d} (g) : Routes xs d → Routes (g :: xs) (-g + d)

def Positive (xs : List Int) := ∀ g ∈ xs, 0 < g
def Grid (c : Int) (xs : List Int) := ∀ d, Routes xs d → c ∣ 2*d

variable {xs : List Int} {c g d : Int}

theorem reflect (r : Routes xs d) : Routes xs (-d) := by
  induction r with
  | nil => exact .nil
  | @left ys a w _ ih => rw [show -(w+a) = -w + -a by omega]; exact .right _ ih
  | @right ys a w _ ih => rw [show -(-w+a) = w + -a by omega]; exact .left _ ih

theorem aligned (xs : List Int) : Routes xs xs.sum := by
  induction xs with
  | nil => exact .nil
  | cons a xs ih => rw [List.sum_cons]; exact .left a ih

theorem single (h : g ∈ xs) : Routes xs (xs.sum - 2*g) := by
  induction xs with
  | nil => cases h
  | cons a xs ih =>
    rw [List.sum_cons]
    rcases List.mem_cons.mp h with rfl | e
    · rw [show g + xs.sum - 2*g = -g + xs.sum by omega]
      exact .right _ (aligned _)
    · rw [show a + xs.sum - 2*g = a + (xs.sum - 2*g) by omega]
      exact .left _ (ih e)

theorem offset (r : Routes xs d) (localGrid : ∀ a ∈ xs, c ∣ 4*a) :
    c ∣ 2*(xs.sum - d) := by
  induction r with
  | nil => exact ⟨0,by simp⟩
  | @left ys a w _ ih =>
    rw [List.sum_cons,show w + ys.sum - (w+a) = ys.sum - a by omega]
    exact ih (fun z m => localGrid z (List.mem_cons_of_mem w m))
  | @right ys a w _ ih =>
    obtain ⟨k,h⟩ := ih (fun z m => localGrid z (List.mem_cons_of_mem w m))
    obtain ⟨l,e⟩ := localGrid w (by simp)
    refine ⟨k+l,?_⟩
    rw [Int.mul_add,List.sum_cons]
    omega

/-- The extreme history and one contact reversal per site suffice. -/
theorem gridIff : Grid c xs ↔ c ∣ 2*xs.sum ∧ ∀ a ∈ xs, c ∣ 4*a := by
  constructor
  · intro ok
    refine ⟨ok _ (aligned _),fun a h => ?_⟩
    obtain ⟨k,p⟩ := ok _ (aligned _)
    obtain ⟨l,q⟩ := ok _ (single h)
    refine ⟨k-l,?_⟩
    rw [Int.mul_sub]
    omega
  · rintro ⟨⟨k,h⟩,e⟩ a r
    obtain ⟨l,q⟩ := offset r e
    refine ⟨k-l,?_⟩
    rw [Int.mul_sub]
    omega

theorem lower (ok : Grid c xs) (p : Positive xs) :
    c*(xs.length : Int) ≤ 4*xs.sum := by
  have all := (gridIff.mp ok).2
  clear ok
  induction xs with
  | nil =>
    change c*0 ≤ 4*0
    rw [Int.mul_zero,Int.mul_zero]
    exact Int.le_refl _
  | cons a xs ih =>
    have m := Int.le_of_dvd (show 0 < 4*a by have := p a (by simp);omega) (all a (by simp))
    have n := ih (fun z h => p z (List.mem_cons_of_mem a h))
      (fun z h => all z (List.mem_cons_of_mem a h))
    rw [List.length_cons,Int.natCast_succ,Int.mul_add,Int.mul_one,List.sum_cons]
    omega

theorem count (pos : 0 < c) (ok : Grid c xs) (p : Positive xs)
    {h : Int} (endPoint : 2*xs.sum = c*h) : (xs.length : Int) ≤ 2*h := by
  have e := lower ok p
  apply Int.le_of_mul_le_mul_left _ pos
  rw [Int.mul_left_comm,← endPoint]
  omega

/-- Under the strict width bound the number and sizes of the contacts
are forced. No equal-weight assumption is used. -/
def Shape (c : Int) (xs : List Int) :=
  xs = [] ∨ (∃ a, xs = [a] ∧ c = 2*a) ∨ ∃ a, xs = [a,a] ∧ c = 4*a

theorem rigidity (pos : 0 < c) (p : Positive xs) (narrow : 2*xs.sum < 2*c) :
    Grid c xs ↔ Shape c xs := by
  constructor
  · intro ok
    obtain ⟨h,m⟩ := (gridIff.mp ok).1
    have small : h < 2 := Int.lt_of_mul_lt_mul_left (by rw [← m]; omega) (Int.le_of_lt pos)
    have len := count pos ok p m
    have all := (gridIff.mp ok).2
    clear ok
    cases xs with
    | nil => exact .inl rfl
    | cons a xs =>
      have u : 0 < a := p a (by simp)
      have e := Int.le_of_dvd (show 0 < 4*a by omega) (all a (by simp))
      have hn : h = 1 := by simp only [List.length_cons,Int.natCast_succ] at len;omega
      rw [hn,Int.mul_one] at m
      cases xs with
      | nil => exact .inr (.inl ⟨a,rfl,by simpa using m.symm⟩)
      | cons b xs =>
        have v : 0 < b := p b (by simp)
        have f := Int.le_of_dvd (show 0 < 4*b by omega) (all b (by simp))
        have emp : xs = [] := List.eq_nil_of_length_eq_zero (by simp at len;omega)
        subst xs
        simp only [List.sum_cons,List.sum_nil,Int.add_zero] at m
        exact .inr (.inr ⟨a,by rw [show b = a by omega],by omega⟩)
  · intro h
    apply gridIff.mpr
    rcases h with rfl | ⟨a,rfl,rfl⟩ | ⟨a,rfl,rfl⟩
    · exact ⟨⟨0,by simp⟩,by simp⟩
    · exact ⟨⟨1,by simp⟩,by simp;exact ⟨2,by omega⟩⟩
    · exact ⟨⟨1,by simp;omega⟩,by simp⟩

end UHM.RouteGrid
