import ActicaBasis
set_option autoImplicit false

/-! Competing mechanisms of information loss. A common second
endpoint does not imply a quarter return rate. Erasure of one
particular swap by every coarse detector does not imply erasure
of all swaps. -/
namespace OperationalNetwork.Actica
namespace SquareMotion
abbrev State := Bool × Fin 4
def mul (x y : State) : State :=
  (x.1 ^^ y.1, if x.1 then x.2 - y.2 else x.2 + y.2)

def G : Arena State where
  names := [false,true].flatMap fun b => (List.finRange 4).map fun i => (b,i)
  full := by
    rintro ⟨b,i⟩
    exact List.mem_flatMap.mpr ⟨b,by cases b <;> decide,
      List.mem_map.mpr ⟨i,List.mem_finRange i,rfl⟩⟩
  e := (false,0)
  mul := mul
  left := by rintro ⟨b,i⟩; revert b i; decide
  right := by rintro ⟨b,i⟩; revert b i; decide
  assoc := by
    rintro ⟨p,i⟩ ⟨q,j⟩ ⟨r,k⟩
    apply Prod.ext (Bool.xor_assoc _ _ _)
    apply Fin.ext
    cases p <;> cases q <;> cases r <;>
      simp [mul,Fin.val_add,Fin.val_sub] <;> omega
  access := by
    rintro ⟨b,i⟩
    refine ⟨(b,if b then i else 0-i),?_⟩
    revert b i
    decide

theorem excess : CommonDouble G ∧ returnCount G = 6 ∧ G.names.length = 8 ∧
    (∃ a b, G.mul a b ≠ G.mul b a) ∧ ¬ Transport G := by
  have ne : G.mul (true,0) (true,1) ≠ G.mul (true,1) (true,0) := by decide
  refine ⟨?_,by decide,by decide,⟨_,_,ne⟩,fun h => ne (((diagonalIff ne).mp h).2 _ _
    (by decide) (by decide))⟩
  rintro ⟨p,i⟩ ⟨q,j⟩
  revert p i q j
  decide
end SquareMotion

namespace Refinement
/-- The same observer can distinguish one swap, even though all
incomplete observers lose another genuine swap. -/
theorem contrast :
    let c := G.mul a a
    G.mul b c ≠ G.mul c b ∧
    compression G (G.mul b c) (G.mul c b) = none ∧
    compression G (G.mul b a) (G.mul a b) ≠ none := by
  dsimp only
  refine ⟨ContextCases.q16Pair.1,(erasedIff _ _).mpr ?_,?_⟩
  · intro R l
    have hit := l.step (G.mul b (G.mul a a)) _ _ (shared l)
    rwa [G.right,show G.mul (G.mul b (G.mul a a)) j = G.mul (G.mul a a) b by decide] at hit
  intro no
  have loss := blendLoss (G := G) (b := j) (by decide) (by decide)
  exact (by unfold Blend; decide : ¬ Blend G j (G.mul b a) (G.mul a b)) ((erasedIff _ _).mp no _ loss)

end Refinement
#print axioms SquareMotion.excess
#print axioms Refinement.contrast
end OperationalNetwork.Actica
