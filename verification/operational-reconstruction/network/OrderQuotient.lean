import ScaleTail
set_option autoImplicit false

/-! The finest exact quotient for unrestricted reordering of commands.
Each round preserves multiplicities. No observation is supplied to the
construction. A protected reading can be tested afterwards. -/
namespace UHM.OrderQuotient
open UHM.ScaleTail (run run_append)

variable {A B X Y : Type} (f : A → X → X) (R : X → X → Prop)

def Stable := ∀ a ⦃x y⦄, R x y → R (f a x) (f a y)

def Swaps := ∀ a b x, R (f a (f b x)) (f b (f a x))

def AllOrders := ∀ ⦃u v : List A⦄, u.Perm v → ∀ ⦃x y⦄, R x y → R (run f u x) (run f v y)

variable {f R} {x y : X}

theorem Stable.runWord (s : Stable f R) (w : List A) (h : R x y) :
    R (run f w x) (run f w y) := by
  induction w generalizing x y with
  | nil => exact h
  | cons a _ ih => exact ih (s a h)

/-- Singletons force stability. The two possible orders of a pair force
the generators. For sufficiency a shared suffix transports each swap. -/
theorem orders_iff (e : Equivalence R) :
    AllOrders f R ↔ Stable f R ∧ Swaps f R := by
  constructor
  · intro h
    exact ⟨fun a _ _ r => h (.refl [a]) r, fun a b x => h (.swap a b []) (e.refl x)⟩
  rintro ⟨s,swap⟩ u v p
  induction p with
  | nil => exact fun _ _ h => h
  | cons a _ ih => exact fun _ _ h => ih (s a h)
  | swap a b w =>
    intro x y h
    exact s.runWord w (e.trans (swap a b x) (s b (s a h)))
  | trans _ _ ih jh => exact fun x _ h => e.trans (ih (e.refl x)) (jh h)

inductive Same (f : A → X → X) : X → X → Prop
  | swap (a b : A) (x : X) : Same f (f a (f b x)) (f b (f a x))
  | refl (x : X) : Same f x x
  | symm {x y : X} : Same f x y → Same f y x
  | trans {x y z : X} : Same f x y → Same f y z → Same f x z
  | step (a : A) {x y : X} : Same f x y → Same f (f a x) (f a y)

theorem Same.eqv (f : A → X → X) : Equivalence (Same f) :=
  ⟨Same.refl, Same.symm, Same.trans⟩

theorem Same.orders (f : A → X → X) : AllOrders f (Same f) :=
  (orders_iff (Same.eqv f)).mpr ⟨Same.step, Same.swap⟩

theorem Same.respects (h : Same f x y) (e : Equivalence R) (s : Stable f R)
    (swap : Swaps f R) : R x y := by
  induction h with
  | swap a b z => exact swap a b z
  | refl z => exact e.refl z
  | symm _ ih => exact e.symm ih
  | trans _ _ ih jh => exact e.trans ih jh
  | step a _ ih => exact s a ih

theorem least (e : Equivalence R) (orders : AllOrders f R) (h : Same f x y) : R x y :=
  ((orders_iff e).mp orders).elim (h.respects e)

def space (f : A → X → X) : Setoid X := ⟨Same f, Same.eqv f⟩
abbrev Core (f : A → X → X) := Quotient (space f)
def label (f : A → X → X) (x : X) : Core f := Quotient.mk _ x

theorem label_eq : label f x = label f y ↔ Same f x y :=
  ⟨fun h => Quotient.exact h, fun h => Quotient.sound h⟩

def step (f : A → X → X) (a : A) : Core f → Core f :=
  Quotient.lift (fun x => label f (f a x)) (fun _ _ h => label_eq.mpr (.step a h))

theorem commute (a b : A) (z : Core f) : step f a (step f b z) = step f b (step f a z) := by
  induction z using Quotient.ind with
  | _ x => exact label_eq.mpr (.swap a b x)

