import ActicaReturnBudget
import ActicaIssuedContact
set_option autoImplicit false

/-! The response table is held fixed while varying the autonomous
waiting law. The actual withdrawal experiment changes the available
edges. No grant or statistical preparation is an axiom of Actica. -/
namespace UHM.ThermalSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact Vital Fluctuation ReturnBudget FibreCost

/-- If the certified calls are always privately available there is
no compulsory handoff. Availability is additional to certification. -/
theorem independent {A : AutRealObj} (C : SelfReproCert A)
    (G H : State A → State A → Prop)
    (privateCall : ∀ x y : State A, call C x = some y.val → G x y)
    (x : State A) : Lives G x ∧ Survives G H x := by
  have go (z : State A) : G z (update C z) := privateCall z _ (executes C z).2.1
  have live : Lives G x := ⟨fun k => Nat.repeat (update C) k x,rfl,fun _ => go _⟩
  exact ⟨live,(alternatives _ _).mpr (.inl live)⟩

variable {X O : Type} (xs : List X) (once : xs.Nodup) (full : ∀ x, x ∈ xs)
variable (G H : X → X → Prop) [DecidableRel G] [DecidableRel H]

/-- Test every initial failure state, not a convenient subset of them.
The offer can arrive at any completed step from 1 through n. -/
def Guarantee (f : X → X) (n : Nat) :=
  ∀ x, ¬ Survives G H x → Robust G H f x n

local notation "Q" => usable xs G H
include full

theorem operational (f : X → X) (n : Nat) : Guarantee G H f n ↔ Window Q f n := by
  have no (x) : ¬ Survives G H x ↔ Q x = false := by
    rw [← diagnose xs full G H]
    rw [Bool.not_eq_true]
  simp only [Guarantee,Robust,Window,no,diagnose xs full G H]

theorem reversal (p : Shuffle X) (n : Nat) :
    Guarantee G H p.run n ↔ Guarantee G H p.undo n := by
  rw [operational xs full,operational xs full]
  exact symmetric

include once in
theorem criterion [DecidableEq X] (n : Nat) :
    (∃ p : Shuffle X, Guarantee G H p.run n) ↔
      volume xs Q false * n ≤ volume xs Q true := by
  simp only [operational xs full]
  exact capacity once full

include once in
theorem lastStep {p : Shuffle X} {n : Nat} (h : Guarantee G H p.run n)
    (tight : volume xs Q false * n = volume xs Q true) (x : X) (pre : ¬ Survives G H x) :
    ¬ Survives G H (Nat.repeat p.run (n+1) x) := by
  rw [← diagnose xs full G H,Bool.not_eq_true] at pre ⊢
  exact saturated once full ((operational xs full G H _ _).mp h) tight x pre

include once in
theorem finiteLimit (p : Shuffle X) (x : X) (pre : ¬ Survives G H x) :
    ¬ Guarantee G H p.run xs.length := by
  intro h
  have ratio := preparation once full ((operational xs full G H _ _).mp h)
  have a : Q x = false := (Bool.not_eq_true (Q x)).mp (fun e => pre ((diagnose xs full _ _ _).mp e))
  have pos : 0 < volume xs Q false :=
    List.length_pos_of_mem (List.mem_filter.mpr ⟨full x,decide_eq_true a⟩)
  have enough := Nat.le_mul_of_pos_left (xs.length+1) pos
  omega

variable [DecidableEq X]
include once in
/-- The *same* executed calls establish the capability and the
multiplicity bound. The withdrawal graph is tested at the actual
reached state. The implication still applies in the presence of
refusals, without counting them as physical updates. -/
theorem issued {p : Shuffle X} {n : Nat} (h : Guarantee G H p.run n)
    (tag : X → O) (inv : ∀ x, tag (p.run x) = tag x)
    (x : X) (pre : ¬ Survives G H x) (r : Nat → Nat) (t : Nat)
    (pos : 0 < paid r t) (le : paid r t ≤ n) :
    let R := Rooted.rooted p.run x
    let A := Rooted.realization p.run tag
    let C := Rooted.certificate p.run tag inv
    let s := trace p.run tag x r t
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc x) ∧
    (Nat.repeat (update C) (paid r t) (⟨x,trivial⟩ : State A)).val = s ∧
    Nat.repeat (fun b => R.act b b) (paid r t) (Loom.loc x) = Loom.loc s ∧
    A.sem s = A.sem x ∧ Survives G H s ∧
    (¬ Lives G s → Rescue G H s) ∧
    volume xs Q (Q x) * n ≤ volume xs Q (Q s) := by
  obtain ⟨laws,names,anchor,prod,act,sem⟩ := bridge p.run tag x r inv t
  have live : Survives G H (trace p.run tag x r t) := by
    rw [count]
    exact h x pre _ pos le
  refine ⟨laws,names,anchor,prod,act,sem,live,
    fun no => ((alternatives G H).mp live).resolve_left no,?_⟩
  have before := (Bool.not_eq_true (Q x)).mp (fun e => pre ((diagnose xs full G H x).mp e))
  have after := (diagnose xs full G H _).mpr live
  rw [before,after]
  exact bound once full ((operational xs full G H _ _).mp h)

end UHM.ThermalSource
