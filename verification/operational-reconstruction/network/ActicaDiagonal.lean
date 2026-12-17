import ActicaCriterion
set_option autoImplicit false

/-! Squared actions are measured on a single preparation. Neither a
direction of a step nor a preferred nontrivial square is prescribed. -/
namespace OperationalNetwork.Actica
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

def CommonDouble (G : Arena A) :=
  ∀ x y, G.mul x x ≠ G.e → G.mul y y ≠ G.e → G.mul x x = G.mul y y

theorem equalDouble {x y : A} (eq : (x ◇ y) ◇ (x ◇ y) = y ◇ y) :
    x ◇ y ◇ x = y := by
  apply G.sameRight (a := y)
  rwa [G.assoc (x ◇ y)]

theorem reverseShort {x y : A} (sq : x ◇ x = G.e)
    (h : x ◇ y ◇ x = y) : x ◇ y = y ◇ x := by
  apply G.sameRight (a := x)
  rw [h,G.assoc,sq,G.right]

theorem returnFromMoving {x y j : A} (ne : x ◇ y ≠ y ◇ x)
    (top : ∀ u v, u ◇ v ≠ v ◇ u → u ◇ u = j) : x ◇ y ◇ x = y := by
  have prod : (x ◇ y) ◇ y ≠ y ◇ (x ◇ y) := by
    intro e
    rw [← G.assoc y] at e
    exact ne (G.sameRight e)
  exact equalDouble ((top _ _ prod).trans (top _ _ (Ne.symm ne)).symm)

theorem CommonDouble.central (d : CommonDouble G)
    (close : ∀ x y, x ◇ x = G.e → y ◇ y = G.e → x ◇ y = y ◇ x)
    {x : A} (sq : x ◇ x = G.e) : Quiet G x := by
  intro y
  by_cases ret : y ◇ y = G.e
  · exact close x y sq ret
  by_cases hit : (x ◇ y) ◇ (x ◇ y) = G.e
  · have t := close x (x ◇ y) sq hit
    rw [G.assoc x y x] at t
    exact G.sameLeft t
  exact reverseShort sq (equalDouble (d _ _ hit ret))

theorem diagonalIff (ne : a ◇ b ≠ b ◇ a) :
    Transport G ↔ CommonDouble G ∧
      ∀ x y, x ◇ x = G.e → y ◇ y = G.e → x ◇ y = y ◇ x := by
  rw [trackIff]
  constructor
  · intro law
    refine ⟨?_,fun x y sx _ => law.fixed x sx y⟩
    have one (t : A) (live : t ◇ t ≠ G.e) : t ◇ t = a ◇ a := by
      rcases law.squares ne t with h | h
      · exact False.elim (live h.2.2)
      exact h.2
    exact fun x y hx hy => (one x hx).trans (one y hy).symm
  rintro ⟨d,close⟩ x y
  by_cases eq : x ◇ y = y ◇ x
  · exact .inl eq
  have live : y ◇ y ≠ G.e := fun h => eq (d.central close h x).symm
  have prod : (x ◇ y) ◇ (x ◇ y) ≠ G.e := by
    intro h
    have t := d.central close h y
    rw [← G.assoc y] at t
    exact eq (G.sameRight t)
  exact .inr (equalDouble (d _ _ prod live))

#print axioms diagonalIff
end OperationalNetwork.Actica
