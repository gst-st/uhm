import ActicaCriterionRepair
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- The source commits to preserving an experimentally acquired family
of contexts. The book of capacities and the test book are distinct. -/
def law (w r : Book) (u v : Nat × Nat) :=
  ∀ z ∈ w, can r (v.1+z.1) (v.2+z.2) → can r (u.1+z.1) (u.2+z.2)

def ExactOn (w r : Book) := ∀ u v, law w r u v ↔ atLeast r u v

theorem restrict {w r : Book} {u v : Nat × Nat} (h : atLeast r u v) :
    law w r u v := fun z _ => h z.1 z.2

theorem stricter {w s : Book} (sub : ∀ z ∈ w, z ∈ s) (r : Book) (u v : Nat × Nat) :
    law s r u v → law w r u v := fun h z mem => h z (sub _ mem)

theorem compose {w r : Book} {u v a : Nat × Nat} (l : law w r u v)
    (k : law w r v a) : law w r u a :=
  fun z mem h => l z mem (k z mem h)

def move (u z : Nat × Nat) := (u.1+z.1,u.2+z.2)

/-- This condition checks just the two elementary operations on a
current judgment. It does not mention the target order. -/
def stableUnder (R : Nat × Nat → Nat × Nat → Prop) := ∀ u v, R u v →
  R (move u (1,0)) (move v (1,0)) ∧ R (move u (0,1)) (move v (0,1))

def Stable (w r : Book) := stableUnder (law w r)

theorem translations {R : Nat × Nat → Nat × Nat → Prop}
    (h : stableUnder R) (u v : Nat × Nat) (g : R u v) (p q : Nat) : R (move u (p,q)) (move v (p,q)) := by
  induction p with
  | zero =>
    induction q with
    | zero => exact g
    | succ q ih =>
      simpa only [move,Nat.add_zero,Nat.add_assoc] using (h _ _ ih).2
  | succ p ih =>
    simpa only [move,Nat.add_zero,Nat.add_assoc] using (h _ _ ih).1

theorem fixed_point {w r : Book} (zero : (0,0) ∈ w) :
    Stable w r ↔ ExactOn w r := by
  constructor
  · intro h u v
    exact ⟨fun g p q => translations (R:=law w r) h u v g p q _ zero,restrict⟩
  intro ex u v l
  have h := (adequate r u v ((ex _ _).mp l)).2
  exact ⟨restrict (h 1 0),restrict (h 0 1)⟩

end UHM.Principle
