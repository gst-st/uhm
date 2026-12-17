import ActicaArena
set_option autoImplicit false

/-! The test is on a single undirected move between two preparations.
A common continuation may reverse its direction but must preserve its label. -/
namespace OperationalNetwork.Actica
variable {A : Type} {G : Arena A}
local infixl:70 " ◇ " => G.mul

def Adjacent (G : Arena A) (a x y : A) := G.mul a x = y ∨ G.mul a y = x

def Transport (G : Arena A) :=
  ∀ a b x y, Adjacent G a x y → Adjacent G a (G.mul b x) (G.mul b y)

def Track (G : Arena A) :=
  ∀ a b, G.mul a b = G.mul b a ∨ G.mul (G.mul a b) a = b

def OnlySquare (G : Arena A) (x : A) :=
  ∀ t, G.mul t t = G.e → t = G.e ∨ t = G.mul x x

theorem trackIff : Transport G ↔ Track G := by
  constructor
  · intro h a b
    have r := h a b G.e a (.inl (G.right a))
    rwa [Adjacent,G.right,← G.assoc] at r
  intro h a b x y edge
  have next (t : A) : Adjacent G a (b ◇ t) (b ◇ (a ◇ t)) := by
    rcases h a b with c|u
    · exact .inl (by rw [← G.assoc,c,G.assoc])
    exact .inr (by rw [← G.assoc b,← G.assoc,← G.assoc,u])
  rcases edge with rfl|rfl
  · exact next x
  exact Or.symm (next y)

#print axioms trackIff
end OperationalNetwork.Actica
