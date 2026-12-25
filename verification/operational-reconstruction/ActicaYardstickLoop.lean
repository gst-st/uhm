import ActicaYardstickPort
set_option autoImplicit false

/-! Each working step has a fresh blank and its own two-unit offer.
The initial reference comes from a paid direct write. A successful
working write retains the PRE-pulse input, not the constant payload.
The newborn may join on the next trial. The old phase is then tried
again. A failed reuse restarts from the surviving description. -/
namespace UHM.Yardstick
open OwnGoal NecessityBirth IndividuationBus FreeLaw

inductive State (C : Type) where
  | seed (x stock : Nat) (slot : Option Nat)
  | scan (x : Nat) (line : List Nat) (token : C) (z : Nat)
  | held (x : Nat) (line : List Nat) (token : C) (z child : Nat)
  | stopped
deriving Repr, DecidableEq

variable {C : Type} [DecidableEq C]

/-- Only the marker and the symbol choose whether to store the
candidate. A missing material carrier cannot be attached. -/
def record (enc : Bool → C) (x : Nat) (line : List Nat) (token : C)
    (z retry : Nat) (out : Option Slots) : State C :=
  if recognize token (enc out.isSome) then
    match out.bind Prod.snd with
    | some y => .held x line token z y
    | none => .stopped
  else .scan x line token retry

def action (m : Nat) (emit : Nat → Nat) (enc : Bool → C) (connect : Bool) :
    State C → State C → State C
  | .seed w _ _, .seed x stock slot =>
    let out := issue x stock slot w
    match witness enc out, out.bind Prod.snd with
    | some u, some y => .scan x [y,x] u y
    | _, _ => .stopped
  | .scan _ _ _ z, .scan x line token _ =>
    let a := cell m emit line
    record enc x line token z (pulse a z) (attempt a x z)
  | .held _ _ _ z _, .held x line token _ child =>
    let next := join connect child line
    record enc x next token z x (attempt (cell m emit next) x z)
  | _, _ => .stopped

def step (m : Nat) (emit : Nat → Nat) (enc : Bool → C) (connect : Bool)
    (s : State C) := action m emit enc connect s s

def execute (m : Nat) (emit : Nat → Nat) (enc : Bool → C) (connect : Bool)
    (s : State C) (n : Nat) :=
  iterate (fun y => (lift (action m emit enc connect)).act y y) (embed s) n

theorem applied (m : Nat) (emit : Nat → Nat) (enc : Bool → C) (connect : Bool) :
    Joint (lift (action m emit enc connect)) ∧ ∀ s n, execute m emit enc connect s n =
      embed (iterate (step m emit enc connect) s n) := by
  refine ⟨liftJoint _,fun s n => ?_⟩
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [execute,iterate]
    unfold execute at ih
    rw [ih]
    rfl

theorem boot (m : Nat) (emit : Nat → Nat) (enc : Bool → C) (connect : Bool)
    (x stock : Nat) (slot : Option Nat) :
    step m emit enc connect (.seed x stock slot) =
      if slot = none ∧ stock = 2 then .scan x [x,x] (enc true) x else .stopped := by
  change (match witness enc (opening x stock slot), (opening x stock slot).bind Prod.snd with
    | some u, some y => State.scan x [y,x] u y
    | _, _ => State.stopped) = _
  cases e : opening x stock slot with
  | none =>
    have missing : ¬ (slot = none ∧ stock = 2) := by
      rintro ⟨rfl,rfl⟩
      rw [opening,(accepted _ _ _ _ (filled x)).mpr ⟨rfl,rfl,rfl,rfl⟩] at e
      contradiction
    rw [ite_eq_right missing]
    rfl
  | some s =>
    obtain ⟨rfl,rfl,_,rfl⟩ := (accepted _ _ _ _ _).mp e
    rfl

theorem recordIff {enc : Bool → C} (sep : separates enc)
    (a : Cell) (x : Nat) (line : List Nat) (z retry : Nat) :
    record enc x line (enc true) z retry (attempt a x z) =
      if ready a x z then .held x line (enc true) z x else .scan x line (enc true) retry := by
  rw [receipt]
  have read := (reusable (enc true) enc).mpr ⟨rfl,sep⟩
  split <;> simp [record,read,filled]

end UHM.Yardstick
