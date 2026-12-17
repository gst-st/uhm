import MathFoundations.Metatheory.DualActica13Axioms2Cat
import MathFoundations.Autogeny.Autopoiema
set_option autoImplicit false

/-! A two-object model of the strict Actica interface. The co-orbit of the
anchor changes once. Its failure of corepresentability comes from loss of
distinctions between parallel arrows at a fixed object. -/
namespace UHM.ActicaAbsorber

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
  | h : Arrow t b
  | z : Arrow t t

open Arrow

def compose {x y w : Point} : Arrow x y → Arrow y w → Arrow x w
  | unit _, g => g
  | h, unit _ => h
  | z, unit _ => z
  | z, h => h
  | z, z => z

/-- The only 2-cells are identities. -/
abbrev C : Strict2Cat.{0,0,0} where
  Obj := Point
  Hom1 := Arrow
  id1 := unit
  comp1 := compose
  id1_comp1 _ := rfl
  comp1_id1 f := by cases f <;> rfl
  assoc1 f g k := by cases f <;> cases g <;> cases k <;> rfl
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

def liftArrow {x y : Point} : Arrow x y → Arrow t t
  | unit _ => unit t
  | h => z
  | z => z

abbrev A : Strict2FunctorP C C where
  obj _ := t
  map1 := liftArrow
  map1_id _ := rfl
  map1_comp f g := by cases f <;> cases g <;> rfl
  map2 α := ⟨congrArg liftArrow α.down⟩
  map2_id _ := rfl
  map2_vcomp _ _ := rfl
  map2_hcomp _ _ := rfl

def evaluate : Point → Strict2FunctorP C C
  | b => idStrict2Functor C
  | t => A

abbrev model : Actica13Sig where
  C := C
  EndCat := C
  idEnd := b
  eval := evaluate
  ι_cand := some (idStrict2Functor C)
  IsA x := x = t
  IsAnchor x := x = b
  ρ x := x
  act x y := (evaluate x).obj y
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
  rintro ⟨_,⟨e⟩⟩
  nomatch e.inv

theorem diagonal (x : Point) : model.act x x = x := by cases x <;> rfl

theorem idempotent : (∀ x, A.obj (A.obj x) = A.obj x) ∧
    (∀ {x y} (f : Arrow x y), A.map1 (A.map1 f) = A.map1 f) :=
  ⟨fun _ => rfl, by intro x y f; cases f <;> rfl⟩

theorem tail (n : Nat) : iterA model t (n+1) b = t := rfl

theorem tail_step (n : Nat) : coOrbitStep model t b h (n+1) = z := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change liftArrow (coOrbitStep model t b h (n+1)) = z
    rw [ih]
    rfl

theorem erased : unit t ≠ z ∧ C.comp1 z (unit t) = C.comp1 z z :=
  ⟨(fun eq => nomatch eq), rfl⟩

abbrev Entry := CoOrbitColimObj model t b t

private theorem absorbs (n : Nat) (f : Arrow (iterA model t n b) t) :
    compose (coOrbitStep model t b h n) f = z := by
  cases n with
  | zero => nomatch f
  | succ n =>
    change Arrow t t at f
    rw [tail_step]
    cases f <;> rfl

private theorem pushed (p : Entry) (d : Nat) :
    pushCoOrbitObj model t b h p (d+1) = z :=
  (C.assoc1 (coOrbitStep model t b h (p.stage+d))
    (coOrbitTrans model t b h p.stage d) p.hom).trans
      (absorbs (p.stage+d) (pushCoOrbitObj model t b h p d))

/-- The common stage is one step beyond the sum of the two stages.
Both arrows have been precomposed at least once. -/
def merged (p q : Entry) : CoOrbitColim2 model t b h p q := by
  refine ⟨q.stage+1, p.stage+1, congrArg Nat.succ (Nat.add_comm p.stage q.stage), ⟨?_⟩⟩
  rw [pushed, pushed]
  have transport (i j : Nat) (e : i = j) :
      @Eq.rec Nat (i+1) (fun n _ => model.C.Hom1 (iterA model t n b) t)
        z (j+1) (congrArg Nat.succ e) = z := by
    cases e
    rfl
  exact transport _ _ (Nat.add_comm _ _)

