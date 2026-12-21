import ActicaRecontactTime
set_option autoImplicit false

/-! A test on independent ordinal comparisons. No numerical response
scale, trichotomy of all reports, or private phenomenal state is assumed. -/
namespace UHM.NeedOrder
variable {X : Type} {R : X → X} {d : X → Nat} {L : X → X → Prop}

/-- One recovery step consumes one unit until the first arrival. -/
def Countdown (R : X → X) (d : X → Nat) := ∀ x, d (R x) = d x - 1

/-- L x y means "no sharper in x than in y" on this single aspect. -/
structure Coherent (R : X → X) (d : X → Nat) (L : X → X → Prop) : Prop where
  chain : ∀ {x y z}, L x y → L y z → L x z
  base : ∀ x y, d x = 0 → d y = 0 → L x y
  step : ∀ x y, 0 < d x → 0 < d y → (L x y ↔ L (R x) (R y))

theorem reverse (h : Coherent R d L) : Coherent R d (fun x y => L y x) :=
  ⟨fun ab bc => h.chain bc ab,fun x y a b => h.base y x b a,fun x y a b => h.step y x b a⟩

theorem same (r : Countdown R d) (h : Coherent R d L)
    {x y : X} (e : d x = d y) : L x y := by
  suffices aux : ∀ n a b, d a = n → d b = n → L a b from aux _ x y rfl e.symm
  intro n
  induction n with
  | zero => exact h.base
  | succ n ih =>
    intro a b u v
    exact (h.step _ _ (by omega) (by omega)).mpr
      (ih _ _ (by rw [r,u]; rfl) (by rw [r,v]; rfl))

variable {z u : X}

theorem adjacent (r : Countdown R d) (h : Coherent R d L)
    (zero : d z = 0) (one : d u = 1) (x y : X) (gap : d y = d x + 1) :
    L x y ↔ L z u := by
  suffices aux : ∀ n a b, d a = n → d b = n+1 → (L a b ↔ L z u) from
    aux _ x y rfl gap
  intro n
  induction n with
  | zero =>
    intro a b m n
    exact ⟨fun e => h.chain (same r h (zero.trans m.symm))
      (h.chain e (same r h (n.trans one.symm))),
      fun e => h.chain (same r h (m.trans zero.symm))
        (h.chain e (same r h (one.trans n.symm)))⟩
  | succ n ih =>
    intro a b m l
    exact (h.step _ _ (by omega) (by omega)).trans
      (ih _ _ (by rw [r,m]; rfl) (by rw [r,l]; rfl))

theorem along (r : Countdown R d) (h : Coherent R d L)
    (zero : d z = 0) (one : d u = 1) (anchor : L z u)
    {x y : X} (le : d x ≤ d y) : L x y := by
  suffices aux : ∀ n b, d b = n → d x ≤ n → L x b from aux _ y rfl le
  intro n
  induction n with
  | zero =>
    intro b m l
    exact same r h (by omega)
  | succ n ih =>
    intro b m l
    rcases Nat.eq_or_lt_of_le l with eq|lt
    · exact same r h (eq.trans m.symm)
    have k : d (R b) = n := by rw [r,m]; rfl
    exact h.chain (ih _ k (by omega)) ((adjacent r h zero one (R b) b (by omega)).mpr anchor)

/-- A single independently oriented pair suffices even if comparability
of arbitrary states was never assumed. -/
theorem orient (r : Countdown R d) (h : Coherent R d L)
    (zero : d z = 0) (one : d u = 1) (anchor : L z u) (strict : ¬ L u z)
    (x y : X) : L x y ↔ d x ≤ d y := by
  refine ⟨?_,fun le => along r h zero one anchor le⟩
  intro cmp
  apply Nat.le_of_not_gt
  intro gt
  have k := r x
  have back := h.chain cmp (along r h zero one anchor (show d y ≤ d (R x) by omega))
  exact strict ((adjacent r (reverse h) zero one (R x) x (by omega)).mp back)

theorem classify (r : Countdown R d) (h : Coherent R d L)
    (zero : d z = 0) (one : d u = 1)
    (test : (L z u ∧ ¬L u z) ∨ (L u z ∧ ¬L z u) ∨ (L z u ∧ L u z)) :
    (∀ x y, L x y ↔ d x ≤ d y) ∨ (∀ x y, L x y ↔ d y ≤ d x) ∨ (∀ x y, L x y) := by
  have tie (a : L z u) (b : L u z) (x y : X) : L x y := by
    rcases Nat.le_total (d x) (d y) with le|ge
    · exact along r h zero one a le
    exact along r (reverse h) zero one b ge
  rcases test with ⟨a,b⟩|⟨b,a⟩|⟨a,b⟩
  · exact .inl (orient r h zero one a b)
  · exact .inr (.inl (fun x y => orient r (reverse h) zero one b a y x))
  exact .inr (.inr (tie a b))

theorem canonical (r : Countdown R d) : Coherent R d (fun x y => d x ≤ d y) := by
  refine ⟨fun a b => Nat.le_trans a b,fun _ _ a b => Nat.le_of_eq (a.trans b.symm),?_⟩
  intro x y hx hy
  change d x ≤ d y ↔ d (R x) ≤ d (R y)
  rw [r,r]
  exact ⟨fun _ => by omega,fun _ => by omega⟩

theorem uniform (R : X → X) (d : X → Nat) : Coherent R d (fun _ _ => True) :=
  ⟨fun _ _ => trivial,fun _ _ _ _ => trivial,fun _ _ _ _ => Iff.rfl⟩

end UHM.NeedOrder
