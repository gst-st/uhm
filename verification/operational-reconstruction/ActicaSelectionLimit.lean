import ActicaAgreementCost
import ActicaSweepBlocks
set_option autoImplicit false

/-! Exact selection criterion for finite local tickets sampled with
replacement. The initial state is arbitrary, not sampled uniformly.
A schedule length counts contacts only. -/
namespace UHM.SelectionLimit
open SignLineage ArrowAssembly SweepBlocks

variable {Y A : Type} {F : Y → A → Y} {G : Y → Prop} [DecidablePred G]
    {L : List A}

def Almost (F : Y → A → Y) (G : Y → Prop) [DecidablePred G] (L : List A) :=
  ∀ x k, ∃ n, ∀ t, n ≤ t → k * misses F G L x t < L.length ^ t

/-- A destructive ticket occurs after at least one extension of
each successful prefix. No independence of *states* is used. -/
theorem leak (a : A) (ha : a ∈ L) (bad : ∀ x, G x → ¬ G (F x a)) (x : Y) (n : Nat) :
    L.length ^ n ≤ misses F G L x n + misses F G L x (n+1) := by
  rw [misses_add,← length_words L n]
  change (words L n).length ≤ (words L n).countP (fun w => decide (¬ G (w.foldl F x))) +
    ((words L n).map fun w => misses F G L (w.foldl F x) 1).sum
  generalize words L n = ws
  induction ws with
  | nil => exact Nat.zero_le _
  | cons w ws ih =>
    rw [List.length_cons,List.countP_cons,List.map_cons,List.sum_cons]
    by_cases h : G (w.foldl F x)
    · have pos : 0 < misses F G L (w.foldl F x) 1 := by
        unfold misses
        rw [List.countP_eq_length_filter]
        apply List.length_pos_of_mem (a := [a])
        exact List.mem_filter.mpr ⟨mem_words.mpr ⟨rfl, by simpa using ha⟩,
          decide_eq_true (bad _ h)⟩
      omega
    rw [ite_eq_left (decide_eq_true h)]
    omega

theorem forbids (freq : Almost F G L) (x : Y) (a : A) (ha : a ∈ L)
    (bad : ∀ y, G y → ¬ G (F y a)) : False := by
  obtain ⟨n,h⟩ := freq x (L.length+1)
  have now := h n (Nat.le_refl _)
  have later := h (n+1) (Nat.le_succ _)
  have sum := Nat.mul_le_mul_left (L.length+1) (leak (F := F) (G := G) a ha bad x n)
  rw [Nat.mul_add,Nat.succ_mul _ (L.length ^ n)] at sum
  rw [Nat.pow_succ,Nat.mul_comm (L.length ^ n)] at later
  omega

theorem possible (freq : Almost F G L) (x : Y) :
    ∃ w : List A, (∀ a ∈ w, a ∈ L) ∧ G (w.foldl F x) := by
  obtain ⟨n,h⟩ := freq x 1
  have lt := h n (Nat.le_refl _)
  rw [Nat.one_mul,← length_words L n] at lt
  unfold misses at lt
  generalize eq : words L n = ws at lt
  have find (ts : List (List A)) (few : ts.countP (fun w => decide (¬ G (w.foldl F x))) < ts.length) :
      ∃ w ∈ ts, G (w.foldl F x) := by
    induction ts with
    | nil => contradiction
    | cons w ts ih =>
      by_cases good : G (w.foldl F x)
      · exact ⟨w,List.mem_cons_self,good⟩
      rw [List.countP_cons,ite_eq_left (decide_eq_true good),List.length_cons] at few
      obtain ⟨t,mem,g⟩ := ih (by omega)
      exact ⟨t,.tail w mem,g⟩
  obtain ⟨w,mem,g⟩ := find ws lt
  exact ⟨w,(mem_words.mp (eq.symm ▸ mem)).2,g⟩

/-- Success for each starting state can be compiled into one
successful word when success is preserved. -/
theorem uniformWord (freq : Almost F G L) (absorb : ∀ x, G x → ∀ a ∈ L, G (F x a))
    (xs : List Y) :
    ∃ w : List A, (∀ a ∈ w, a ∈ L) ∧ ∀ x ∈ xs, G (w.foldl F x) := by
  induction xs with
  | nil => exact ⟨[],by simp,by simp⟩
  | cons x xs ih =>
    obtain ⟨w,l,g⟩ := ih
    obtain ⟨v,r,h⟩ := possible freq (w.foldl F x)
    refine ⟨w ++ v,?_,?_⟩
    · intro a ha; exact (List.mem_append.mp ha).elim (l a) (r a)
    intro y hy
    rw [List.foldl_append]
    rcases List.mem_cons.mp hy with e|m
    · subst y; exact h
    exact fold_good absorb r (g y m)

