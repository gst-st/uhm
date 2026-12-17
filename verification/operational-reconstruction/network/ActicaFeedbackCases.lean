import ActicaFeedback
import ActicaResolutionCases
set_option autoImplicit false

/-! On a triangle and a square the image of vertex zero remembers
order while forgetting a reflection. Requiring stability under right
substitution erases every swap in every incomplete record. -/
namespace OperationalNetwork.Actica

section
variable {A : Type} [DecidableEq A] {G : Arena A}
local infixl:70 " ◇ " => G.mul

/-- For these polygons, r is a single rotation step and d is two
steps backwards. If t is hidden, right and left stability give
r ~ t r ~ t r t. Thus every nontrivial loss hides d. -/
private theorem polygon (r d : A)
    (turn : ∀ t, t ≠ G.e → t = d ∨ t ◇ r ◇ t = r ◇ d)
    (swap : ∀ x y, x ◇ y = y ◇ x ∨ x ◇ y = y ◇ x ◇ d ∨ y ◇ x = x ◇ y ◇ d) :
    ClosedFragile G := by
  intro R l right x y
  have hidden : R G.e d := by
    obtain ⟨t,live,h⟩ := l.atStart
    rcases turn t live with rfl|eq
    · exact h
    have p := right r _ _ h
    have q := l.step (t ◇ r) _ _ h
    rw [G.left] at p
    rw [G.right,eq] at q
    have k := l.step (G.rev r) _ _ (l.trans p q)
    rwa [G.undo,G.cancel] at k
  have shift (z : A) : R z (z ◇ d) := by
    have k := l.step z _ _ hidden
    rwa [G.right] at k
  rcases swap x y with e|e|e
  · rw [e]; exact l.refl _
  · rw [e]; exact l.symm (shift _)
  · rw [e]; exact shift _
end

namespace Triangle
theorem closedFragile : ClosedFragile G := by
  apply polygon (G := G) (false,1) (false,1)
  · rintro ⟨b,i⟩; revert b i; decide
  rintro ⟨p,i⟩ ⟨q,j⟩; revert p i q j; decide

theorem vertexStable : Stable G Prod.snd := fun t _ _ h => congrArg (vertex t) h

/-- Every single test agrees at the start and the reflection fixing
zero. After one rotation their squares send zero to 2 and 0. -/
theorem depthTwo :
    let f : A → Fin 3 := Prod.snd
    let t : A := (true,0)
    let r : A := (false,1)
    let sq := fun x => G.mul x x
    f G.e = f t ∧ (∀ x, f (G.mul x G.e) = f (G.mul x t)) ∧
    f (sq G.e) = f (sq t) ∧ f (sq (G.mul r G.e)) ≠ f (sq (G.mul r t)) :=
  ⟨rfl,fun x => vertexStable x _ _ rfl,rfl,by decide⟩

theorem notEssential : ¬ Essential G := by
  intro all
  have inj := all _ vertexStable (true,0) (false,1) G.e (by decide)
  exact (by decide : (true,0) ≠ G.e) (inj rfl)
end Triangle

namespace SquareMotion
theorem closedFragile : ClosedFragile G := by
  apply polygon (G := G) (false,1) (false,2)
  · rintro ⟨b,i⟩; revert b i; decide
  rintro ⟨p,i⟩ ⟨q,j⟩; revert p i q j; decide

theorem notEssential : ¬ Essential G := by
  have stable : Stable G Prod.snd := fun t _ _ h =>
    congrArg (fun i => (G.mul t (false,i)).2) h
  intro all
  have inj := all _ stable (true,0) (false,1) G.e (by decide)
  exact (by decide : (true,0) ≠ G.e) (inj rfl)
end SquareMotion

namespace Parallel
/-- The projection forgetting the independent bit also respects
right substitution and retains a swap. -/
theorem notClosedFragile : ¬ ClosedFragile H := by
  intro all
  have right : RightStable H (fun x y => x.1 = y.1) :=
    fun t _ _ h => congrArg (fun a => Witness.G.mul a t.1) h
  exact (by decide : (H.mul first second).1 ≠ (H.mul second first).1)
    (all _ forgetExtra right first second)
end Parallel

#print axioms Triangle.closedFragile
#print axioms Triangle.vertexStable
#print axioms Triangle.depthTwo
#print axioms Triangle.notEssential
#print axioms SquareMotion.closedFragile
#print axioms SquareMotion.notEssential
#print axioms Parallel.notClosedFragile
end OperationalNetwork.Actica