theorem run_label (w : List A) (x : X) :
    run (step f) w (label f x) = label f (run f w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (f a x)

theorem core_orders {u v : List A} (p : u.Perm v) (z : Core f) :
    run (step f) u z = run (step f) v z := by
  induction z using Quotient.ind with
  | _ x =>
    exact (run_label u x).trans ((label_eq.mpr (Same.orders f p (.refl x))).trans
      (run_label v x).symm)

/-- The quotient can run a plan on its own states. Each implementation
can choose its order using all the information in its exact state. -/
theorem rounds_label (plan : B → Core f → List A) (order : B → X → List A)
    (legal : ∀ b x, (order b x).Perm (plan b (label f x))) (bs : List B) (x : X) :
    run (fun b z => run (step f) (plan b z) z) bs (label f x) =
      label f (run (fun b z => run f (order b z) z) bs x) := by
  induction bs generalizing x with
  | nil => rfl
  | cons b bs ih =>
    have h := (core_orders (legal b x) (label f x)).symm.trans (run_label _ _)
    exact (congrArg (run (fun b z => run (step f) (plan b z) z) bs) h).trans (ih _)

/-- Two schedulers may consult different exact states at each round.
Only the multiset of commands must agree across the class. Apply this
to any prefix to compare intermediate round boundaries as well. -/
theorem rounds (left right : B → X → List A)
    (agree : ∀ b x y, label f x = label f y → (left b x).Perm (right b y))
    (bs : List B) (start : label f x = label f y) :
    label f (run (fun b z => run f (left b z) z) bs x) =
      label f (run (fun b z => run f (right b z) z) bs y) := by
  induction bs generalizing x y with
  | nil => exact start
  | cons b _ ih =>
    exact ih (label_eq.mpr (Same.orders f (agree b x y start) (label_eq.mp start)))

/-- The unique factor of an exact map into a commuting system is
itself exact. The target may contain states outside the image. -/
theorem universal (g : A → Y → Y) (q : X → Y)
    (square : ∀ a x, q (f a x) = g a (q x))
    (comm : ∀ a b z, g a (g b z) = g b (g a z)) :
    ∃ lift : Core f → Y, (∀ x, lift (label f x) = q x) ∧
      (∀ a z, lift (step f a z) = g a (lift z)) ∧
      ∀ k : Core f → Y, (∀ x, k (label f x) = q x) → k = lift := by
  have respects (x y : X) (h : Same f x y) : q x = q y := by
    apply h.respects (R := fun x y => q x = q y) ⟨fun _ => rfl, Eq.symm, Eq.trans⟩
    · intro a u v eq
      rw [square, square, eq]
    · intro a b z
      rw [square, square, square, square, comm]
  refine ⟨Quotient.lift q respects, fun _ => rfl, ?_, ?_⟩
  · intro a z
    induction z using Quotient.ind with
    | _ x => exact square a x
  · intro k hk
    funext z
    induction z using Quotient.ind with
    | _ x => exact hk x

/-- Can we recover a prescribed reading after every future test,
including the empty test? Exactly when no such test detects a swap. -/
theorem reading_iff (r : X → Y) :
    (∃ read : Core f → Y, ∀ w x, read (run (step f) w (label f x)) = r (run f w x)) ↔
      ∀ a b x w, r (run f w (f a (f b x))) = r (run f w (f b (f a x))) := by
  constructor
  · rintro ⟨read,h⟩ a b x w
    rw [← h, ← h, label_eq.mpr (Same.swap (f := f) a b x)]
  intro swap
  let E := fun x y => ∀ w, r (run f w x) = r (run f w y)
  have eqv : Equivalence E :=
    ⟨fun _ _ => rfl, fun h w => (h w).symm, fun h k w => (h w).trans (k w)⟩
  have stable : Stable f E := fun a _ _ h w => h (a :: w)
  have respects (x y : X) (h : Same f x y) : r x = r y := h.respects eqv stable swap []
  refine ⟨Quotient.lift r respects, ?_⟩
  intro w x
  rw [run_label]
  rfl

theorem reading_orders (r : X → Y)
    (swap : ∀ a b x w, r (run f w (f a (f b x))) = r (run f w (f b (f a x))))
    {u v : List A} (p : u.Perm v) (w : List A) (x : X) :
    r (run f (u ++ w) x) = r (run f (v ++ w) x) := by
  obtain ⟨read,h⟩ := (reading_iff r).mpr swap
  rw [run_append, run_append, ← h, ← h, label_eq.mpr (Same.orders f p (.refl x))]

/-- One fixed order of two writes has a well-defined exact output.
Allowing both orders forces even the two Boolean states to coincide. -/
theorem fixed_order :
    let write : Bool → Bool → Bool := fun a _ => a
    (∀ x, run write [false,true] x = true ∧ run write [true,false] x = false) ∧
      label write false = label write true :=
  ⟨fun _ => ⟨rfl,rfl⟩, label_eq.mpr (.swap false true false)⟩

/-- A three-place shift register hides every swap at once. One more
shift exposes the first of the two commands at the last place. -/
theorem immediate_insufficient :
    let shift : Bool → Bool × Bool × Bool → Bool × Bool × Bool :=
      fun a z => (a,z.1,z.2.1)
    let r := fun z : Bool × Bool × Bool => z.2.2
    Swaps shift (fun x y => r x = r y) ∧
      ¬ (∃ read : Core shift → Bool, ∀ x, read (label shift x) = r x) := by
  intro shift r
  refine ⟨fun _ _ _ => rfl, ?_⟩
  rintro ⟨read,h⟩
  have eq := congrArg read (label_eq.mpr (Same.step (f := shift) false
    (.swap false true (false,false,false))))
  rw [h,h] at eq
  exact Bool.noConfusion eq

end UHM.OrderQuotient
