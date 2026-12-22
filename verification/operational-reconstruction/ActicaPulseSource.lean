import ActicaRooted
import PulseMechanism
set_option autoImplicit false

/-! One table for the calibration actions and self-application. The
address of a preparation pulse is distinct from a production address.
All rows execute unconditional words of the very same repertoire.
The programming of the address is visible, including in the no-go result. -/
namespace UHM.ActicaPulseSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open InquirySource SelfTrace PulseOrigin PulseCube PulseMechanism
variable {X I : Type} {P : I → X → X} {s : X} (r : Routes P s)

def address (plan : X → List I) : Sum I X → List I
  | .inl i => [i]
  | .inr x => plan x

def table (P : I → X → X) (plan : X → List I) (u : Sum I X) : Sum I X → Sum I X
  | .inl i => .inl i
  | .inr x => .inr (run P x (address plan u))

/-- The diagonal is not constrained by the commuting translations in
the rows. The full target is paid for in the address map. -/
def program (C : X → X) (x : X) := r.back x ++ r.go (C x)

theorem diagonal (C : X → X) (x : X) :
    table P (program r C) (.inr x) (.inr x) = .inr (C x) := by
  change Sum.inr (run P x (r.back x ++ r.go (C x))) = (Sum.inr (C x) : Sum I X)
  rw [append,r.returns,r.arrives]

theorem reads (plan : X → List I) (i : I) (x : X) :
    table P plan (.inl i) (.inr x) = .inr (P i x) := rfl

variable [DecidableEq I] (B : Bench P s)

include B in
theorem rows (plan : X → List I) (a b : Sum I X) (x : Sum I X) :
    table P plan a (table P plan a x) = x ∧
    table P plan a (table P plan b x) = table P plan b (table P plan a x) := by
  cases x with
  | inl i => exact ⟨rfl,rfl⟩
  | inr x =>
    have commute (v w : List I) (y : X) :
        run P (run P y v) w = run P (run P y w) v := by
      induction v generalizing y with
      | nil => rfl
      | cons i v ih =>
        change run P (run P (P i y) v) w = run P (P i (run P y w)) v
        rw [ih,slide (B.free.commute i)]
    refine ⟨?_,congrArg Sum.inr (commute _ _ _)⟩
    have eq := cancels B.free (address plan a ++ address plan a)
      (fun i => by rw [List.count_append]; omega) x
    rw [append] at eq
    exact congrArg Sum.inr eq

omit [DecidableEq I] in
theorem fixes {C : X → X} (radial : Sphere P s C) : C s = s := by
  obtain ⟨w,e,l⟩ := (radial s 0).mpr ⟨[],rfl,Nat.le_refl _⟩
  rw [List.eq_nil_of_length_eq_zero (show w.length = 0 by omega)] at e
  exact e

omit [DecidableEq I] in
include B in
theorem fixedWord (w : List I) (radial : Sphere P s (fun x => run P x w)) :
    ∀ x, run P x w = x := by
  have stable := fixes radial
  have passive (v : List I) : run P (run P s v) w = run P s v := by
    have byWord (x : X) (u : run P x w = x) : run P (run P x v) w = run P x v := by
      induction v generalizing x with
      | nil => exact u
      | cons i v ih =>
        exact ih _ ((slide (B.free.commute i) w x).trans (congrArg (P i) u))
    exact byWord _ stable
  intro x
  simpa only [B.r.arrives] using passive (B.r.go x)

variable (C : X → X)

abbrev source := ActicaCountermodels.source (Loom.table (table P (program B.r C)))

abbrev machine : AutRealObj where
  S := X
  P := Sum I X
  R := Nat
  O := Nat
  ev u x := (Loom.eval (table P (program B.r C)) u (.inr x)).getRight?
  prod x u n := if n = 0 then none else
    (Loom.eval (table P (program B.r C)) u (.inr x)).getRight?
  desc := Sum.inr
  sem x := B.distance x s
  Valid _ := True
  Goal x := C x = x
  Admissible _ _ n := 0 < n
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := X
  obs := id
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

variable (radial : Sphere P s C)

def cert (radial : Sphere P s C) : SelfReproCert (machine B C) where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next x _ := ⟨C x,congrArg Sum.getRight? (diagonal B.r C x),trivial,B.radial radial x⟩

include radial in
theorem realize :
    SatAll13Act (source B C) ∧ SatA5_inj (source B C) ∧
    (∀ i x, (source B C).act (Loom.loc (.inl i)) (Loom.loc (.inr x)) =
      Loom.loc (.inr (P i x)) ∧ (machine B C).ev (.inl i) x = some (P i x)) ∧
    ∀ x n, (Nat.repeat (update (cert B C radial)) n ⟨x,trivial⟩).val = Nat.repeat C n x ∧
      Nat.repeat (fun z => (source B C).act z z) n (Loom.loc (.inr x)) =
        Loom.loc (.inr (Nat.repeat C n x)) := by
  have ok := Loom.complete (table P (program B.r C))
  refine ⟨ok.1,ok.2.1,fun _ _ => ⟨rfl,rfl⟩,?_⟩
  intro x n
  have step (z : State (machine B C)) :
      (update (cert B C radial) z).val = C z.val :=
    Option.some.inj ((executes (cert B C radial) z).2.1.symm.trans
      (congrArg Sum.getRight? (diagonal B.r C z.val)))
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    refine ⟨(step _).trans (congrArg C ih.1),?_⟩
    exact (congrArg (fun z => (source B C).act z z) ih.2).trans
      (congrArg Loom.loc (diagonal B.r C _))

/-- The mathematical levels of the actic source can still grow when
the designated material orbit admits no two distinguishable readings. -/
theorem silent :
    let P₀ := fun _ x : Unit => x
    let c := Rooted.certificate (id : Unit → Unit) id (fun _ => rfl)
    SatAll13Act (Rooted.rooted id ()) ∧ SatA5_inj (Rooted.rooted id ()) ∧
    (∀ n, (Nat.repeat (update c) n ⟨(),trivial⟩).val = ()) ∧
    (∀ n, Nat.repeat (fun z => (Rooted.rooted id ()).act z z) n (Loom.loc ()) = Loom.loc ()) ∧
    (∀ w : List Unit, run P₀ () w = ()) ∧ ¬∃ q : Unit → Bool, ∃ x y, q x ≠ q y := by
  refine ⟨(Rooted.axioms id ()).1,(Rooted.axioms id ()).2.1,fun _ => rfl,?_,fun _ => rfl,?_⟩
  · intro n
    exact (Rooted.iterate id () n).trans rfl
  · rintro ⟨q,x,y,bad⟩
    exact bad rfl

end UHM.ActicaPulseSource
