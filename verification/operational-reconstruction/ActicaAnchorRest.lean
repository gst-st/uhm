import MathFoundations.Metatheory.DualActica13Axioms2Cat
import MathFoundations.Autogeny.Autopoiema
set_option autoImplicit false

/-! In the strict Actica signature the activation and the anchor can
have the same name. Even the activation itself can then fix the anchor
from stage zero. A-6 is witnessed elsewhere. As in ActicaAbsorber, the
obstruction in A-8 is a loss of distinctions between parallel arrows.
Here the two components are disjoint and have the same endomorphisms. -/
namespace UHM.ActicaAnchorRest
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema

inductive Point where
  | b | t

open Point

inductive Arrow : Point → Point → Type where
  | unit (x : Point) : Arrow x x
  | z (x : Point) : Arrow x x

open Arrow

def compose {x y w : Point} : Arrow x y → Arrow y w → Arrow x w
  | unit _, g => g
  | z _, unit _ => z _
  | z _, z _ => z _

abbrev C : Strict2Cat.{0,0,0} where
  Obj := Point
  Hom1 := Arrow
  id1 := unit
  comp1 := compose
  id1_comp1 _ := rfl
  comp1_id1 f := by cases f <;> rfl
  assoc1 f g h := by cases f <;> cases g <;> cases h <;> rfl
  Hom2 f g := PLift (f = g)
  id2 _ := ⟨rfl⟩
  vcomp α β := ⟨α.down.trans β.down⟩
  hcomp α β := ⟨congr (congrArg compose α.down) β.down⟩
  id2_vcomp _ := rfl
  vcomp_id2 _ := rfl
  vcomp_assoc _ _ _ := rfl
  hcomp_id2 _ _ := rfl
  interchange _ _ _ _ := rfl
  whiskerL_id1 _ := rfl
  whiskerR_id1 _ := rfl
  hcomp_assoc _ _ _ := rfl

def move (f : Point → Point) {x y : Point} : Arrow x y → Arrow (f x) (f y)
  | unit _ => unit _
  | z _ => z _

def lift (f : Point → Point) : Strict2FunctorP C C where
  obj := f
  map1 := move f
  map1_id _ := rfl
  map1_comp g h := by cases g <;> cases h <;> rfl
  map2 α := ⟨congrArg (move f) α.down⟩
  map2_id _ := rfl
  map2_vcomp _ _ := rfl
  map2_hcomp _ _ := rfl

def evaluate : Point → Strict2FunctorP C C
  | b => idStrict2Functor C
  | t => lift (fun _ => t)

abbrev model : Actica13Sig where
  C := C
  EndCat := C
  idEnd := b
  eval := evaluate
  ι_cand := some (idStrict2Functor C)
  IsA x := x = t
  IsAnchor x := x = t
  ρ := id
  act a x := (evaluate a).obj x
  Conf := Point
  Adm _ := True
  Sat x y := x = y
  ActVis x y := Nonempty (Arrow x y)
  Pred := Unit
  predDepth _ := 0
  predModal _ := 0
  objDepth _ := 1
  objModalCap _ := 1
  CompAllowed _ _ := True

theorem visible : ¬ ObjEquiv model.EndCat (model.ρ ((model.eval t).obj b)) (model.ρ b) := by
  rintro ⟨f,_⟩
  nomatch f

theorem diagonal (x : Point) : model.act x x = x := by cases x <;> rfl

theorem fixed (a : Point) : model.act a t = t := by cases a <;> rfl

theorem commands (w : List Point) : w.foldl (fun x a => model.act a x) t = t := by
  induction w with
  | nil => rfl
  | cons a w ih => rw [List.foldl_cons, fixed, ih]

theorem orbit (n : Nat) : iterA model t n t = t := by cases n <;> rfl

theorem step (n : Nat) : coOrbitStep model t t (z t) (n+1) = z t := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change move (fun _ => t) (coOrbitStep model t t (z t) (n+1)) = z t
    rw [ih]
    rfl

abbrev Entry := CoOrbitColimObj model t t t

private theorem absorbs (n : Nat) (f : Arrow (iterA model t n t) t) :
    compose (coOrbitStep model t t (z t) n) f = z t := by
  cases n with
  | zero => change Arrow t t at f; cases f <;> rfl
  | succ n =>
    change Arrow t t at f
    rw [step]
    cases f <;> rfl

private theorem pushed (p : Entry) (d : Nat) :
    pushCoOrbitObj model t t (z t) p (d+1) = z t :=
  (C.assoc1 (coOrbitStep model t t (z t) (p.stage+d))
    (coOrbitTrans model t t (z t) p.stage d) p.hom).trans
      (absorbs (p.stage+d) (pushCoOrbitObj model t t (z t) p d))

