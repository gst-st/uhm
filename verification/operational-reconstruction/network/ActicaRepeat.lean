import ActicaHistory
set_option autoImplicit false

/-! Complete states admit a much smaller invariant than the entire
comparison history. This reduction is invalid for general readouts. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy
variable {B C X : Type} {f : Nat → B} {g : Nat → C}

structure First (f : Nat → B) (r n : Nat) : Prop where
  before : r < n
  returns : f r = f n
  fresh : ∀ i j, i < j → j < n → f i ≠ f j

def Predictable (f : Nat → B) := ∀ i j, f i = f j → f (i+1) = f (j+1)

theorem predictable (T : X → X) (x : X) : Predictable (fun n => run T n x) := by
  intro i j h
  simp only [append,h]

theorem firstExists [DecidableEq X] (states : List X) (full : ∀ x, x ∈ states)
    (T : X → X) (x : X) : ∃ r n, n ≤ states.length ∧ First (fun t => run T t x) r n := by
  let a := fun t => run T t x
  have find (k : Nat) (hit : ∃ i j, i < j ∧ j ≤ k ∧ a i = a j) :
      ∃ r n, n ≤ k ∧ First a r n := by
    induction k with
    | zero => obtain ⟨_,_,p,q,_⟩ := hit; exact False.elim (Nat.not_lt_zero _ (Nat.lt_of_lt_of_le p q))
    | succ k ih =>
      let earlier := (List.range (k+1)).any fun i =>
        (List.range (k+1)).any fun j => decide (i < j ∧ a i = a j)
      have seen : earlier = true ↔ ∃ i ∈ List.range (k+1), ∃ j ∈ List.range (k+1),
          i < j ∧ a i = a j := by simp only [earlier,List.any_eq_true,decide_eq_true_iff]
      by_cases early : earlier = true
      · obtain ⟨i,_,j,lt,less,e⟩ := seen.mp early
        obtain ⟨r,n,l,t⟩ := ih ⟨i,j,less,Nat.le_of_lt_succ (List.mem_range.mp lt),e⟩
        exact ⟨r,n,Nat.le_succ_of_le l,t⟩
      obtain ⟨i,j,lt,l,e⟩ := hit
      exact ⟨i,j,l,lt,e,fun u v p q same => early <| seen.mpr
        ⟨u,List.mem_range.mpr (by omega),v,List.mem_range.mpr (by omega),p,same⟩⟩
  obtain ⟨i,less,e⟩ := revisit states full T x states.length
  exact find _ ⟨i,_,less,Nat.le_refl _,e⟩

theorem transfer {r n : Nat} (h : First f r n) (e : Same f g) : First g r n :=
  ⟨h.before,(e _ _).mp h.returns,fun i j a b t => h.fresh i j a b ((e i j).mpr t)⟩

theorem unique {r n s m : Nat} (h : First f r n) (k : First f s m) :
    r = s ∧ n = m := by
  have eq : n = m := Nat.le_antisymm
    (Nat.le_of_not_gt fun t => h.fresh s m k.before t k.returns)
    (Nat.le_of_not_gt fun t => k.fresh r n h.before t h.returns)
  subst m
  have e := h.returns.trans k.returns.symm
  exact ⟨Nat.le_antisymm (Nat.le_of_not_gt fun t => h.fresh s r t h.before e.symm)
    (Nat.le_of_not_gt fun t => h.fresh r s t k.before e),rfl⟩

private theorem reducePair {r n : Nat} (h : First f r n) (k : First g r n)
    (p : Predictable f) (q : Predictable g) (t : Nat) :
    ∃ j < n, f t = f j ∧ g t = g j := by
  induction t with
  | zero => exact ⟨0,Nat.zero_lt_of_lt h.before,rfl,rfl⟩
  | succ t ih =>
    obtain ⟨j,jlt,a,b⟩ := ih
    rcases Nat.lt_or_eq_of_le jlt with less|last
    · exact ⟨j+1,less,p _ _ a,q _ _ b⟩
    rw [← last] at h k ⊢
    exact ⟨r,h.before,(p _ _ a).trans h.returns.symm,(q _ _ b).trans k.returns.symm⟩

theorem classification {r n s m : Nat} (h : First f r n) (k : First g s m)
    (p : Predictable f) (q : Predictable g) :
    Same f g ↔ r = s ∧ n = m := by
  refine ⟨fun e => unique (transfer h e) k,?_⟩
  rintro ⟨rfl,rfl⟩ i j
  obtain ⟨u,hu,a,b⟩ := reducePair h k p q i
  obtain ⟨v,hv,c,d⟩ := reducePair h k p q j
  rw [a,b,c,d]
  rcases Nat.lt_trichotomy u v with l|rfl|l
  · exact iff_of_false (h.fresh u v l hv) (k.fresh u v l hv)
  · exact iff_of_true rfl rfl
  exact iff_of_false (fun e => h.fresh v u l hu e.symm) (fun e => k.fresh v u l hu e.symm)

/-- The first two readings agree, but only one stream later changes. -/
theorem coarse :
    ∃ f g : Nat → Bool, First f 0 1 ∧ First g 0 1 ∧ ¬ Same f g := by
  exact ⟨fun _ => false,fun n => decide (n = 2),⟨by decide,rfl,by intro i j a b; omega⟩,
    ⟨by decide,rfl,by intro i j a b; omega⟩,fun h => Bool.noConfusion ((h 0 2).mp rfl)⟩

#print axioms firstExists
#print axioms classification
#print axioms coarse
end OperationalNetwork.Actica.Temporal
