import ActicaGeometryWords
set_option autoImplicit false

namespace UHM.GeometryWords
open OperationalNetwork WordResponse Bell ResponseChoice
variable {A B : Type} {l : Row A} {r : Row B}

/-- Independent command alphabets are allowed. A common right response
is tested, not inferred from the four outcome tables. -/
structure Paired (l : Row A) (r : Row B) : Prop where
  left : l.Calibrated (panel false) 12
  right : r.Calibrated (panel true) 12
  common : l.internal = r.internal

theorem unique {x y} (p : Gap l x) (q : Gap l y) : x = y := by
  obtain ⟨⟨_,a,rfl,b⟩,f⟩ := p
  obtain ⟨⟨_,c,rfl,d⟩,g⟩ := q
  exact Int.le_antisymm (f _ c d) (g _ a b)

theorem matchBack {i : Bool} (p : l.Calibrated (panel i) 12) :
    l.Match (panel i) := by
  intro j
  have size : (panel i j).size = 12 := by cases i <;> cases j <;> rfl
  rw [Counts.oneLeft,Counts.oneRight,Counts.together,p.dynamics.plus,
    p.unitA,p.unitB,p.joint,size]
  have e := (panel i j).contrast
  rw [size] at e
  exact ⟨rfl,rfl,by omega⟩

theorem range (p : Paired l r) : -1 ≤ l.internal ∧ l.internal ≤ 1 :=
  (distinct _).mp ⟨A,B,l,r,p.left.dynamics,p.right.dynamics,matchBack p.left,
    matchBack p.right,rfl,p.common.symm⟩

theorem gaps (p : Paired l r) :
    Gap l (4 + 2*l.internal) ∧ Gap r (4 - 2*l.internal) := by
  obtain ⟨lo,hi⟩ := range p
  refine ⟨shortest p.left lo hi,?_⟩
  rw [p.common] at lo hi ⊢
  have e := shortest p.right lo hi
  simpa only [polarity,↓reduceIte,Int.mul_neg,Int.sub_eq_add_neg] using e

/-- Two comparisons of minima (less, equal, greater) suffice. The
minimum itself need not be reported in physical units. -/
theorem select (p : Paired l r) {x y : Int} (s : Gap l x) (t : Gap r y) :
    (x < y ↔ l.overlap = 22) ∧ (x = y ↔ l.overlap = 24) ∧ (y < x ↔ l.overlap = 26) := by
  have f := unique s (gaps p).1
  have g := unique t (gaps p).2
  have v := (distances l p.left).1
  obtain ⟨lo,hi⟩ := range p
  refine ⟨?_,?_,?_⟩ <;> constructor <;> intro _ <;> omega

theorem reconstruct (p : Paired l r) {x y : Int} (s : Gap l x) (t : Gap r y) :
    x + y = 8 ∧ x - y = 4*l.internal ∧ l.overlap = 20 + x ∧ r.overlap = 20 + x := by
  have f := unique s (gaps p).1
  have g := unique t (gaps p).2
  have v := (distances l p.left).1
  have w := (distances r p.right).1
  rw [← p.common] at w
  exact ⟨by omega,by omega,by omega,by omega⟩

theorem witness (h : Int) (lo : -1 ≤ h) (hi : h ≤ 1) :
    Paired (row 6 4 h false) (row 6 4 h true) ∧
    (row 6 4 h false).internal = h := by
  have bound : Interval 6 4 h := by unfold Interval;constructor <;> omega
  have ok := experiment 6 4 h (by decide) bound
  have size (i j : Bool) : (panel i j).size = 12 := by cases i <;> cases j <;> rfl
  have fits (i : Bool) : (row 6 4 h i).Match (panel i) :=
    calibration 5 1 h (by decide) (by decide) i
  exact ⟨⟨Row.calibrate _ ok (size false) (fits false),Row.calibrate _ ok (size true)
    (fits true),(overlap ..).trans (overlap ..).symm⟩,overlap ..⟩

end UHM.GeometryWords
