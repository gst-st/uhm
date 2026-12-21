import Std
set_option autoImplicit false

namespace UHM.ReturnPairs

variable {A X : Type}

/-- Remove one occurrence from the covering list for each distinct entry. -/
private theorem fits {ys xs : List A} (once : ys.Nodup) (sub : ys ⊆ xs) :
    ys.length ≤ xs.length := by
  induction ys generalizing xs with
  | nil => exact Nat.zero_le _
  | cons y ys ih =>
    obtain ⟨front,back,rfl⟩ := List.mem_iff_append.mp (sub List.mem_cons_self)
    obtain ⟨fresh,rest⟩ := List.nodup_cons.mp once
    have small : ys ⊆ front ++ back := by
      intro z hz
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem y hz)) with a|b
      · exact List.mem_append.mpr (.inl a)
      rcases List.mem_cons.mp b with rfl|h
      · exact False.elim (fresh hz)
      exact List.mem_append.mpr (.inr h)
    rw [List.length_cons,List.length_append,List.length_cons,Nat.add_succ front.length,
      ← List.length_append]
    exact Nat.succ_le_succ (ih rest small)

private theorem capacity (xs : List X) (full : ∀ x, x ∈ xs)
    (ys : List (X × X)) (once : ys.Nodup) : ys.length ≤ xs.length * xs.length := by
  have size (as : List X) :
      (as.flatMap fun x => xs.map (Prod.mk x)).length = as.length * xs.length := by
    induction as with
    | nil => simp only [List.flatMap_nil,List.length_nil,Nat.zero_mul]
    | cons a as ih =>
      rw [List.flatMap_cons,List.length_append,List.length_map,ih,
        List.length_cons,Nat.succ_mul,Nat.add_comm]
  rw [← size xs]
  apply fits once
  rintro ⟨x,y⟩ _
  exact List.mem_flatMap.mpr ⟨x,full x,List.mem_map.mpr ⟨y,full y,rfl⟩⟩

section Search
variable [DecidableEq A] (next : A → List A)

/-- A unit of fuel pays for expanding one previously unseen vertex.
Repeated work items are skipped before the next expansion. -/
private def search : Nat → List A → List A → List A
  | 0, seen, _ => seen
  | n+1, seen, todo =>
    match todo.dropWhile (fun x => decide (x ∈ seen)) with
    | [] => seen
    | x :: rest => search n (x :: seen) (next x ++ rest)

private theorem search_spec (limit : Nat) (bound : ∀ xs : List A, xs.Nodup → xs.length ≤ limit)
    (P : A → Prop) (stable : ∀ x, P x → ∀ y ∈ next x, P y)
    (fuel : Nat) (seen todo : List A) (room : limit ≤ seen.length + fuel)
    (once : seen.Nodup) (valid : ∀ x ∈ seen ++ todo, P x)
    (queued : ∀ x ∈ seen, next x ⊆ seen ++ todo) :
    let out := search next fuel seen todo
    out.Nodup ∧ seen ++ todo ⊆ out ∧ (∀ x ∈ out, P x) ∧ ∀ x ∈ out, next x ⊆ out := by
  induction fuel generalizing seen todo with
  | zero =>
    have cover : seen ++ todo ⊆ seen := by
      intro x _
      by_cases h : x ∈ seen
      · exact h
      have big := bound (x :: seen) (List.nodup_cons.mpr ⟨h,once⟩)
      exact False.elim (Nat.not_succ_le_self _ (Nat.le_trans big room))
    exact ⟨once,cover,fun x h => valid x (List.mem_append.mpr (.inl h)),
      fun x h => (queued x h).trans cover⟩
  | succ n ih =>
    let old (x : A) := decide (x ∈ seen)
    have keep : seen ++ todo ⊆ seen ++ todo.dropWhile old := by
      intro y hy
      rcases List.mem_append.mp hy with a|b
      · exact List.mem_append.mpr (.inl a)
      rw [← List.takeWhile_append_dropWhile (p := old) (l := todo)] at b
      rcases List.mem_append.mp b with c|d
      · exact List.mem_append.mpr (.inl
          (of_decide_eq_true (List.all_eq_true.mp (List.all_takeWhile (p := old)) y c)))
      exact List.mem_append.mpr (.inr d)
    have sub : todo.dropWhile old ⊆ todo := List.dropWhile_subset _
    have fresh := List.head?_dropWhile_not old todo
    simp only [search]
    cases h : todo.dropWhile old with
    | nil =>
      rw [h,List.append_nil] at keep
      exact ⟨once,keep,fun x hx => valid x (List.mem_append.mpr (.inl hx)),
        fun x hx => (queued x hx).trans keep⟩
    | cons x rest =>
      rw [h] at fresh sub keep
      have new : x ∉ seen := of_decide_eq_false fresh
      have px := valid x (List.mem_append.mpr (.inr (sub List.mem_cons_self)))
      have carry : seen ++ todo ⊆ (x :: seen) ++ (next x ++ rest) := by
        apply keep.trans
        intro y hy
        rcases List.mem_append.mp hy with a|b
        · exact List.mem_append.mpr (.inl (List.mem_cons_of_mem x a))
        rcases List.mem_cons.mp b with rfl|c
        · exact List.mem_append.mpr (.inl List.mem_cons_self)
        exact List.mem_append.mpr (.inr (List.mem_append.mpr (.inr c)))
      have sound : ∀ y ∈ (x :: seen) ++ (next x ++ rest), P y := by
        intro y hy
        rcases List.mem_append.mp hy with a|b
        · rcases List.mem_cons.mp a with rfl|c
          · exact px
          exact valid _ (List.mem_append.mpr (.inl c))
        rcases List.mem_append.mp b with c|d
        · exact stable x px y c
        exact valid _ (List.mem_append.mpr (.inr (sub (List.mem_cons_of_mem x d))))
      have openEdges : ∀ y ∈ x :: seen, next y ⊆ (x :: seen) ++ (next x ++ rest) := by
        intro y hy
        rcases List.mem_cons.mp hy with rfl|a
        · exact (List.subset_append_left _ _).trans (List.subset_append_right _ _)
        exact (queued _ a).trans carry
      obtain ⟨nd,all,ok,closed⟩ := ih (x :: seen) (next x ++ rest)
        (by rw [List.length_cons,Nat.succ_add]; exact room)
        (List.nodup_cons.mpr ⟨new,once⟩) sound openEdges
      exact ⟨nd,carry.trans all,ok,closed⟩

