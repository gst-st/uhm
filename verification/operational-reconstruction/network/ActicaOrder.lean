import ActicaCore
import ActicaContrast
set_option autoImplicit false

/-! A relative sign can be prepared by changing the order of two
commands, before introducing counts or a choice of positive end. -/
namespace OperationalNetwork.Actica
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul

/-- Two involutive updates whose composite is involutive commute on
the quotient. No group cancellation is needed here. -/
theorem View.exchange (V : View G I) (a b x : A) :
    V.atPort ((a ◇ b) ◇ x) = V.atPort ((b ◇ a) ◇ x) := by
  have t := V.twice (a ◇ b) x
  simp only [G.assoc] at t
  have u := V.stable a _ _ t
  rw [V.twice] at u
  have w := V.stable b _ _ u
  rw [V.twice] at w
  rwa [G.assoc,G.assoc]

namespace Pairing
variable [DecidableEq A] (P : Pairing V)

theorem relative (a b x : A) :
    a ◇ b ≠ b ◇ a ↔ (b ◇ a) ◇ x = ((a ◇ b) ◇ x) ◇ P.j := by
  constructor
  · intro ne
    exact ((P.fibre _ _).mp (V.exchange a b x)).resolve_left (fun t => ne (G.sameRight t.symm))
  intro h eq
  rw [← eq] at h
  exact P.distinct _ h.symm

/-- Compute the partner of an arbitrary preparation using the same
two commands and a return. This protocol does not need a pulse meter. -/
theorem prepare {a b : A} (order : a ◇ b ≠ b ◇ a) (x : A) :
    G.rev (a ◇ b) ◇ ((b ◇ a) ◇ x) = x ◇ P.j := by
  rw [(P.relative a b x).mp order,G.assoc,G.cancel]

open ActicaBalance
theorem orderedCounts (F : Frame V) (f : I → Counts → Int) (h : ∀ i, Additive (f i))
    {a b : A} (order : a ◇ b ≠ b ◇ a) (n : A → Nat) (i : I) :
    P.compared F f (place (G := G) (b ◇ a) n) i =
      -P.compared F f (place (G := G) (a ◇ b) n) i := by
  have inv : G.rev (b ◇ a) ≠ G.rev (a ◇ b) := by
    intro eq
    have r := congrArg G.rev eq
    rw [G.twice,G.twice] at r
    exact order r.symm
  rw [G.backward,G.backward] at inv
  have flip := (P.relative _ _ (F.rep i)).mp inv
  rw [← G.backward,← G.backward] at flip
  have swapCounts : P.counts (place (G := G) (a ◇ b) n) (F.rep i) =
      swap (P.counts (place (G := G) (b ◇ a) n) (F.rep i)) := by
    unfold counts place swap
    simp only [← G.assoc,flip,P.twice]
  unfold compared
  rw [swapCounts,ActicaBalance.opposite (contrast_add (h i)) (contrast_stable (h i)),Int.neg_neg]
end Pairing

namespace Witness
open EchoGroup (ix iy)
theorem order : ∃ a b, Witness.G.mul a b ≠ Witness.G.mul b a := ⟨ix,iy,by decide⟩

/-- Transport separating questions back along the inclusion into
the product with an extra bit. -/
theorem questions (x y : EchoGroup.A) :
    Witness.G.point x = Witness.G.point y ↔ Witness.V.atPort x = Witness.V.atPort y := by
  rw [Arena.pointEq]
  constructor
  · intro q
    have k := (Parallel.binary (x,false) (y,false)).mpr (fun f h =>
      q (fun z => f (z,false)) (fun a u v => h (a,false) (u,false) (v,false)))
    exact congrArg Prod.fst k
  intro eq f h
  have e : f j = f Witness.G.e := Arena.Question.twice (G := Witness.G) h ix Witness.G.e
  rcases (good.fibre x y).mp eq with same|other
  · rw [same]
  have t := h x _ _ e
  rw [Witness.G.right] at t
  rw [other]
  exact t.symm

theorem signal : ∃ a, Witness.G.point a ≠ Witness.G.point Witness.G.e :=
  ⟨ix,fun e => (by decide : Witness.V.atPort ix ≠ Witness.V.atPort Witness.G.e)
    ((questions _ _).mp e)⟩

theorem attained : Missing Witness.G ∧ Maximal Witness.G (Witness.G.visible order signal) := by
  apply (fusionIff _ _).mp
  exact fun R l x y h => finest R l x y ((questions x y).mp h)

end Witness

namespace Parallel
theorem order : ∃ a b, H.mul a b ≠ H.mul b a := ⟨first,second,noncommuting⟩

theorem signal : ∃ a, H.point a ≠ H.point H.e :=
  ⟨extra,fun eq => extraSquare.1 ((binary _ _).mpr ((H.pointEq _ _).mp eq))⟩

theorem obstruction : Maximal H (H.visible order signal) ∧ ¬ Missing H := by
  refine ⟨?_,repairable⟩
  intro R l finer x y eq
  have h (u v : State) : H.point u = H.point v ↔ port u = port v :=
    (H.pointEq u v).trans (binary u v).symm
  exact P.maximal R l (fun u v e => (h u v).mp (finer u v e)) x y ((h x y).mp eq)
end Parallel

#print axioms Parallel.obstruction
#print axioms View.exchange
#print axioms Pairing.relative
#print axioms Pairing.prepare
#print axioms Pairing.orderedCounts
#print axioms Witness.attained
end OperationalNetwork.Actica
