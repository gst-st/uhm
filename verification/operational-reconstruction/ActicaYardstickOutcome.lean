import ActicaYardstickPeriod
set_option autoImplicit false

/-! A second use of a certified trace, on a fresh offer. The test
rig fixes the preparation length. Neither the pending child nor the
clock appears in the correction rule. A missing calibration is
distinguished from refusal of a tested offer. -/
namespace UHM.Yardstick
open IndividuationBus OwnGoal FreeLaw

variable {C : Type} [DecidableEq C]

def service (m : Nat) (emit : Nat → Nat) (z n : Nat) :
    Nat × Option (State C) → Option Bool
  | (0,some (.held x line _ mark _)) =>
    some (useTrace (cell m emit line) x mark z n).isSome
  | _ => none

def answered (m x : Nat) (emit : Nat → Nat) (enc : Bool → C) (i z n : Nat) :=
  service m emit z n
    (execute m emit enc true (.seed x 2 none) (time m x emit true i)) = some true

theorem actual (m x : Nat) (hx : x < m) (emit : Nat → Nat) {enc : Bool → C}
    (sep : separates enc) (i z n : Nat) (hz : z < m) :
    answered m x emit enc i z n ↔ budgets (group ⟨m,emit x⟩ (i+2)) x z n := by
  rw [answered,(emergence m x hx emit sep true).2.2]
  let a := cell m emit (lineAt x true i)
  change some (useTrace a x (back a x) z n).isSome = some true ↔ _
  rw [Option.some.injEq,useIff a x z n hx hz]
  unfold a
  rw [(bodies m x emit i).1]
  rfl

/-- Bring the preparation experiment back to the future question.
The equivalence requires the earlier contact pressure, not an
external score for a copy or a constant survival preference. -/
theorem contact (m x : Nat) (hx : x < m) (emit : Nat → Nat) {enc : Bool → C}
    (sep : separates enc) (i z n : Nat) (hz : z < m)
    (tests : List Motive.Event) (h : Motive.pressure tests) :
    answered m x emit enc i z n ↔
      Motive.possibleReply tests (group ⟨m,emit x⟩ (i+2)) x z n := by
  rw [actual m x hx emit sep i z n hz,Motive.reduced _ h]

def ranks (m x : Nat) (emit : Nat → Nat) (enc : Bool → C) (i u v : Nat) :=
  ∀ n, answered m x emit enc i v n → answered m x emit enc i u n

theorem evaluated (m x : Nat) (hx : x < m) (emit : Nat → Nat) {enc : Bool → C}
    (sep : separates enc) (i u v : Nat) (hu : u < m) (hv : v < m) :
    ranks m x emit enc i u v ↔ dominates (group ⟨m,emit x⟩ (i+2)) x u v := by
  simp only [ranks,dominates,actual m x hx emit sep i u _ hu,actual m x hx emit sep i v _ hv]

/-- The complete ordering repeats at an exactly identified period in
certifications on one self-applied trajectory. No direct access to
the trace or a chosen diagnostic phase is needed in the comparison. -/
theorem returnLaw (m x : Nat) (hx : x < m) (emit : Nat → Nat) {enc : Bool → C}
    (sep : separates enc) (i d : Nat) :
    (∀ u v, u < m → v < m →
      (ranks m x emit enc (i+d) u v ↔ ranks m x emit enc i u v)) ↔
      span ⟨m,emit x⟩ ∣ d := by
  rw [← fullOrder ⟨m,emit x⟩ (i+2) d x hx,show i+2+d = i+d+2 from Nat.add_right_comm i 2 d]
  constructor
  · intro h u v hu hv
    rw [← evaluated m x hx emit sep (i+d) u v hu hv,← evaluated m x hx emit sep i u v hu hv]
    exact h u v hu hv
  intro h u v hu hv
  rw [evaluated m x hx emit sep (i+d) u v hu hv,evaluated m x hx emit sep i u v hu hv]
  exact h u v hu hv

end UHM.Yardstick
