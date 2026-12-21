import ActicaMotionHorizon
import ActicaRooted
set_option autoImplicit false

/-! Both evolutions run from the same preparation with the same organization.
Only the feedback evolution is forced to meet the deadlines. The actic and
reproduction axioms by themselves admit stationary evolution too. -/
namespace UHM.MotionSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace BondTree SingleContact FlowSchedule MotionLaw

variable {A V : Type} [DecidableEq V]
    {vs : List V} (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    {F : A → Field V → Field V} (h : ∀ a, Laws (F a))
    {cs : List A} (full : ∀ a, a ∈ cs) (q : Field V → Bool)

abbrev charge (vs : List V) (x : Field V) := mass vs (fun _ => true) x

include nd all h in
theorem invariant (cs : List A) (x : Field V) :
    charge vs (MotionHorizon.feedback F cs q vs x) = charge vs x := by
  rw [MotionHorizon.choice F cs q vs all]
  rcases MotionPolicy.legal F cs q (2^vs.length) x with e | ⟨a,_,e⟩
  · rw [e]
  rw [e]
  exact conserved vs nd all _ (h a) x

variable [DecidableEq (Field V)]

include nd all h full in
theorem realization (x : Field V) (n : Nat) :
    let f := MotionHorizon.feedback F cs q vs
    let R := Rooted.rooted f x
    let M := Rooted.realization f (charge vs)
    let c := Rooted.certificate f (charge vs) (invariant nd all h q cs)
    let z := (Nat.repeat (update c) n (⟨x,trivial⟩ : State M)).val
    SatAll13Act R ∧ SatA5_inj R ∧
      Nat.repeat (fun a => R.act a a) n (Loom.loc x) = Loom.loc z ∧
      (q z = true ↔ ∃ y es, q y = true ∧ Links (Link F) es ∧
        Balances vs x y es ∧ es.length ≤ n) := by
  intro f R M c z
  have laws := Rooted.axioms f x
  have run := Rooted.same f x (charge vs) (invariant nd all h q cs) n
  refine ⟨laws.1,laws.2.1,run.2,?_⟩
  rw [show z = Nat.repeat f n x from run.1]
  rw [show f = MotionPolicy.policy F cs q (2^vs.length) from
    MotionHorizon.choice F cs q vs all]
  refine (MotionHorizon.universal vs all full n x).trans ?_
  constructor
  · rintro ⟨y,t,p⟩
    obtain ⟨es,r,b,l⟩ := (FlowSchedule.criterion nd all n).mp ((exact_budget all h x y n).mp t)
    exact ⟨y,es,p,r,b,l⟩
  rintro ⟨y,es,p,r,b,l⟩
  exact ⟨y,(exact_budget all h x y n).mpr
    ((FlowSchedule.criterion nd all n).mpr ⟨es,r,b,l⟩),p⟩

omit [DecidableEq V] in
theorem stationary (vs : List V) (x : Field V) (n : Nat) :
    let R := Rooted.rooted id x
    let M := Rooted.realization id (charge vs)
    let c := Rooted.certificate id (charge vs) (fun _ => rfl)
    SatAll13Act R ∧ SatA5_inj R ∧
      Nat.repeat (fun a => R.act a a) n (Loom.loc x) = Loom.loc x ∧
      (Nat.repeat (update c) n (⟨x,trivial⟩ : State M)).val = x := by
  have laws := Rooted.axioms id x
  have run := Rooted.same id x (charge vs) (fun _ => rfl) n
  have stay : Nat.repeat id n x = x := by
    clear run
    induction n with
    | zero => rfl
    | succ _ ih => exact ih
  exact ⟨laws.1,laws.2.1,run.2.trans (congrArg Loom.loc (run.1.trans stay)),run.1.trans stay⟩

end UHM.MotionSource
