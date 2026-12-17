import MathFoundations.Metatheory.DualActica13Axioms2Cat
import InquiryCofinal
set_option autoImplicit false

/-! A-8 for the strict preorder models with two 2-cells on each arrow.
In this class the support of the co-orbit detects corepresentability.
The forward implication from a corepresenter to principal support
uses no special form of the category. -/
namespace UHM.ActicaSupport
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open OperationalNetwork.Inquiry.Cofinal

abbrev Arrow (S : Actica13Sig) (x y : S.C.Obj) := Nonempty (S.C.Hom1 x y)
abbrev stages (S : Actica13Sig) (A : S.EndCat.Obj) (a : S.C.Obj) (n : Nat) :=
  iterA S A n a

variable {S : Actica13Sig} {A : S.EndCat.Obj} {a u : S.C.Obj}

theorem principal {costep : S.C.Hom1 ((S.eval A).obj a) a}
    (rep : CoOrbitRepEquiv S A a costep u) (x : S.C.Obj) :
    Support (Arrow S) (stages S A a) x ↔ Arrow S u x := by
  constructor
  · rintro ⟨n,⟨f⟩⟩
    exact ⟨rep.toRep x ⟨n,f⟩⟩
  rintro ⟨g⟩
  exact ⟨(rep.fromRep x g).stage,⟨(rep.fromRep x g).hom⟩⟩

variable {X : Type} {R : X → X → Prop} {refl : ∀ x, R x x}
  {trans : ∀ {x y z}, R x y → R y z → R x z}

/-- A single stage over u suffices for the inverse on every hom.
Both comparisons use the common stage j + p.stage. The two cell maps
copy the actual ℤ₂ label in each direction. -/
theorem rep_iff (hC : S.C = preorderZ2Cat X R refl trans)
    (costep : S.C.Hom1 ((S.eval A).obj a) a) (u : S.C.Obj) :
    Nonempty (CoOrbitRepEquiv S A a costep u) ↔
      ∀ x, Support (Arrow S) (stages S A a) x ↔ Arrow S u x := by
  constructor
  · rintro ⟨rep⟩
    exact principal rep
  intro supp
  obtain ⟨j,⟨atU⟩⟩ := (supp u).mpr ⟨S.C.id1 u⟩
  cases S with
  | mk C =>
    dsimp at hC
    subst hC
    let B := preorderZ2Cat X R refl trans
    refine ⟨{
      toRep := fun x p => ⟨by
        obtain ⟨f⟩ := (supp x).mp ⟨p.stage,⟨p.hom⟩⟩
        exact f.down⟩
      fromRep := fun _ g => ⟨j,⟨trans atU.down g.down⟩⟩
      toRep2 := fun c => c.cell
      fromRep2 := fun β => ⟨0,0,rfl,β⟩
      toRep2_id := fun _ => rfl
      natToRep := fun _ _ => rfl
      natFromRep := fun _ _ => rfl
      counitIso := fun _ g => Iso2.refl B g
      toRep2_fromRep2 := fun {x f g} β => ?_
      unitCell := fun _ p => ⟨p.stage,j,Nat.add_comm j p.stage,0⟩
      unitCellInv := fun _ p => ⟨j,p.stage,Nat.add_comm p.stage j,0⟩
      unit_toRep2_inv := fun _ _ => ⟨rfl,rfl⟩
    }⟩
    exact (B.id2_vcomp (X := u) (Y := x) (f := f) (g := g)
      (B.vcomp (X := u) (Y := x) (f := f) (g := g) (h := g) β (B.id2 g))).trans
        (B.vcomp_id2 (X := u) (Y := x) (f := f) (g := g) β)

theorem nonprincipal_iff (hC : S.C = preorderZ2Cat X R refl trans)
    (costep : S.C.Hom1 ((S.eval A).obj a) a) :
    Nonprincipal (Arrow S) (stages S A a) ↔
      ∀ u, CoOrbitRepEquiv S A a costep u → False := by
  constructor
  · exact fun h u rep => h ⟨u,principal rep⟩
  rintro none ⟨u,supp⟩
  obtain ⟨rep⟩ := (rep_iff hC costep u).mpr supp
  exact none u rep

theorem chain (hC : S.C = preorderZ2Cat X R refl trans)
    (costep : S.C.Hom1 ((S.eval A).obj a) a)
    (norep : ∀ u, CoOrbitRepEquiv S A a costep u → False) :
    Chain (Arrow S) (stages S A a) := by
  refine ⟨fun x => ⟨S.C.id1 x⟩,?_,fun n => ⟨coOrbitStep S A a costep n⟩,
    (nonprincipal_iff hC costep).mpr norep⟩
  rintro x y z ⟨f⟩ ⟨g⟩
  exact ⟨S.C.comp1 f g⟩

/-- Keep the existential activation and anchor supplied by A-8. -/
theorem of_a8 (hC : S.C = preorderZ2Cat X R refl trans) (h8 : SatA8 S) :
    ∃ A, S.IsA A ∧ ∃ a, S.IsAnchor a ∧
      Arrow S ((S.eval A).obj a) a ∧ Chain (Arrow S) (stages S A a) := by
  obtain ⟨A,active,a,anchor,costep,norep⟩ := h8
  exact ⟨A,active,a,anchor,⟨costep⟩,chain hC costep norep⟩

/-- At any two distinct stages, even a single arrow against the
co-step direction would make a finite stage cover the entire orbit. -/
theorem no_reverse (h : Chain (Arrow S) (stages S A a)) {i j : Nat} (lt : i < j) :
    ¬ Arrow S (stages S A a i) (stages S A a j) := by
  have cover : Covers (Arrow S) (stages S A a) (stages S A a) :=
    fun n => ⟨n,h.refl _⟩
  refine no_repeat_observed (D := (S.eval A).obj) (E := fun x y => Arrow S y x)
    h (fun _ => rfl) cover cover ?_ ?_ lt
  · rintro x y ⟨f⟩
    exact ⟨(S.eval A).map1 f⟩
  exact fun hyx _ hxz => h.trans hyx hxz

#print axioms principal
#print axioms rep_iff
#print axioms nonprincipal_iff
#print axioms chain
#print axioms of_a8
#print axioms no_reverse

end UHM.ActicaSupport
