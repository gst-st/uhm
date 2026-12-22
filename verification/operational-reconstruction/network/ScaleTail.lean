import Std
set_option autoImplicit false

/-! A common loss of distinctions under all sufficiently long
experiments. No selected input history or preferred final state. -/
namespace UHM.ScaleTail
universe u v w
variable {A : Type u} {X : Type v} (f : A → X → X)

def run (w : List A) (x : X) := w.foldl (fun y a => f a y) x

theorem run_append (w t : List A) (x : X) :
    run f (w ++ t) x = run f t (run f w x) := List.foldl_append

def By (n : Nat) (x y : X) := ∀ w : List A, n ≤ w.length → run f w x = run f w y
def Tail (x y : X) := ∃ n, By f n x y
def Can (x y : X) := ∃ w, run f w x = run f w y
def Common := ∀ ⦃x y⦄, Can f x y → Tail f x y
def Cancels := ∀ a x y, Tail f (f a x) (f a y) → Tail f x y
def LimitAt (n : Nat) := ∀ w : List A, n ≤ w.length → ∀ x y,
    run f w x = run f w y ↔ Tail f x y

variable {f} {x y z : X} {n m : Nat}

theorem By.later (h : By f n x y) (le : n ≤ m) : By f m x y :=
  fun w len => h w (Nat.le_trans le len)

theorem By.eqv (f : A → X → X) (n : Nat) : Equivalence (By f n) :=
  ⟨fun _ _ _ => rfl,fun h w le => (h w le).symm,fun h g w le => (h w le).trans (g w le)⟩

theorem zero : By f 0 x y ↔ x = y :=
  ⟨fun h => h [] (Nat.zero_le _),fun h _ _ => congrArg _ h⟩

theorem succ : By f (n+1) x y ↔ ∀ a, By f n (f a x) (f a y) := by
  constructor
  · exact fun h a w le => h (a::w) (Nat.succ_le_succ le)
  · intro h w le
    cases w with
    | nil => exact False.elim (Nat.not_succ_le_zero _ le)
    | cons a w => exact h a w (Nat.le_of_succ_le_succ le)

theorem Tail.eqv (f : A → X → X) : Equivalence (Tail f) := by
  refine ⟨fun x => ⟨0,zero.mpr rfl⟩,?_,?_⟩
  · rintro _ _ ⟨n,h⟩
    exact ⟨n,(By.eqv f n).symm h⟩
  · rintro _ _ _ ⟨m,h⟩ ⟨n,g⟩
    exact ⟨max m n,(By.eqv f _).trans (h.later (Nat.le_max_left _ _))
      (g.later (Nat.le_max_right _ _))⟩

theorem By.step (h : By f n x y) (a : A) : By f n (f a x) (f a y) :=
  succ.mp (h.later (Nat.le_succ _)) a

theorem Tail.step (h : Tail f x y) (a : A) : Tail f (f a x) (f a y) := by
  obtain ⟨n,e⟩ := h
  exact ⟨n,e.step a⟩

theorem Tail.can (h : Tail f x y) (a : A) : Can f x y := by
  obtain ⟨n,e⟩ := h
  exact ⟨List.replicate n a,e _ (by simp)⟩

theorem pull (cancel : Cancels f) (w : List A)
    (h : Tail f (run f w x) (run f w y)) : Tail f x y := by
  induction w generalizing x y with
  | nil => exact h
  | cons a w ih => exact cancel a x y (ih h)

theorem collapse_iff : Common f ↔ Cancels f := by
  constructor
  · intro c a x y eq
    obtain ⟨w,e⟩ := eq.can a
    exact c ⟨a::w,e⟩
  · rintro h x y ⟨w,e⟩
    exact pull h w (by rw [e]; exact (Tail.eqv _).refl _)

theorem enough (converges : LimitAt f n) : Common f := by
  rintro x y ⟨w,h⟩
  cases w with
  | nil => exact ⟨0,zero.mpr h⟩
  | cons a w =>
    apply (converges ((a::w) ++ List.replicate n a) (by simp; omega) x y).mp
    rw [run_append,run_append,h]

def space (f : A → X → X) : Setoid X := ⟨Tail f,Tail.eqv f⟩
abbrev Core (f : A → X → X) := Quotient (space f)
def label (f : A → X → X) (x : X) : Core f := Quotient.mk _ x

theorem label_eq : label f x = label f y ↔ Tail f x y :=
  ⟨fun e => Quotient.exact e,fun h => Quotient.sound h⟩

def onCore (f : A → X → X) (a : A) : Core f → Core f :=
  Quotient.lift (fun x => label f (f a x)) (fun _ _ h => label_eq.mpr (Tail.step h a))

theorem core_iff : Common f ↔ ∀ a, Function.Injective (onCore f a) := by
  rw [collapse_iff]
  constructor
  · intro h a
    intro i j
    induction i using Quotient.ind with
    | _ x =>
      induction j using Quotient.ind with
      | _ y => exact fun eq => label_eq.mpr (h a x y (label_eq.mp eq))
  · exact fun h a x y e => label_eq.mp (h a (label_eq.mpr e))

/-- Any exact representation with cancellable steps factors uniquely
through the tail classes. This clause does not assume Common. -/
theorem universal {Y : Type w} (g : A → Y → Y) (q : X → Y)
    (square : ∀ a x, q (f a x) = g a (q x)) (inj : ∀ a, Function.Injective (g a))
    (a : A) : ∃ lift : Core f → Y, (∀ x, lift (label f x) = q x) ∧
      ∀ h : Core f → Y, (∀ x, h (label f x) = q x) → ∀ i, h i = lift i := by
  have back (w : List A) : ∀ x y, run f w x = run f w y → q x = q y := by
    induction w with
    | nil => exact fun _ _ e => congrArg q e
    | cons b w ih =>
      intro x y e
      apply inj b
      rw [← square,← square]
      exact ih _ _ e
  have respects : ∀ x y, Tail f x y → q x = q y := by
    intro x y e
    obtain ⟨w,h⟩ := e.can a
    exact back w x y h
  refine ⟨Quotient.lift q respects,fun _ => rfl,?_⟩
  intro h e i
  induction i using Quotient.ind with
  | _ x => exact e x

theorem persistent (a : A) (inj : Function.Injective (f a)) (h : Tail f x y) : x = y := by
  obtain ⟨n,e⟩ := h
  induction n generalizing x y with
  | zero => exact zero.mp e
  | succ n ih => exact inj (ih (succ.mp e a))

end UHM.ScaleTail