/-- Pushing both representatives to stage i+j+1 erases both labels. -/
def merged (p q : Entry) : CoOrbitColim2 model t t (z t) p q := by
  refine ⟨q.stage+1,p.stage+1,congrArg Nat.succ (Nat.add_comm p.stage q.stage),⟨?_⟩⟩
  rw [pushed,pushed]
  have transport (i j : Nat) (e : i = j) :
      @Eq.rec Nat (i+1) (fun n _ => model.C.Hom1 (iterA model t n t) t)
        (z t) (j+1) (congrArg Nat.succ e) = z t := by
    cases e
    rfl
  exact transport _ _ (Nat.add_comm _ _)

theorem no_rep (u : Point) (r : CoOrbitRepEquiv model t t (z t) u) : False := by
  cases u with
  | b => nomatch r.toRep t ⟨0,unit t⟩
  | t =>
    have cell := r.toRep2 (merged (r.fromRep t (unit t)) (r.fromRep t (z t)))
    have eq : unit t = z t := ((r.counitIso t (unit t)).inv.down.trans cell.down).trans
      (r.counitIso t (z t)).hom.down
    nomatch eq

theorem all : SatAll13Act model := by
  have six : SatA6 model := ⟨t,rfl,b,visible⟩
  exact ⟨⟨t⟩,⟨idStrict2Functor C,rfl,idStrict2Functor_is2FullyFaithful C⟩,
    ⟨fun _ => rfl,t,rfl⟩,⟨t,rfl⟩,fun _ _ => rfl,impl_A6_to_A5 model six,six,
    ⟨idStrict2Functor C,rfl,t,rfl,fun _ => objEquiv_refl C t⟩,
    ⟨t,rfl,t,rfl,z t,no_rep⟩,fun x _ => ⟨x,rfl⟩,
    ⟨t,rfl,b,fun ⟨f⟩ => nomatch f⟩,fun _ _ _ => Nat.zero_lt_one,
    fun _ _ _ => ⟨Nat.zero_lt_one,Nat.zero_lt_one⟩⟩

def exchange : Point → Point
  | b => t
  | t => b

theorem homogeneous : SatTEpsHom model := by
  have twice : ∀ x, exchange (exchange x) = x := by intro x; cases x <;> rfl
  refine ⟨t,rfl,fun x _ => ?_⟩
  cases x with
  | b => exact ⟨⟨lift exchange,lift exchange,twice,twice⟩,rfl⟩
  | t => exact ⟨⟨idStrict2Functor C,idStrict2Functor C,fun _ => rfl,fun _ => rfl⟩,rfl⟩

/-- A tariff can be zero. With a positive tariff the witness in the
certificate need not equal the amount supplied to an actual call. -/
abbrev plant (price : Nat) : AutRealObj where
  S := Point
  P := Point
  R := Nat
  O := Point
  ev a x := some (model.act a x)
  prod x a r := if price ≤ r then some (model.act a x) else none
  desc := id
  sem := id
  Valid _ := True
  Goal _ := True
  Admissible _ _ r := price ≤ r
  kappa _ _ _ := price
  tau _ _ _ := price
  Obs := Point
  obs := id
  baseTier := .linAct
  grade n := price ≤ n
  grade_mono h hm := Nat.le_trans hm h

theorem self_step (price : Nat) (x : Point) :
    (plant price).prod x ((plant price).desc x) price = some x := by
  change (if price ≤ price then some (model.act x x) else none) = some x
  rw [ite_eq_left (Nat.le_refl _),diagonal]

def cert (price : Nat) : SelfReproCert (plant price) where
  witnessRes _ := price
  admissible _ _ := Nat.le_refl _
  defined_next x _ := ⟨x,self_step price x,trivial,rfl⟩

theorem production (price r : Nat) (a : Point) :
    (plant price).prod t a r = if price ≤ r then some t else none := by
  change (if price ≤ r then some (model.act a t) else none) = _
  rw [fixed]

/-- At zero supply a free call succeeds and a priced call is refused.
Every successful request preserves the entire state, even if the
command is selected externally and the exact state can be read. -/
theorem counterexample :
    SatAll13Act model ∧ SatA5_inj model ∧ SatTEpsHom model ∧
    (∀ a, model.IsA a ↔ a = t) ∧ (∀ x, model.IsAnchor x ↔ x = t) ∧
    (∀ u, CoOrbitRepEquiv model t t (z t) u → False) ∧
    (∀ n, iterA model t n t = t) ∧ (∀ a, model.act a t = t) ∧
    (∀ price, Nonempty (SelfReproCert (plant price))) ∧
    (∀ a, (plant 0).prod t a 0 = some t ∧ (plant 1).prod t a 0 = none) ∧
    (∀ price r a, (plant price).prod t a r = if price ≤ r then some t else none) :=
  ⟨all,fun _ _ h => h,homogeneous,fun _ => Iff.rfl,fun _ => Iff.rfl,no_rep,
   orbit,fixed,fun p => ⟨cert p⟩,fun a => ⟨production 0 0 a,production 1 0 a⟩,production⟩

end UHM.ActicaAnchorRest
