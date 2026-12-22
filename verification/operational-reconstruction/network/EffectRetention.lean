import BellCycles
import ActicaTail

/-! Deterministic reproduction through a complete record.
Repeated messages, not repeated hidden states, certify the boundary.
The relation may be the full experimental equivalence of an infinite source. -/

set_option autoImplicit false
namespace UHM.EffectRetention

open OperationalNetwork.Bell
open OperationalNetwork.Actica.Tail (repeatVisit)

variable {X B : Type} {D : X → X} {R : X → X → Prop} {q : X → B}

/-- Equal surviving messages give successors with identical experimental
futures. No converse, and no preservation of the OLD effect, is assumed. -/
structure Transfer (D : X → X) (R : X → X → Prop) (q : X → B) : Prop where
  eq : Equivalence R
  stable : ∀ x y, R x y → R (D x) (D y)
  complete : ∀ x y, q x = q y → R (D x) (D y)

/-- A repeat in the actual prefix, including the present reading. -/
def Repeat (D : X → X) (q : X → B) (x : X) (n : Nat) : Prop :=
  ∃ i j, i < j ∧ j ≤ n ∧ q (orbit D i x) = q (orbit D j x)

def Returns (D : X → X) (R : X → X → Prop) (x : X) : Prop :=
  ∃ m, R (orbit D (m+1) x) x

theorem repeatAt (ports : List B) (cover : ∀ b, b ∈ ports)
    (D : X → X) (q : X → B) (x : X) (n : Nat) (late : ports.length ≤ n) :
    Repeat D q x n := by
  obtain ⟨i,j,lt,le,h⟩ := repeatVisit ports cover (fun t => q (orbit D t x))
  exact ⟨i,j,lt,Nat.le_trans le late,h⟩

theorem plus (D : X → X) (n m : Nat) (x : X) :
    orbit D m (orbit D n x) = orbit D (n+m) x := by
  induction m with
  | zero => rfl
  | succ m ih => exact congrArg D ih

namespace Transfer
variable (h : Transfer D R q)
include h

theorem forward {x y : X} (a : R x y) (k : Nat) :
    R (orbit D k x) (orbit D k y) := by
  induction k with
  | zero => exact a
  | succ k ih => exact h.stable _ _ ih

/-- The transient may persist until the second occurrence, but no later.
A repeat at i,j gives periodicity from i+1 onward, with period j-i. -/
theorem after {x : X} {i j n : Nat} (lt : i < j) (le : i < n)
    (same : q (orbit D i x) = q (orbit D j x)) :
    R (orbit D (j-i) (orbit D n x)) (orbit D n x) := by
  have e : R (orbit D (j+1) x) (orbit D (i+1) x) :=
    h.eq.symm (h.complete _ _ same)
  have both := h.forward e (n-(i+1))
  rw [plus,plus,show j+1+(n-(i+1)) = n+(j-i) by omega,
    show i+1+(n-(i+1)) = n by omega] at both
  rw [plus]
  exact both

theorem recurrence {x : X} {n : Nat} (seen : Repeat D q x n) :
    Returns D R (orbit D n x) := by
  obtain ⟨i,j,lt,le,same⟩ := seen
  refine ⟨j-i-1,?_⟩
  rw [show j-i-1+1 = j-i by omega]
  exact h.after lt (Nat.lt_of_lt_of_le lt le) same

/-- A nontrivial distinction at a recurrent phase survives arbitrarily
many further calls. The two histories need not have the same age or period. -/
theorem reflect {x y : X} (hx : Returns D R x) (hy : Returns D R y)
    {m : Nat} (hit : R (orbit D m x) (orbit D m y)) : R x y := by
  induction m with
  | zero => exact hit
  | succ m ih =>
    have later (z : X) (back : Returns D R z) : Returns D R (orbit D m z) := by
      obtain ⟨u,r⟩ := back
      exact ⟨u, by
        have p := h.forward r m
        rw [plus] at p
        rw [plus,Nat.add_comm m]
        exact p⟩
    exact ih (recurrentInjective D R h.eq h.stable (later x hx) (later y hy) hit)

theorem retained {x y : X} {n m : Nat} (left : Repeat D q x n) (right : Repeat D q y m)
    (collision : q (orbit D n x) = q (orbit D m y)) :
    R (orbit D n x) (orbit D m y) :=
  h.reflect (h.recurrence left) (h.recurrence right) (m := 1) (h.complete _ _ collision)

/-- A finite message alphabet is enough. No cardinality bound on the
hidden carrier, prescribed period or common clock for the two histories. -/
theorem finite (ports : List B) (cover : ∀ b, b ∈ ports)
    {n m : Nat} (hn : ports.length ≤ n) (hm : ports.length ≤ m) {x y : X}
    (collision : q (orbit D n x) = q (orbit D m y)) :
    R (orbit D n x) (orbit D m y) :=
  h.retained (repeatAt ports cover _ _ x n hn) (repeatAt ports cover _ _ y m hm) collision

/-- On phases certified by repeated messages the effect classes
form the coarsest possible complete record. They themselves suffice. -/
theorem minimal {x y : X} (hx : Returns D R x) (hy : Returns D R y) :
    R x y ↔ R (D x) (D y) :=
  ⟨h.stable _ _, fun e => h.reflect hx hy (m := 1) e⟩

end Transfer
end UHM.EffectRetention
