import ActicaBornTransfer
set_option autoImplicit false

/-! From a recombiner calibration and a bounded returning experiment
to Born ratios. The input is the signed analysis circuit, not the
squared overlap or any probability assignment. -/
namespace UHM.BornReadout
open OperationalNetwork.SevenReadout
open MathFoundations.Autogeny.ActionFrequency
open BornChannel BornTransfer

variable {L X : Type} [DecidableEq L] (s : Recorder X L) (x : X) (ls : List L)
variable (w : G → Int)

theorem pure (t : Tests w) (z : L → G) (ports : Ports ls)
    (run : Repeatable s x (fun i => w (z i))) {n : Nat} (pos : 0 < n)
    (back : Nat.repeat s.step n x = x) (i : L) :
    count s x n i * total ls (fun j => sq (z j)) = n * sq (z i) := by
  have h := (closed s x _ ls ports run pos back).2 i
  rw [show (fun i => w (z i)) = fun i => w unit * sq (z i) from
    funext fun i => square w t (z i),sumScale,Int.mul_left_comm,
    square w t (z i),Int.mul_left_comm (n : Int)] at h
  exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt t.2.1) h

/-- A stationary evaluation of every nonnegative integer observable
on the actual orbit. Its scale need not be one. -/
theorem stationaryBorn (t : Tests w) (z : L → G) (ports : Ports ls)
    (run : Repeatable s x (fun i => w (z i))) {n : Nat} (pos : 0 < n)
    (back : Nat.repeat s.step n x = x) (i : L)
    {P : (X → Nat) → Int} (law : Stationary s.step x P) :
    P (fun y => if bit s i y then 1 else 0) * total ls (fun j => sq (z j)) =
      P (fun _ => 1) * sq (z i) := by
  have rep (k : Nat) (v : Int) : copies k v = k * v := by
    induction k with
    | zero => simp [copies]
    | succ k ih => rw [copies,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]
  have freq := stationary s.step (bit s i) x back law
  rw [rep,rep] at freq
  change _ = count s x n i * P _ at freq
  apply Int.eq_of_mul_eq_mul_left (show (n : Int) ≠ 0 by omega)
  rw [← Int.mul_assoc,freq,Int.mul_comm (count s x n i),Int.mul_assoc,
    pure s x ls w t z ports run pos back,Int.mul_left_comm]

def amplitude (v u : State) : G :=
  ⟨total basis (fun j => innerRe (v j) (u j)), total basis (fun j => innerIm (v j) (u j))⟩

def raw (v u : List State) :=
  total v (fun a => total u (fun b => w (amplitude a b)))

theorem measured (t : Tests w) (v u : List State) :
    raw w v u = w unit * outcomeWeight v u := by
  unfold raw
  have eq (a b : State) : w (amplitude a b) = w unit * overlap basis a b :=
    square w t _
  simp only [eq,sumScale,outcomeWeight]

variable (effects : Label → List State) (D : Int)

/-- A calibration by comparing port sums, before computing overlaps. -/
def Complete := ∀ v : State, total labels (fun i => raw w [v] (effects i)) =
  total basis (fun j => w (v j)) * D

theorem normalize (t : Tests w) (cal : Complete w effects D) : normalized effects D := by
  intro v
  have h := cal v
  have eq (j : Index) : w (v j) = w unit * sq (v j) := square w t _
  simp only [measured w t,eq,sumScale,Int.mul_assoc] at h
  have a := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt t.2.1) h
  simpa only [outcomeWeight,total,List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,
    Int.add_zero,energy] using a

theorem mass (good : normalized effects D) (v : List State) :
    total labels (fun i => outcomeWeight v (effects i)) = mixtureMass v * D := by
  unfold outcomeWeight
  unfold normalized at good
  rw [exchange]
  simp only [good,sumScaleRight,mixtureMass]

theorem mixed (t : Tests w) (cal : Complete w effects D) (v : List State)
    (dev : Recorder X Label) (start : X)
    (run : Repeatable dev start (fun i => raw w v (effects i))) {n : Nat}
    (pos : 0 < n) (back : Nat.repeat dev.step n start = start) (i : Label) :
    mixtureMass v * (count dev start n i * D) = n * outcomeWeight v (effects i) := by
  have cover : Ports labels := by unfold Ports; decide
  have h := (closed dev start _ labels cover run pos back).2 i
  simp only [measured w t,sumScale,mass effects D (normalize w effects D t cal)] at h
  rw [Int.mul_left_comm,Int.mul_left_comm (n : Int)] at h
  have e := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt t.2.1) h
  rw [Int.mul_left_comm]
  exact e

/-- Same readout inequality with a physical count on the left and
no Born hypothesis. Seven is the size of this test circuit. -/
theorem eight (t : Tests w) (cal : Complete w effects D) (posD : 0 < D)
    (v : Label → List State) (positive : ∀ i, 0 < mixtureMass (v i))
    (dev : Label → Recorder X Label) (start : Label → X)
    (run : ∀ i, Repeatable (dev i) (start i) (fun j => raw w (v i) (effects j)))
    {n : Nat} (pos : 0 < n) (back : ∀ i, Nat.repeat (dev i).step n (start i) = start i) :
    total labels (fun i => count (dev i) (start i) n i) ≤ 7*n :=
  eightLabelsSeven v effects D n posD (by omega) positive
    (normalizedIsCalibrated _ _ (normalize w effects D t cal)) _
    (fun i => mixed w effects D t cal (v i) (dev i) (start i) (run i) pos (back i) i)

end UHM.BornReadout