theorem no_rep (u : Point) (r : CoOrbitRepEquiv model t b h u) : False := by
  cases u with
  | b => nomatch r.toRep t ⟨1,unit t⟩
  | t =>
    have cell := r.toRep2 (merged (r.fromRep t (unit t)) (r.fromRep t z))
    exact erased.1 (((r.counitIso t (unit t)).inv.down.trans cell.down).trans
      (r.counitIso t z).hom.down)

theorem all : SatAll13Act model := by
  have six : SatA6 model := ⟨t, rfl, b, visible⟩
  exact ⟨⟨b⟩, ⟨idStrict2Functor C, rfl, idStrict2Functor_is2FullyFaithful C⟩,
    ⟨fun _ => rfl, t, rfl⟩, ⟨b, rfl⟩, fun _ _ => rfl, impl_A6_to_A5 model six, six,
    ⟨idStrict2Functor C, rfl, t, rfl, fun _ => objEquiv_refl C t⟩,
    ⟨t, rfl, b, rfl, h, no_rep⟩, fun x _ => ⟨x, rfl⟩,
    ⟨b, rfl, t, fun ⟨f⟩ => nomatch f⟩, fun _ _ _ => Nat.zero_lt_one,
    fun _ _ _ => ⟨Nat.zero_lt_one, Nat.zero_lt_one⟩⟩

/-- Self-description and organization are both the entire state. Every
positive resource permits execution of the actual action table. -/
abbrev plant : AutRealObj where
  S := Point
  P := Point
  R := Nat
  O := Point
  ev a x := some (model.act a x)
  prod x a r := if r = 0 then none else some (model.act a x)
  desc x := x
  sem x := x
  Valid _ := True
  Goal _ := True
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Point
  obs x := x
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

theorem self_step (x : Point) (r : Nat) (hr : 0 < r) :
    plant.prod x (plant.desc x) r = some x := by
  change (if r = 0 then none else some (model.act x x)) = some x
  rw [ite_eq_right (Nat.ne_of_gt hr), diagonal]

def cert : SelfReproCert plant where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_one
  defined_next x _ := ⟨x, self_step x 1 Nat.zero_lt_one, trivial, rfl⟩

/-- The same activation witnesses A-6 at the anchor and A-8. The orbit
stabilizes at stage one despite faithful names and exact self-reproduction. -/
theorem counterexample :
    SatAll13Act model ∧ SatA5_inj model ∧
    model.IsA t ∧ model.IsAnchor b ∧
    ¬ ObjEquiv model.EndCat (model.ρ ((model.eval t).obj b)) (model.ρ b) ∧
    (∀ u, CoOrbitRepEquiv model t b h u → False) ∧
    (∀ n, iterA model t (n+1) b = t ∧ coOrbitStep model t b h (n+1) = z) ∧
    (unit t ≠ z ∧ C.comp1 z (unit t) = C.comp1 z z) ∧
    (∀ x, model.act x x = x) ∧ Nonempty (SelfReproCert plant) ∧
    (∀ x r, 0 < r → plant.prod x (plant.desc x) r = some x) :=
  ⟨all, fun _ _ eq => eq, rfl, rfl, visible, no_rep, fun n => ⟨tail n, tail_step n⟩,
   erased, diagonal, ⟨cert⟩, self_step⟩

#print axioms all
#print axioms idempotent
#print axioms counterexample

end UHM.ActicaAbsorber

/-! Transfer along co-steps in the underlying ordinary category. All
comparisons below are equalities of 1-cells, including both inverse laws.
No assumption about 2-cell equivalence or A-8 is used. -/
namespace UHM.ActicaTransfer

open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.DualActica13

universe u v w

section Arrows
variable (B : Strict2Cat.{u,v,w}) {x y z : B.Obj}

/-- With the composition convention of Strict2Cat, comp1 p f is f ∘ p. -/
def Epi (p : B.Hom1 x y) : Prop :=
  ∀ {a} (f g : B.Hom1 y a), B.comp1 p f = B.comp1 p g → f = g

def StrictIso (p : B.Hom1 x y) : Prop :=
  ∃ r : B.Hom1 y x, B.comp1 p r = B.id1 x ∧ B.comp1 r p = B.id1 y

theorem retention_iff (p : B.Hom1 x y) :
    (∀ a, Function.Injective (fun f : B.Hom1 y a => B.comp1 p f)) ↔ Epi B p :=
  ⟨fun inj _ _ _ eq => inj _ eq, fun epi _ f g => epi f g⟩

