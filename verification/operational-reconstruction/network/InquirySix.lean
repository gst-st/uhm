import InquiryBranching
set_option autoImplicit false

/-! A common return time for six positions. If the sixth iterate
moves a point, its cycle has length four or five. Every other cycle
then fits in the remaining two positions or the remaining one. -/
namespace OperationalNetwork.Inquiry.Six
variable {p : Fin 6 → Fin 6}

private theorem fit {xs ys : List (Fin 6)} (nd : xs.Nodup) (sub : xs ⊆ ys) :
    xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨miss,tail⟩ := List.nodup_cons.mp nd
    obtain ⟨l,r,rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    have rest : xs ⊆ l ++ r := by
      intro i hi
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem _ hi)) with a|b
      · exact .inl a
      exact .inr ((List.mem_cons.mp b).resolve_left (fun eq => miss (eq ▸ hi)))
    have le := ih tail rest
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

private theorem capacity {xs : List (Fin 6)} (nd : xs.Nodup) : xs.length ≤ 6 := by
  have bound := fit (ys := List.finRange 6) nd (fun {_} _ => List.mem_finRange _)
  rwa [List.length_finRange] at bound

private theorem add (p : Fin 6 → Fin 6) (a b : Nat) (x : Fin 6) :
    Nat.repeat p (a+b) x = Nat.repeat p b (Nat.repeat p a x) := by
  induction b with
  | zero => rfl
  | succ b ih => exact congrArg p ih

private theorem cancel (bij : Branching.Permutes p) (n : Nat) {x y : Fin 6}
    (eq : Nat.repeat p n x = Nat.repeat p n y) : x = y := by
  induction n with
  | zero => exact eq
  | succ n ih => exact ih (bij.1 _ _ eq)

private def orbit (p : Fin 6 → Fin 6) (x : Fin 6) (n : Nat) :=
  (List.range n).map fun i => Nat.repeat p i x

private theorem distinct (bij : Branching.Permutes p) (x : Fin 6) (n : Nat)
    (miss : ∀ k, 0 < k → k < n → Nat.repeat p k x ≠ x) : (orbit p x n).Nodup := by
  rw [orbit,List.Nodup,List.pairwise_map,List.pairwise_iff_getElem]
  intro i j hi hj lt
  rw [List.getElem_range,List.getElem_range]
  rw [List.length_range] at hj
  intro eq
  apply miss (j-i) (by omega) (by omega)
  apply cancel bij i
  rw [← add,Nat.sub_add_cancel (Nat.le_of_lt lt)]
  exact eq.symm

/-- Stop at the first return. A seventh distinct point cannot fit. -/
private theorem cycle (bij : Branching.Permutes p) (x : Fin 6) :
    ∃ k, 0 < k ∧ k ≤ 6 ∧ Nat.repeat p k x = x ∧ (orbit p x k).Nodup := by
  have search (n : Nat) :
      (∃ k, 0 < k ∧ k ≤ n ∧ Nat.repeat p k x = x ∧ (orbit p x k).Nodup) ∨
        ∀ k, 0 < k → k ≤ n → Nat.repeat p k x ≠ x := by
    induction n with
    | zero => exact .inr fun _ pos le => False.elim (by omega)
    | succ n ih =>
      rcases ih with ⟨k,pos,le,hit,nd⟩|miss
      · exact .inl ⟨k,pos,Nat.le_succ_of_le le,hit,nd⟩
      by_cases hit : Nat.repeat p (n+1) x = x
      · exact .inl ⟨n+1,Nat.succ_pos _,Nat.le_refl _,hit,
          distinct bij x _ (fun k pos lt => miss k pos (Nat.le_of_lt_succ lt))⟩
      right
      intro k pos le
      rcases Nat.eq_or_lt_of_le le with rfl|lt
      · exact hit
      exact miss k pos (Nat.le_of_lt_succ lt)
  rcases search 6 with done|miss
  · exact done
  have over := capacity (distinct bij x 7 (fun k pos lt => miss k pos (Nat.le_of_lt_succ lt)))
  simp only [orbit,List.length_map,List.length_range] at over
  exact False.elim (Nat.not_succ_le_self 6 over)

private theorem shift (bij : Branching.Permutes p) (x : Fin 6) (i k : Nat) :
    Nat.repeat p k (Nat.repeat p i x) = Nat.repeat p i x ↔ Nat.repeat p k x = x := by
  rw [← add,Nat.add_comm,add]
  exact ⟨cancel bij i,congrArg (Nat.repeat p i)⟩

private theorem multiple {x : Fin 6} {m n : Nat} (hit : Nat.repeat p m x = x)
    (dvd : m ∣ n) : Nat.repeat p n x = x := by
  obtain ⟨a,rfl⟩ := dvd
  induction a with
  | zero => rfl
  | succ a ih => rw [Nat.mul_succ,add,ih,hit]

theorem order (p : Fin 6 → Fin 6) (bij : Branching.Permutes p) :
    ∃ n : Nat, 0 < n ∧ n ≤ 6 ∧ ∀ i, Nat.repeat p n i = i := by
  by_cases moved : ∃ x, Nat.repeat p 6 x ≠ x
  · obtain ⟨x,hx⟩ := moved
    obtain ⟨k,pos,le,hit,nd⟩ := cycle bij x
    have sizes : ∀ n : Fin 7, 0 < n.val → n.val ∣ 6 ∨ n.val = 4 ∨ n.val = 5 := by decide
    have long : k = 4 ∨ k = 5 :=
      (sizes ⟨k,Nat.lt_succ_of_le le⟩ pos).resolve_left fun h => hx (multiple hit h)
    refine ⟨k,pos,le,?_⟩
    intro y
    apply Decidable.byContradiction
    intro hy
    obtain ⟨m,mp,_,back,other⟩ := cycle bij y
    have disjoint : (orbit p x k ++ orbit p y m).Nodup := by
      refine List.nodup_append.mpr ⟨nd,other,?_⟩
      intro a ha b hb
      obtain ⟨i,_,rfl⟩ := List.mem_map.mp ha
      obtain ⟨j,_,rfl⟩ := List.mem_map.mp hb
      intro eq
      have returns := (shift bij x i k).mpr hit
      rw [eq] at returns
      exact hy ((shift bij y j k).mp returns)
    have bound := capacity disjoint
    simp only [orbit,List.length_append,List.length_map,List.length_range] at bound
    apply hy
    apply multiple back
    rcases long with rfl|rfl
    · have small : m = 1 ∨ m = 2 := by omega
      rcases small with rfl|rfl <;> decide
    rw [show m = 1 by omega]
    decide
  exact ⟨6,by decide,by decide,fun x => Decidable.byContradiction fun h => moved ⟨x,h⟩⟩

#print axioms order
end OperationalNetwork.Inquiry.Six
