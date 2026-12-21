import ActicaBondMachine
import ActicaBondOrbit
import ActicaBondCapacity
set_option autoImplicit false

/-! The same charge, microscopic preparation, validity, organization
and actic axioms support several different laws. Existence of the
vertical act in A-8 does not fix the diagonal act at the anchor. -/
namespace UHM.BondOrigin

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace BondCell BondCapture

def Realized (f : Patch → Patch) (p : Patch) (inv : ∀ q, charge (f q) = charge q) :=
  let R := Rooted.rooted f p
  let M := Rooted.realization f charge
  let c := Rooted.certificate f charge inv
  SatAll13Act R ∧ SatA5_inj R ∧ (∀ a, R.IsAnchor a ↔ a = Loom.loc p) ∧
    ∀ n, (Nat.repeat (update c) n (⟨p,trivial⟩ : State M)).val = Nat.repeat f n p ∧
      Nat.repeat (fun a => R.act a a) n (Loom.loc p) = Loom.loc (Nat.repeat f n p)

theorem actual (f : Patch → Patch) (p : Patch) (inv : ∀ q, charge (f q) = charge q) :
    Realized f p inv := by
  have laws := Rooted.axioms f p
  exact ⟨laws.1,laws.2.1,laws.2.2,fun n =>
    ⟨(Rooted.same f p charge inv n).1,Rooted.iterate f p n⟩⟩

theorem separation (p : Patch) (h : charge p = 2) :
    Realized id p (fun _ => rfl) ∧ Realized forward p conserved ∧
    (∀ n, Nat.repeat (id : Patch → Patch) n p = p) ∧
    mode (forward p) ≠ mode p ∧ Nat.repeat forward 3 p = p ∧
    ReturnBridge.Continues turn revertTurn (mode p) ReturnBridge.ready := by
  refine ⟨actual _ _ _,actual _ _ _,?_,movement p h,rfl,branch p h⟩
  intro n
  induction n with
  | zero => rfl
  | succ n ih => exact ih

/-- In the actual FIFO source each completed contact has the same
reading as the raw exchange dynamics, including the seed reading. -/
theorem agreement (p : Patch) (n : Nat) :
    let s := mode p
    let F := ReturnQueue.step turn revertTurn
    let R := Rooted.rooted F [s]
    let M := Rooted.realization F ReturnBridge.ready
    let c := Rooted.certificate F ReturnBridge.ready (ReturnBridge.renewed turn revertTurn)
    let x := (Nat.repeat (update c) n (⟨[s],trivial⟩ : State M)).val
    SatAll13Act R ∧ SatA5_inj R ∧
    Nat.repeat (fun a => R.act a a) n (Loom.loc [s]) = Loom.loc x ∧
    x.headD s = mode (ReturnQueue.q forward backward p n) := by
  intro s F R M c x
  obtain ⟨a,b,_,u,v,_,_,_,out⟩ := ReturnBridge.actual turn revertTurn (mode p) n
  rw [projection]
  exact ⟨a,b,v.trans (congrArg Loom.loc u.symm),
    (congrArg (fun w : List CarrierContact.Cell => w.headD s) u).trans out⟩

end UHM.BondOrigin
