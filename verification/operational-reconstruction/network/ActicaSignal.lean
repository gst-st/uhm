import ActicaArena
set_option autoImplicit false

/-! A letter launches one field of actions. A relay composes incoming
actions in time order. A nonidentity result enables a local operation.
No primitive letter need act on a single recipient. -/
namespace OperationalNetwork.Actica.Wire
variable {K P I : Type}

def origin (G : Arena K) : I → K := fun _ => G.e

def send (G : Arena K) (port : P → I → K) (p : P) (v : I → K) (i : I) :=
  G.mul (v i) (port p i)

def pattern (G : Arena K) (port : P → I → K) (w : List P) : I → K :=
  w.foldl (fun v p => send G port p v) (origin G)

def Selects (G : Arena K) (port : P → I → K) (i : I) (w : List P) :=
  ∀ j, pattern G port w j ≠ G.e ↔ j = i

def Full (G : Arena K) (port : P → I → K) := ∀ i, ∃ w, Selects G port i w

theorem snoc (G : Arena K) (port : P → I → K) (w : List P) (p : P) :
    pattern G port (w ++ [p]) = send G port p (pattern G port w) := by
  simp [pattern,List.foldl_append]

end OperationalNetwork.Actica.Wire
