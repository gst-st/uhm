import ActicaReturnInvariant
import ActicaReturnLineage
import InquiryFixed
set_option autoImplicit false

/-! Register and self-contact realizations of repeated exposure.
The actor need not persist as a carrier. The receiver's response
is tested on the full probe panel, including on returning aliases. -/
namespace UHM.ActicaReturnSource
open MathFoundations.Autogeny.Autopoiema OperationalNetwork.Actica.Autonomy
open ContactTransport ActicaReturnControls OrbitImage EncounterRecurrence
open ActicaReturnLineage ActicaOrbit ContactScale SelfTrace

variable {X : Type} {L : X → X → X} {a b : X}

/-- The actor touches itself and the receiver in the same round. -/
def pulse (L : X → X → X) (p : X × X) : X × X := (L p.1 p.1, L p.1 p.2)

theorem freeRun (law : Law L) (i : Nat) (a b : X) :
    let v := Nat.repeat (pulse L) i (a,b)
    L v.1 = L a ∧ v.2 = run (L a) i b := by
  induction i with
  | zero => exact ⟨rfl,rfl⟩
  | succ i ih =>
    let v := Nat.repeat (pulse L) i (a,b)
    change L v.1 = L a ∧ v.2 = _ at ih
    change L (D L v.1) = L a ∧ L v.1 v.2 = _
    rw [law.stable,ih.1,ih.2,append]
    exact ⟨rfl,rfl⟩

variable [DecidableEq X] {xs : List X}

/-- Start the marker at the actor. The two auxiliary settings may
be chosen arbitrarily, since every pair has a predecessor. -/
def initial (ret : Repeats L) (a b z s : X) : State (record L) :=
  ⟨⟨z,s,a,a,b⟩,(invertible (ret z s)).2 (a,b)⟩

theorem forced (c : SelfReproCert (record L)) (v : State (record L)) :
    (update c v).val = present L v.val v.val.actor := by
  obtain ⟨h,e,_⟩ := executes c v
  change 2 ≤ (c.witnessRes v.val : Nat) at h
  change (if 2 ≤ (c.witnessRes v.val : Nat) then
    some (present L v.val v.val.actor) else none) = some (update c v).val at e
  rw [ite_eq_left h] at e
  exact (Option.some.inj e).symm

/-- The normal certified update reproduces the same contact history
as the free pair. No external phase or return time enters either. -/
theorem realized (law : Law L) (ret : Repeats L) (c : SelfReproCert (record L))
    (i : Nat) (a b z s : X) :
    let v := (Nat.repeat (update c) i (initial ret a b z s)).val
    v.actor = a ∧ (v.mark,v.probe) = Nat.repeat (pulse L) i (a,b) := by
  induction i with
  | zero => exact ⟨rfl,rfl⟩
  | succ i ih =>
    let v := Nat.repeat (update c) i (initial ret a b z s)
    let pair := Nat.repeat (pulse L) i (a,b)
    change v.val.actor = a ∧ (v.val.mark,v.val.probe) = pair at ih
    have stable : L pair.1 = L a := (freeRun law i a b).1
    change (update c v).val.actor = a ∧
      ((update c v).val.mark,(update c v).val.probe) = pulse L pair
    rw [forced]
    change v.val.actor = a ∧ (L v.val.actor v.val.mark,L v.val.actor v.val.probe) =
      (L pair.1 pair.1,L pair.1 pair.2)
    rw [ih.1,stable,← ih.2]
    exact ⟨rfl,rfl⟩

/-- A pulse gates reproduction solely by observable agreement. -/
theorem triggered (full : ∀ x, x ∈ xs) (law : Law L) (ret : Repeats L)
    (c : SelfReproCert (record L)) (i B : Nat) (a b z s : X) :
    let v := (Nat.repeat (update c) (i+1) (initial ret a b z s)).val
    (xs.all (fun x => decide (L v.probe x = L b x)) = matchAt xs L a b i) ∧
    (matchAt xs L a b i = true ↔ L v.probe = L b) ∧
    (if xs.all (fun x => decide (L v.probe x = L b x)) then List.range B else [0]) =
      slots xs L a b B i := by
  have e := congrArg Prod.snd (realized law ret c (i+1) a b z s).2
  have hit := e.trans (freeRun law (i+1) a b).2
  dsimp only at hit ⊢
  rw [hit]
  exact ⟨rfl,readback full,rfl⟩

/-- Find a first return by a finite scan. The bound uses recurrence
of the carrier, but the test may stop sooner at a response alias. -/
theorem existsFirst (full : ∀ x, x ∈ xs) (law : Law L) (a b : X) :
    ∃ p, First L a b p := by
  obtain ⟨k,back⟩ := periodic xs full (law.cancel a) b
  have hit := (readback (L := L) (a := a) (b := b) (i := k) full).mpr (congrArg L back)
  obtain ⟨le,found,minimal⟩ := OperationalNetwork.Inquiry.earliest hit
  exact ⟨_,Nat.succ_pos _,(readback full).mp found,by
    rintro (_|j) pos lt eq
    · exact Nat.lt_irrefl _ pos
    · have := minimal j (by omega) ((readback full).mpr eq)
      omega⟩

end UHM.ActicaReturnSource
