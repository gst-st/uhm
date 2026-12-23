import ActicaSwitchDouble
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open OperationalNetwork.Bell.Plane
open MathFoundations.Metatheory.DualActica13 ActicaCountermodels ActicaBell
namespace Double

def s₁ (z : W) : List W := [((z.1.1,-z.1.2),(z.2.1,-z.2.2))]
def s₂ (z : W) : List W := [((z.1.2,z.1.1),(z.2.2,z.2.1))]
def turn (z : W) : List W := [((-z.2.1,-z.2.2),z.1)]
def s₃ := chain (chain s₂ s₁) turn

abbrev fst (w : List W) := position (w.map Prod.fst)
abbrev snd (w : List W) := position (w.map Prod.snd)
theorem mixed (x y : List W) :
    effect read x y = 8 * dot (fst x) (fst y) + 8 * dot (snd x) (snd y) := by
  rw [polar,response,response]

theorem first : SwitchTest read s₁ := by
  constructor <;> intro a b <;>
    simp only [mixed,fst,snd,List.map_cons,List.map_nil,s₁,position,add,
               Int.add_zero,dot,Int.neg_mul,Int.mul_neg,Int.neg_neg]

theorem second : SwitchTest read s₂ := by
  constructor <;> intro a b <;>
    simp only [mixed,fst,snd,List.map_cons,List.map_nil,s₂,position,add,
               Int.add_zero,dot,Int.add_comm]

theorem ports (w : List W) :
    fst (wire s₁ w) = ((fst w).1,-(fst w).2) ∧ snd (wire s₁ w) = ((snd w).1,-(snd w).2) ∧
    fst (wire s₂ w) = ((fst w).2,(fst w).1) ∧ snd (wire s₂ w) = ((snd w).2,(snd w).1) ∧
    fst (wire turn w) = (-(snd w).1,-(snd w).2) ∧ snd (wire turn w) = fst w := by
  induction w with
  | nil => simp [wire,fst,snd,position]
  | cons a w ih =>
    obtain ⟨e,f,g,h,i,j⟩ := ih
    unfold fst snd at *
    simp only [wire,List.flatMap_cons,s₁,s₂,turn,List.cons_append,List.nil_append,
      List.map_cons,position] at *
    simp only [e,f,g,h,i,j,add,Int.neg_add,and_self]

theorem neutral : Independent read s₁ s₂ := by
  intro w _
  obtain ⟨e,f,g,h,_⟩ := ports w
  rw [valid.plus,mixed,e,f,g,h]
  simp only [dot,Int.mul_comm,Int.mul_neg]
  omega

theorem orient : Phase read turn := by
  constructor <;> intro x y <;> obtain ⟨_,_,_,_,a,b⟩ := ports x <;>
    obtain ⟨_,_,_,_,c,d⟩ := ports y <;>
    simp only [mixed,a,b,c,d,dot,Int.neg_mul,Int.mul_neg,Int.neg_neg] <;> omega

theorem compatible : Shares read turn s₁ ∧ Shares read turn s₂ := by
  constructor
  · apply (visibleCommute valid first).mpr
    intro x z
    have e : wire turn (wire s₁ x) = wire s₁ (wire turn x) := by
      induction x with
      | nil => rfl
      | cons a w ih => exact congrArg (List.cons ((-(a.2.1),- -a.2.2),(a.1.1,-a.1.2))) ih
    rw [e]
  apply (visibleCommute valid second).mpr
  intro x z
  have e : wire turn (wire s₂ x) = wire s₂ (wire turn x) := by
    induction x with
    | nil => rfl
    | cons a w ih => exact congrArg (List.cons ((-a.2.2,-a.2.1),(a.1.2,a.1.1))) ih
  rw [e]

theorem four :
    SatAll13Act (source board₂) ∧ SatA5_inj (source board₂) ∧ Laws lab ∧
    sq lab.read [((1,0),(0,0))] = 8 ∧
    SwitchTest lab.read s₁ ∧ SwitchTest lab.read s₂ ∧ Independent lab.read s₁ s₂ ∧
    SwitchTest lab.read s₃ ∧ Independent lab.read s₃ s₁ ∧ Independent lab.read s₃ s₂ := by
  refine ⟨allThirteen _,injective _,laws,?_⟩
  rw [readEq]
  exact ⟨by decide,first,second,neutral,complete valid first second neutral orient
    compatible.1 compatible.2⟩

end Double

end UHM.Switch
