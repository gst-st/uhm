import ActicaPair
import EchoEdges
set_option autoImplicit false

/-! From transported counts to calibrated pulses. Reversal is computed
by the return experiment. The frame is arbitrary throughout. -/
namespace OperationalNetwork.Actica
open EchoSource
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul
namespace Pairing
variable [DecidableEq A] (P : Pairing V) (F : Frame V)

def menu (P : Pairing V) (F : Frame V) : Menu A I where
  run := run F
  back := G.rev
  link := G.mul
  twice := G.twice
  reverse := G.backward
  wire a b v := by
    funext i
    change lift F v (G.rev (a ◇ b) ◇ F.rep i) =
      lift F (run F b v) (G.rev a ◇ F.rep i)
    rw [P.rich,G.backward,G.assoc]
  add a v w i := by
    unfold run lift
    split <;> simp only [Int.neg_add]

variable [DecidableEq I]

def entry (V : View G I) (x y : A) : Int :=
  if x = y then 1 else if V.atPort x = V.atPort y then -1 else 0

theorem unit (x : A) (i : I) : lift F (pulse i) x = entry V x (F.rep i) := by
  unfold entry lift
  rw [F.sectionAt]
  by_cases e : V.atPort x = i
  · rw [e,ite_eq_left rfl,show pulse i i = 1 by simp [pulse]]
  have d : x ≠ F.rep i := fun h => e ((congrArg V.atPort h).trans (F.sectionAt i))
  rw [ite_eq_right e,ite_eq_right d,show pulse i (V.atPort x) = 0 from ite_eq_right e]
  split <;> rfl

theorem transpose (x y : A) : entry V x y = entry V y x := by
  unfold entry
  simp only [eq_comm]

theorem left (a x y : A) : entry V (a ◇ x) (a ◇ y) = entry V x y := by
  have same : a ◇ x = a ◇ y ↔ x = y := ⟨G.sameLeft,congrArg (G.mul a)⟩
  have equiv : V.atPort (a ◇ x) = V.atPort (a ◇ y) ↔ V.atPort x = V.atPort y := by
    refine ⟨fun e => ?_,V.stable _ _ _⟩
    have h := V.stable (G.rev a) _ _ e
    rwa [G.cancel,G.cancel] at h
  simp only [entry,same,equiv]

theorem matrix (a : A) (i j : I) :
    (P.menu F).run a (pulse i) j = entry V (a ◇ F.rep i) (F.rep j) := by
  change lift F (pulse i) (G.rev a ◇ F.rep j) = _
  rw [unit,← left a,G.restore,transpose]

theorem reciprocal : (P.menu F).Reciprocal := by
  intro a i j
  change lift F (pulse i) (G.rev (G.rev a) ◇ F.rep j) = _
  rw [G.twice,unit,P.matrix]

theorem hits (a : A) (i j : I) :
    (P.menu F).Hits a i j ↔ V.atPort (a ◇ F.rep i) = j := by
  unfold Menu.Hits
  rw [P.matrix,entry,F.sectionAt]
  split
  · rename_i e
    exact ⟨fun _ => (congrArg V.atPort e).trans (F.sectionAt _),fun _ => by decide⟩
  split <;> simp_all

/-- One column with its signs retained determines a whole command. -/
theorem faithful (a b : A) (i : I)
    (same : ∀ j, (P.menu F).run a (pulse i) j = (P.menu F).run b (pulse i) j) : a = b := by
  let j := V.atPort (a ◇ F.rep i)
  have live := (P.hits F a i j).mpr rfl
  have e := same j
  have eq : V.atPort (b ◇ F.rep i) = j := (P.hits F b i j).mp (fun h => live (e.trans h))
  apply G.sameRight (a := F.rep i)
  have va : V.atPort (a ◇ F.rep i) = V.atPort (F.rep j) := (F.sectionAt _).symm
  have vb := eq.trans (F.sectionAt j).symm
  rw [P.matrix,P.matrix,entry,entry,ite_eq_left va,ite_eq_left vb] at e
  rcases (P.fibre _ _).mp va.symm with h|h <;>
    rcases (P.fibre _ _).mp vb.symm with g|g <;> rw [h,g] at e ⊢ <;>
    first | rfl | (simp only [ite_true,ite_eq_right (P.distinct _)] at e; contradiction)

/-- Reciprocity is equivalent to naming the actual restorer on the
underlying histories. A formal reversal of names alone is insufficient. -/
theorem reciprocalIff (a b : A) :
    (∀ i j, (P.menu F).run b (pulse i) j = (P.menu F).run a (pulse j) i) ↔
      ∀ x, b ◇ (a ◇ x) = x := by
  rw [← G.backIff]
  constructor
  · intro e
    exact P.faithful F b (G.rev a) (V.atPort G.e)
      (fun j => (e _ j).trans (P.reciprocal F a _ j).symm)
  rintro rfl
  exact P.reciprocal F a

theorem reached (i j : I) : ∃ a, (P.menu F).Hits a i j := by
  refine ⟨F.rep j ◇ G.rev (F.rep i),(P.hits _ _ _ _).mpr ?_⟩
  rw [G.assoc,G.undo,G.right,F.sectionAt]

#print axioms reciprocalIff
#print axioms reached
end Pairing
end OperationalNetwork.Actica
