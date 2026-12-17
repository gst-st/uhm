import Std
set_option autoImplicit false

/-! Finite stages of an activation and the orbit of a closed law.
R x y means that an arrow goes from x to y. Support records only the
existence of arrows. Nonprincipality here is a preorder hypothesis.
Non-corepresentability of a general Cat-valued co-orbit alone does
not imply this hypothesis. -/
namespace OperationalNetwork.Inquiry.Cofinal

variable {X : Type} {R E : X → X → Prop} {c d : Nat → X} {D : X → X}

def Support (R : X → X → Prop) (c : Nat → X) (x : X) :=
  ∃ n, R (c n) x

def Nonprincipal (R : X → X → Prop) (c : Nat → X) :=
  ¬ ∃ u, ∀ x, Support R c x ↔ R u x

/-- Every stage of c can be reached from some stage of d. -/
def Covers (R : X → X → Prop) (c d : Nat → X) :=
  ∀ n, ∃ k, R (d k) (c n)

structure Chain (R : X → X → Prop) (c : Nat → X) : Prop where
  refl : ∀ x, R x x
  trans : ∀ {x y z}, R x y → R y z → R x z
  down : ∀ n, R (c (n+1)) (c n)
  nonprincipal : Nonprincipal R c

theorem covers_iff (h : Chain R c) :
    Covers R c d ↔ ∀ x, Support R c x → Support R d x := by
  constructor
  · rintro cover x ⟨n,hx⟩
    obtain ⟨k,reach⟩ := cover n
    exact ⟨k,h.trans reach hx⟩
  exact fun incl n => incl (c n) ⟨n,h.refl _⟩

theorem Chain.later (h : Chain R c) {i j : Nat} (le : i ≤ j) : R (c j) (c i) := by
  induction le with
  | refl => exact h.refl _
  | step _ ih => exact h.trans (h.down _) ih

/-- A finite prefix admits a common bound as soon as each of its
members is accessible from a finite stage. -/
theorem Chain.prefix_bound (h : Chain R c) (back : Covers R d c) (j : Nat) :
    ∃ N, ∀ k < j, R (c N) (d k) := by
  induction j with
  | zero => exact ⟨0,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩
  | succ j ih =>
    obtain ⟨N,bound⟩ := ih
    obtain ⟨M,reach⟩ := back j
    refine ⟨max N M,fun k hk => ?_⟩
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hk) with lt|rfl
    · exact h.trans (h.later (Nat.le_max_left _ _)) (bound k lt)
    exact h.trans (h.later (Nat.le_max_right _ _)) reach

/-- Only the prefix preceding the proposed repetition needs a bound.
The tests used here are directional. Equality of observational classes
is more than sufficient if the classes determine all outgoing tests. -/
theorem no_return (h : Chain R c) (step : ∀ n, d (n+1) = D (d n))
    (cover : Covers R c d) (stable : ∀ {x y}, E x y → E (D x) (D y))
    (reads : ∀ {x y}, E x y → ∀ z, R x z → R y z)
    {i j : Nat} (lt : i < j) (bounded : ∃ N, ∀ k < j, R (c N) (d k)) :
    ¬ E (d j) (d i) := by
  intro again
  obtain ⟨N,bound⟩ := bounded
  have shift (m : Nat) : E (d (j+m)) (d (i+m)) := by
    induction m with
    | zero => exact again
    | succ m ih =>
      rw [Nat.add_succ,Nat.add_succ,step,step]
      exact stable ih
  have reduce (x : X) (k : Nat) (out : R (d k) x) : R (c N) x := by
    induction k using Nat.strongRecOn with
    | ind k ih =>
      by_cases early : k < j
      · exact h.trans (bound k early) out
      have reduce_lt : i + (k-j) < k :=
        Nat.lt_of_lt_of_eq (Nat.add_lt_add_right lt _) (Nat.add_sub_of_le (Nat.le_of_not_lt early))
      apply ih (i + (k-j)) reduce_lt
      apply reads (shift (k-j)) x
      rwa [Nat.add_sub_of_le (Nat.le_of_not_lt early)]
  apply h.nonprincipal
  refine ⟨c N,fun x => ⟨?_,fun out => ⟨N,out⟩⟩⟩
  intro hx
  obtain ⟨k,out⟩ := (covers_iff h).mp cover x hx
  exact reduce x k out

/-- Sharing the initial stage bounds the prefix of length one.
No assumption on the later states of d is needed in the reverse direction. -/
theorem first_observed (h : Chain R c) (start : d 0 = c 0) (step : ∀ n, d (n+1) = D (d n))
    (cover : Covers R c d) (stable : ∀ {x y}, E x y → E (D x) (D y))
    (reads : ∀ {x y}, E x y → ∀ z, R x z → R y z) :
    ¬ E (d 1) (d 0) := by
  apply no_return (E := E) h step cover stable reads (Nat.zero_lt_succ 0)
  refine ⟨0,fun k lt => ?_⟩
  rw [Nat.eq_zero_of_le_zero (Nat.le_of_lt_succ lt),start]
  exact h.refl _

theorem no_repeat_observed (h : Chain R c) (step : ∀ n, d (n+1) = D (d n))
    (cover : Covers R c d) (back : Covers R d c)
    (stable : ∀ {x y}, E x y → E (D x) (D y))
    (reads : ∀ {x y}, E x y → ∀ z, R x z → R y z)
    {i j : Nat} (lt : i < j) : ¬ E (d j) (d i) :=
  no_return (E := E) h step cover stable reads lt (h.prefix_bound back j)

theorem first (h : Chain R c) (start : d 0 = c 0) (step : ∀ n, d (n+1) = D (d n))
    (cover : Covers R c d) : d 1 ≠ d 0 :=
  first_observed (E := Eq) h start step cover (fun eq => congrArg D eq)
    (fun eq _ out => eq ▸ out)

theorem no_repeat (h : Chain R c) (step : ∀ n, d (n+1) = D (d n))
    (cover : Covers R c d) (back : Covers R d c) {i j : Nat} (lt : i < j) :
    d j ≠ d i :=
  no_repeat_observed (E := Eq) h step cover back (fun eq => congrArg D eq)
    (fun eq _ out => eq ▸ out) lt

#print axioms covers_iff
#print axioms Chain.later
#print axioms Chain.prefix_bound
#print axioms no_return
#print axioms first_observed
#print axioms no_repeat_observed
#print axioms first
#print axioms no_repeat

end OperationalNetwork.Inquiry.Cofinal
