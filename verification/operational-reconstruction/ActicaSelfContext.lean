import ActicaFreeLaw
set_option autoImplicit false

/-! No arbitrary numerical reading. The one proposition used here is
stability under self-application. It need not be decidable, and we do
not assume its physical registration. Contexts may use either slot. -/
namespace UHM.SelfContext
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open FreeLaw
variable {X Y : Type} (m : X → X → X)

def fixed (x : X) := m x x = x

def system : System X (X ⊕ X) Unit Prop where
  step
    | .inl a => m a
    | .inr b => fun x => m x b
  read _ := fixed m

def stable (R : Setoid X) : Prop :=
  (∀ a b x y, R.r a b → R.r x y → R.r (m a x) (m b y)) ∧
  (∀ x y, R.r x y → (fixed m x ↔ fixed m y))

def indist : Setoid X :=
  ⟨Equivalent (system m), equivalent_refl _, equivalent_symm _, equivalent_trans _⟩

theorem natural : stable m (indist m) := by
  refine ⟨fun a b x y ab xy => equivalent_trans (system m)
    (equivalent_step _ ab (.inr x)) (equivalent_step _ xy (.inl b)), ?_⟩
  intro x y e
  exact iff_of_eq (e _ (.seed ()))

/-- The largest congruence compatible with self-stability. -/
theorem maximal (R : Setoid X) (h : stable m R) (x y : X) (e : R.r x y) :
    (indist m).r x y := by
  intro f hf
  induction hf generalizing x y with
  | seed => exact propext (h.2 _ _ e)
  | pullback a _ _ ih =>
    cases a with
    | inl b => exact ih _ _ (h.1 _ _ _ _ (R.iseqv.refl b) e)
    | inr b => exact ih _ _ (h.1 _ _ _ _ e (R.iseqv.refl b))

/-- A closed part of an Actica source. No observer or partition is in
the embedding. Self-stability is reflected as well as preserved. -/
structure Part (S : Actica13Sig) where
  point : X → S.C.Obj
  inj : Function.Injective point
  active : ∀ x, S.IsA (S.ρ (point x))
  acts : ∀ a x, S.act (point a) (point x) = point (m a x)

variable {m} {S : Actica13Sig} (p : Part m S)

def Part.view : Setoid X where
  r x y := (indist S.act).r (p.point x) (p.point y)
  iseqv := ⟨fun _ => (indist S.act).iseqv.refl _,
    fun e => (indist S.act).iseqv.symm e,
    fun e f => (indist S.act).iseqv.trans e f⟩

theorem Part.actual (sat : SatA4 S) (a x : X) :
    (S.eval (S.ρ (p.point a))).obj (p.point x) = p.point (m a x) :=
  (sat _ _).symm.trans (p.acts a x)

theorem Part.reflects (x : X) : fixed S.act (p.point x) ↔ fixed m x := by
  unfold fixed
  rw [p.acts]
  exact p.inj.eq_iff

theorem Part.respects : stable m p.view := by
  constructor
  · intro a b x y ab xy
    change (indist S.act).r (p.point _) (p.point _)
    rw [← p.acts,← p.acts]
    exact (natural S.act).1 _ _ _ _ ab xy
  · intro x y e
    rw [← p.reflects,← p.reflects]
    exact (natural S.act).2 _ _ e

theorem Part.internal (x y : X) (e : p.view.r x y) : (indist m).r x y :=
  maximal m _ p.respects _ _ e

/-- Every passive attribution recovered from the entire internal history
must be constant on the corresponding classes. No first-person premise. -/
theorem decodes (f : X → Y) :
    (∃ g : Quotient p.view → Y, ∀ x, g (Quotient.mk p.view x) = f x) ↔
    ∀ x y, p.view.r x y → f x = f y := by
  constructor
  · rintro ⟨g,h⟩ x y e
    rw [← h,← h]
    exact congrArg g (Quotient.sound e)
  · intro h
    exact ⟨Quotient.lift f (fun a b => h a b),fun _ => rfl⟩

end UHM.SelfContext
