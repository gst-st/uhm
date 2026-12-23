import ActicaOrganizationShelf
set_option autoImplicit false

/-! Enumerate subsets by cardinality. The first success certifies
minimality. A pause before then does not certify infeasibility. -/
namespace UHM.Organization
open List
variable {X : Type} {pool keep : List X} {test : List X → Bool}

def choices : List X → Nat → List (List X)
  | [], 0 => [[]]
  | [], _+1 => []
  | _::_, 0 => [[]]
  | x::xs, k+1 => (choices xs k).map (x :: ·) ++ choices xs (k+1)

theorem listed (pool keep : List X) (k : Nat) :
    keep ∈ choices pool k ↔ keep <+ pool ∧ keep.length = k := by
  have zero (keep xs : List X) : keep ∈ ([[]] : List (List X)) ↔
      keep <+ xs ∧ keep.length = 0 := by
    rw [mem_singleton,length_eq_zero_iff]
    exact ⟨fun e => ⟨by rw [e]; exact nil_sublist _,e⟩,fun h => h.2⟩
  induction pool generalizing keep k with
  | nil =>
    cases k with
    | zero => exact zero _ _
    | succ n =>
      refine ⟨fun h => False.elim (not_mem_nil h),fun ⟨m,l⟩ => ?_⟩
      rw [sublist_nil.mp m] at l
      exact False.elim (Nat.succ_ne_zero n l.symm)
  | cons p ps ih =>
    cases k with
    | zero => exact zero _ _
    | succ k =>
      rw [choices,mem_append,mem_map,sublist_cons_iff]
      constructor
      · rintro (⟨r,m,rfl⟩|tail)
        · obtain ⟨h,e⟩ := (ih r k).mp m
          exact ⟨.inr ⟨r,rfl,h⟩,congrArg Nat.succ e⟩
        obtain ⟨h,e⟩ := (ih keep (k+1)).mp tail
        exact ⟨.inl h,e⟩
      rintro ⟨h,e⟩
      rcases h with yes|⟨r,rfl,m⟩
      · exact .inr ((ih keep (k+1)).mpr ⟨yes,e⟩)
      exact .inl ⟨r,(ih r k).mpr ⟨m,Nat.succ.inj e⟩,rfl⟩

def seek (pool : List X) (test : List X → Bool) : Nat → Option (List X)
  | 0 => none
  | k+1 => match seek pool test k with
    | some w => some w
    | none => (choices pool k).find? test

theorem search (pool : List X) (test : List X → Bool) (k : Nat) :
    match seek pool test k with
    | none => ∀ w, w <+ pool → test w = true → k ≤ w.length
    | some v => v <+ pool ∧ test v = true ∧ v.length < k ∧
        ∀ w, w <+ pool → test w = true → v.length ≤ w.length := by
  induction k with
  | zero => exact fun _ _ _ => Nat.zero_le _
  | succ k ih =>
    rw [seek]
    cases h : seek pool test k with
    | some v =>
      rw [h] at ih
      exact ⟨ih.1,ih.2.1,Nat.lt_succ_of_lt ih.2.2.1,ih.2.2.2⟩
    | none =>
      rw [h] at ih
      change ∀ w, w <+ pool → test w = true → k ≤ w.length at ih
      simp only
      cases q : (choices pool k).find? test with
      | none =>
        intro w m ok
        exact Nat.lt_of_le_of_ne (ih w m ok) fun e =>
          find?_eq_none.mp q w ((listed pool w k).mpr ⟨m,e.symm⟩) ok
      | some v =>
        obtain ⟨mv,len⟩ := (listed pool v k).mp (mem_of_find?_eq_some q)
        exact ⟨mv,find?_some q,by omega,fun w m ok => len.symm ▸ ih w m ok⟩

end UHM.Organization
