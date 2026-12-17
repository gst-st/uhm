import ActicaHorizon
import ActicaProduction
set_option autoImplicit false

/-! One source, one instrument and one intrinsic grade. Self-contact
and the bottom command are both genuine evaluations on the source. -/
namespace UHM.WaitingTrial
open MathFoundations.Metatheory
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry
open Threshold Point
open Waiting
open Occurrence (Complete)
open UHM.Waiting
open FirstSource
open ActicaProduction (organization)

def sensor (b i : Nat) : Bool := decide (b < i)

theorem readout (b i : Nat) :
    Iteration.refusal (↑b+1) (cell i) = sensor b i := by
  apply Bool.eq_iff_iff.mpr
  rw [Iteration.reached]
  simp only [sensor,decide_eq_true_eq]
  exact Int.add_one_le_iff.trans Int.ofNat_lt

abbrev env (b : Nat) : ActEnv.{0} where
  State := Nat
  initState := 0
  Step := Nat.le
  step_refl := Nat.le_refl
  step_trans := Nat.le_trans
  pres := {
    Obs := Bool
    initObs := false
    Entails := fun i j => i = true → j = true
    entails_refl _ h := h
    entails_trans p q h := q (p h) }
  observe := sensor b
  obs_init := by simp [sensor]
  obs_step := by
    intro x y h t
    simp only [sensor,decide_eq_true_eq] at t ⊢
    exact Nat.lt_of_lt_of_le t h

def go (i j : Nat) := j = i+1
def pause (i j : Nat) := i = j ∨ go i j

theorem walk (b : Nat) : Presents (env b) go := by
  intro x y
  change Path go x y ↔ x ≤ y
  constructor
  · intro p
    induction p with
    | nil => exact Nat.le_refl _
    | cons e _ ih =>
      unfold go at e
      exact Nat.le_trans (e ▸ Nat.le_succ _) ih
  intro le
  induction le with
  | refl => exact .nil
  | step _ ih => exact ih.cat (.single rfl)

theorem follow : Tails go := tails_of_next Nat.succ (fun _ => .inl rfl)

theorem trajectory {f : Nat → Nat} (h : Complete go 0 f) (n : Nat) : f n = n := by
  induction n with
  | zero => exact h.1
  | succ n ih =>
    rcases h.2 n with e | ⟨dead,_⟩
    · exact e.trans (congrArg Nat.succ ih)
    exact False.elim (dead _ rfl)

theorem timing (b n : Nat) : Deadline go (sensor b) 0 n ↔ b < n := by
  constructor
  · intro d
    obtain ⟨i,le,h⟩ := d id ⟨rfl,fun _ => .inl rfl⟩
    simp [sensor] at h
    exact Nat.lt_of_lt_of_le h le
  · intro le f h
    exact ⟨b+1,le,by rw [trajectory h]; simp [sensor]⟩

theorem convex (b : Nat) : Convex (env b) := by
  apply convex_of_separated
  intro u v
  change (u = true → v = true) → (v = true → u = true) → u = v
  cases u <;> cases v <;> simp

theorem cost (b n : Nat) : ActCostGrade n (env b) ↔ b ≤ n := by
  have spec := sharp (n := n) (walk b) follow (convex b)
  have enough := (sharp (n := b) (walk b) follow (convex b)).mp
    ((timing b _).mpr (Nat.lt_succ_self _))
  exact ⟨fun h => Nat.le_of_lt_succ ((timing b _).mp (spec.mpr ⟨h,enough.2⟩)),
    fun le => (spec.mp ((timing b _).mpr (Nat.lt_succ_of_le le))).1⟩