variable {V X : Type} {R : V → X → X → Prop} {p : Field V} {root : V}
  {tickets : List (Route V)}

def Mergeable (tickets : List (Route V)) :=
  ∀ i j : V, ∃ w : List (Route V), (∀ a ∈ w, a ∈ tickets) ∧
    (paths w).parent i = (paths w).parent j

/-- Prefixing a history cannot separate endpoints already sharing an ancestor. -/
theorem coalesce (meet : Mergeable tickets) (root : V) (vs : List V) :
    ∃ w : List (Route V), (∀ a ∈ w, a ∈ tickets) ∧
      ∀ i ∈ vs, (paths w).parent i = (paths w).parent root := by
  induction vs with
  | nil => exact ⟨[],by simp,by simp⟩
  | cons i vs ih =>
    obtain ⟨t,l,e⟩ := ih
    obtain ⟨w,r,s⟩ := meet ((paths t).parent i) ((paths t).parent root)
    refine ⟨w ++ t,?_,?_⟩
    · intro a ha; exact (List.mem_append.mp ha).elim (r a) (l a)
    intro j hj
    rw [suffix,suffix]
    rcases List.mem_cons.mp hj with h|m
    · subst j; exact s
    rw [e j m]

private theorem retained (reach : Reached R root) (a : Route V)
    (outside : ∃ j, a.parent j = j ∧ a.mask j = false)
    (x : Field V) (hx : Valid R x) (success : Valid R (act x a)) : Stable R a := by
  obtain ⟨j,idle,plain⟩ := outside
  apply spectator (R := R) reach idle plain
  intro y hy
  rcases (two R reach hx).mp hy with e|e
  · rw [e]; exact success
  rw [e,reverse]; exact opposite R success

theorem failsBoth (reach : Reached R root) (a : Route V)
    (outside : ∃ j, a.parent j = j ∧ a.mask j = false)
    (miss : ¬ Stable R a) (x : Field V) (hx : Valid R x) : ¬ Valid R (act x a) := by
  exact fun success => miss (retained reach a outside x hx success)

variable [DecidableEq V] [DecidablePred (Valid R)]

/-- Once retention is established, the ancestry criterion also
applies to an interaction that updates every site at once. -/
theorem concentrating (reach : Reached R root) (hp : Valid R p)
    (vs : List V) (full : ∀ i, i ∈ vs)
    (nonempty : 0 < tickets.length) (keep : ∀ a ∈ tickets, Stable R a) :
    Almost act (Valid R) tickets ↔ Mergeable tickets := by
  have absorb (x) (hx : Valid R x) (a) (ha : a ∈ tickets) : Valid R (act x a) := by
    rw [keep a ha x hx]; exact hx
  constructor
  · intro freq
    obtain ⟨w,allow,good⟩ := uniformWord freq absorb (AncestorCount.assignments vs)
    have sweep (x) : Valid R (act x (paths w)) := by
      rw [← history]; exact good _ (AncestorCount.complete full x)
    have one := (single reach hp _ (stableHistory w (fun a h => keep a (allow a h)))).mp sweep
    exact fun i j => ⟨w,allow,(one i).trans (one j).symm⟩
  intro meet
  obtain ⟨w,allow,one⟩ := coalesce meet root vs
  have sweep (x) : Valid R (w.foldl act x) := by
    rw [history]
    exact (single reach hp _ (stableHistory w (fun a h => keep a (allow a h)))).mpr
      (fun i => one i (full i)) x
  intro x k
  exact ⟨_,fun t h => misses_small absorb allow rfl sweep nonempty x k t h⟩

/-- Locality leaves a spectator for each ticket. Absorption is
a consequence of high concentration at all sufficiently late times.
No prior over inputs is required for this equivalence. -/
theorem selection (reach : Reached R root) (hp : Valid R p)
    (vs : List V) (full : ∀ i, i ∈ vs)
    (nonempty : 0 < tickets.length)
    (locality : ∀ a ∈ tickets, ∃ j, a.parent j = j ∧ a.mask j = false) :
    Almost act (Valid R) tickets ↔
      (∀ a ∈ tickets, Stable R a) ∧ Mergeable tickets := by
  constructor
  · intro freq
    have keep (a) (ha : a ∈ tickets) : Stable R a := by
      intro x hx
      have same : Valid R (act x a) := by
        by_cases z : Valid R (act x a)
        · exact z
        exact False.elim (forbids freq p a ha (failsBoth reach a (locality a ha)
          (fun stable => z ((stable x hx).symm ▸ hx))))
      exact retained reach a (locality a ha) x hx same x hx
    exact ⟨keep,(concentrating reach hp vs full nonempty keep).mp freq⟩
  rintro ⟨keep,meet⟩
  exact (concentrating reach hp vs full nonempty keep).mpr meet

end UHM.SelectionLimit
