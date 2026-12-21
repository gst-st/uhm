import ActicaBondTree
set_option autoImplicit false

namespace UHM.MoveFlow
open BondTree
variable {V : Type} [DecidableEq V]

/-- One step must move a unit. Repetitions of a state are not counted. -/
inductive Walk (R : V → V → Prop) : Field V → Field V → Nat → Prop
  | stay (x : Field V) : Walk R x x 0
  | step {x y : Field V} {a b : V} {n : Nat} : R a b → x a = true → x b = false →
      Walk R (exchange (a,b) x) y n → Walk R x y (n+1)

theorem move_mass {vs : List V} (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    {x : Field V} {a b : V} (ha : x a = true) (hb : x b = false) (d : Field V) :
    mass vs d (exchange (a,b) x) + (d a).toNat = mass vs d x + (d b).toNat := by
  simpa [ha,hb] using mass_balance nd (a,b) ⟨all a,all b⟩ d x

end UHM.MoveFlow