/-- Admitting extra forward jumps cannot increase this deadline.
A loop anywhere before detection defeats even unbounded liveness. -/
theorem exact (b : Nat) {G : Nat → Nat → Prop} (p : Presents (env b) G)
    (tails : Tails G) :
    Eventually G (sensor b) 0 ↔ ∀ i, i ≤ b → ¬ G i i := by
  have enough := (sharp (n := b) (walk b) follow (convex b)).mp
    ((timing b _).mpr (Nat.lt_succ_self _))
  have zone (i : Nat) : Zone (env b) i ↔ i ≤ b := by
    change (0 ≤ i ∧ sensor b 0 = sensor b i) ↔ _
    simp [sensor]
  rw [eventually_iff p tails (convex b) enough.1]
  exact ⟨fun h i le => h.2.2 i ((zone i).mpr le),
    fun none => ⟨enough.2.1,enough.2.2.1,fun i z => none i ((zone i).mp z)⟩⟩

def address : Option Nat → Point
  | none => low
  | some j => cell j

def applyTo : Option Nat → Nat → Nat
  | none, i => i
  | some j, i => if i ≤ j then i+1 else i

theorem physical (p : Option Nat) (i : Nat) :
    (model 1).act (address p) (cell i) = cell (applyTo p i) := by
  change law 1 _ _ = _
  cases p with
  | none => rfl
  | some j =>
    simp only [law,address,shift,applyAt,applyTo]
    split <;> split <;> simp_all <;> omega

abbrev machine (b : Nat) : AutRealObj :=
  AutRealObj.ofActEnv Nat (Option Nat) Nat Point Bool
    (fun p i => some (applyTo p i))
    (fun i p r => if r = 0 then none else some (applyTo p i))
    some (fun i => organization (cell i)) (fun _ => True) (fun i => sensor b i = true)
    (fun _ _ r => 0 < r) (fun _ _ _ => 1) (fun _ _ _ => 1) (sensor b) .linAct (env b)

def cert (b : Nat) : SelfReproCert (machine b) where
  witnessRes _ := (1 : Nat)
  admissible _ _ := Nat.zero_lt_succ 0
  defined_next i _ := ⟨applyTo (some i) i,rfl,trivial,rfl⟩

theorem ports (b i : Nat) (p : Option Nat) :
    (machine b).ev p i = some (applyTo p i) ∧
    (machine b).prod i p (1 : Nat) = some (applyTo p i) ∧
    (machine b).prod i p (0 : Nat) = none ∧
    (machine b).obs i = Iteration.refusal (↑b+1) (cell i) ∧
    (model 1).act (address p) (cell i) = cell (applyTo p i) :=
  ⟨rfl,rfl,rfl,(readout b i).symm,physical p i⟩

theorem selections (b i j : Nat) :
    (go i j ↔ (machine b).prod i ((machine b).desc i) ((cert b).witnessRes i) = some j) ∧
    (pause i j ↔ ∃ p, (machine b).prod i p (1 : Nat) = some j) := by
  have self : applyTo (some i) i = i+1 := by simp [applyTo]
  constructor
  · change j = i+1 ↔ some (applyTo (some i) i) = some j
    rw [self,Option.some.injEq,eq_comm]
  constructor
  · rintro (rfl|e)
    · exact ⟨none,rfl⟩
    · exact ⟨some i,congrArg some (self.trans e.symm)⟩
  rintro ⟨p,eq⟩
  have h : applyTo p i = j := Option.some.inj eq
  rw [← h]
  cases p with
  | none => exact .inl rfl
  | some k =>
    simp only [applyTo]
    split
    · exact .inr rfl
    exact .inl rfl

theorem paired (b : Nat) :
    SatAll13Act (model 1) ∧ Nonempty (SelfReproCert (machine b)) ∧
    (∀ n, (machine b).grade n ↔ b ≤ n) ∧
    Presents (env b) go ∧ Presents (env b) pause ∧
    Deadline go (sensor b) 0 (b+1) ∧ ¬ Eventually pause (sensor b) 0 := by
  refine ⟨FirstSource.all 1,⟨cert b⟩,cost b,walk b,same_presentation (walk b),
    (timing b _).mpr (Nat.lt_succ_self _),?_⟩
  intro hit
  obtain ⟨_,ne⟩ := hit (fun _ => 0) ⟨rfl,fun _ => .inl (.inl rfl)⟩
  exact ne rfl

end UHM.WaitingTrial
