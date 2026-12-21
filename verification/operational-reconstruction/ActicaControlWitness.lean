import ActicaJointActivation
import ActicaMotionSource
set_option autoImplicit false

/-! In square order the two autonomous laws both execute 1100 ↔ 0101.
Moving the control mark from the second to the third site preserves
both target bits and the charge. On 1010 only the fixed exchange fires. -/
namespace UHM.ControlWitness
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace BondTree SingleContact JointActivation MoveEffect
open ContactIndependence (Four square Preserves)
open MotionSource (charge)

private theorem cover (i : Four) : i ∈ square := by
  rcases i with ⟨_|_,_|_⟩ <;> decide

local instance : DecidableEq (Field Four) := fun x y =>
  decidable_of_iff (∀ i ∈ square, x i = y i)
    ⟨fun h => funext fun i => h i (cover i),by rintro rfl _ _; rfl⟩

def e : Edge Four := ((false,false),(false,true))
def f : Edge Four := ((true,false),(true,true))
def prepared : Field Four := fun i => !i.1
def probe : Field Four := fun i => !i.2
abbrev gated := control e f
abbrev plain := exchange (e.1,f.2)

private theorem separate : Separate e f := by unfold Separate; decide

private theorem first : Ready probe e := ⟨rfl,rfl⟩
private theorem second : Ready probe f := ⟨rfl,rfl⟩

theorem laws :
    Preserves square plain ∧ Laws plain ∧ Preserves square gated ∧
    (∀ z, gated (gated z) = z) ∧ OneLoss gated ∧ ¬ SingleContact.Monotone gated := by
  have h := (SingleContact.criterion square cover plain).mpr
    (.inr ⟨e.1,f.2,separate.2.1,rfl⟩)
  obtain ⟨a,b,c,_,_,_,_,d⟩ := triggered first second separate square (by decide) cover
  exact ⟨conserved square (by decide) cover plain h,h,a,b,c,d⟩

/-- Even restricting the comparison to charge two rules out every
rectangle-preserving explanation of the full response table. -/
theorem sector (F : Field Four → Field Four) (h : Linear F) :
    ¬ ∀ x, charge square x = 2 → F x = gated x := by
  intro agrees
  obtain ⟨_,_,_,a,b,c,d,_⟩ := triggered first second separate square (by decide) cover
  exact d ((agrees _ rfl).symm.trans (fourth h (probes separate probe)
    ((agrees _ rfl).trans a) ((agrees _ rfl).trans b) ((agrees _ rfl).trans c)))

def orbit (n : Nat) := Nat.repeat plain n prepared

private theorem high (n : Nat) : orbit n e.2 = true := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem agreement (n : Nat) : Nat.repeat gated n prepared = orbit n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change gated (Nat.repeat gated n prepared) = plain (orbit n)
    rw [ih]
    exact ite_eq_left (high n)

theorem motion (n : Nat) :
    charge square (orbit n) = 2 ∧ orbit (n+2) = orbit n ∧ orbit (n+1) ≠ orbit n := by
  refine ⟨?_,exchange_exchange _ _,?_⟩
  · induction n with
    | zero => rfl
    | succ n ih => exact (laws.1 (orbit n)).trans ih
  induction n with
  | zero => decide
  | succ n ih => exact fun eq => ih (eq.symm.trans (exchange_exchange _ (orbit n)))

theorem counterfactual :
    probe = exchange (e.2,f.1) prepared ∧ charge square probe = 2 ∧
    Ready prepared (e.1,f.2) ∧ Ready probe (e.1,f.2) ∧
    (∀ n, probe ≠ orbit n) ∧ gated probe = probe ∧ gated probe ≠ plain probe := by
  refine ⟨by decide,rfl,⟨rfl,rfl⟩,⟨rfl,rfl⟩,?_,rfl,by decide⟩
  intro n eq
  exact Bool.noConfusion ((congrFun eq e.2).trans (high n))

def Realized (F : Field Four → Field Four) (inv : Preserves square F) :=
  let R := Rooted.rooted F prepared
  let M := Rooted.realization F (charge square)
  let c := Rooted.certificate F (charge square) inv
  SatAll13Act R ∧ SatA5_inj R ∧ (∀ a, R.IsAnchor a ↔ a = Loom.loc prepared) ∧
    ∀ n, (Nat.repeat (update c) n (⟨prepared,trivial⟩ : State M)).val = orbit n ∧
      Nat.repeat (fun a => R.act a a) n (Loom.loc prepared) = Loom.loc (orbit n)

private theorem realizes (F : Field Four → Field Four) (inv : Preserves square F)
    (same : ∀ n, Nat.repeat F n prepared = orbit n) : Realized F inv := by
  obtain ⟨a,b,c⟩ := Rooted.axioms F prepared
  refine ⟨a,b,c,fun n => ?_⟩
  have run := Rooted.same F prepared (charge square) inv n
  have eq := run.1.trans (same n)
  exact ⟨eq,run.2.trans (congrArg Loom.loc eq)⟩

/-- Both certified production histories and both diagonal histories
agree forever. A diagonal test away from that orbit separates the acts. -/
theorem sources :
    let p := Loom.loc probe
    Realized plain laws.1 ∧ Realized gated laws.2.2.1 ∧
      (Rooted.rooted gated prepared).act p p ≠ (Rooted.rooted plain prepared).act p p := by
  intro p
  refine ⟨realizes _ _ (fun _ => rfl),realizes _ _ agreement,?_⟩
  unfold p
  rw [Rooted.closed,Rooted.closed]
  obtain ⟨_,_,_,_,_,_,different⟩ := counterfactual
  exact fun eq => different (Rooted.faithful _ _ eq)

end UHM.ControlWitness
