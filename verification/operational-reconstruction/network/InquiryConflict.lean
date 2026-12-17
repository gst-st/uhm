import InquiryBrood
set_option autoImplicit false

namespace OperationalNetwork.Inquiry.Brood.Bed
variable {W A D R S : Type} (b : Bed W A D) (coarse : W → R) (fine : W → S)

/-- Only comparisons on present contacts are needed. -/
def Refines := ∀ x ∈ b.sites, ∀ y ∈ b.sites, fine x = fine y → coarse x = coarse y

variable [DecidableEq S]

theorem liftPolicy (seed : A) (ref : b.Refines coarse fine) (p : R → A) :
    ∃ q : S → A, ∀ w ∈ b.sites, q (fine w) = p (coarse w) := by
  -- The seed defines the response off the observed support.
  have fill (xs : List W) (sub : xs ⊆ b.sites) (a : A) :
      ∃ q : S → A, ∀ w ∈ xs, q (fine w) = p (coarse w) := by
    induction xs with
    | nil => exact ⟨fun _ => a,by simp⟩
    | cons x xs ih =>
      obtain ⟨q,eq⟩ := ih (fun _ m => sub (List.mem_cons_of_mem _ m))
      refine ⟨set q (fine x) (p (coarse x)),fun w m => ?_⟩
      by_cases h : fine w = fine x
      · simp [set,h,ref w (sub m) x (sub List.mem_cons_self) h]
      have l := (List.mem_cons.mp m).resolve_left fun e => h (congrArg fine e)
      simp [set,h,eq _ l]
  exact fill b.sites (fun _ h => h) seed

omit [DecidableEq S] in
theorem simulated {p : R → A} {q : S → A}
    (same : ∀ w ∈ b.sites, q (fine w) = p (coarse w)) :
    b.count fine q = b.count coarse p := by
  rw [tally,tally]
  exact congrArg List.sum (List.map_congr_left (fun w hw => by rw [same w hw]))

theorem monotone (seed : A) (ref : b.Refines coarse fine)
    {q : S → A} (opt : b.Best fine q) (p : R → A) :
    b.count coarse p ≤ b.count fine q := by
  obtain ⟨u,e⟩ := b.liftPolicy coarse fine seed ref p
  rw [← b.simulated coarse fine e]
  exact opt _

def Compatible :=
  ∀ w ∈ b.sites, ∃ a, ∀ x ∈ b.sites, coarse x = coarse w → b.Maximizes fine (fine x) a

variable [DecidableEq R]

private theorem glue (seed : A) (ok : b.Compatible coarse fine) :
    ∃ p : R → A, ∀ w ∈ b.sites, b.Maximizes fine (fine w) (p (coarse w)) := by
  have fill (xs : List W) (sub : xs ⊆ b.sites) :
      ∃ p : R → A, ∀ w ∈ xs, b.Maximizes fine (fine w) (p (coarse w)) := by
    induction xs with
    | nil => exact ⟨fun _ => seed,by simp⟩
    | cons x xs ih =>
      obtain ⟨a,h⟩ := ok x (sub List.mem_cons_self)
      obtain ⟨p,m⟩ := ih (fun _ u => sub (List.mem_cons_of_mem _ u))
      refine ⟨set p (coarse x) a,fun w u => ?_⟩
      unfold set
      split
      next same => exact h w (sub u) same
      next diff => exact m w ((List.mem_cons.mp u).resolve_left fun e => diff (congrArg coarse e))
  exact fill _ (fun _ m => m)

/-- Exact equality including ties, multiplicities and zero births.
No additive reward for a split is present in the contact law. -/
theorem equalIff (seed : A) (ref : b.Refines coarse fine)
    {p : R → A} {q : S → A} (old : b.Best coarse p) (new : b.Best fine q) :
    b.count coarse p = b.count fine q ↔ b.Compatible coarse fine := by
  constructor
  · intro tied
    obtain ⟨u,eq⟩ := b.liftPolicy coarse fine seed ref p
    have e := b.simulated coarse fine eq
    have best : b.Best fine u := by
      intro v
      rw [e,tied]
      exact new _
    intro w _
    refine ⟨p (coarse w),fun x h same => ?_⟩
    rw [← same,← eq x h]
    exact (b.bestIff fine u).mp best x h
  intro ok
  obtain ⟨v,h⟩ := b.glue coarse fine seed ok
  obtain ⟨u,eq⟩ := b.liftPolicy coarse fine seed ref v
  have best : b.Best fine u := (b.bestIff fine u).mpr fun w m => by
    rw [eq w m]
    exact h w m
  apply Nat.le_antisymm (b.monotone coarse fine seed ref new p)
  apply Nat.le_trans (best q)
  rw [b.simulated coarse fine eq]
  exact old _

theorem strictIff (seed : A) (ref : b.Refines coarse fine)
    {p : R → A} {q : S → A} (old : b.Best coarse p) (new : b.Best fine q) :
    b.count coarse p < b.count fine q ↔ ¬ b.Compatible coarse fine := by
  rw [← b.equalIff coarse fine seed ref old new]
  have le := b.monotone coarse fine seed ref new p
  exact ⟨Nat.ne_of_lt,fun h => Nat.lt_of_le_of_ne le h⟩

#print axioms liftPolicy
#print axioms equalIff
#print axioms strictIff
end OperationalNetwork.Inquiry.Brood.Bed
