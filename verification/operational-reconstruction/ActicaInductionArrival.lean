import ActicaInductionPath
set_option autoImplicit false

/-! Time is counted in applications of a drive. No common metric
or choice of coordinates for settings and replies is required. -/
namespace UHM.ContactLearning
variable {X Y : Type} {L : X → X → X} {M : Y → Y → Y}
  {F : X → Y} {p : X × X} {q : Y × Y}

def Within (L : X → X → X) (p : X × X) (x y : X) (budget : Nat) :=
  ∃ n, n ≤ budget ∧ run L p x n = y

theorem noLater (h : Sends F (ContactTransport.effect L p) (ContactTransport.effect M q))
    {x y : X} {k : Nat} (w : Within L p x y k) : Within M q (F x) (F y) k := by
  obtain ⟨n,le,rfl⟩ := w
  exact ⟨n,le,(h.path x n).symm⟩

theorem noShortcuts (h : Sends F (ContactTransport.effect L p) (ContactTransport.effect M q)) :
    (∀ x y k, Within M q (F x) (F y) k ↔ Within L p x y k) ↔ Function.Injective F := by
  constructor
  · intro same x y eq
    obtain ⟨n,le,hit⟩ := (same x y 0).mp ⟨0,Nat.le_refl _,eq⟩
    rw [Nat.eq_zero_of_le_zero le] at hit
    exact hit
  intro inj x y k
  refine ⟨?_,noLater h⟩
  rintro ⟨n,le,hit⟩
  exact ⟨n,le,inj ((h.path x n).trans hit)⟩

end UHM.ContactLearning
