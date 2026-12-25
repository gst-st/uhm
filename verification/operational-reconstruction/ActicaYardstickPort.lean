import ActicaOwnGoalPort
set_option autoImplicit false

/-! A physical receipt and a presentation of it to a reader.
A calibrated readout may be recoded. The reader sees neither x nor
a correctness bit. A failed opening leaves no reference. -/
namespace UHM.Yardstick
open OwnGoal NecessityBirth IndividuationBus
open MathFoundations.Autogeny.Autopoiema

variable {C : Type}

def separates (code : Bool → C) := code false ≠ code true

def opening (x r : Nat) (slot : Option Nat) := issue x r slot x

def witness (code : Bool → C) (t : Option Slots) : Option C :=
  t.map fun _ => code t.isSome

theorem sample (code : Bool → C) (x r : Nat) (slot : Option Nat) (u : C) :
    witness code (opening x r slot) = some u ↔
      slot = none ∧ r = 2 ∧ u = code true := by
  cases h : opening x r slot with
  | none =>
    have missing : ¬ (slot = none ∧ r = 2) := by
      rintro ⟨rfl,rfl⟩
      rw [opening,(accepted _ _ _ _ (filled x)).mpr ⟨rfl,rfl,rfl,rfl⟩] at h
      contradiction
    exact iff_of_false (fun eq => by contradiction) (fun g => missing ⟨g.1,g.2.1⟩)
  | some t =>
    obtain ⟨rfl,rfl,_,rfl⟩ := (accepted _ _ _ _ _).mp h
    change some (code true) = some u ↔ _
    simp [eq_comm]

def recognize [DecidableEq C] (token : C) (signal : C) := decide (signal = token)

theorem anchored [DecidableEq C] {code : Bool → C} (sep : separates code)
    {x r : Nat} {slot : Option Nat} {u : C}
    (h : witness code (opening x r slot) = some u) (b : Bool) :
    recognize u (code b) = b := by
  rw [((sample _ _ _ _ _).mp h).2.2]
  unfold separates at sep
  cases b <;> simp [recognize,sep]

/-- A lone reading with an unknown assignment cannot orient the channels. -/
theorem unlabelled (code : Bool → C) (sep : separates code) :
    ¬ ∃ read : C → Bool, ∀ enc : Bool → C, separates enc → ∀ b, read (enc b) = b := by
  rintro ⟨read,h⟩
  exact Bool.false_ne_true ((h code sep false).symm.trans
    (h (fun b => code (!b)) (Ne.symm sep) true))

/-- If both old and new outcomes must be recognized, the old token
is still valid precisely when it agrees with the new positive symbol. -/
theorem reusable [DecidableEq C] (u : C) (enc : Bool → C) :
    (∀ b, recognize u (enc b) = b) ↔ u = enc true ∧ separates enc := by
  constructor
  · intro ok
    have p := of_decide_eq_true (ok true)
    exact ⟨p.symm,fun e => Bool.false_ne_true
      ((ok false).symm.trans ((congrArg (recognize u) e).trans (ok true)))⟩
  rintro ⟨rfl,sep⟩ b
  unfold separates at sep
  cases b <;> simp [recognize,sep]

/-- Physical coupling law. The same carrier program contributes its
own emission once. The two wirings differ only in whether the newborn
also receives the next broadcast. -/
def cell (m : Nat) (emit : Nat → Nat) (line : List Nat) : Cell :=
  ⟨m,(line.map emit).sum⟩

def join (connect : Bool) (child : Nat) (line : List Nat) :=
  if connect then child::line else line

def attempt (a : Cell) (x z : Nat) := issue x 2 none (pulse a z)

theorem paid (a : Cell) (x z : Nat) (t : Slots) (h : attempt a x z = some t) :
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    t = filled x ∧ pulse a z = x := by
  have h' := (accepted _ _ _ _ _).mp h
  exact ⟨birth _,h'.2.2.2,h'.2.2.1⟩

theorem receipt (a : Cell) (x z : Nat) :
    attempt a x z = if ready a x z then some (filled x) else none := by
  split
  · rename_i ok
    exact (genuine _ _ _ _ ok).2.2
  rename_i bad
  cases h : attempt a x z with
  | none => rfl
  | some t =>
    exact False.elim (bad ((writes _ _ _).mpr (paid _ _ _ _ h).2.2))

end UHM.Yardstick
