import ActicaContactTrace
set_option autoImplicit false

/-! Two moving pairs. The first supplies a transformation by its actual
contacts. A refusal routes the second pair's own address through the first
before the next production. No counter, table of target views or address
of a successful probe is an input to the wiring. -/
namespace UHM.ContactTrace
open ContactTransport ActicaContactFormation
variable {X : Type} {L : X → X → X} {P : X → X}

def Reverses (P f : X → X) := ∀ x, P (f (P x)) = f x

structure Aligned (L : X → X → X) (P : X → X) (q : X × X) : Prop where
  flip : Reverses P (L q.2)
  commute : ∀ x, effect L q (P x) = P (effect L q x)

/-- The address of the ordinary update is q.2. Only its path changes. -/
def feedback (L : X → X → X) (p q : X × X) :=
  applyPair L (effect L p q.2) q

theorem wired (L : X → X → X) (p q : X × X) :
    (plant L).prod q ((plant L).desc q) 1 = some (renew L q) ∧
    (plant L).prod q (L p.2 (L p.1 ((plant L).desc q))) 1 =
      some (feedback L p q) := ⟨rfl,rfl⟩

variable (law : Law L)
include law

private theorem along (p : X × X) (b x : X) :
    L (effect L p b) (effect L p x) = effect L p (L b x) := by
  simp only [effect,Function.comp_apply,law.moves]

/-- The double step is forced, not programmed. Conversely, if it occurs
on every probe, the actual address reverses P. -/
theorem square (p q : X × X) :
    (∀ x, effect L (feedback L p q) x = effect L p (effect L p (effect L q x))) ↔
    Reverses (effect L p) (L q.2) := by
  have onto : Function.Surjective (effect L p) := by
    intro z
    obtain ⟨y,rfl⟩ := law.onto p.2 z
    obtain ⟨x,rfl⟩ := law.onto p.1 y
    exact ⟨x,rfl⟩
  have inj : Function.Injective (effect L p) :=
    (law.cancel p.2).comp (law.cancel p.1)
  have step (x : X) : effect L (feedback L p q) x =
      L (effect L p q.2) (L q.1 x) :=
    congrFun (incoming law.consistency q (effect L p q.2)) x
  constructor
  · intro h x
    obtain ⟨y,hx⟩ := law.onto q.1 (effect L p x)
    have e := (step y).symm.trans (h y)
    change _ = effect L p (effect L p (L q.2 (L q.1 y))) at e
    rw [hx,along law] at e
    exact (inj e).symm
  · intro h x
    rw [step]
    obtain ⟨z,hz⟩ := onto (L q.1 x)
    change _ = effect L p (effect L p (L q.2 (L q.1 x)))
    rw [← hz,along law,h]

variable {q : X × X}

/-- Having placed an address, commutation of the pair gives reversal
at its new second site. No inverse operation is executed by the plant. -/
private theorem pass (onto : Function.Surjective P)
    (front : Reverses P (L q.1)) (central : ∀ x, effect L q (P x) = P (effect L q x)) :
    Aligned L P q := by
  refine ⟨?_,central⟩
  intro x
  obtain ⟨y,rfl⟩ := law.onto q.1 x
  obtain ⟨z,rfl⟩ := onto y
  rw [front]
  exact (central z).symm

theorem Aligned.waits (h : Aligned L P q) (onto : Function.Surjective P) (n : Nat) :
    Aligned L P (wait L q n) := by
  induction n with
  | zero => exact h
  | succ n ih =>
    apply pass law onto ih.flip
    rw [stable law.consistency]
    exact h.commute

theorem Aligned.advances (h : Aligned L P q) (p : X × X) (ep : effect L p = P)
    (onto : Function.Surjective P) :
    Aligned L P (feedback L p q) ∧
    ∀ x, effect L (feedback L p q) x = P (P (effect L q x)) := by
  subst P
  have step := (square law p q).mpr h.flip
  refine ⟨pass law onto ?_ ?_,step⟩
  · change Reverses (effect L p) (L (effect L p q.2))
    intro x
    obtain ⟨y,rfl⟩ := onto x
    rw [along law,along law,h.flip]
  · intro x
    rw [step,step,h.commute]

/-- Both priming contacts use the same anchor. Only the two seed rows
must be involutions. No assumptions on the other rows beyond Law. -/
theorem ready (a b : X) (ha : ∀ x, L a (L a x) = x) (hb : ∀ x, L b (L b x) = x)
    (q : X × X) :
    Aligned L (L b ∘ L a) (imprint L q a a) ∧ effect L (imprint L q a a) = id := by
  have e : effect L (imprint L q a a) = id :=
    ((formed law.consistency q a a 0).2).trans (funext ha)
  refine ⟨⟨?_,?_⟩,e⟩
  · change Reverses (L b ∘ L a) (L (D L a))
    rw [law.stable]
    intro x
    simp only [Function.comp_apply,ha,hb]
  · rw [e]
    exact fun _ => rfl

end UHM.ContactTrace
