import MathFoundations.Metatheory.DualActica13Axioms2Cat
import InquiryThreshold
import InquiryCofinal
set_option autoImplicit false

/-! The same anchor, operators and nonprincipal support, with different
order-preserving names. All addresses act on the entire category.
The activation in A-6 is also the one in A-7 and A-8. -/
namespace UHM.FirstSource
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open Threshold Point

abbrev space := preorderZ2Cat Point arrow refl trans

theorem equivalent (x y : Point) : ObjEquiv space x y ↔ x = y := by
  constructor
  · rintro ⟨f,g,_,_⟩
    exact antisymm f.down g.down
  · rintro rfl
    exact objEquiv_refl _ _

private def zero : Fin 2 := 0
private def plus (a b : Fin 2) : Fin 2 := ⟨(a.val + b.val)%2, by omega⟩
private theorem units : ∀ i : Fin 2, plus zero (plus i zero) = i := by decide

def lift (f : Point → Point) (ok : ∀ {x y}, arrow x y → arrow (f x) (f y)) :
    Strict2FunctorP space space where
  obj := f
  map1 h := ⟨ok h.down⟩
  map2 α := α
  map1_id _ := rfl
  map1_comp _ _ := rfl
  map2_id _ := rfl
  map2_vcomp _ _ := rfl
  map2_hcomp α β := by
    change plus zero (plus (plus α β) zero) = plus α β
    exact units _

def naming (k : Int) := lift (shift k) (fun {x y} => (shift_arrow k x y).mpr)

def naming_inverse (k : Int) :
    Strict2Aut space :=
  ⟨naming k,naming (-k),unshift k,restore k⟩

def depth : Point → Nat
  | cell i => i.natAbs
  | _ => 1

abbrev anchor := cell 0

abbrev model (k : Int) : Actica13Sig where
  C := space
  EndCat := space
  idEnd := low
  eval a := lift (applyAt a) (monotone a)
  ι_cand := some (idStrict2Functor _)
  IsA a := a ≠ low
  IsAnchor x := x = anchor
  ρ := (naming k).obj
  act := law k
  Conf := Point × Point
  Adm p := arrow p.1 p.2
  Sat x p := arrow p.1 x ∧ arrow x p.2
  ActVis := arrow
  Pred := Nat × Nat
  predDepth := Prod.fst
  predModal := Prod.snd
  objDepth := depth
  objModalCap := depth
  CompAllowed p x := p.1 < depth x ∧ p.2 < depth x

theorem faithful (k : Int) : SatA5_inj (model k) := by
  intro x y h
  have eq : shift k x = shift k y := (equivalent _ _).mp h
  exact (equivalent _ _).mpr ((unshift k x).symm.trans ((congrArg (shift (-k)) eq).trans
    (unshift k y)))

theorem different_programs (k : Int) : Function.Injective (model k).act := by
  intro x y h
  have eq := separate (show applyAt (shift k x) = applyAt (shift k y) from h)
  exact (unshift k x).symm.trans ((congrArg (shift (-k)) eq).trans (unshift k y))

theorem joint (k : Int) (a b x y : Point) (ab : arrow a b) (xy : arrow x y) :
    arrow ((model k).act a x) ((model k).act b y) :=
  trans ((order_iff _ _).mp ((shift_arrow k a b).mpr ab) x) (monotone _ xy)

theorem sync (k : Int) (x : Point) :
    (model k).act high ((model k).ρ x) = (model k).ρ (((model k).eval high).obj x) := by
  change shift 1 (shift k x) = shift k (shift 1 x)
  cases x <;> simp [shift] <;> omega

theorem orbit (k : Int) (n : Nat) : iterA (model k) high n anchor = cell n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [iterA,ih]
    rfl

def stages (n : Nat) := cell n

theorem nonprincipal : Cofinal.Nonprincipal arrow stages := by
  rintro ⟨u,rep⟩
  obtain ⟨n,hu⟩ := (rep u).mpr (refl _)
  have out := (rep (stages (n+1))).mp ⟨n+1,refl _⟩
  have bad : (↑(n+1 : Nat) : Int) ≤ n := trans hu out
  omega

theorem chain : Cofinal.Chain arrow stages :=
  ⟨refl,trans,fun n => (show (n : Int) ≤ ↑(n+1 : Nat) by omega),nonprincipal⟩

theorem no_rep (k : Int)
    (costep : space.Hom1 (((model k).eval high).obj anchor) anchor) (u : Point)
    (rep : CoOrbitRepEquiv (model k) high anchor costep u) : False := by
  apply nonprincipal
  refine ⟨u,fun x => ⟨?_,?_⟩⟩
  · rintro ⟨n,h⟩
    exact (rep.toRep x ⟨n,by rw [orbit]; exact ⟨h⟩⟩).down
  · intro h
    let p := rep.fromRep x ⟨h⟩
    refine ⟨p.stage,?_⟩
    have q : arrow (iterA (model k) high p.stage anchor) x := p.hom.down
    rwa [orbit] at q

theorem all (k : Int) : SatAll13Act (model k) := by
  have active : (model k).IsA high := by exact Point.noConfusion
  have distinct : ¬ ObjEquiv space (shift k (cell 1)) (shift k anchor) := by
    intro h
    have bad := (equivalent _ _).mp h
    simp [shift] at bad
    omega
  refine ⟨⟨anchor⟩,⟨idStrict2Functor _,rfl,idStrict2Functor_is2FullyFaithful _⟩,
    ⟨fun _ => rfl,high,active⟩,⟨anchor,rfl⟩,fun _ _ => rfl,
    ⟨cell 1,anchor,distinct⟩,⟨high,active,anchor,distinct⟩,
    ⟨idStrict2Functor _,rfl,high,active,fun x => (equivalent _ _).mpr (sync k x)⟩,
    ⟨high,active,anchor,rfl,⟨show (0:Int) ≤ 1 by decide⟩,no_rep k _⟩,
    fun p h => ⟨p.1,refl _,h⟩,⟨anchor,rfl,high,fun h => h⟩,fun _ _ h => h.1,fun _ _ h => h⟩

theorem homogeneous (k : Int) : SatTEpsHom (model k) := by
  refine ⟨anchor,rfl,fun x h => ?_⟩
  change depth x = 0 at h
  have eq : x = anchor := by cases x <;> simp_all [depth,anchor]
  exact ⟨naming_inverse 0,(shift_zero anchor).trans eq.symm⟩

end UHM.FirstSource
