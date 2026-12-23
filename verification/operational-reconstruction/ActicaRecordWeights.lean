import ActicaRecordOrder
import BellLimit
set_option autoImplicit false

/-! Quantitative test of the common-law theorem. The only new input
is an assignment of integer masses to complete records. This is a
separation argument, not a derivation or a simulation of probabilities. -/
namespace UHM.RecordWeights
open RecordOrder SelfContext OperationalNetwork.Bell

def count (c : Counts) (a b : Bool) : Int :=
  if a then (if b then c.mm else c.mp) else (if b then c.pm else c.pp)

/-- Same order, same reports, same total in each setting, invariant
under a simultaneous swap, no zero-mass history. -/
def Fits (C : Box) (D : Int) :=
  Fair C D ∧ NoSignal C ∧
  ∀ i j a b, let x := point (done i j a b)
    let y := point (done i j (!a) (!b))
    reaches W.act (point blank) x ∧
    ¬ (indist W.act).r x y ∧ reverseAll x = y ∧
    0 < count (C i j) a b ∧ count (C i j) a b = count (C i j) (!a) (!b)

theorem parameter (c : Counts) (s : ∀ a b, count c a b = count c (!a) (!b)) :
    c.pp = c.mm ∧ c.pm = c.mp ∧
    2*c.left = c.size ∧ 2*c.right = c.size ∧ c.cross = 2*(c.pp-c.pm) := by
  have e : c.pp = c.mm := s false false
  have f : c.pm = c.mp := s false true
  unfold Counts.left Counts.right Counts.cross Counts.size
  exact ⟨e,f,by omega,by omega,by omega⟩

def weights (u v : Int) (hu : 0 < u) (hv : 0 < v) : Box :=
  let a := Int.le_of_lt hu
  let b := Int.le_of_lt hv
  fun i j => if i && j then ⟨v,u,u,v,b,a,a,b⟩ else ⟨u,v,v,u,a,b,b,a⟩

theorem family (u v : Int) (hu : 0 < u) (hv : 0 < v) :
    Fits (weights u v hu hv) (2*(u+v)) ∧ score (weights u v hu hv) = 8*(u-v) := by
  refine ⟨⟨⟨by omega,?_⟩,⟨?_,?_⟩,?_⟩,?_⟩
  · intro i j
    cases i <;> cases j <;> simp [weights,Counts.size] <;> omega
  · intro i
    cases i <;> simp [weights,Counts.left] <;> omega
  · intro j
    cases j <;> simp [weights,Counts.right] <;> omega
  · intro i j a b
    refine ⟨(actual.2.1 _ _).mpr ⟨.inl rfl,.inl rfl⟩,
      (limit (fun _ => ()) (fun _ => rfl) i j a b).1,rfl,?_⟩
    cases a <;> cases b <;> simp [count,weights] <;> split <;> simp [hu,hv]
  · simp [score,weights,Counts.cross]
    omega

/-- All rational scores in the open algebraic interval with a common
denominator after normalization. Choose a single family, not a new
transition or a new probe for each value. -/
theorem interior (n d : Int) (low : -4*d < n) (high : n < 4*d) :
    ∃ C, Fits C (16*d) ∧ score C = 16*n := by
  have h := family (4*d+n) (4*d-n) (by omega) (by omega)
  rw [show 2*(4*d+n+(4*d-n)) = 16*d by omega,
      show 8*(4*d+n-(4*d-n)) = 16*n by omega] at h
  exact ⟨_,h⟩

theorem strict {C : Box} {D : Int} (h : Fits C D) :
    -4*D < score C ∧ score C < 4*D := by
  have bound (i j : Bool) : -D < (C i j).cross ∧ (C i j).cross < D := by
    have pos (a b : Bool) : 0 < count (C i j) a b := (h.2.2 i j a b).2.2.2.1
    have x : 0 < (C i j).pp := pos false false
    have y : 0 < (C i j).pm := pos false true
    have z : 0 < (C i j).mp := pos true false
    have w : 0 < (C i j).mm := pos true true
    have size := h.1.2 i j
    unfold Counts.size at size
    unfold Counts.cross
    constructor <;> omega
  have a := bound false false
  have b := bound false true
  have c := bound true false
  have d := bound true true
  unfold score
  constructor <;> omega

theorem obstruction {A B : Type} {C : Box} (h : Fits C 16) (three : score C = 48)
    (l : Row A) (r : Row B) (p : OperationalNetwork.WordResponse.Experiment l.q)
    (q : OperationalNetwork.WordResponse.Experiment r.q)
    (a : l.Match (C false)) (b : r.Match (C true)) :
    8 ≤ l.overlap - r.overlap := by
  have k := defect h.1.1 (l.calibrate p (h.1.2 false) a) (r.calibrate q (h.1.2 true) b)
  rw [three] at k
  unfold allowance at k
  omega

theorem separation :
    ∃ C D, Fits C 16 ∧ Fits D 16 ∧ score C = 0 ∧ score D = 48 ∧
      8 * 16 * 16 < score D * score D := by
  obtain ⟨C,h,e⟩ := interior 0 1 (by decide) (by decide)
  obtain ⟨D,k,f⟩ := interior 3 1 (by decide) (by decide)
  exact ⟨C,D,h,k,e,f,by rw [f]; decide⟩

end UHM.RecordWeights
