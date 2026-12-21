import ActicaValueStep
set_option autoImplicit false

namespace UHM.InternalValue
open LearningLoop Recontact

/-- A strict difference in available tests, making no tradeoff between
tests. Neither an optimal policy nor a numerical reward occurs here. -/
def More (P Q : Nat → Prop) :=
  (∀ n, Q n → P n) ∧ ∃ n, P n ∧ ¬ Q n

theorem strict {P Q : Nat → Prop} (h : More P Q) : ¬ More Q P := by
  obtain ⟨n,p,q⟩ := h.2
  exact fun e => q (e.1 n p)

theorem dead (g : Nat → Nat) {m s : Nat} (over : m < s) (b : Bool) (n : Nat) :
    ¬ Future g ⟨m,s,b⟩ (n+1) := by
  apply stuck
  intro a
  cases b
  · simp only [drive,Bool.false_eq_true,ite_false,(bit _ _).mpr over,ite_true]
  exact stalled g _ _ (Nat.ne_of_lt over)

/-- When there is a winner, its future contains every finite length.
The loser is missing at least length two, regardless of later wiring. -/
theorem better {g : Nat → Nat} (retain : ∀ i, g i ≤ i)
    (m s : Nat) (b : Bool) :
    More (Future g ⟨m,s,b⟩) (Future g ⟨m,s,!b⟩) ↔ Normal ⟨m,s,b⟩ := by
  constructor
  · intro h
    by_cases le : s ≤ m
    · have cannot : ¬ Normal ⟨m,s,!b⟩ := by
        obtain ⟨n,_,no⟩ := h.2
        exact fun ok => no (horizon retain ok n)
      rcases Nat.eq_or_lt_of_le le with eq|lt
      · subst s
        cases b
        · exact False.elim (cannot ⟨Nat.le_refl _,⟨fun _ => rfl,fun _ => rfl⟩⟩)
        exact ⟨Nat.le_refl _,⟨fun _ => rfl,fun _ => rfl⟩⟩
      have correct : Normal ⟨m,s,false⟩ :=
        (exact_test retain _).1.mp ((polarity retain m s).2.mpr lt)
      cases b
      · exact correct
      exact False.elim (cannot correct)
    obtain ⟨n,yes,no⟩ := h.2
    cases n with
    | zero => exact False.elim (no (.stop _))
    | succ n => exact False.elim (dead g (Nat.lt_of_not_ge le) b n yes)
  intro ok
  refine ⟨fun n _ => horizon retain ok n,2,horizon retain ok 2,?_⟩
  intro possible
  have other := short possible
  cases b
  · exact Bool.false_ne_true (ok.2.mpr (other.2.mp rfl))
  exact Bool.false_ne_true (other.2.mpr (ok.2.mp rfl))

/-- A distinct physical test on a separate copy. After one event,
which fresh loads can the peer displace through its own outgoing port? -/
def external (g : Nat → Nat) (m : Nat) (active next : Bool) (t : Nat) :=
  hit (drive g next ⟨m,m,active⟩).peer t ≠ t

theorem response (s t : Nat) : hit s t ≠ t ↔ t ≤ s := by
  unfold hit
  split
  · rename_i le
    exact ⟨fun _ => le,fun _ => Nat.succ_ne_self _⟩
  rename_i n
  exact ⟨fun e => False.elim (e rfl),fun le => False.elim (n le)⟩

theorem interval (g : Nat → Nat) (m : Nat) (b : Bool) (t : Nat) :
    (external g m false b t ∧ ¬ external g m true b t) ↔ g m < t ∧ t ≤ m+1 := by
  have a : drive g b ⟨m,m,true⟩ = spent m (g m) := engage _ _
  unfold external
  rw [push _ _ (Nat.le_refl _),a,response,response]
  exact ⟨fun h => ⟨Nat.lt_of_not_ge h.2,h.1⟩,fun h => ⟨h.2,Nat.not_le_of_gt h.1⟩⟩

/-- Same starting state, same intervention and the very same primitive
contact. Internal continuation and outward reach give opposite orders. -/
theorem reversal {g : Nat → Nat} (retain : ∀ i, g i ≤ i) (m : Nat) (b : Bool) :
    More (Future g ⟨m,m,true⟩) (Future g ⟨m,m,false⟩) ∧
    More (external g m false b) (external g m true b) := by
  refine ⟨(better retain m m true).mpr ⟨Nat.le_refl _,⟨fun _ => rfl,fun _ => rfl⟩⟩,
    ?_,m+1,(interval g m b _).mpr ⟨Nat.lt_succ_of_le (retain _),Nat.le_refl _⟩⟩
  intro t
  have a : drive g b ⟨m,m,true⟩ = spent m (g m) := engage _ _
  unfold external
  rw [push _ _ (Nat.le_refl _),a,response,response]
  exact fun h => Nat.le_trans h (Nat.le_succ_of_le (retain _))

end UHM.InternalValue
