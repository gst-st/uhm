import ActicaOneContact
set_option autoImplicit false

/-! Separate independence of the reference from independence of the
schedule. The two obstructions already separate on finite carriers. -/
namespace UHM.OrderTest
open OneContact

variable {X : Type} (z : X) (D : X → X → X)
def Drift := ∀ x y t, D (D x t) (D y t) = D x y
def Schedule := ∀ x y t, D (D x y) t = D (D x t) y

theorem recover (right : ∀ x, D x z = x) (drift : Drift D) (x t : X) :
    D (D x t) (D z t) = x := (drift _ _ _).trans (right x)

theorem criterion (right : ∀ x, D x z = x) (dark : ∀ x, D x x = z) :
    Test z D ↔ Drift D ∧ Schedule D := by
  constructor
  · intro h
    exact ⟨fun x y t => by rw [h.swap,dark,right],fun x y t => by
      simpa only [right] using h.swap x y t z⟩
  · rintro ⟨g,s⟩
    refine ⟨right,dark,fun a b c d => ?_⟩
    have e : D (D (D a b) (D c d)) d = D (D (D a c) (D b d)) d := by
      rw [s _ _ d,g,s (D a c) _ d,g,s]
    have u := congrArg (fun x => D x (D z d)) e
    simpa only [recover z D right g] using u

def cut (x y : Bool) := x && !y

/-- The six rigid moves of a triangle, represented by an orientation
and an offset, with right division as comparison. -/
abbrev Move := Bool × Fin 3
def divide (p q : Move) : Move :=
  (xor p.1 q.1, if p.1 = q.1 then p.2 - q.2 else p.2 + q.2)

theorem independent :
    ((∀ x, cut x false = x) ∧ (∀ x, cut x x = false) ∧ Schedule cut ∧ ¬ Drift cut) ∧
    ((∀ x, divide x (false,0) = x) ∧ (∀ x, divide x x = (false,0)) ∧
      Drift divide ∧ ¬ Schedule divide) := by
  refine ⟨?_,?_,?_,?_,?_⟩
  · unfold Schedule Drift; decide
  · rintro ⟨a,b⟩; revert a b; decide
  · rintro ⟨a,b⟩; revert a b; decide
  · rintro ⟨a,b⟩ ⟨c,d⟩ ⟨u,v⟩
    cases a <;> cases c <;> cases u <;> revert b d v <;> decide
  · intro h
    have e := h (false,0) (true,0) (false,1)
    exact (by decide : divide (divide (false,0) (true,0)) (false,1) ≠
       divide (divide (false,0) (false,1)) (true,0)) e

end UHM.OrderTest
