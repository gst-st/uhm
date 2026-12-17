import JointResponse
set_option autoImplicit false

/-! Exact binary pair masses. They may be frequencies of a whole
prepared block, or probabilities after clearing a common denominator.
No coupling of the four microscopic experiments is assumed. -/
namespace OperationalNetwork.Bell
open WordResponse

structure Counts where
  pp : Int
  pm : Int
  mp : Int
  mm : Int
  nonneg : 0 ≤ pp ∧ 0 ≤ pm ∧ 0 ≤ mp ∧ 0 ≤ mm

namespace Counts
def size (c : Counts) := c.pp + c.pm + c.mp + c.mm
def left (c : Counts) := c.pp + c.pm
def right (c : Counts) := c.pp + c.mp
def agree (c : Counts) := c.pp + c.mm
def cross (c : Counts) := c.pp - c.pm - c.mp + c.mm

theorem contrast (c : Counts) : 2 * c.cross = 4 * c.agree - 2 * c.size := by
  unfold cross agree size
  omega

/-- Quadratic total of the recorded signed sum. This is a statistic
of outcomes from one actual joint setting, including the unequal pairs. -/
def output (c : Counts) (m n : Int) :=
  c.pp*((m+n)*(m+n)) + c.pm*((m-n)*(m-n)) +
    c.mp*((n-m)*(n-m)) + c.mm*((-m-n)*(-m-n))

theorem oneLeft (c : Counts) : c.output 1 0 = c.size := by
  simp [output,size]
theorem oneRight (c : Counts) : c.output 0 1 = c.size := by
  simp [output,size]
theorem together (c : Counts) : c.output 1 1 = 4 * c.agree := by
  simp [output,agree,Int.mul_comm] <;> omega
end Counts

abbrev Box := Bool → Bool → Counts
def Fair (C : Box) (D : Int) := 0 < D ∧ ∀ i j, (C i j).size = D
def NoSignal (C : Box) := (∀ i, (C i false).left = (C i true).left) ∧
   ∀ j, (C false j).right = (C true j).right
def score (C : Box) := (C false false).cross + (C false true).cross +
    ((C true false).cross - (C true true).cross)

/-- Each context contains one left program and the two right programs.
The response is measured by repeating an actual program (sq). -/
structure Row (A : Type) where
  q : List A → Int
  a : List A
  b : Bool → List A

namespace Row
variable {A : Type} (r : Row A)

def Match (C : Bool → Counts) := ∀ j,
    sq r.q r.a = (C j).output 1 0 ∧ sq r.q (r.b j) = (C j).output 0 1 ∧
    sq r.q (r.a ++ r.b j) = (C j).output 1 1

/-- This additional, same-side trial is not a Bell outcome. -/
def overlap := sq r.q (r.b false ++ r.b true)
def internal := effect r.q (r.b false) (r.b true)

structure Calibrated (C : Bool → Counts) (D : Int) : Prop where
  dynamics : Experiment r.q
  unitA : sq r.q r.a = D
  unitB : ∀ j, sq r.q (r.b j) = D
  joint : ∀ j, effect r.q r.a (r.b j) = (C j).cross

theorem calibrate {C : Bool → Counts} {D : Int} (dyn : Experiment r.q)
    (eq : ∀ j, (C j).size = D) (h : r.Match C) : r.Calibrated C D := by
  have data := h
  unfold Match at data
  simp only [Counts.oneLeft, Counts.oneRight, Counts.together,eq] at data
  refine ⟨dyn,(data false).1,fun j => (data j).2.1,fun j => ?_⟩
  have pair := dyn.plus r.a (r.b j)
  have e := (C j).contrast
  rw [eq] at e
  obtain ⟨p,q,w⟩ := data j
  omega

theorem overlapLaw {C : Bool → Counts} {D : Int} (h : r.Calibrated C D) :
    r.overlap = D+D+2*r.internal := by
  unfold overlap internal
  rw [h.dynamics.plus,h.unitB,h.unitB]

end Row
#print axioms Counts.together
#print axioms Row.calibrate
end OperationalNetwork.Bell
