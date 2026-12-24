import Std
set_option autoImplicit false

/-! Constructive Dickson lemma. A history stores the most recent
observation first. The search extends it only while no earlier stock
vector is coordinatewise below the new one. -/
namespace UHM.StockOrder

variable {I A : Type}

/-- After choosing any point in the region P, continue in the part
outside its upper cone. This tree certifies termination for all choices. -/
private inductive Tree (R : I → I → Prop) : (I → Prop) → Prop where
  | node {P : I → Prop} :
      (∀ x, P x → Tree R (fun y => P y ∧ ¬ R x y)) → Tree R P

section Regions
variable {R S : I → I → Prop} {P Q : I → Prop}

private theorem restrictTree (t : Tree R P) (sub : ∀ x, Q x → P x)
    (le : ∀ x y, Q x → Q y → R x y → S x y) : Tree S Q := by
  induction t generalizing Q with
  | node _ ih =>
    apply Tree.node
    intro x hx
    apply ih x (sub x hx)
    · exact fun y hy => ⟨sub y hy.1,fun h => hy.2 (le x y hx hy.1 h)⟩
    exact fun u v hu hv => le u v hu.1 hv.1

private theorem subsetTree (t : Tree R P) (sub : ∀ x, Q x → P x) : Tree R Q :=
  restrictTree t sub (fun _ _ _ _ h => h)

/-- Follow the subtree of the region that supplied the next point.
The other region can only shrink. -/
private theorem unionTree (p : Tree R P) (q : Tree R Q) :
    Tree R (fun x => P x ∨ Q x) := by
  induction p generalizing Q with
  | node left ih =>
    induction q with
    | node right jh =>
      apply Tree.node
      intro x hx
      cases hx with
      | inl hp =>
        apply subsetTree (ih x hp (Tree.node right))
        rintro y ⟨hy,ne⟩
        exact hy.imp (fun h => ⟨h,ne⟩) id
      | inr hq =>
        apply subsetTree (jh x hq)
        rintro y ⟨hy,ne⟩
        exact hy.imp id (fun h => ⟨h,ne⟩)

private theorem finiteTree (as : List A) (B : A → I → Prop)
    (each : ∀ a ∈ as, Tree R (B a)) : Tree R (fun x => ∃ a ∈ as, B a x) := by
  induction as with
  | nil =>
    apply Tree.node
    rintro _ ⟨_,mem,_⟩
    contradiction
  | cons a as ih =>
    have tail := ih (fun b hb => each b (List.mem_cons_of_mem _ hb))
    apply subsetTree (unionTree (each a List.mem_cons_self) tail)
    rintro x ⟨b,hb,h⟩
    rcases List.mem_cons.mp hb with rfl|mem
    · exact .inl h
    exact .inr ⟨b,mem,h⟩

end Regions

private def below (f : I → A → Nat) (as : List A) (x y : I) :=
  ∀ a ∈ as, f x a ≤ f y a

private theorem dropCoordinate (f : I → A → Nat) (as : List A) (x y : I)
    (bad : ¬ below f as x y) : ∃ a ∈ as, f y a < f x a := by
  induction as with
  | nil => exact False.elim (bad (fun _ mem => by contradiction))
  | cons a as ih =>
    rcases Nat.lt_or_ge (f y a) (f x a) with lt|le
    · exact ⟨a,List.mem_cons_self,lt⟩
    have rest : ¬ below f as x y := by
      intro h
      apply bad
      intro b mem
      rcases List.mem_cons.mp mem with rfl|m
      · exact le
      exact h b m
    obtain ⟨b,m,h⟩ := ih rest
    exact ⟨b,List.mem_cons_of_mem _ m,h⟩

