import WordGeometry
import ObserverCalibration
set_option autoImplicit false

/-! Link cycles of calibrated comparisons to all private continuations.
Here calibration counts are squared readings. Zeros carry no ratio:
they must agree, and are not used as factors along a calibration path. -/
namespace OperationalNetwork.ChartTransfer
open ObserverCalibration WordResponse
variable {O E I A B : Type} {R : Records O E} {i j : O} {a b : Count}
  {q : List A → Int} {s : List B → Int} {f : I → List A} {g : I → List B}

def Matched (R : Records O E) (i j : O) (e : E) (x y : Int) :=
  (x = 0 ∧ y = 0) ∨
  ∃ m n : Count, R i e m ∧ R j e n ∧ x = (m.val : Int) ∧ y = (n.val : Int)

theorem convert (closed : Closed R i) (path : Route R i j a b)
    {e : E} {x y : Int} (obs : Matched R i j e x y) :
    (b.val : Int) * x = (a.val : Int) * y := by
  rcases obs with ⟨rfl,rfl⟩|⟨m,n,u,v,rfl,rfl⟩
  · rw [Int.mul_zero,Int.mul_zero]
  have eq : a*n = b*m := closed (path.chain (.compare v u))
  rw [← Int.natCast_mul,← Int.natCast_mul]
  exact congrArg (fun c : Count => (c.val : Int)) eq.symm

/-- A menu can be specific to this overlap. The two observers can
implement it with unrelated action alphabets. The route determining
the ratio may pass through observations outside the menu. -/
theorem overlap (closed : Closed R i) (path : Route R i j a b)
    (h : WordResponse.Experiment q) (k : WordResponse.Experiment s)
    (tag : List I → E)
    (one : ∀ x, Matched R i j (tag [x]) (sq q (f x)) (sq s (g x)))
    (two : ∀ x y, Matched R i j (tag [x,y])
      (sq q (f x ++ f y)) (sq s (g x ++ g y))) :
    Common q s (b.val : Int) (a.val : Int) f g ∧
    ∀ x y : List I, (∀ z, q (x.flatMap f ++ z) = q (y.flatMap f ++ z)) ↔
      (∀ z, s (x.flatMap g ++ z) = s (y.flatMap g ++ z)) := by
  have small : Small q s (b.val : Int) (a.val : Int) f g :=
    ⟨fun x => convert closed path (one x),fun x y => convert closed path (two x y)⟩
  exact ⟨(sharedIff h k).mp small,
    small.futures h k (by have := b.pos; omega) (by have := a.pos; omega)⟩

#print axioms overlap
end OperationalNetwork.ChartTransfer
