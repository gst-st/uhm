import OrbitConverse
import OrbitRigidity
import ContactFormation
set_option autoImplicit false

/-! Two exposed settings and two returns. The replay takes only two
stored actions and an anchor. The environment F occurs in theorems
and never in the transition that generates the next question or reply. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport
variable {X Y Z : Type} {L : X → X → X} {M : Y → Y → Y} {N : Z → Z → Z}
  {F : X → Y} {H : Y → Z}

def Preserves (L : X → X → X) (M : Y → Y → Y) (F : X → Y) :=
  ∀ x y, F (L x y) = M (F x) (F y)

def run (L : X → X → X) (p : X × X) (x : X) (n : Nat) :=
  Nat.repeat (effect L p) n x

def Sends (F : X → Y) (D : X → X) (R : Y → Y) :=
  ∀ x, F (D x) = R (F x)

theorem Preserves.compose (v : Preserves M N H) (u : Preserves L M F) :
    Preserves L N (H ∘ F) := by
  intro x y
  simp only [Function.comp_apply,u x y,v (F x) (F y)]

theorem Preserves.pair (u : Preserves L M F) (a b : X) :
    Sends F (effect L (a,b)) (effect M (F a,F b)) := by
  intro x
  change F (L b (L a x)) = M (F b) (M (F a) (F x))
  rw [u b,u a]

theorem Sends.path {p : X × X} {q : Y × Y}
    (h : Sends F (effect L p) (effect M q)) (x : X) (n : Nat) :
    F (run L p x n) = run M q (F x) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change F (effect L p (run L p x n)) = effect M q (run M q (F x) n)
    rw [h _,ih]

def Visits (L : X → X → X) (p : X × X) (x : X) :=
  ∀ y, ∃ n, run L p x n = y

/-- One complete trajectory is enough to test a proposed transfer,
including its closing step. No injectivity of the answer is required. -/
theorem fromPath {p : X × X} {q : Y × Y} {x : X} (v : Visits L p x) :
    (∀ n, F (run L p x n) = run M q (F x) n) ↔ Sends F (effect L p) (effect M q) := by
  constructor
  · intro ok t
    obtain ⟨n,rfl⟩ := v t
    rw [ok n]
    exact ok (n+1)
  exact fun h => h.path x

/-- Even if the reply collapses distinctions, the revised strategy
visits exactly the image. This also gives a blind spot certificate. -/
theorem range {p : X × X} {q : Y × Y} {x : X} (v : Visits L p x)
    (h : Sends F (effect L p) (effect M q)) (y : Y) :
    (∃ n, run M q (F x) n = y) ↔ ∃ t, F t = y := by
  constructor
  · rintro ⟨n,rfl⟩
    exact ⟨_,h.path x n⟩
  rintro ⟨t,rfl⟩
  obtain ⟨n,rfl⟩ := v t
  exact ⟨n,(h.path x n).symm⟩

theorem full {p : X × X} {q : Y × Y} {x : X} (v : Visits L p x)
    (h : Sends F (effect L p) (effect M q)) :
    Visits M q (F x) ↔ Function.Surjective F :=
  ⟨fun g y => (range v h y).mp (g y),fun g y => (range v h y).mpr (g y)⟩

end UHM.ContactLearning
