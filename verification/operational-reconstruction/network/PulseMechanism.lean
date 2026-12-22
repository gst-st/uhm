import PulseCube
import PulseSwitch
set_option autoImplicit false

/-! Transport the tests from raw actions. The cost used here counts
preparation pulses only. It is not an energy or a time coordinate. -/
namespace UHM.PulseMechanism
open PulseOrigin PulseCube PulseMetric
variable {X I : Type} [DecidableEq I] {P : I → X → X} {s : X}

structure Bench (P : I → X → X) (s : X) where
  r : Routes P s
  free : Free P s
  sites : List I
  full : ∀ i, i ∈ sites
  nd : sites.Nodup

def Within (P : I → X → X) (x y : X) (n : Nat) :=
  ∃ w : List I, run P x w = y ∧ w.length ≤ n

def Sphere (P : I → X → X) (s : X) (C : X → X) :=
  ∀ x n, Within P (C x) s n ↔ Within P x s n

namespace Bench
variable (B : Bench P s)
def state := bits B.r
def load (z : I → Bool) := run P s (B.sites.filter z)
def distance (x y : X) := dist B.sites (B.state x) (B.state y)
def action (C : X → X) (z : I → Bool) := B.state (C (B.load z))

theorem chart : Chart P s B.state := recover B.r B.free

theorem readBack (z : I → Bool) : B.state (B.load z) = z := by
  rw [load,B.chart.word,B.chart.anchor]
  funext i
  rw [walk_nodup _ (List.Pairwise.filter z B.nd)]
  simp [zero,B.full]

theorem rebuild (x : X) : B.load (B.state x) = x := B.chart.separates (B.readBack _)

theorem cost (x y : X) (n : Nat) :
    Within P x y n ↔ B.distance x y ≤ n := by
  constructor
  · rintro ⟨w,rfl,small⟩
    rw [distance,B.chart.word]
    exact Nat.le_trans (lower _ B.full B.nd _ _) small
  · intro le
    obtain ⟨w,hit,size⟩ := upper _ B.full B.nd (B.state x) (B.state y)
    exact ⟨w,B.chart.separates ((B.chart.word _ _).trans hit),Nat.le_trans (Nat.le_of_eq size) le⟩

variable {C : X → X} {i j : I}

/-- The step does not change the least number of pulses needed to reach
the reference state. No marked-particle inventory is an input. -/
theorem radial (keep : Sphere P s C) (x : X) :
    B.distance (C x) s = B.distance x s := by
  have e (n : Nat) := keep x n
  simp only [B.cost] at e
  exact Nat.le_antisymm ((e _).mpr (Nat.le_refl _)) ((e _).mp (Nat.le_refl _))

def OutsideFixed (C : X → X) (i j : I) :=
  ∀ x k, k ≠ i → k ≠ j → B.state (C x) k = B.state x k

theorem laws (ij : i ≠ j) (onlyPair : B.OutsideFixed C i j) (keep : Sphere P s C)
    (inj : Function.Injective C) : PulseContact.Laws (B.action C) i j := by
  have away (z : I → Bool) (k : I) (u : k ≠ i) (v : k ≠ j) : B.action C z k = z k :=
    (onlyPair _ _ u v).trans (congrFun (B.readBack z) k)
  refine ⟨ij,away,?_,?_⟩
  · intro z
    apply pair B.sites B.full B.nd ij (away z)
    have eq := B.radial keep (B.load z)
    rw [distance,distance,B.chart.anchor,B.readBack] at eq
    exact eq
  · intro x y eq
    exact (B.readBack x).symm.trans
      ((congrArg B.state (inj (B.chart.separates eq))).trans (B.readBack y))

theorem actual (C : X → X) (x : X) : B.action C (B.state x) = B.state (C x) := by
  rw [action,B.rebuild]

/-- The selector is recovered even for equal payloads by an independent
preparation on the same background. -/
theorem contact (h : PulseContact.Laws (B.action C) i j) (x : X) :
    C x ≠ x ↔ B.state x i ≠ B.state x j ∧
      B.state (C (B.load (PulseContact.probe i j (B.state x)))) j = true := by
  have e := PulseContact.active_iff h (B.state x)
  rw [B.actual,ne_eq,B.chart.separates.eq_iff] at e
  exact e

theorem control (h : PulseContact.Laws (B.action C) i j) (k : I)
    (ki : k ≠ i) (kj : k ≠ j) :
    (∃ z on, PulseContact.Controlled (B.action C) i j k z on) ↔
      ∃ x, C (P k x) ≠ P k (C x) := by
  have trace (x : X) :
      B.action C (PulseContact.flip k (B.state x)) ≠
        PulseContact.flip k (B.action C (B.state x)) ↔ C (P k x) ≠ P k (C x) := by
    change B.action C (PulseMetric.flip k (B.state x)) ≠
      PulseMetric.flip k (B.action C (B.state x)) ↔ _
    rw [← B.chart.step,B.actual,B.actual,← B.chart.step,ne_eq,B.chart.separates.eq_iff]
  rw [PulseContact.control_iff_noncommutes h ki kj]
  constructor
  · rintro ⟨z,d⟩
    exact ⟨B.load z,(trace _).mp (by rw [B.readBack]; exact d)⟩
  · rintro ⟨x,d⟩
    exact ⟨_,(trace x).mpr d⟩

/-- Both distances refer to the original transition system. -/
theorem switchTest (h : PulseContact.Laws (B.action C) i j) :
    (∃ k, k ≠ i ∧ k ≠ j ∧ ∃ x, C (P k x) ≠ P k (C x)) ↔
    ∃ x y, B.distance x y = 1 ∧ B.distance (C x) (C y) = 3 := by
  constructor
  · rintro ⟨k,a,b,d⟩
    obtain ⟨z,w,l,m⟩ := PulseSwitch.three _ B.full B.nd h
      ⟨k,a,b,(B.control h k a b).mpr d⟩
    exact ⟨B.load z,B.load w,by rw [distance,B.readBack,B.readBack]; exact l,m⟩
  · rintro ⟨x,y,l,m⟩
    have gain : PulseSwitch.Gain B.sites (B.action C) :=
      ⟨B.state x,B.state y,l,by rw [B.actual,B.actual]; exact m⟩
    obtain ⟨k,a,b,d⟩ := (PulseSwitch.gain_iff _ B.full B.nd h).mp gain
    exact ⟨k,a,b,(B.control h k a b).mp d⟩

end Bench
end UHM.PulseMechanism
