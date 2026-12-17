import ActicaTrials
import ActicaFeedbackCases
set_option autoImplicit false

/-! A raw bit on the eight symmetries of a square. It reports whether
vertex zero lands at vertex one. Each step either applies a fixed
symmetry on the left or applies the current symmetry to itself. -/
namespace OperationalNetwork.Actica.SquareMotion

abbrev Step := Option State

def step (x : State) : Step → State
  | some a => G.mul a x
  | none => G.mul x x

def raw (x : State) := decide (x.2 = 1)
def read (w : List Step) (x : State) := raw (w.foldl step x)

def mirror : State := (true,0)
def turn : State := (false,1)
def trial : List Step := [some turn,none,some turn]

theorem orderBit : Trial.Detects G raw := ⟨turn,mirror,G.e,by decide⟩

theorem rawUnstable : ¬ Stable G raw := Trial.bitChanges orderBit

theorem allEight (x y : State) : Trial.separate G raw x y = none ↔ x = y :=
  Trial.noMiss closedFragile orderBit

/-- Every square sends zero to either zero or two. -/
private theorem squareMiss (x : State) : raw (G.mul x x) = false := by
  rcases x with ⟨b,i⟩
  revert b i
  decide

/-- Left moves preserve agreement on vertex zero. Squaring first
identifies the two preparations, while squaring last always misses. -/
theorem short (w : List Step) (h : w.length ≤ 2) : read w G.e = read w mirror := by
  match w with
  | [] | [none] | [some _] | [none,_] | [some _,some _] => rfl
  | [some a,none] =>
    exact (squareMiss (G.mul a G.e)).trans (squareMiss (G.mul a mirror)).symm
  | _::_::_::_ => simp only [List.length_cons] at h; omega

/-- The first turn makes the squares differ. The last turn brings
exactly one of their images to the observed vertex. -/
theorem depthThree :
    (∀ w : List Step, w.length ≤ 2 → read w G.e = read w mirror) ∧
    trial.length = 3 ∧ read trial G.e = false ∧ read trial mirror = true :=
  ⟨short,rfl,by decide,by decide⟩

#print axioms allEight
#print axioms rawUnstable
#print axioms depthThree
end OperationalNetwork.Actica.SquareMotion
