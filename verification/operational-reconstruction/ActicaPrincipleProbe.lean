import ActicaCriterionRepair
set_option autoImplicit false

namespace UHM.Principle
open Criterion

private theorem pad (t : Book) (ok : valid t) (n : Nat) :
    ∃ r : Book, valid (r ++ t) ∧ (r ++ t).length = t.length+n ∧
    ∀ e ∈ r, e.1 = 0 := by
  induction n with
  | zero => exact ⟨[],ok,rfl,fun _ m => False.elim (List.not_mem_nil m)⟩
  | succ i ih =>
    obtain ⟨r,h,len,axis⟩ := ih
    refine ⟨(0,t.length+i)::r,?_,?_,?_⟩
    · rw [List.cons_append,valid,len]
      exact ⟨Nat.zero_add _,h⟩
    · rw [List.cons_append,List.length_cons,len,Nat.add_assoc]
    intro e mem
    rcases List.mem_cons.mp mem with rfl|old
    · rfl
    exact axis e old

/-- The usual exchange sequence stays valid if the starting row is
replaced by a row of the same level. The subsequent rows all lie
strictly to the left of the original starting row. -/
private theorem tailSpec (a b : Nat) (r : Book)
    (ok : valid r) (len : r.length = a+b+1) :
    valid (wave a b ++ r) ∧ ∀ e ∈ wave a b, e.1 < a := by
  induction a generalizing b r with
  | zero => simp [wave,ok]
  | succ i ih =>
    have shifted : valid ((i,b+2)::r) := ⟨show i+(b+2) = r.length by omega,ok⟩
    have next := ih (b+2) _ shifted (by rw [List.length_cons]; omega)
    rw [wave,List.append_assoc,List.singleton_append]
    refine ⟨next.1,?_⟩
    intro e mem
    rcases List.mem_append.mp mem with prior|row
    · exact Nat.lt_succ_of_lt (next.2 e prior)
    rw [List.mem_singleton.mp row]
    exact Nat.lt_succ_self _

/-- Any existing record stream may be retained intact. A common
baseline depending only on its length puts both offers beyond the
old frontier. Subsequent preparation uses admissible remainders. -/
theorem after_prefix (t : Book) (ok : valid t) :
    ∀ a b : Nat, ∃ f : Book, valid (f ++ t) ∧ ∀ p q : Nat,
      (can (f ++ t) (t.length+1+p) (t.length+q) ∧
       ¬ can (f ++ t) (t.length+p) (t.length+1+q)) ↔ p = a ∧ q = b := by
  intro x y
  let a := t.length+x
  let b := t.length+y
  obtain ⟨w,good,len,axis⟩ := pad t ok (x+b+1)
  have size : (w ++ t).length = a+b+1 := by omega
  let s := (a+1,b) :: (w ++ t)
  let r := wave a (b+1) ++ s
  have vs : valid s := ⟨show a+1+b = (w ++ t).length by omega,good⟩
  have tail := tailSpec a (b+1) s vs (by unfold s; rw [List.length_cons,size]; omega)
  have peak : can r (a+1) b :=
    ⟨(a+1,b),List.mem_append_right _ List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩
  have zone (p q : Nat) :
      can r p q ↔ (p ≤ a+1 ∧ q ≤ b) ∨ (p < a ∧ 2*p+q ≤ 2*a+b+1) := by
    constructor
    · rintro ⟨e,mem,l,k⟩
      rcases List.mem_append.mp mem with inWave|base
      · have := line a (b+1) e inWave
        have := tail.2 e inWave
        exact .inr ⟨by omega,by omega⟩
      rcases List.mem_cons.mp base with eq|old
      · subst e
        exact .inl ⟨l,k⟩
      have := earlier good e old
      rcases List.mem_append.mp old with padding|original
      · have := axis e padding
        rcases Nat.eq_zero_or_pos a with base|pos
        · exact .inl ⟨by omega,by omega⟩
        exact .inr ⟨by omega,by omega⟩
      have := earlier ok e original
      exact .inl ⟨by omega,by omega⟩
    rintro (⟨l,k⟩|⟨lt,bound⟩)
    · exact mono peak l k
    have mem := complete_line a (b+1) p (Nat.le_of_lt lt)
    rcases List.mem_append.mp mem with row|start
    · exact ⟨_,List.mem_append_left _ row,Nat.le_refl _,
        show q ≤ 2*a+(b+1)-2*p by omega⟩
    have eq : p = a := congrArg Prod.fst (List.mem_singleton.mp start)
    exact False.elim (Nat.ne_of_lt lt eq)
  refine ⟨wave a (b+1) ++ (a+1,b)::w,?_⟩
  rw [List.append_assoc,List.cons_append]
  refine ⟨tail.1,?_⟩
  intro p q
  change (can r _ _ ∧ ¬ can r _ _) ↔ _
  rw [zone,zone]
  constructor
  · rintro ⟨yes,no⟩
    rcases yes with ⟨l,k⟩|⟨l,k⟩
    · have ep : p = x := by
        refine Nat.le_antisymm (by omega) (Nat.le_of_not_gt ?_)
        intro lt
        exact no (.inr ⟨by omega,by omega⟩)
      exact ⟨ep,Nat.le_antisymm (by omega)
        (Nat.le_of_not_gt (fun _ => no (.inl ⟨by omega,by omega⟩)))⟩
    exact False.elim (no (.inr ⟨by omega,by omega⟩))
  rintro ⟨rfl,rfl⟩
  refine ⟨.inl ⟨by omega,by omega⟩,?_⟩
  rintro (⟨_,_⟩|⟨_,_⟩) <;> omega

/-- From the empty book the two offers are just single units. -/
theorem pinpoint (a b : Nat) :
    ∃ r : Book, valid r ∧ ∀ p q : Nat,
      (can r (p+1) q ∧ ¬ can r p (q+1)) ↔ p = a ∧ q = b := by
  simpa only [List.append_nil,List.length_nil,Nat.zero_add,Nat.one_add]
    using after_prefix [] trivial a b

end UHM.Principle
