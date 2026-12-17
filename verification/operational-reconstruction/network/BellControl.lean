import BellBoundary
import WordGeometry
set_option autoImplicit false

/-! A one-step marginal cannot certify an entire local future.
These controls also separate local deterministic mixtures from the
calibrated record model. -/
namespace OperationalNetwork.Bell
open WordResponse

def rightTest {A : Type} (r : Row A) (w : List Bool) :=
  sq r.q (w.flatMap r.b)

theorem sharedFuture {A B : Type} {l : Row A} {r : Row B}
    {d e : Bool → Counts} {D : Int} (p : l.Calibrated d D) (q : r.Calibrated e D) :
    l.overlap = r.overlap ↔ ∀ w, rightTest l w = rightTest r w := by
  constructor
  · intro same
    have both : Small l.q r.q 1 1 l.b r.b := by
      constructor
      · intro i; rw [p.unitB,q.unitB]
      intro i j
      rw [Int.one_mul,Int.one_mul,p.dynamics.plus,q.dynamics.plus,
        p.unitB,q.unitB,p.unitB,q.unitB]
      rw [l.overlapLaw p,r.overlapLaw q] at same
      have eq : l.internal = r.internal := by omega
      unfold Row.internal at eq
      cases i <;> cases j
      · rw [show effect l.q (l.b false) (l.b false) = D from p.unitB false,
            show effect r.q (r.b false) (r.b false) = D from q.unitB false]
      · rw [eq]
      · rw [p.dynamics.symm,q.dynamics.symm,eq]
      · rw [show effect l.q (l.b true) (l.b true) = D from p.unitB true,
            show effect r.q (r.b true) (r.b true) = D from q.unitB true]
    intro w
    simpa only [Int.one_mul,rightTest,sq] using both.allPairs p.dynamics q.dynamics w w
  intro all
  simpa [rightTest,Row.overlap] using all [false,true]

/-- Preassigned finite weights certify a rational bound without
testing arbitrary repetitions. The two readings, their agreement
with the expansion, and their signs require actual checks. -/
def Report (C : Box) (D gap m n u v : Int) :=
  0 ≤ u ∧ 0 ≤ v ∧ u + v = 2*m*m*D + n*n*(4*D + gap) - 2*m*n*score C

theorem finiteTest {C : Box} {D gap m n u v : Int} (h : Report C D gap m n u v) :
    2*m*n*score C ≤ 2*m*m*D + n*n*(4*D + gap) := by
  obtain ⟨x,y,z⟩ := h
  omega

def sign (b : Bool) : Int := if b then 1 else -1
def localSum (a b : Bool → Bool) := sign (a false) * sign (b false) +
  sign (a false) * sign (b true) + (sign (a true) * sign (b false) - sign (a true) * sign (b true))

theorem deterministic (a b : Bool → Bool) : localSum a b = 2 ∨ localSum a b = -2 := by
  unfold localSum
  generalize a false = x
  generalize a true = y
  generalize b false = z
  generalize b true = t
  revert x y z t
  decide

def Local (C : Box) (D : Int) :=
  ∃ l : List ((Bool → Bool) × (Bool → Bool)), (l.length : Int) = D ∧
    ∀ i j, (C i j).cross = (l.map fun w => sign (w.1 i)*sign (w.2 j)).sum

theorem classical {C : Box} {D : Int} (h : Local C D) :
    -(2*D) ≤ score C ∧ score C ≤ 2*D := by
  obtain ⟨l,rfl,m⟩ := h
  simp only [score,m]
  clear m
  induction l with
  | nil => decide
  | cons x l ih =>
    have e := deterministic x.1 x.2
    unfold localSum at e
    simp only [List.map_cons,List.sum_cons,List.length_cons,Int.natCast_succ]
    constructor <;> omega

open Plane
theorem outsideLocal : ¬ Local (Triangle.series 1).table (Triangle.series 1).D := by
  intro h
  exact (by decide : ¬ score (Triangle.series 1).table ≤ 2*(Triangle.series 1).D)
    (classical h).2

namespace Counter
def plus : V := (1,0)
def other (i j : Bool) : V := if i && j then (-1,0) else plus
def pr : Box := fun i j => counts plus (other i j)
def station (i : Bool) := probe plus (other i)

theorem control : Fair pr 8 ∧ NoSignal pr ∧ score pr = 4*8 ∧
    (∀ i, (station i).Calibrated (pr i) 8) ∧
    (station false).overlap - (station true).overlap = 4*8 ∧
    score pr * score pr = allowance 8 ((station false).overlap-(station true).overlap) := by
  refine ⟨by unfold Fair; decide,by unfold NoSignal; decide,by decide,?_,by decide,by decide⟩
  intro i
  exact (station i).calibrate experiment (by revert i; decide)
    (fit plus (other i) (by revert i; decide))

theorem impossible {A B : Type} (l : Row A) (r : Row B) (a : Experiment l.q)
    (b : Experiment r.q) (p : l.Match (pr false)) (q : r.Match (pr true)) :
    l.overlap ≠ r.overlap := by
  intro h
  exact (by decide : ¬ score pr * score pr ≤ 8*8*8) (tsirelson control.1 a b p q h)
end Counter

#print axioms sharedFuture
#print axioms classical
#print axioms Counter.control
#print axioms Counter.impossible
end OperationalNetwork.Bell
