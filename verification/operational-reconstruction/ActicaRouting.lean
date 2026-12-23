import MathFoundations.Autogeny.ActionObservation
set_option autoImplicit false

/-! Recover a binary action from allowed transitions and a proposed
partition. The enumeration may change the representative, never its
class. No transitivity assumption is needed for a single step. -/
namespace UHM.Routing

variable {X : Type} (P : X → X → Prop) (R : Setoid X)

def Lift : Prop :=
  ∀ x x' y, R.r x x' → P x y → ∃ y', P x' y' ∧ R.r y y'

/-- Reach a representative of the target class if possible. -/
def Good (a x z : X) : Prop :=
  P x z ∧ (R.r a z ∨ (z = x ∧ ∀ y, P x y → ¬ R.r a y))

theorem related (h : Lift P R) {a b x y u v : X}
    (ab : R.r a b) (xy : R.r x y) (f : Good P R a x u) (g : Good P R b y v) :
    R.r u v := by
  obtain ⟨pu,hit|⟨rfl,miss⟩⟩ := f <;> obtain ⟨pv,ok|⟨rfl,no⟩⟩ := g
  · exact R.iseqv.trans (R.iseqv.symm hit) (R.iseqv.trans ab ok)
  · obtain ⟨w,pw,uw⟩ := h x _ u xy pu
    exact False.elim (no w pw (R.iseqv.trans (R.iseqv.symm ab) (R.iseqv.trans hit uw)))
  · obtain ⟨w,pw,vw⟩ := h y _ v (R.iseqv.symm xy) pv
    exact False.elim (miss w pw (R.iseqv.trans ab (R.iseqv.trans ok vw)))
  · exact xy

variable [DecidableRel P] [DecidableRel R.r]

def select (xs : List X) (a x : X) : X :=
  if P x a then a else (xs.find? fun z => decide (P x z ∧ R.r a z)).getD x

theorem selectGood (xs : List X) (all : ∀ x, x ∈ xs) (refl : ∀ x, P x x) (a x : X) :
    Good P R a x (select P R xs a x) := by
  unfold select
  split
  · next ok => exact ⟨ok,.inl (R.iseqv.refl _)⟩
  cases found : xs.find? (fun z => decide (P x z ∧ R.r a z)) with
  | some y =>
    have test := List.find?_some found
    obtain ⟨py,ay⟩ := of_decide_eq_true test
    exact ⟨py,.inl ay⟩
  | none =>
    refine ⟨refl _,.inr ⟨rfl,fun y py ay => ?_⟩⟩
    exact List.find?_eq_none.mp found y (all y) (decide_eq_true ⟨py,ay⟩)

theorem route (xs : List X) (all : ∀ x, x ∈ xs) (refl : ∀ x, P x x) (h : Lift P R) :
    ∃ m : X → X → X, (∀ a x, P x (m a x)) ∧
      (∀ a x, P x a → m a x = a) ∧
      (∀ a b x y, R.r a b → R.r x y → R.r (m a x) (m b y)) := by
  have good := selectGood P R xs all refl
  refine ⟨select P R xs,fun a x => (good a x).1,?_,?_⟩
  · exact fun a x p => ite_eq_left p
  · exact fun a b x y ab xy => related P R h ab xy (good a x) (good b y)

end UHM.Routing
