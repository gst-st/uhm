import BellCounts
set_option autoImplicit false

/-! Only three programs coexist in each of two possibly different
machines. A failed bound forces a discrepancy on a right-only test. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A B : Type}

/-- The witness is a physically executable word. Negative coefficients
are realized by the command erasers of WordResponse. -/
theorem trial {q : List A → Int} (h : Experiment q) (x y : List A) (m n : Int) :
    ∃ w, sq q w = m*m*sq q x + n*n*sq q y + 2*m*n*effect q x y := by
  obtain ⟨u,p⟩ := h.signed x m
  obtain ⟨v,r⟩ := h.signed y n
  refine ⟨u ++ v,?_⟩
  rw [h.plus,h.normMul p,h.normMul r,p,h.symm x v,r,h.symm y x]
  simp only [Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]

/-- A copy of b₁ or an eraser of b₁. No joint choice of the
two left settings and no common distribution of four bits. -/
private theorem rightPair {C : Bool → Counts} {D : Int} (r : Row A)
    (h : r.Calibrated C D) (s : Int) (unit : s*s = 1) :
    ∃ y, sq r.q y = D + D + 2*s*r.internal ∧
    effect r.q r.a y = (C false).cross + s*(C true).cross := by
  obtain ⟨v,e⟩ := h.dynamics.signed (r.b true) s
  have row (x) : effect r.q x v = s * effect r.q x (r.b true) := by
    rw [h.dynamics.symm x v,e,h.dynamics.symm]
  refine ⟨r.b false ++ v,?_,?_⟩
  · rw [h.dynamics.plus,h.dynamics.normMul e,h.unitB,h.unitB,row,Int.mul_assoc D,unit,
        Int.mul_one,← Int.mul_assoc 2]
    rfl
  rw [h.dynamics.right,row,h.joint,h.joint]

/-- Exact energy paid by one of the two test programs. -/
private theorem residual {C : Bool → Counts} {D : Int} (r : Row A)
    (h : r.Calibrated C D) (s : Int) (unit : s*s = 1) (m n : Int) :
    ∃ w, sq r.q w = m*m*D + n*n*(D+D+2*s*r.internal) -
      2*m*n*((C false).cross + s*(C true).cross) := by
  obtain ⟨y,f,g⟩ := rightPair r h s unit
  obtain ⟨w,e⟩ := trial h.dynamics r.a y m (-n)
  refine ⟨w,?_⟩
  rw [e,g,f,h.unitA]
  rw [Int.neg_mul_neg,Int.mul_neg,Int.neg_mul,Int.sub_eq_add_neg]

variable {C : Box} {D : Int} {l : Row A} {r : Row B}

/-- A signed discrepancy, in the units of the directly observed
double-pass overlap. The expression is exact, not a fitted tolerance. -/
def allowance (D gap : Int) := 8*D*D + 2*D*gap

/-- Coefficients may be fixed in advance, before the scores are known. -/
theorem audit (p : l.Calibrated (C false) D) (q : r.Calibrated (C true) D) (m n : Int) :
    ∃ u v, sq l.q u + sq r.q v =
      2*m*m*D + n*n*(4*D + (l.overlap-r.overlap)) - 2*m*n*score C := by
  obtain ⟨u,f⟩ := residual l p 1 rfl m n
  obtain ⟨v,g⟩ := residual r q (-1) rfl m n
  refine ⟨u,v,?_⟩
  simp only [Int.one_mul,Int.neg_one_mul,← Int.sub_eq_add_neg] at f g
  rw [f,g,l.overlapLaw p,r.overlapLaw q]
  unfold score
  generalize (C false false).cross + (C false true).cross = a
  generalize (C true false).cross - (C true true).cross = b
  generalize l.internal = j
  generalize r.internal = k
  simp only [Int.mul_sub,Int.mul_add,Int.add_mul,
    Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

theorem balance (p : l.Calibrated (C false) D) (q : r.Calibrated (C true) D) :
    ∃ u v, sq l.q u + sq r.q v =
      2*D*(allowance D (l.overlap-r.overlap) - score C * score C) := by
  obtain ⟨u,v,e⟩ := audit p q (score C) (2*D)
  refine ⟨u,v,?_⟩
  rw [e]
  unfold allowance
  generalize l.overlap-r.overlap = j
  generalize score C = S
  simp only [Int.mul_sub,Int.mul_add,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

theorem defect (n : 0 < D) (p : l.Calibrated (C false) D) (q : r.Calibrated (C true) D) :
    score C * score C ≤ allowance D (l.overlap-r.overlap) := by
  obtain ⟨u,v,law⟩ := balance p q
  have pos : 0 ≤ sq l.q u + sq r.q v :=
    Int.add_nonneg (p.dynamics.positive u) (q.dynamics.positive v)
  rw [law] at pos
  have h := Int.le_of_mul_le_mul_left (by rwa [Int.mul_zero] :
    2*D*0 ≤ 2*D*(allowance D (l.overlap-r.overlap) - score C * score C)) (by omega)
  omega

theorem tsirelson (h : Fair C D) (p : Experiment l.q) (q : Experiment r.q)
    (a : l.Match (C false)) (b : r.Match (C true)) (shared : l.overlap = r.overlap) :
    score C * score C ≤ 8*D*D := by
  have u := defect h.1 (l.calibrate p (h.2 false) a) (r.calibrate q (h.2 true) b)
  simpa only [allowance,shared,Int.sub_self,Int.mul_zero,Int.add_zero] using u

#print axioms trial
#print axioms balance
#print axioms defect
#print axioms tsirelson
end OperationalNetwork.Bell
