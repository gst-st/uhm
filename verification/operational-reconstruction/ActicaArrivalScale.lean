import ActicaArrivalTrial
import CommonGeometry
set_option autoImplicit false

/-! A control experiment measures a geometry. Units at level n are
dyadic ticks as in the corpus's network limit. -/
namespace UHM.Arrival
open OperationalNetwork.Refinement OperationalNetwork.Continuum
variable {X B M R : Type} {T : X → X → Int} {g : TimedNetwork X}

def maxCost (f : B → Nat) : List B → Nat
  | [] => 0
  | i :: is => max (f i) (maxCost f is)

theorem maxBound (f : B → Nat) (bs : List B) (m : Nat) :
    maxCost f bs ≤ m ↔ ∀ i ∈ bs, f i ≤ m := by
  induction bs with
  | nil => simp [maxCost]
  | cons b bs ih => simp only [maxCost,Nat.max_le,List.forall_mem_cons,ih]

def width (T : X → X → Int) (bs : List B) (p : B → X) (x y : X) :=
  maxCost (fun i => maxCost (fun j => (contrast T x y (p i) (p j)).toNat) bs) bs

def stopError (T : X → X → Int) (bs : List B) (p : B → X) (x y : X) :=
  (width T bs p x y + 3) / 4

theorem widthBound (T : X → X → Int) (bs : List B) (p : B → X) (x y : X) (m : Nat) :
    width T bs p x y ≤ m ↔ ∀ i ∈ bs, ∀ j ∈ bs, contrast T x y (p i) (p j) ≤ m := by
  have cast (z : Int) : z.toNat ≤ m ↔ z ≤ m := by constructor <;> intro h <;> omega
  simp only [width,maxBound,cast]

theorem value (T : X → X → Int) (bs : List B) (p : B → X) (x y : X)
    {i j : B} (hi : i ∈ bs) (hj : j ∈ bs) :
    contrast T x y (p i) (p j) ≤ width T bs p x y :=
  (widthBound T bs p x y _).mp (Nat.le_refl _) i hi j hj

theorem observedTriangle (T : X → X → Int) (bs : List B) (p : B → X) (x y z : X) :
    width T bs p x z ≤ width T bs p x y + width T bs p y z := by
  rw [widthBound]
  intro i hi j hj
  have := value T bs p x y hi hj
  have := value T bs p y z hi hj
  unfold contrast at *
  omega

/-- The first integer error at which a guarantee fails. No claim about
average accuracy follows from a worst-case guarantee. -/
theorem threshold [DecidableEq X] [DecidableEq R] (T : X → X → Int)
    (bs : List B) (p : B → X) (full : ∀ i, i ∈ bs)
    (x y : X) (ne : y ≠ x) (e : Nat) (hold : M → R) (bit : ∃ i j, hold i ≠ hold j) :
    CanAct T p e [x,y] hold (late x) ↔ e < stopError T bs p x y := by
  have eq : Confusable T p e x y ↔ width T bs p x y ≤ 4 * e := by
    rw [widthBound]
    constructor
    · intro h i _ j _
      have := h i j
      omega
    · intro h i j
      have := h i (full i) j (full j)
      omega
  rw [distinguish _ _ ne e hold _ full,eq,and_iff_left bit]
  unfold stopError
  constructor <;> intro h <;> omega

def roundTrip (T : X → X → Int) (x y : X) := (loop T x y).toNat

/-- Endpoints may be missing. Coverage is charged in the measured
round-trip units, with no symmetry required of individual journeys. -/
theorem budget (h : Fits T g) (bs : List B) (p : B → X) (x y : X)
    {i j : B} (hi : i ∈ bs) (hj : j ∈ bs) :
    4 * stopError T bs p x y ≤ roundTrip T x y + 3 ∧
    roundTrip T x y ≤ 4 * stopError T bs p x y +
      roundTrip T y (p i) + roundTrip T x (p j) := by
  have b : width T bs p x y ≤ roundTrip T x y := by
    rw [widthBound]
    intro k _ l _
    have := upper h x y (p k) (p l)
    unfold roundTrip
    omega
  have := lower h x y (p i) (p j)
  have := value T bs p x y hi hj
  unfold roundTrip stopError at *
  constructor <;> omega

variable {tables : Nat → X → X → Int} {net : Nat → TimedNetwork X}

def distance (tables : Nat → X → X → Int) (n : Nat) := roundTrip (tables n)

/-- Metrics from arrival records use the sum of the two directions.
Cauchy convergence must be checked separately for the calibrated unit. -/
def geometryLimit (fits : ∀ n, Fits (tables n) (net n))
    (converges : ∀ x y, Cauchy (fun n => distance tables n x y)) : LimitPseudometric X :=
  fromReadings (distance tables) converges
    (fun n x => by unfold distance roundTrip; rw [(geometry (fits n) x x x).1]; rfl)
    (fun x y => by
      have eq : (fun n => distance tables n x y) = (fun n => distance tables n y x) := by
        funext n
        unfold distance roundTrip
        rw [(geometry (fits n) x y x).2.1]
      rw [eq]
      exact ⟨dominatesPointwise (fun _ => Nat.le_refl _),dominatesPointwise (fun _ => Nat.le_refl _)⟩)
    (fun n x y z => by
      have := (geometry (fits n) x y z).2.2.2
      unfold distance roundTrip
      omega)

/-- At finer scales the sensor sets and both nearest anchors may change.
The measured failure threshold is multiplied by four before calibration. -/
theorem tracking (fits : ∀ n, Fits (tables n) (net n))
    {Index : Nat → Type} (bs : ∀ n, List (Index n)) (p : ∀ n, Index n → X)
    (x y : X) (i j : ∀ n, Index n) (hi : ∀ n, i n ∈ bs n) (hj : ∀ n, j n ∈ bs n)
    (mesh : Sublinear (fun n => distance tables n y (p n (i n)) +
      distance tables n x (p n (j n)))) :
    Close (fun n => 4 * stopError (tables n) (bs n) (p n) x y)
          (fun n => distance tables n x y) := by
  have b := fun n => budget (fits n) (bs n) (p n) x y (hi n) (hj n)
  constructor
  · have small : Sublinear (fun _ => 3) := by
      intro k
      refine ⟨k+2,?_⟩
      intro n hn
      have := Nat.pow_le_pow_right (n := 2) (by decide) hn
      rw [Nat.pow_add] at this
      change 2^k * 3 ≤ 2^n
      omega
    exact observedDomination small (fun n => (b n).1)
  · apply observedDomination mesh
    intro n
    rw [← Nat.add_assoc]
    exact (b n).2

/-- Two independently calibrated networks may have different internal
links. With the tracking estimates, agreement at the limit can be tested
on either the task thresholds or the physical returns. -/
theorem transfer {a b f g : Nat → Nat} (ha : Close a f) (hb : Close b g) :
    Close a b ↔ Close f g := by
  constructor
  · intro eq
    exact ⟨dominatesTrans ha.2 (dominatesTrans eq.1 hb.1),
           dominatesTrans hb.2 (dominatesTrans eq.2 ha.1)⟩
  · intro eq
    exact ⟨dominatesTrans ha.1 (dominatesTrans eq.1 hb.2),
           dominatesTrans hb.1 (dominatesTrans eq.2 ha.2)⟩

end UHM.Arrival
