import Std
set_option autoImplicit false

/-! Raw commands are effective histories, including the empty word.
Multiplication is execution of the right word followed by the left.
Accessibility back to the start is a reachability test on a single
preparation. There is no chosen physical reversal in the data. -/
namespace OperationalNetwork.Actica

structure Arena (A : Type) where
  names : List A
  full : ∀ x, x ∈ names
  e : A
  mul : A → A → A
  left : ∀ x, mul e x = x
  right : ∀ x, mul x e = x
  assoc : ∀ x y z, mul (mul x y) z = mul x (mul y z)
  access : ∀ x, ∃ y, mul y x = e

variable {A I : Type} (G : Arena A)
local infixl:70 " ◇ " => G.mul

/-- The ports carry a quotient of the actual transitions. A command
returns on the coarse view after two applications. The hidden states
and their number have not been specified. -/
structure View (I : Type) where
  atPort : A → I
  onto : ∀ i, ∃ x, atPort x = i
  stable : ∀ a x y, atPort x = atPort y → atPort (a ◇ x) = atPort (a ◇ y)
  twice : ∀ a x, atPort (a ◇ (a ◇ x)) = atPort x
  hidden : ∃ x, x ≠ G.e ∧ atPort x = atPort G.e
  visible : ∃ x, atPort x ≠ atPort G.e

/-- An arbitrary deterministic coarsening, stable under future
commands. In particular, stability under right substitution is NOT
part of the observer definition. -/
structure Loss (R : A → A → Prop) : Prop extends Equivalence R where
  step : ∀ a x y, R x y → R (a ◇ x) (a ◇ y)
  merges : ∃ x y, x ≠ y ∧ R x y

def Finest (V : View G I) :=
  ∀ R : A → A → Prop, Loss G R → ∀ x y, V.atPort x = V.atPort y → R x y

def Inside (V : View G I) (x : A) := V.atPort x = V.atPort G.e

variable [DecidableEq A]

/-- A search on the actual finite support, with proof that some
candidate passes. -/
def pick (p : A → Prop) [DecidablePred p] (ok : ∃ a, p a) : { a // p a } :=
  let test := fun a => decide (p a)
  have found : (G.names.find? test).isSome := by
    obtain ⟨a,hit⟩ := ok
    exact List.find?_isSome.mpr ⟨a,G.full a,decide_eq_true hit⟩
  have pass := List.find?_some (Option.some_get found).symm
  ⟨(G.names.find? test).get found,of_decide_eq_true pass⟩

def Arena.rev (a : A) := (pick G (fun b => b ◇ a = G.e) (G.access a)).val

theorem Arena.undo (a : A) : G.rev a ◇ a = G.e :=
  (pick G (fun b => b ◇ a = G.e) (G.access a)).property

theorem Arena.unique {a b : A} (h : b ◇ a = G.e) : a = G.rev b := by
  calc
    a = (G.rev b ◇ b) ◇ a := by rw [G.undo,G.left]
    _ = G.rev b := by rw [G.assoc,h,G.right]

theorem Arena.twice (a : A) : G.rev (G.rev a) = a := (G.unique (G.undo a)).symm

theorem Arena.redo (a : A) : a ◇ G.rev a = G.e := by
  have h := G.undo (G.rev a)
  rwa [G.twice] at h

theorem Arena.backward (a b : A) : G.rev (a ◇ b) = G.rev b ◇ G.rev a := by
  symm
  apply G.unique
  rw [G.assoc,← G.assoc b,G.redo,G.left,G.redo]

theorem Arena.cancel (a x : A) : G.rev a ◇ (a ◇ x) = x := by
  rw [← G.assoc,G.undo,G.left]

theorem Arena.restore (a x : A) : a ◇ (G.rev a ◇ x) = x := by
  rw [← G.assoc,G.redo,G.left]

theorem Arena.sameLeft {a b c : A} (h : a ◇ b = a ◇ c) : b = c := by
  have e := congrArg (G.mul (G.rev a)) h
  rwa [G.cancel,G.cancel] at e

theorem Arena.sameRight {a b c : A} (h : b ◇ a = c ◇ a) : b = c := by
  have e : (b ◇ a) ◇ G.rev a = (c ◇ a) ◇ G.rev a := congrArg (fun t => t ◇ G.rev a) h
  rwa [G.assoc,G.assoc,G.redo,G.right,G.right] at e

theorem Arena.backIff (a b : A) : b = G.rev a ↔ ∀ x, b ◇ (a ◇ x) = x := by
  constructor
  · rintro rfl x
    exact G.cancel _ _
  intro h
  have e := h G.e
  rw [G.right] at e
  exact (G.sameRight (e.trans (G.undo a).symm))

#print axioms Arena.backIff
end OperationalNetwork.Actica
