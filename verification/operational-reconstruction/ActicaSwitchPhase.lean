import ActicaSwitchBound
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

/-- Composition of two physical dictionaries, outer switch first in the notation. -/
def chain (s t : A → List A) (a : A) := wire s (t a)

theorem compose (s t : A → List A) (x : List A) :
    wire (chain s t) x = wire s (wire t x) := by
  induction x with
  | nil => rfl
  | cons a v ih =>
    change wire s (t a) ++ wire (chain s t) v = wire s (t a ++ wire t v)
    rw [join,ih]

/-- A physical quarter-turn on observable classes, with no complex scalars in the input. -/
structure Phase (q : List A → Int) (c : A → List A) : Prop where
  metric : ∀ x y, effect q (wire c x) (wire c y) = effect q x y
  change : ∀ x y, effect q (wire c x) y = -effect q x (wire c y)

/-- For a reciprocal switch, this tests commutation on response classes. -/
def Shares (q : List A → Int) (c s : A → List A) :=
  ∀ x y, effect q (wire c (wire s x)) y = effect q (wire c x) (wire s y)

def Flips (q : List A → Int) (c s : A → List A) :=
  ∀ x y, effect q (wire c (wire s x)) y = -effect q (wire c x) (wire s y)

variable {c : A → List A}

theorem Phase.square (f : Phase q c) (x y : List A) :
    effect q (wire c (wire c x)) y = -effect q x y := by
  rw [f.change,f.metric]

theorem Phase.axis (f : Phase q c) (h : Experiment q) (x : List A) :
    effect q (wire c x) x = 0 := by
  have e := f.change x x
  rw [h.symm x] at e
  omega

theorem Phase.turn (f : Phase q c) (h : Experiment q) (x : List A) :
    Undo q x (wire c (wire c x)) := by
  intro a b
  apply (h.sameRows _ _).mp
  intro y
  rw [h.left,h.left,f.square]
  omega

theorem visibleCommute (h : Experiment q) (l : SwitchTest q s) :
    Shares q c s ↔ ∀ x z, q (wire c (wire s x) ++ z) = q (wire s (wire c x) ++ z) := by
  simp only [Shares,← h.sameRows,adj h l (wire c _)]

theorem independentSymm (h : Experiment q) (m : Independent q s t) :
    Independent q t s := by
  intro x _
  rw [h.plus,h.symm,perpendicular h m,Int.mul_zero,Int.add_zero]

theorem flipIff (h : Experiment q) (l : SwitchTest q s) (r : SwitchTest q t) :
    Flips q s t ↔ Independent q s t := by
  rw [orderIff h l r]
  simp only [Flips,Opposite,adj h r (wire s _)]

variable (h : Experiment q) (l : SwitchTest q s) (r : SwitchTest q t)
    (m : Independent q s t)
include h l r m

theorem localPhase : Phase q (chain s t) := by
  constructor <;> intro x y <;> simp only [compose]
  · rw [iso h l,iso h r]
  exact converse h l r m x y

theorem localLeft : Flips q (chain s t) s := by
  intro x y
  rw [compose,compose,(orderIff h l r).mp m,adj h r (wire s (wire s x)),twice h l,iso h l,adj h r]

theorem localRight : Flips q (chain s t) t := by
  intro x y
  rw [compose,compose,adj h l (wire t (wire t x)),twice h r,
    (orderIff h l r).mp m x,iso h r,Int.neg_neg,adj h l]

end UHM.Switch
