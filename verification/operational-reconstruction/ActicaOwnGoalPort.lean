import ActicaIndividuationBus
import ActicaNecessityBirth
set_option autoImplicit false

/-! The word on the production port is a reading, not a new target.
The same inherited organization checks it, before or after a pulse.
The blank and payment are separate from those used at the first birth. -/
namespace UHM.OwnGoal
open NecessityBirth IndividuationBus
open MathFoundations.Autogeny.Autopoiema

def issue (x r : Nat) (slot : Option Nat) (word : Nat) :=
  device.prodStep (some x,slot) (some word) r

theorem accepted (x r : Nat) (slot : Option Nat) (word : Nat) (t : Slots) :
    issue x r slot word = some t ↔
      slot = none ∧ r = 2 ∧ word = x ∧ t = filled x := by
  rw [issue,production]
  constructor
  · rintro ⟨v,h,a,b,c⟩
    cases h
    exact ⟨rfl,b,Option.some.inj a,c⟩
  rintro ⟨rfl,rfl,h,rfl⟩
  subst word
  exact ⟨x,rfl,rfl,rfl,rfl⟩

theorem openPort (x r : Nat) (slot : Option Nat) (word : Nat) :
    (issue x r slot word).isSome = true ↔
      slot = none ∧ r = 2 ∧ word = x := by
  rw [Option.isSome_iff_exists]
  exact ⟨fun ⟨t,h⟩ => let ⟨a,b,c,_⟩ := (accepted _ _ _ _ _).mp h; ⟨a,b,c⟩,
    fun ⟨a,b,c⟩ => ⟨filled x,(accepted _ _ _ _ _).mpr ⟨a,b,c,rfl⟩⟩⟩

/-- A productive proposal actually runs the inherited program, with its
original balance and birth certificate. No predicate on the step count. -/
theorem genuine (x r : Nat) (slot : Option Nat) (word : Nat)
    (h : (issue x r slot word).isSome = true) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (some x,slot) r ∧
    some word = device.desc (some x,slot) ∧
    issue x r slot word = some (filled x) := by
  obtain ⟨rfl,rfl,rfl⟩ := (openPort x r slot word).mp h
  exact ⟨birth _,rfl,(accepted _ _ _ _ _).mpr ⟨rfl,rfl,rfl,rfl⟩⟩

def pulse (a : Cell) (z : Nat) := response a z 1

/-- The single tick required to write is a wiring hypothesis. Readiness
can be checked locally by preview, with no material spent on previews. -/
abbrev ready (a : Cell) (x z : Nat) :=
  (issue x 2 none (pulse a z)).isSome = true

theorem writes (a : Cell) (x z : Nat) : ready a x z ↔ pulse a z = x := by
  rw [ready,openPort]
  exact ⟨fun h => h.2.2,fun h => ⟨rfl,rfl,h⟩⟩

/-- Bypass the writing tick while keeping all possible preparations.
The resulting immediate goal is identical on both ports. -/
theorem direct (x z : Nat) : (issue x 2 none z).isSome = true ↔ z = x := by
  rw [openPort]
  exact ⟨fun h => h.2.2,fun h => ⟨rfl,rfl,h⟩⟩

end UHM.OwnGoal
