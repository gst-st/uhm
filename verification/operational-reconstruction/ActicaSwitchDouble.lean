import ActicaSwitchCompletion
import ActicaSwitchWitness
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open OperationalNetwork.Bell.Plane MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13 ActicaCountermodels ActicaBell

theorem noThirdPlane :
    ¬ ∃ u, SwitchTest reading u ∧ Independent reading u mirror ∧ Independent reading u swap := by
  rintro ⟨u,k,a,b⟩
  let w : List V := [(1,0)]
  have f := perpendicular experiment a w
  have g := perpendicular experiment b w
  have n := size experiment k w
  rw [response,(positions w).1] at f
  rw [response,(positions w).2] at g
  have e : position w = (1,0) := rfl
  rw [e] at f g
  simp only [dot,Int.neg_zero,Int.mul_zero,Int.mul_one,Int.add_zero,Int.zero_add] at f g
  have x : (position (wire u w)).1 = 0 := by omega
  have y : (position (wire u w)).2 = 0 := by omega
  rw [repeated,repeated,e] at n
  unfold energy at n
  rw [x,y] at n
  omega

theorem noSharedPlane :
    ¬ ∃ c, Phase reading c ∧ Shares reading c mirror ∧ Shares reading c swap :=
  fun e => noThirdPlane ((commonIff experiment leftTest rightTest test).mp e)

/-! Couple identical instruments with an additive readout. Each command
supplies the two displacements. No phase or Hilbert space in the wiring. -/
namespace Double

abbrev W := V × V
def board₂ : Table W where
  idle := ((0,0),(0,0))
  apply a b := (add a.1 b.1, add a.2 b.2)
  rest x := by simp [add]

def read (x : List W) := reading (x.map Prod.fst) + reading (x.map Prod.snd)
def lab := bench board₂ id (fun z => cost z.1 + cost z.2) ((0,0),(0,0))

theorem travel₂ (w : List W) (s : Nat × W) :
    (run lab.system w s).2 =
      (add (position (w.map Prod.fst)) s.2.1,add (position (w.map Prod.snd)) s.2.2) := by
  induction w generalizing s with
  | nil => simp [run,position,add]
  | cons a w ih =>
    rw [run,ih]
    change (add _ (add a.1 s.2.1), add _ (add a.2 s.2.2)) = _
    simp only [List.map_cons,position,add,Int.add_assoc,Int.add_left_comm,Int.add_comm]

theorem readEq : lab.read = read := by
  funext w
  change cost (run lab.system w lab.startAt).2.1 + cost (run lab.system w lab.startAt).2.2 - 0 = _
  rw [travel₂]
  change cost (add _ (0,0)) + cost (add _ (0,0)) - 0 = _
  simp [add,read,reading]

theorem polar (x y : List W) :
    effect read x y = effect reading (x.map Prod.fst) (y.map Prod.fst) +
      effect reading (x.map Prod.snd) (y.map Prod.snd) := by
  simp only [effect,read,List.map_append]
  omega

theorem valid : Experiment read := by
  refine ⟨⟨rfl,?_⟩,⟨0,fun w => ?_⟩,?_⟩
  · intro a b w
    have x := experiment.ends a.1 b.1 (w.map Prod.fst)
    have y := experiment.ends a.2 b.2 (w.map Prod.snd)
    rw [polar]
    simp only [read,List.map_append,List.map_cons,List.map_nil]
    omega
  · have a := positive (position (w.map Prod.fst))
    have b := positive (position (w.map Prod.snd))
    unfold read reading cost
    omega
  intro a
  let b : W := ((-a.1.1,-a.1.2),(-a.2.1,-a.2.2))
  have erase (w) : read (a::b::w) = read w := by
    simp only [read,reading,List.map_cons,position,b,add,← Int.add_assoc,Int.add_right_neg,Int.zero_add]
  refine ⟨[b],erase [],?_,fun i => erase [i]⟩
  intro i
  simp only [read,reading,List.map_cons,position,b,add,← Int.add_assoc,Int.add_right_neg,
    Int.zero_add]

theorem laws : Laws lab := by
  apply fromFloor
  · rw [readEq]; exact valid
  rw [readEq]
  refine ⟨[],fun w => ?_⟩
  rw [List.nil_append]
  change 0 ≤ read w
  have a := positive (position (w.map Prod.fst))
  have b := positive (position (w.map Prod.snd))
  unfold read reading cost
  omega

end Double

end UHM.Switch
