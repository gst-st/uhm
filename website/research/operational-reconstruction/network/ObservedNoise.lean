import Std
set_option autoImplicit false

/-! Inversion after probing two axes of a seven-point triple cover.
On the five remaining axes each triple is identified by the pair it omits.
All entries below are rational observations after a common rescaling to
integers. Reconstruction needs no rounding or tests for generic weights. -/
namespace OperationalNetwork.ObservedNoise

abbrev Edge := Fin 10
abbrev Weights := Edge → Int

/-- Lexicographic enumeration of all two-element subsets. -/
def ends (i : Edge) : Fin 5 × Fin 5 :=
  #[(0,1),(0,2),(0,3),(0,4),(1,2),(1,3),(1,4),(2,3),(2,4),(3,4)][i.val]

def disjoint (i j : Edge) : Bool :=
  let x := ends i
  let y := ends j
  x.1.val != y.1.val && x.1.val != y.2.val &&
    x.2.val != y.1.val && x.2.val != y.2.val

def total (z : Weights) : Int :=
  z 0 + z 1 + z 2 + z 3 + z 4 + z 5 + z 6 + z 7 + z 8 + z 9

def observe (z : Weights) (i : Edge) :=
  total fun j => if disjoint i j then z j else 0

theorem complete :
    ∀ a b : Fin 5, a < b → ∃ i : Edge, ends i = (a,b) := by decide

theorem mass (z : Weights) : total (observe z) = 3 * total z := by
  simp +decide [total, observe]
  omega

theorem square (z : Weights) : ∀ i, observe (observe z) i + observe z i =
    2 * z i + total z := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [observe, total]
  repeat' apply And.intro
  all_goals omega

def decodeSix (h : Weights) (i : Edge) := 3 * (observe h i + h i) - total h

theorem recover (z : Weights) (i : Edge) : decodeSix (observe z) i = 6 * z i := by
  unfold decodeSix
  rw [square, mass]
  omega

theorem unique (z w : Weights) (h : observe z = observe w) : z = w := by
  funext i
  have hz := recover z i
  rw [h, recover] at hz
  omega

end OperationalNetwork.ObservedNoise
