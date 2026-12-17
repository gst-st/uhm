import BellLimit
set_option autoImplicit false

/-! Change the preparation, then use the same physical counter.
The repeated increment cancels the entire initial history. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A : Type} {q : List A → Int}

def twice (q : List A → Int) (p w : List A) :=
  q (p ++ (w ++ w)) - 2*q (p ++ w) + q p

theorem preparation (law : PairLaw q) (p w : List A) :
    twice q p w = sq q w := by
  have k := law.right p w w
  unfold twice sq effect at *
  omega

/-- The only relation to event frequencies is a separate calibration
of three directly recorded readings per pair of settings. -/
def Check (q : List A → Int) (p a : Bool → List A) (b : Bool → List A) (C : Box) :=
  ∀ i j, twice q (p i) (a i) = (C i j).output 1 0 ∧
    twice q (p i) (b j) = (C i j).output 0 1 ∧
    twice q (p i) (a i ++ b j) = (C i j).output 1 1

theorem checked {p a b : Bool → List A} {C : Box} (law : PairLaw q) :
    Check q p a b C ↔ ∀ i, (Row.mk q (a i) b).Match (C i) := by
  simp only [Check,Row.Match,preparation law]

theorem common {p a b : Bool → List A} {C : Box} {D : Int} (fair : Fair C D)
    (dyn : Experiment q) (cal : Check q p a b C) : score C * score C ≤ 8*D*D := by
  have check := (checked dyn.toPairLaw).mp cal
  exact tsirelson fair dyn dyn (check false) (check true) rfl

/-- A fixed finite-range instrument cannot realize the all-word
hypotheses nontrivially. A finite sweep alone does not certify them. -/
theorem unbounded {x : List A} (dyn : Experiment q) (positive : 0 < sq q x)
    (cap : Int) : ∃ w, cap < q w := by
  obtain ⟨floor,low⟩ := dyn.bounded
  let k := (cap - 2*floor).toNat + 1
  obtain ⟨w,row⟩ := dyn.copies x k
  have law := dyn.normMul row
  have big : cap - 2*floor < (k : Int) := by unfold k; omega
  have u : 1 ≤ (k : Int) := by unfold k; omega
  have h : (k : Int) ≤ sq q x * k := by
    simpa only [Int.one_mul] using Int.mul_le_mul_of_nonneg_right
      (show 1 ≤ sq q x by omega) (Int.natCast_nonneg k)
  have s := Int.mul_le_mul_of_nonneg_left u (show 0 ≤ sq q x * k by omega)
  rw [Int.mul_one] at s
  have e : q (w ++ w) = sq q w + q w + q w := by unfold sq effect; omega
  exact ⟨w ++ w,by have := low w; omega⟩

#print axioms preparation
#print axioms common
#print axioms unbounded
end OperationalNetwork.Bell
