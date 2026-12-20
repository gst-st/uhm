import ActicaRecurrentSupply
import ActicaWorkHorizon
set_option autoImplicit false

namespace UHM.Work.Motion
open OperationalNetwork.Inquiry
open Development Powered

section Diagonal
variable {X : Type} {m k : X → X → X} {a : X}

/-- Predict departure before observing the diagonal entry. -/
theorem forced (inj : Function.Injective (m a))
    (hit : ∃ x, x ≠ a ∧ m a x = a) : m a a ≠ a := by
  obtain ⟨x,ne,back⟩ := hit
  exact fun rest => ne (inj (back.trans rest.symm))

theorem test (inj : Function.Injective (m a)) (onto : ∀ y, ∃ x, m a x = y) :
    m a a ≠ a ↔ ∃ x, x ≠ a ∧ m a x = a := by
  refine ⟨?_,forced inj⟩
  intro ne
  obtain ⟨x,back⟩ := onto a
  exact ⟨x,fun e => ne (e ▸ back),back⟩

/-- Agreement away from self-contact determines the missing entry.
Only one map needs to cover the other map's diagonal output. -/
theorem missing [DecidableEq X] (inj : Function.Injective (m a))
    (onto : ∀ y, ∃ x, k a x = y)
    (cross : ∀ x, x ≠ a → m a x = k a x) : m a a = k a a := by
  obtain ⟨x,h⟩ := onto (m a a)
  by_cases e : x = a
  · exact h.symm.trans (congrArg (k a) e)
  exact (e (inj ((cross x e).trans h))).elim

theorem first {s : Nat → X} (move : ∀ t, s (t+1) = m (s t) (s t))
    (injects : ∀ t, Function.Injective (m (s t)))
    (access : ∀ t, ∃ x, x ≠ s t ∧ m (s t) x = s t) (t : Nat) :
    s (t+1) ≠ s t := by
  rw [move]
  exact forced (injects t) (access t)

/-- Reversible rows can produce perpetual alternation without growth. -/
theorem flip :
    let f : Bool → Bool → Bool := fun _ x => !x
    (∀ a, Function.Injective (f a) ∧ ∃ x, x ≠ a ∧ f a x = a) ∧
      ∀ a, f (f a a) (f a a) = a := by
  refine ⟨fun a => ⟨fun {x y} h => ?_,!a,?_,?_⟩,?_⟩
  · cases x <;> cases y <;> first | rfl | contradiction
  · cases a <;> decide
  · cases a <;> rfl
  intro a
  cases a <;> rfl

end Diagonal

/-- A local additive observable, with the empty baseline subtracted.
A passive wire can have an arbitrary weight until the contact is tested. -/
def read4 (A B C D : Int) (z : Product.Four) : Int :=
  (if z.1 then A else 0) + (if z.2.1 then B else 0) +
  (if z.2.2.1 then C else 0) + (if z.2.2.2 then D else 0)

def conserved (A B C D : Int) :=
  ∀ z, read4 A B C D (Product.step z) = read4 A B C D z

theorem charge (A B C D : Int) : conserved A B C D ↔ A = B ∧ A = C ∧ A = D := by
  constructor
  · intro h
    have ab : 0+0+C+D = A+B+0+0 := h (true,true,false,false)
    have ac : 0+B+0+D = A+0+C+0 := h (true,false,true,false)
    have ad : 0+B+C+0 = A+0+0+D := h (true,false,false,true)
    exact ⟨by omega,by omega,by omega⟩
  rintro ⟨rfl,rfl,rfl⟩ ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;>
    simp [Product.step,Product.flip,Product.weight,read4]

inductive Linked {I : Type} (contact : I → I → I → I → Prop) : I → I → Prop
  | refl {x} : Linked contact x x
  | pair {a b c d} : contact a b c d → Linked contact a b
  | symm {x y} : Linked contact x y → Linked contact y x
  | trans {x y z} : Linked contact x y → Linked contact y z → Linked contact x z

/-- List each physical contact under all its wire permutations.
Local conservation then fixes the unit on each connected component. -/
theorem connected {I : Type} (contact : I → I → I → I → Prop)
    (weight : I → Int) (law : ∀ a b c d, contact a b c d →
      conserved (weight a) (weight b) (weight c) (weight d))
    {x y} (path : Linked contact x y) : weight x = weight y := by
  induction path with
  | refl => rfl
  | pair h => exact ((charge _ _ _ _).mp (law _ _ _ _ h)).1
  | symm _ ih => exact ih.symm
  | trans _ _ l r => exact l.trans r

end UHM.Work.Motion