/-- Fix a coordinate where the new vector falls below the first one.
Each of its finitely many smaller values leaves one fewer coordinate
to compare inside that region. -/
private theorem coordinates (f : I → A → Nat) (as : List A) :
    Tree (below f as) (fun _ => True) := by
  induction len : as.length using Nat.strongRecOn generalizing as with
  | ind n ih =>
    apply Tree.node
    intro x _
    let slice := fun a => fun y => ∃ k ∈ List.range (f x a), f y a = k
    have each (a : A) (m : a ∈ as) : Tree (below f as) (slice a) := by
      apply finiteTree (List.range (f x a)) (fun k y => f y a = k)
      intro k _
      obtain ⟨l,r,rfl⟩ := List.append_of_mem m
      have shorter : (l ++ r).length < n := by
        simp only [List.length_append,List.length_cons] at len ⊢
        omega
      apply restrictTree (ih _ shorter (l ++ r) rfl) (fun _ _ => trivial)
      intro u v hu hv h b mem
      rcases List.mem_append.mp mem with ml|mr
      · exact h b (List.mem_append_left _ ml)
      rcases List.mem_cons.mp mr with rfl|mr
      · exact Nat.le_of_eq (hu.trans hv.symm)
      exact h b (List.mem_append_right _ mr)
    apply subsetTree (finiteTree as slice each)
    intro y hy
    obtain ⟨a,m,lt⟩ := dropCoordinate f as x y hy.2
    exact ⟨a,m,f y a,List.mem_range.mpr lt,rfl⟩

variable {d : Nat}

/-- A new index can be prepended only if no old vector is below it. -/
def BadStep (f : I → Fin d → Nat) (ys xs : List I) : Prop :=
  ∃ j, ys = j :: xs ∧ ∀ i ∈ xs, ¬ ∀ a, f i a ≤ f j a

theorem wellFounded (f : I → Fin d → Nat) : WellFounded (BadStep f) := by
  let R := fun i j => ∀ a, f i a ≤ f j a
  have root : Tree R (fun _ => True) :=
    restrictTree (coordinates f (List.finRange d)) (fun _ _ => trivial)
      (fun _ _ _ _ h a => h a (List.mem_finRange a))
  have acc (P : I → Prop) (t : Tree R P) (xs : List I)
      (cover : ∀ j, (∀ i ∈ xs, ¬ R i j) → P j) : Acc (BadStep f) xs := by
    induction t generalizing xs with
    | node _ ih =>
      apply Acc.intro
      rintro _ ⟨j,rfl,bad⟩
      apply ih j (cover j bad)
      intro k h
      exact ⟨cover k (fun i m => h i (List.mem_cons_of_mem j m)),h j List.mem_cons_self⟩
  exact ⟨fun xs => acc _ root xs (fun _ _ => trivial)⟩

/-- Read in source order and stop at the first index admitting a
comparison. The history is searched from most recent to oldest. -/
def search (f : Nat → Fin d → Nat) :
    {p : Nat × Nat // p.1 < p.2 ∧ ∀ a, f p.1 a ≤ f p.2 a} :=
  (wellFounded f).fix
    (C := fun xs => (n : Nat) → (∀ i ∈ xs, i < n) →
      {p : Nat × Nat // p.1 < p.2 ∧ ∀ a, f p.1 a ≤ f p.2 a})
    (fun xs next n earlier =>
      match h : xs.find? (fun i => decide (∀ a, f i a ≤ f n a)) with
      | some i =>
        have hit := List.find?_some h
        ⟨(i,n),earlier i (List.mem_of_find?_eq_some h),of_decide_eq_true hit⟩
      | none =>
        next (n :: xs)
          ⟨n,rfl,fun i m le => List.find?_eq_none.mp h i m (decide_eq_true le)⟩
          (n+1) (by
            intro i m
            rcases List.mem_cons.mp m with rfl|mem
            · exact Nat.lt_succ_self _
            exact Nat.lt_succ_of_lt (earlier i mem)))
    [] 0 (fun _ m => by contradiction)

theorem pair (f : Nat → Fin d → Nat) : ∃ i j, i < j ∧ ∀ a, f i a ≤ f j a :=
  ⟨(search f).val.1,(search f).val.2,(search f).property⟩

end UHM.StockOrder