theorem epi_id (a : B.Obj) : Epi B (B.id1 a) := by
  intro c f g eq
  exact (B.id1_comp1 f).symm.trans (eq.trans (B.id1_comp1 g))

theorem epi_comp {p : B.Hom1 x y} {q : B.Hom1 z x}
    (hp : Epi B p) (hq : Epi B q) : Epi B (B.comp1 q p) := by
  intro a f g eq
  rw [B.assoc1, B.assoc1] at eq
  exact hp f g (hq _ _ eq)

/-- A left inverse of an epimorphism is also a right inverse. -/
theorem new_id_iff {p : B.Hom1 x y} (hp : Epi B p) :
    (¬ ∃ f : B.Hom1 y x, B.comp1 p f = B.id1 x) ↔ ¬ StrictIso B p := by
  constructor
  · rintro fresh ⟨r, left, _⟩
    exact fresh ⟨r, left⟩
  rintro noIso ⟨r, left⟩
  apply noIso
  refine ⟨r, left, hp _ _ ?_⟩
  rw [← B.assoc1, left, B.id1_comp1, B.comp1_id1]

/-- At a later stage the image of the new identity is q. An old f
reaches it there exactly when f already represented that identity. -/
theorem later_eq_iff (p : B.Hom1 x y) {q : B.Hom1 z x}
    (hq : Epi B q) (f : B.Hom1 y x) :
    B.comp1 (B.comp1 q p) f = q ↔ B.comp1 p f = B.id1 x := by
  rw [B.assoc1]
  constructor
  · exact fun eq => hq _ _ (eq.trans (B.comp1_id1 q).symm)
  · intro eq
    rw [eq, B.comp1_id1]

end Arrows

section Orbit
variable {S : Actica13Sig} {A : S.EndCat.Obj} {e : S.C.Obj}
  {c : S.C.Hom1 ((S.eval A).obj e) e}

theorem epi_trans (steps : ∀ n, Epi S.C (coOrbitStep S A e c n)) (n d : Nat) :
    Epi S.C (coOrbitTrans S A e c n d) := by
  induction d with
  | zero => exact epi_id S.C _
  | succ d ih => exact epi_comp S.C ih (steps (n+d))

theorem retain (steps : ∀ n, Epi S.C (coOrbitStep S A e c n)) (n d : Nat)
    {a : S.C.Obj} {f g : S.C.Hom1 (iterA S A n e) a} (ne : f ≠ g) :
    S.C.comp1 (coOrbitTrans S A e c n d) f ≠ S.C.comp1 (coOrbitTrans S A e c n d) g :=
  fun eq => ne (epi_trans steps n d f g eq)

/-- There is no later finite stage where a record from stage n
coincides with the image of the stage n+1 identity. -/
theorem never_merge (steps : ∀ n, Epi S.C (coOrbitStep S A e c n)) (n : Nat)
    (proper : ¬ StrictIso S.C (coOrbitStep S A e c n)) (d : Nat)
    (f : S.C.Hom1 (iterA S A n e) (iterA S A (n+1) e)) :
    let q := coOrbitTrans S A e c (n+1) d
    S.C.comp1 (S.C.comp1 q (coOrbitStep S A e c n)) f ≠ q := by
  intro q eq
  exact (new_id_iff S.C (steps n)).mpr proper
    ⟨f, (later_eq_iff S.C _ (epi_trans steps (n+1) d) f).mp eq⟩

end Orbit

open UHM.ActicaAbsorber UHM.ActicaAbsorber.Point UHM.ActicaAbsorber.Arrow

/-- The identity at t really is new relative to z. After one more
co-step z its image coincides with that of the old identity. -/
theorem new_but_lost :
    ¬ Epi C z ∧ (¬ ∃ f : Arrow t t, C.comp1 z f = C.id1 t) ∧
    C.comp1 (C.comp1 z z) (unit t) = z := by
  refine ⟨fun ep => erased.1 (ep _ _ erased.2), ?_, rfl⟩
  rintro ⟨f, eq⟩
  cases f <;> exact erased.1 eq.symm

#print axioms retention_iff
#print axioms retain
#print axioms new_id_iff
#print axioms never_merge
#print axioms new_but_lost

end UHM.ActicaTransfer
