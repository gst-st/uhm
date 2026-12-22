import EncounterGeneration
set_option autoImplicit false

/-! A bond is obtained by presenting both inputs to the same
successive actions. It needs neither a distance nor a list of neighbours. -/
namespace UHM.OrbitSupport
variable {X : Type}

inductive Bond (L : X → X → X) (a b : X) : X → X → Prop where
  | seed : Bond L a b a b
  | flip {x y} : Bond L a b x y → Bond L a b y x
  | move (z : X) {x y} : Bond L a b x y → Bond L a b (L z x) (L z y)

inductive Path (R : X → X → Prop) (x : X) : X → Prop where
  | start : Path R x x
  | add {u v} : Path R x u → R u v → Path R x v

def Connected (R : X → X → Prop) := ∀ x y, Path R x y
def Thin (R : X → X → Prop) :=
  ∀ x y z w, R x y → R x z → R x w → y = z ∨ y = w ∨ z = w

end UHM.OrbitSupport
