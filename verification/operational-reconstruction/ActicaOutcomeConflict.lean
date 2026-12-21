import ActicaRooted
set_option autoImplicit false

/-! Separate the evaluations in EndCat from the commands supplied by
objects through ρ. No reset, comparison oracle or choice of a schedule
is part of the axioms. -/
namespace UHM.OutcomeConflict
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13

variable {S : Actica13Sig}

/-- A proposition about the result. Deciding it on every object would
require further information about the source. -/
def hit (S : Actica13Sig) (x y : S.C.Obj) := S.ρ y = S.ρ x

theorem evaluation (idle : SatA2 S) (motion : SatA6 S) :
    ∃ (A : S.EndCat.Obj) (x : S.C.Obj), S.IsA A ∧
      (∀ y, (S.eval S.idEnd).obj y = y) ∧
      ¬ ObjEquiv S.EndCat (S.ρ ((S.eval A).obj x)) (S.ρ x) := by
  obtain ⟨A,active,x,ne⟩ := motion
  exact ⟨A,x,active,idle.1,ne⟩

theorem separates (sat : SatAll13Act S) :
    ∃ (A : S.EndCat.Obj) (x : S.C.Obj), S.IsA A ∧
      (∀ y, (S.eval S.idEnd).obj y = y) ∧ ¬ hit S x ((S.eval A).obj x) := by
  obtain ⟨_,_,idle,_,_,_,motion,_⟩ := sat
  obtain ⟨A,x,active,rest,ne⟩ := evaluation idle motion
  refine ⟨A,x,active,rest,fun same => ne ?_⟩
  rw [show S.ρ ((S.eval A).obj x) = S.ρ x from same]
  exact objEquiv_refl _ _

/-- Two exact result specifications, each fulfilled on the same input.
No outcome, even from a third command, can meet them jointly. -/
theorem incompatible (sat : SatAll13Act S) :
    ∃ (A : S.EndCat.Obj) (x z : S.C.Obj), S.IsA A ∧
      (S.eval S.idEnd).obj x = x ∧ (S.eval A).obj x = z ∧
      ¬ ∃ y, hit S x y ∧ hit S z y := by
  obtain ⟨A,x,active,rest,ne⟩ := separates sat
  exact ⟨A,x,_,active,rest x,rfl,fun ⟨_,p,q⟩ => ne (Eq.trans (Eq.symm q) p)⟩

/-- It suffices that these two evaluations have names. The signatures
do not require every evaluation to have one. -/
theorem named (realize : SatA4 S) {A : S.EndCat.Obj} {x i a : S.C.Obj}
    (rest : ∀ y, (S.eval S.idEnd).obj y = y) (ne : ¬ hit S x ((S.eval A).obj x))
    (first : S.ρ i = S.idEnd) (second : S.ρ a = A) :
    (∀ y, S.act i y = y) ∧ ¬ hit S x (S.act a x) := by
  constructor
  · intro y
    rw [realize,first,rest]
  rw [realize,second]
  exact ne

theorem internal (sat : SatAll13Act S) (idle : ∃ i, S.ρ i = S.idEnd)
    (active : ∀ A, S.IsA A → ∃ a, S.ρ a = A) :
    ∃ i a x, S.IsA (S.ρ a) ∧ (∀ y, S.act i y = y) ∧ ¬ hit S x (S.act a x) := by
  obtain ⟨A,x,ok,rest,ne⟩ := separates sat
  obtain ⟨i,hi⟩ := idle
  obtain ⟨a,ha⟩ := active A ok
  exact ⟨i,a,x,ha.symm ▸ ok,named sat.2.2.2.2.1 rest ne hi ha⟩

namespace Boundary
open UHM.ActicaCountermodels
open MathFoundations.Autogeny.Autopoiema

abbrev emptyTable : Table Unit := ⟨(),fun _ x => x,fun _ => rfl⟩
abbrev Point := Nat × Unit
abbrev atLevel (n : Nat) : Point := (n,())

