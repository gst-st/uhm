import ActicaThreshold
import InquiryCompression
import MathFoundations.Autogeny.Autopoiema
import MathFoundations.Autogeny.ActionObservation
set_option autoImplicit false

namespace UHM.ActicaProduction
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2
open MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Inquiry
open Threshold Point
open FirstSource

/-- The two boundary organizations and the interior. A change within
the interior remains visible to the separate observation port. -/
def organization : Point → Point
  | cell _ => cell 0
  | x => x

abbrev plant (k : Int) : AutRealObj where
  S := Point
  P := Point
  R := Nat
  O := Point
  ev a x := some ((model k).act a x)
  prod x a r := if r = 0 then none else some ((model k).act a x)
  desc x := x
  sem := organization
  Valid _ := True
  Goal x := organization x = cell 0
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := Point
  obs x := x
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

def cert (k : Int) : SelfReproCert (plant k) where
  witnessRes _ := (1 : Nat)
  admissible _ _ := Nat.zero_lt_succ 0
  defined_next s _ := by
    refine ⟨closed k s,rfl,trivial,?_⟩
    change organization (closed k s) = organization s
    rw [diagonal]
    split <;> cases s <;> rfl

abbrev next (k : Int) (x : Point) :=
  (plant k).prod x ((plant k).desc x) ((cert k).witnessRes x)

theorem paired :
    (∀ k, SatAll13Act (model k) ∧ Nonempty (SelfReproCert (plant k))) ∧
    (∀ a x : Point, a ≠ x → (plant 0).ev a x = (plant 1).ev a x) ∧
    (∀ x : Point, next 0 x = some x) ∧
    (∀ i : Int, next 1 (cell i) = some (cell (i+1)) ∧ cell (i+1) ≠ cell i) := by
  exact ⟨fun k => ⟨FirstSource.all k,⟨cert k⟩⟩,
    fun _ _ h => congrArg some (same_cross h),fun x => congrArg some (frozen x),
    fun i => ⟨congrArg some (Iteration.bilateral i).1,(Iteration.bilateral i).2⟩⟩

/-- The strict certificate already includes the change of the blank
predicate. It cannot be invoked to generate the first such change. -/
theorem born_changes {Slot : Type} {sys : RegionSlotSystem Slot}
    {src dst : DecRegion Slot} {x : sys.State} {r : sys.Res}
    (h : AutopoiemaBirthCriterion sys src dst x r) :
    ∃ y, sys.prodStep x (sys.desc x) r = some y ∧ y ≠ x := by
  obtain ⟨y,run,_,_,filled,_⟩ := h.born
  exact ⟨y,run,fun eq => filled (eq.symm ▸ h.copy_slot_initially_empty)⟩

section Closure
variable {X O V : Type} (P : System X X O V) (s : X)

/-- No constants, no external addresses. -/
inductive Generated : X → Prop
  | root : Generated s
  | join {a x} : Generated a → Generated x → Generated (P.step a x)

def AddressStable := ∀ {a b}, Equivalent P a b → ∀ x, Equivalent P (P.step a x) (P.step b x)

theorem collapse (address : AddressStable P) (fix : Equivalent P (P.step s s) s)
    {x} (h : Generated P s x) : Equivalent P x s := by
  induction h with
  | root => exact equivalent_refl _ _
  | join _ _ ha hx =>
    exact equivalent_trans P (address ha _) (equivalent_trans P (equivalent_step P hx s) fix)

theorem exact_test (address : AddressStable P) :
    Equivalent P (P.step s s) s ↔ ∀ x, Generated P s x → Equivalent P x s :=
  ⟨fun fix _ => collapse P s address fix,fun h => h _ (.join .root .root)⟩

theorem generated_motion {S : Actica13Sig} (Q : System S.C.Obj S.C.Obj O V)
    (agree : Q.step = S.act) (x : S.C.Obj)
    (address : AddressStable Q)
    (sound : ∀ {u v}, Equivalent Q u v → ObjEquiv S.EndCat (S.ρ u) (S.ρ v))
    {A : S.EndCat.Obj} {y : S.C.Obj}
    (visible : ¬ ObjEquiv S.EndCat (S.ρ ((S.eval A).obj y)) (S.ρ y))
    (initial : Generated Q x y) (final : Generated Q x ((S.eval A).obj y)) :
    ¬ Equivalent Q (S.act x x) x := by
  rw [← agree]
  intro fix
  exact visible (sound (equivalent_trans Q (collapse Q x address fix final)
    (equivalent_symm Q (collapse Q x address fix initial))))

end Closure

/-- A single refusal test distinguishes consecutive finite states.
Use the same physical threshold, regardless of the internal naming. -/
def instrument (k : Int) : System Point Point Int Bool :=
  ⟨(model k).act,Iteration.refusal⟩

theorem first_visible (k i : Int) :
    Equivalent (instrument k) (closed k (cell i)) (cell i) ↔ k ≤ 0 := by
  rw [diagonal]
  split
  · rename_i pos
    refine ⟨fun e => False.elim (?_),fun le => False.elim ((Int.not_le.mpr pos) le)⟩
    have ne := (Iteration.edge (i+1) (i+1)).mpr rfl
    rw [Int.add_sub_cancel] at ne
    exact ne (e _ (.seed (i+1))).symm
  · rename_i rest
    exact ⟨fun _ => Int.le_of_not_gt rest,fun _ => equivalent_refl _ _⟩
end UHM.ActicaProduction
