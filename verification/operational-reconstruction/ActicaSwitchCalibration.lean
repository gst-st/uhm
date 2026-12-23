import WordGeometry
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

/- A switch rewires the preparation. Appending another command could
never implement this effect on a nonzero response class. -/
def wire (s : A → List A) (x : List A) := x.flatMap s

theorem join (s : A → List A) (x y : List A) :
    wire s (x ++ y) = wire s x ++ wire s y := List.flatMap_append

@[simp] theorem one (s : A → List A) (a : A) : wire s [a] = s a := by simp [wire]

structure SwitchTest (q : List A → Int) (s : A → List A) : Prop where
  cost : ∀ a b, effect q (s a) (s b) = effect q [a] [b]
  reciprocal : ∀ a b, effect q (s a) [b] = effect q [a] (s b)

theorem lift₂ {f g : List A → List A → Int}
    (zero : ∀ y, f [] y = g [] y) (nil : ∀ x, f x [] = g x [])
    (left : ∀ a x y, f [a] y = g [a] y → f x y = g x y → f (a::x) y = g (a::x) y)
    (right : ∀ b x y, f x [b] = g x [b] → f x y = g x y → f x (b::y) = g x (b::y))
    (basis : ∀ a b, f [a] [b] = g [a] [b]) (x y : List A) : f x y = g x y := by
  induction x with
  | nil => exact zero _
  | cons a w ih =>
    apply left _ _ _ _ ih
    clear ih
    induction y with
    | nil => exact nil _
    | cons b v h => exact right b _ v (basis a b) h

variable (h : Experiment q) (k : SwitchTest q s)
include h

theorem consL (a : A) (x y : List A) :
    effect q (a::x) y = effect q [a] y + effect q x y := h.left [a] x y
theorem consR (a : A) (x y : List A) :
    effect q x (a::y) = effect q x [a] + effect q x y := h.right x [a] y
theorem head (s : A → List A) (a : A) (x y : List A) :
    effect q (wire s (a::x)) y = effect q (s a) y + effect q (wire s x) y :=
  h.left (s a) _ _
theorem tail (s : A → List A) (a : A) (x y : List A) :
    effect q x (wire s (a::y)) = effect q x (s a) + effect q x (wire s y) :=
  h.right x _ _

include k
theorem iso (x y : List A) : effect q (wire s x) (wire s y) = effect q x y := by
  refine lift₂ (f := fun x y => effect q (wire s x) (wire s y)) (g := effect q)
    (by simp [wire,effect,h.zero]) (by simp [wire,effect,h.zero]) ?_ ?_ ?_ x y
  · intro a v w u e
    simp only [one] at u
    rw [head h,consL h,u,e]
  · intro b v w u e
    simp only [one] at u
    rw [tail h,consR h,u,e]
  · simpa only [one] using k.cost

theorem adj (x y : List A) : effect q (wire s x) y = effect q x (wire s y) := by
  refine lift₂ (f := fun x y => effect q (wire s x) y) (g := fun x y => effect q x (wire s y))
    (by simp [wire,effect,h.zero]) (by simp [wire,effect,h.zero]) ?_ ?_ ?_ x y
  · intro a v w u e
    simp only [one] at u
    rw [head h,consL h,u,e]
  · intro b v w u e
    simp only [one] at u
    rw [consR h,tail h,u,e]
  · simpa only [one] using k.reciprocal

theorem twice (x y : List A) : effect q (wire s (wire s x)) y = effect q x y := by
  rw [adj h k,iso h k]

theorem size (x : List A) : sq q (wire s x) = sq q x := iso h k x x

end UHM.Switch
