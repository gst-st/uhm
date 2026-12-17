import SharedSigns
import FanoResponse
import FusionNoise

/-! Glue the seven observed rates to the eight-address positivity test. -/
set_option autoImplicit false

namespace OperationalNetwork.SharedSigns

/-- A generator has the opposite sign to a correlation kernel on the
subspace where the all-ones initial correlation vanishes. -/
def Negative (f : Vec) : Prop := ∀ v, total v = 0 → quadratic f v ≤ 0

theorem negative_iff (f : Vec) : Negative f ↔ ∀ a, a ≠ 0 → spectrum f a ≤ 0 := by
  constructor
  · intro h a ha
    have zero : ∀ i : Word, i ≠ 0 → total (sign i) = 0 := by decide
    have e := h (sign a) (zero a ha)
    rw [mode] at e
    omega
  · intro h v hv
    let f' : Vec := fun k => total f - 8 * f k
    have pos : Positive f' := by
      apply (positive_iff _).mpr
      intro a
      have e : spectrum f' a = total (sign a) * total f - 8 * spectrum f a := by
        simp only [spectrum, total, f', Int.mul_sub, Int.add_mul, Int.mul_add]
        have shift (x y : Int) : x * (8 * y) = 8 * (x * y) := Int.mul_left_comm _ _ _
        simp only [shift]
        omega
      rw [e]
      by_cases ha : a = 0
      · subst a
        have s0 : ∀ x, sign 0 x = 1 := by decide
        simp only [spectrum, total, s0, Int.one_mul]
        omega
      · have zero : ∀ i : Word, i ≠ 0 → total (sign i) = 0 := by decide
        rw [zero a ha]
        have := h a ha
        omega
    have e (x : Word) : (total fun y => f' (x ^^^ y) * v y) =
        -8 * (total fun y => f (x ^^^ y) * v y) := by
      have a : (total fun y => f' (x ^^^ y) * v y) =
        total f * total v - 8 * (total fun y => f (x ^^^ y) * v y) := by
        simp only [f', total, Int.sub_mul, Int.mul_assoc, Int.mul_add]
        omega
      rw [a, hv]
      omega
    have hv' := pos v
    have shift (x y : Int) : x * (-8 * y) = -8 * (x * y) := Int.mul_left_comm _ _ _
    unfold quadratic at *
    simp only [e, shift] at hv'
    have pull (z : Vec) : (total fun x => -8 * z x) = -8 * total z := by
      simp only [total, Int.mul_add]
    rw [pull] at hv'
    omega

def extend (s : FanoResponse.Vector) : Vec := Fin.cases 0 s

/-- D is the negative-sign incidence matrix. The inverse generator weight
is exactly −3 times the unnormalized Walsh coefficient in these units. -/
theorem bridge (s : FanoResponse.Vector) :
    ∀ a : Fin 7, FanoResponse.inverse s a = -3 * spectrum (extend s) a.succ := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [spectrum, total, sign, FanoResponse.inverse, FanoResponse.response,
    FanoResponse.total, Int.neg_mul, Int.one_mul]
  all_goals simp only [show extend s 0 = 0 from rfl, show extend s 1 = s 0 from rfl,
    show extend s 2 = s 1 from rfl, show extend s 3 = s 2 from rfl,
    show extend s 4 = s 3 from rfl, show extend s 5 = s 4 from rfl,
    show extend s 6 = s 5 from rfl, show extend s 7 = s 6 from rfl]
  all_goals repeat' apply And.intro
  all_goals omega

theorem generator_iff (s : FanoResponse.Vector) :
    Negative (extend s) ↔ ∀ a, 0 ≤ FanoResponse.inverse s a := by
  rw [negative_iff]
  constructor
  · intro h a
    rw [bridge]
    have := h a.succ (Fin.succ_ne_zero _)
    omega
  · intro h i
    refine Fin.cases ?_ ?_ i
    · exact fun e => False.elim (e rfl)
    · intro a _
      have e := h a
      rw [bridge] at e
      omega

theorem observed_iff (cal : FanoResponse.Calibration) (r : FanoResponse.Table) :
    (∃ g, (∀ ℓ, 0 ≤ g ℓ) ∧ FanoResponse.fits r g) ↔
    FanoResponse.consistent cal r ∧ Negative (extend (FanoResponse.sample cal r)) := by
  rw [generator_iff, FanoResponse.realizable_iff cal]

end OperationalNetwork.SharedSigns

namespace OperationalNetwork.SharedSigns
open FusionNoise

/-- Coefficients recorded in integer units (one = f 0). For this test the
Gram condition is needed only on eight chosen two-port marks at a time. -/
def GramTest {E : Type} (B : E → E → Int) (v : Ports Pairing.binary → E) : Prop :=
  ∀ (r : Word → Ports Pairing.binary) (z : Vec),
    0 ≤ total fun x => z x * total fun y => B (v (r x)) (v (r y)) * z y

def readings (f : Vec) (a b : Site Pairing.binary) : Int := f (a.val ^^^ b.val)

/-- No access to an eighth one-port basis state is used. -/
theorem forcedPositive {E : Type} {B : E → E → Int} {v : Ports Pairing.binary → E}
    {f : Vec} (obs : Compatible Pairing.binary (f 0) (readings f) B v)
    (sep : ∀ p q, B (v p) (v q) = f 0 → v p = v q)
    (gram : GramTest B v) : Positive f := by
  obtain ⟨w, hw⟩ := (binary_iff sep).mp obs
  obtain ⟨r, hr⟩ := realization Pairing.binary Pairing.binaryRoom
  have eq (x y : Word) : B (v (r x)) (v (r y)) = f (x ^^^ y) := by
    rw [hw.pullsBack, hw.pullsBack (r y), hr, hr]
    let p := r (x ^^^ y)
    have h : Pairing.binary.move x y = Pairing.binary.move p.1.val p.2.val :=
      (hr (x ^^^ y)).symm
    rw [hw.coefficient x y p.1 p.2 h]
    exact congrArg f h.symm
  intro z
  simpa only [eq, quadratic] using gram r z

/-- The same random sign is applied at both ports. The normalization of
each weight is 8·f(0), positive for a nonzero instrument. -/
def shared (w : Vec) (p q : Ports Pairing.binary) : Int :=
  total fun a => (sign a p.1.val * sign a p.2.val) *
    (sign a q.1.val * sign a q.2.val) * w a

theorem shared_formula (f : Vec) (p q : Ports Pairing.binary) :
    shared (spectrum f) p q = 8 * f (fuse Pairing.binary p ^^^ fuse Pairing.binary q) := by
  rw [← invert]
  unfold shared spectrum
  apply congrArg total
  funext a
  change _ = sign ((p.1.val ^^^ p.2.val) ^^^ (q.1.val ^^^ q.2.val)) a * _
  rw [symmetric ((p.1.val ^^^ p.2.val) ^^^ (q.1.val ^^^ q.2.val)) a, character, character, character]

theorem commonSigns (f : Vec) (h : Positive f) :
    (∀ a, 0 ≤ spectrum f a) ∧ total (spectrum f) = 8 * f 0 ∧
    Compatible Pairing.binary (8 * f 0) (fun a b => 8 * readings f a b)
      (shared (spectrum f)) id := by
  refine ⟨(positive_iff f).mp h, mass f, ?_, ?_⟩
  · intro p q same
    simp only [id, shared_formula, same]
    exact congrArg (fun k => 8 * f k) (Pairing.binary.self _)
  · intro a a' b
    simp only [id, shared_formula, readings]
    apply congrArg (fun k => 8 * f k)
    have h := Pairing.binary.triangle Pairing.binaryLaw a.val b.val a'.val
    rw [Pairing.binary.comm Pairing.binaryLaw b.val a'.val] at h
    exact h

theorem witnessImpossible {E : Type} {B : E → E → Int} {v : Ports Pairing.binary → E}
    (sep : ∀ p q, B (v p) (v q) = witness 0 → v p = v q)
    (gram : GramTest B v) :
    ¬ Compatible Pairing.binary (witness 0) (readings witness) B v :=
  fun h => witnessRejected (forcedPositive h sep gram)

end OperationalNetwork.SharedSigns

namespace OperationalNetwork.SharedSigns

/-- This is one and the same generator as the Gram construction, evaluated
at a single exact time in units with exp(−t/6) = 99/100. -/
theorem sameWitness : ∀ i j : FanoResponse.Label,
    witness (i.succ ^^^ j.succ) =
      99 ^ (FanoResponse.control i j).toNat * 100 ^ (24 - (FanoResponse.control i j).toNat) := by
  decide

/-- Even a simultaneous uncertainty of 1/500 on each normalized nonzero
coefficient cannot make the fourth mode nonnegative. The multiplier m
permits refining the denominator by any positive integral factor. -/
theorem robust (g : Vec) (m : Int) (hm : 0 < m) (unit : g 0 = m * witness 0)
    (error : ∀ x, x ≠ 0 → -g 0 ≤ 500 * (g x - m * witness x) ∧
      500 * (g x - m * witness x) ≤ g 0) : ¬ Positive g := by
  intro h
  have pos := (positive_iff g).mp h 4
  have e₁ := (error 1 (by decide)).2
  have e₂ := (error 2 (by decide)).2
  have e₃ := (error 3 (by decide)).2
  have e₄ := (error 4 (by decide)).1
  have e₅ := (error 5 (by decide)).1
  have e₆ := (error 6 (by decide)).1
  have e₇ := (error 7 (by decide)).1
  have margin : 500 * spectrum witness 4 + 7 * witness 0 < 0 := by decide
  have neg := Int.mul_neg_of_pos_of_neg hm margin
  simp +decide [spectrum, total, sign, Int.neg_mul, Int.one_mul, Int.mul_add,
    Int.mul_neg] at pos neg
  simp only [Int.mul_left_comm m 500, Int.mul_left_comm m 7] at neg
  omega

end OperationalNetwork.SharedSigns