/-- Only evaluation 1 moves. The injection ρ names every other
evaluation, including the identity. A-6 and A-8 use 1, A-7 uses 2. -/
abbrev model : Actica13Sig :=
  { source emptyTable with
    eval := fun a => liftStep (if a.1 = 1 then 1 else 0) id
    ρ := fun x => atLevel (if x.1 = 0 then 0 else x.1+1)
    act := fun _ x => x }

theorem missing (A : Point) : (∃ a, model.ρ a = A) ↔ A ≠ atLevel 1 := by
  constructor
  · rintro ⟨⟨_|n,u⟩,rfl⟩ eq <;> cases eq
  rintro ne
  rcases A with ⟨_|(_|n),_⟩
  · exact ⟨atLevel 0,rfl⟩
  · exact False.elim (ne rfl)
  exact ⟨atLevel (n+1),rfl⟩

theorem orbit (n : Nat) : iterA model (atLevel 1) n (atLevel 0) = atLevel n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [iterA,ih]
    rfl

theorem signature : SatAll13Act model := by
  obtain ⟨h0,h1,_,h3,_,_,_,_,_,h9,vis,p,q⟩ := allThirteen emptyTable
  have active : model.IsA (atLevel 1) := by decide
  have six : SatA6 model := by
    refine ⟨_,active,atLevel 0,fun e => ?_⟩
    exact (by decide : atLevel 2 ≠ atLevel 0) ((equivalentLevel _ _).mp e)
  refine ⟨h0,h1,⟨fun _ => rfl,_,active⟩,h3,?_,impl_A6_to_A5 model six,six,
    ⟨idStrict2Functor _,rfl,atLevel 2,by decide,fun _ => objEquiv_refl _ _⟩,
    ⟨_,active,atLevel 0,rfl,⟨.inl (Nat.lt_succ_self 0)⟩,?_⟩,h9,vis,p,q⟩
  · rintro ⟨_|n,u⟩ x <;> rfl
  intro z rep
  have h := rep.toRep (atLevel (z.1+1)) ⟨z.1+1,⟨.inr (orbit _)⟩⟩
  rcases h.down with lt | eq
  · exact Nat.not_lt_of_ge (Nat.le_succ _) lt
  exact Nat.ne_of_lt (Nat.lt_succ_self _) (congrArg Prod.fst eq)

theorem injective : SatA5_inj model := by
  intro x y eq
  have e := congrArg Prod.fst ((equivalentLevel _ _).mp eq)
  change (if x.1 = 0 then 0 else x.1+1) = (if y.1 = 0 then 0 else y.1+1) at e
  exact (equivalentLevel _ _).mpr (Prod.ext
    (by split at e <;> split at e <;> omega) (Subsingleton.elim _ _))

abbrev plant := Rooted.realization (id : Point → Point) id

/-- The anchor moves under the A-6 activation. At every input all
object commands and their funded productions leave the operand fixed. -/
theorem counterexample :
    SatAll13Act model ∧ SatA5_inj model ∧ SatTEpsHom model ∧
    model.IsAnchor (atLevel 0) ∧ model.ρ (atLevel 0) = model.idEnd ∧
    (∀ n, iterA model (atLevel 1) n (atLevel 0) = atLevel n) ∧
    (∀ x (w : List Point), w.foldl (fun y a => model.act a y) x = x) ∧
    Nonempty (SelfReproCert plant) ∧
    (∀ a x, plant.ev a x = some (model.act a x) ∧
      plant.prod x a 1 = some (model.act a x)) := by
  refine ⟨signature,injective,homogeneous emptyTable,rfl,rfl,orbit,?_,
    ⟨Rooted.certificate id id (fun _ => rfl)⟩,?_⟩
  · intro x w
    induction w with
    | nil => rfl
    | cons _ _ ih => exact ih
  intro a x
  have eq : plant.ev a x = some (model.act a x) :=
    congrArg some (OperationalNetwork.Inquiry.Routes.swap_self a x)
  exact ⟨eq,eq⟩
end Boundary

open Lean Elab Command in
run_cmd
  for decl in [``evaluation,``separates,``incompatible,``named,``internal,
      ``Boundary.missing,``Boundary.counterexample] do
    for ax in ← collectAxioms decl do
      unless [`propext,``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

end UHM.OutcomeConflict
