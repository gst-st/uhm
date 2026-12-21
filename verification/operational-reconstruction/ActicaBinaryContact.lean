import ActicaIssuedContact
set_option autoImplicit false

/-! A deterministic contact reads at most two binary ports per output.
Neutrality means equivariance under a simultaneous reversal. No copy,
agreement, conservation or independence assumption enters the classification. -/
namespace UHM.BinaryContact

abbrev Rule := Bool → Bool → Bool
def Neutral (f : Rule) := ∀ u v, f (!u) (!v) = !(f u v)
def right (f : Rule) := f false false ^^ f false true

theorem form (f : Rule) : Neutral f ↔
    ∀ u v, f u v = ((if right f then v else u) ^^ f false false) := by
  constructor
  · intro h u v
    have tt : f true true = !(f false false) := h false false
    have tf : f true false = !(f false true) := h false true
    unfold right
    cases u
    · cases v <;> cases f false false <;> cases f false true <;> rfl
    cases v
    · rw [tf]; cases f false false <;> cases f false true <;> rfl
    rw [tt]; cases f false false <;> cases f false true <;> rfl
  intro h u v
  rw [h (!u) (!v),h u v]
  cases right f <;> cases f false false <;> cases u <;> cases v <;> rfl

/-- For aligned inputs in the same convention, neutrality allows
only projection if the common value has to be returned. -/
theorem retain {f : Rule} (h : Neutral f) :
    (∀ v, f v v = v) ↔ (∀ u v, f u v = if right f then v else u) := by
  constructor
  · intro e u v
    rw [(form f).mp h,e,Bool.xor_false]
  intro e v
  rw [e]; simp

/-- Interchanging the two participants just interchanges their outputs.
Neither ordering of the ports can be used to settle a disagreement. -/
theorem anonymous {f g : Rule} (h : Neutral f)
    (anon : ∀ u v, g u v = f v u) (u v : Bool) :
    (f u v = g u v) ↔ u = v := by
  rw [anon,(form f).mp h u v,(form f).mp h v u]
  cases right f <;> cases f false false <;> cases u <;> cases v <;> decide

/-- A third input changes the classification. -/
def majority (x y z : Bool) := (x && y) || (x && z) || (y && z)

theorem arity :
    (∀ x y z, majority (!x) (!y) (!z) = !(majority x y z)) ∧
    (∀ x, majority x x x = x) ∧
    ¬ ((∀ x y z, majority x y z = x) ∨
       (∀ x y z, majority x y z = y) ∨ (∀ x y z, majority x y z = z)) := by
  refine ⟨by decide,by decide,?_⟩
  rintro (a|b|c)
  · exact Bool.false_ne_true (a true false false)
  · exact Bool.false_ne_true (b false true false)
  exact Bool.false_ne_true (c false false true)

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact

abbrev Pair := Bool × Bool
def step (f g : Rule) (z : Pair) := (f z.1 z.2,g z.1 z.2)

/-- An arbitrary contact law is realized as an actual update. This is
a model construction, not a derivation of the choice of that law. -/
theorem issued (f g : Rule) (z : Pair) :
    let F := step f g
    let tag := fun _ : Pair => (f,g)
    let R := Rooted.rooted F z
    let A := Rooted.realization F tag
    let C := Rooted.certificate F tag (fun _ => rfl)
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc z) ∧
    (update C (⟨z,trivial⟩ : State A)).val = F z ∧
    R.act (Loom.loc z) (Loom.loc z) = Loom.loc (F z) ∧ A.sem (F z) = A.sem z := by
  have h := bridge (step f g) (fun _ => (f,g)) z (fun _ => 1) (fun _ => rfl) 1
  rw [count] at h
  exact h

/-- Exchange the mismatch with an auxiliary bit. The previous
mismatch is preserved on the side. -/
def exchange (s : Bool) (z : Bool × Bool × Bool) :=
  (z.1, z.1 ^^ s ^^ z.2.2, z.1 ^^ s ^^ z.2.1)

theorem exchangeLaw (s u v h : Bool) :
    exchange s (exchange s (u,v,h)) = (u,v,h) ∧
    ((exchange s (u,v,h)).2.1 = (u ^^ s) ↔ h = false) := by
  cases s <;> cases u <;> cases v <;> cases h <;> decide

end UHM.BinaryContact
