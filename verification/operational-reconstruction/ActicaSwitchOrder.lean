import ActicaSwitchCalibration
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

/-- Interleave the independently switched copies on short preparations.
No composed switch is used by the test. -/
def Independent (q : List A → Int) (s t : A → List A) :=
  ∀ x : List A, x.length ≤ 2 →
    sq q (wire s x ++ wire t x) = sq q (wire s x) + sq q (wire t x)

def Opposite (q : List A → Int) (s t : A → List A) :=
  ∀ x y, effect q (wire s (wire t x)) y = -effect q (wire t (wire s x)) y

def Quarter (q : List A → Int) (s t : A → List A) :=
  ∀ x y, effect q (wire s (wire t (wire s (wire t x)))) y = -effect q x y

variable (h : Experiment q) (l : SwitchTest q s) (r : SwitchTest q t)
include h
theorem short (m : Independent q s t) (x : List A) (n : x.length ≤ 2) :
    effect q (wire s x) (wire t x) = 0 := by
  have e := m x n
  rw [h.plus] at e
  omega

theorem skew (m : Independent q s t) (x y : List A) :
    effect q (wire s x) (wire t y) = -effect q (wire t x) (wire s y) := by
  refine lift₂ (f := fun x y => effect q (wire s x) (wire t y))
    (g := fun x y => -effect q (wire t x) (wire s y))
    (by simp [wire,effect,h.zero]) (by simp [wire,effect,h.zero]) ?_ ?_ ?_ x y
  · intro a v w u e
    simp only [one] at u
    rw [head h,head h,u,e]
    omega
  · intro b v w u e
    simp only [one] at u
    rw [tail h,tail h,u,e]
    omega
  · intro a b
    have aa := short h m [a] (by simp)
    have bb := short h m [b] (by simp)
    have ab := short h m ([a] ++ [b]) (by simp)
    rw [join,join,h.left,h.right,h.right,aa,bb,h.symm (wire s [b])] at ab
    omega

theorem perpendicular (m : Independent q s t) (x : List A) :
    effect q (wire s x) (wire t x) = 0 := by
  have e := skew h m x x
  rw [h.symm (wire t x)] at e
  omega

include l r

theorem orderIff : Independent q s t ↔ Opposite q s t := by
  constructor
  · intro m x y
    rw [adj h l,adj h r (wire s x),skew h m x y]
    omega
  · intro op x _
    have e := op x x
    rw [adj h l,adj h r (wire s x),h.symm (wire t x)] at e
    rw [h.plus]
    omega

theorem quarterIff : Opposite q s t ↔ Quarter q s t := by
  constructor
  · intro op x y
    rw [op,adj h r,twice h l,iso h r]
  · intro four x y
    have f := four x (wire s (wire t y))
    rw [iso h l,iso h r,← adj h l x,← adj h r (wire s x)] at f
    exact f

theorem converse (m : Independent q s t) (x y : List A) :
    effect q (wire s (wire t x)) y = -effect q x (wire s (wire t y)) := by
  rw [(orderIff h l r).mp m,adj h r,adj h l]

end UHM.Switch
