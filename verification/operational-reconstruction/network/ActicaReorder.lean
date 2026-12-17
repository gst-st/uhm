import ActicaContext
set_option autoImplicit false

/-! Keep the commands and their multiplicities fixed. Which quiet
commands can be obtained by reordering a word that returns to the start? -/
namespace OperationalNetwork.Actica
variable {A : Type}

def assemble (G : Arena A) (w : List A) := w.foldr G.mul G.e

def FromOrder (G : Arena A) :=
  ∀ z, Quiet G z → ∃ u v : List A, u.Perm v ∧ assemble G u = G.e ∧ assemble G v = z

namespace Track
variable [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul
variable (law : Track G) (ne : G.mul a b ≠ G.mul b a)
include law ne

/-- Every noncommuting swap contributes the same square, even when
the commands to its right prepare an arbitrary state. -/
theorem swapOrder {x y : A} (diff : x ◇ y ≠ y ◇ x) (t : A) :
    y ◇ (x ◇ t) = (x ◇ (y ◇ t)) ◇ (a ◇ a) := by
  have sq : x ◇ x = a ◇ a := by
    rcases law.squares ne x with h|h
    · exact False.elim (diff (law.fixed _ h.2.2 y))
    exact h.2
  have flip : (x ◇ y) ◇ (a ◇ a) = y ◇ x := by
    rw [← sq,← G.assoc,(law x y).resolve_left diff]
  have quiet := law.fixed _ (law.fourth ne)
  rw [← G.assoc,← G.assoc x y,← flip,G.assoc (x ◇ y),quiet t,← G.assoc]

/-- Adjacent swaps suffice. Prefixes act by left multiplication and
successive swaps compose by transitivity of the same relation. -/
theorem permBlend {u v : List A} (perm : u.Perm v) :
    Blend G (a ◇ a) (assemble G u) (assemble G v) := by
  have loss := blendLoss (law.active ne) (law.fourth ne)
  induction perm with
  | nil => exact loss.refl _
  | cons x _ h => exact loss.step x _ _ h
  | swap x y w =>
    change Blend G (a ◇ a) (y ◇ (x ◇ assemble G w)) (x ◇ (y ◇ assemble G w))
    by_cases eq : x ◇ y = y ◇ x
    · exact .inl (by rw [← G.assoc,← G.assoc x y,eq])
    exact .inr (law.swapOrder ne eq _)
  | trans _ _ h k => exact loss.trans h k

/-- Every quiet command is obtainable by reordering some neutral
word exactly when the only solutions of x² = e are e and a². -/
theorem fromOrderIff : FromOrder G ↔ OnlySquare G a := by
  constructor
  · intro all z sq
    obtain ⟨u,v,p,unit,out⟩ := all z (law.fixed _ sq)
    have h := law.permBlend ne p.symm
    rwa [out,unit,Blend,G.left] at h
  intro only z quiet
  rcases only z ((law.quietIff ne z).mp quiet) with rfl|rfl
  · exact ⟨[],[],.nil,rfl,rfl⟩
  let tail := [G.rev (a ◇ b)]
  have start : a ◇ (b ◇ assemble G tail) = G.e := by
    rw [← G.assoc]
    change (a ◇ b) ◇ (G.rev (a ◇ b) ◇ G.e) = G.e
    rw [G.right,G.redo]
  refine ⟨a :: b :: tail,b :: a :: tail,.swap b a tail,start,?_⟩
  change b ◇ (a ◇ assemble G tail) = a ◇ a
  rw [law.swapOrder ne ne,start,G.left]

end Track
#print axioms Track.swapOrder
#print axioms Track.permBlend
#print axioms Track.fromOrderIff
end OperationalNetwork.Actica