end Search

variable (l r : X → X)

/-- Successive pairs start either inside one return or across two returns. -/
def children (z : X × X) : List (X × X) := [(l z.1,r z.1),(r z.1,l z.2)]

variable [DecidableEq X]

def catalogue (s : X) (xs : List X) : List (X × X) :=
  search (children l r) (xs.length * xs.length) [] [(s,l s)]

private theorem catalogue_spec (s : X) (xs : List X) (full : ∀ x, x ∈ xs)
    (P : X × X → Prop) (seed : P (s,l s))
    (stable : ∀ z, P z → ∀ y ∈ children l r z, P y) :
    let out := catalogue l r s xs
    out.Nodup ∧ (s,l s) ∈ out ∧ (∀ z ∈ out, P z) ∧ ∀ z ∈ out, children l r z ⊆ out := by
  obtain ⟨once,sub,ok,closed⟩ := search_spec (children l r) _ (capacity xs full)
    P stable (xs.length * xs.length) [] [(s,l s)] (Nat.le_add_left _ _) List.nodup_nil
    (by intro z hz; exact (List.mem_singleton.mp hz).symm ▸ seed)
    (by intro z hz; exact False.elim (List.not_mem_nil hz))
  exact ⟨once,sub List.mem_cons_self,ok,closed⟩

theorem nodup (s : X) (xs : List X) (full : ∀ x, x ∈ xs) :
    (catalogue l r s xs).Nodup :=
  (catalogue_spec l r s xs full (fun _ => True) trivial (fun _ _ _ _ => trivial)).1

theorem length_le (s : X) (xs : List X) (full : ∀ x, x ∈ xs) :
    (catalogue l r s xs).length ≤ xs.length * xs.length :=
  capacity xs full _ (nodup l r s xs full)

/-- The finite search covers exactly the adjacent observations of the entire stream. -/
theorem occurs (q : Nat → X) (left : ∀ i, q (2*i+1) = l (q i))
    (right : ∀ i, q (2*i+2) = r (q i)) (xs : List X) (full : ∀ x, x ∈ xs)
    (z : X × X) : z ∈ catalogue l r (q 0) xs ↔ ∃ i, z = (q i,q (i+1)) := by
  let pair (i : Nat) := (q i,q (i+1))
  have start : (q 0,l (q 0)) = pair 0 := Prod.ext rfl (left 0).symm
  have branch (i : Nat) :
      children l r (pair i) = [pair (2*i+1),pair (2*i+2)] := by
    change [(l (q i),r (q i)),(r (q i),l (q (i+1)))] =
      [(q (2*i+1),q (2*i+2)),(q (2*i+2),q (2*i+2+1))]
    rw [left i,right i,← left (i+1),Nat.mul_succ]
  let P (y : X × X) := ∃ i, y = pair i
  have stable : ∀ x, P x → ∀ y ∈ children l r x, P y := by
    rintro _ ⟨i,rfl⟩ y hy
    rw [branch] at hy
    rcases List.mem_cons.mp hy with a|b
    · exact ⟨_,a⟩
    exact ⟨_,List.mem_singleton.mp b⟩
  obtain ⟨_,root,ok,closed⟩ := catalogue_spec l r (q 0) xs full P ⟨0,start⟩ stable
  refine ⟨ok z,?_⟩
  rintro ⟨i,rfl⟩
  change pair i ∈ catalogue l r (q 0) xs
  induction i using Nat.strongRecOn with
  | ind i ih =>
    cases i with
    | zero => rw [← start]; exact root
    | succ n =>
      have both := closed _ (ih (n/2) (Nat.lt_succ_of_le (Nat.div_le_self n 2)))
      rw [branch] at both
      have split := Nat.mod_add_div n 2
      rcases Nat.mod_two_eq_zero_or_one n with h|h
      · rw [h,Nat.zero_add] at split
        rw [← split]
        exact both List.mem_cons_self
      rw [h,Nat.add_comm] at split
      rw [← split]
      exact both (List.mem_cons_of_mem _ List.mem_cons_self)

end UHM.ReturnPairs
