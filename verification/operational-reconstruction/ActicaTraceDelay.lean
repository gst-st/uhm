import ActicaEffect
set_option autoImplicit false

/-! A local test for loss of future experimental distinctions.
The distinguished production is a member of the executable alphabet.
The pullback of the readout along it must be checked independently. -/
namespace UHM.TraceDelay
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Bell
open OperationalNetwork.Actica.Tail (repeatVisit)
variable {X A O V : Type} (S : System X A O V) (d : A)

def Protects := ∀ o x, S.read o (S.step d x) = S.read o x

def Reflects := ∀ x y, Equivalent S (S.step d x) (S.step d y) → Equivalent S x y

/-- A single translated program per operation, with no dependence on
the old state. The comparison is experimental, not literal equality. -/
def Postpone := ∀ a, ∃ w, ∀ x,
  Equivalent S (run S w (S.step d x)) (S.step d (S.step a x))

def Stable := ∀ x y, Equivalent S (S.step d x) (S.step d y) → ∀ a,
  Equivalent S (S.step d (S.step a x)) (S.step d (S.step a y))

theorem follow {x y : X} (e : Equivalent S x y) (w : List A) :
    Equivalent S (run S w x) (run S w y) := by
  induction w generalizing x y with
  | nil => exact e
  | cons a w ih => exact ih (equivalent_step S e a)

theorem localLaw (h : Postpone S d) : Stable S d := by
  intro x y eq a
  obtain ⟨w,g⟩ := h a
  exact equivalent_trans S (equivalent_symm S (g x))
    (equivalent_trans S (follow S eq w) (g y))

/-- No bound on the number of profiles is needed in either direction. -/
theorem criterion (safe : Protects S d) : Reflects S d ↔ Stable S d := by
  constructor
  · intro r x y e a
    exact equivalent_step S (equivalent_step S (r x y e) a) d
  · intro stable x y e
    apply (equivalent_iff_all_words S x y).mpr
    intro o w
    induction w generalizing x y with
    | nil =>
      exact (safe o x).symm.trans ((e _ (.seed o)).trans (safe o y))
    | cons a w ih => exact ih _ _ (stable x y e a)

theorem next (safe : Protects S d) (h : Postpone S d) :
    Reflects S d := (criterion S d safe).mpr (localLaw S d h)

theorem forward {x y : X} (e : Equivalent S x y) (i : Nat) :
    Equivalent S (orbit (S.step d) i x) (orbit (S.step d) i y) := by
  induction i with
  | zero => exact e
  | succ i ih => exact equivalent_step S ih d

theorem back (h : Reflects S d) (i : Nat) (x y : X)
    (e : Equivalent S (orbit (S.step d) i x) (orbit (S.step d) i y)) :
    Equivalent S x y := by
  induction i with
  | zero => exact e
  | succ i ih => exact ih (h _ _ e)

def Period (x : X) (p : Nat) := Equivalent S (orbit (S.step d) p x) x

/-- Merely an upper bound on a common multiple, not the waiting cost
of a receiver with extra information or a proposed physical clock. -/
def common : Nat → Nat
  | 0 => 1
  | n+1 => common n * (n+1)

theorem positive (m : Nat) : 0 < common m := by
  induction m with
  | zero => exact Nat.zero_lt_one
  | succ m ih => exact Nat.mul_pos ih (Nat.succ_pos _)

theorem divides {p m : Nat} (pos : 0 < p) (le : p ≤ m) : p ∣ common m := by
  induction m with
  | zero => omega
  | succ m ih =>
    by_cases e : p = m+1
    · subst p
      exact Nat.dvd_mul_left _ _
    · exact Nat.dvd_trans (ih (by omega)) (Nat.dvd_mul_right _ _)

theorem multiple {x : X} {p m : Nat} (rep : Period S d x p) (div : p ∣ m) :
    Period S d x m := by
  obtain ⟨u,rfl⟩ := div
  unfold Period
  induction u with
  | zero => exact equivalent_refl S x
  | succ u ih =>
    rw [Nat.mul_succ,← EffectRetention.plus]
    exact equivalent_trans S (forward S d ih p) rep

variable {B : Type} (keys : List B) (read : X → B)
    (covered : ∀ b, b ∈ keys) (sufficesFor : ∀ x y, read x = read y → Equivalent S x y)
include covered sufficesFor in
theorem period (reflect : Reflects S d) (x : X) :
    ∃ p, 0 < p ∧ p ≤ keys.length ∧ Period S d x p := by
  obtain ⟨i,j,lt,le,e⟩ := repeatVisit keys covered (fun k => read (orbit (S.step d) k x))
  refine ⟨j-i,by omega,by omega,back S d reflect i _ _ ?_⟩
  rw [EffectRetention.plus,show j-i+i = j by omega]
  exact equivalent_symm S (sufficesFor _ _ e)

theorem prependRun (a : A) (w : List A) (n : Nat) (x : X) :
    run S (List.replicate n a ++ w) x = run S w (orbit (S.step a) n x) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ,List.cons_append,run,ih]
    have eq := EffectRetention.plus (S.step a) 1 n x
    rw [Nat.add_comm] at eq
    rw [show orbit (S.step a) n (S.step a x) = orbit (S.step a) (n+1) x from eq]

theorem delay {n : Nat} (pos : 0 < n) (turn : ∀ x, Period S d x n) :
    Postpone S d := by
  intro a
  refine ⟨List.replicate (n-1) d ++ [a,d],?_⟩
  intro x
  rw [prependRun]
  have eq := EffectRetention.plus (S.step d) 1 (n-1) x
  rw [Nat.add_sub_of_le pos] at eq
  rw [show orbit (S.step d) (n-1) (S.step d x) = orbit (S.step d) n x from eq]
  exact equivalent_step S (equivalent_step S (turn x) a) d

include covered sufficesFor in
theorem finite (safe : Protects S d) : Reflects S d ↔ Postpone S d := by
  refine ⟨fun r => delay S d (positive keys.length) ?_,next S d safe⟩
  intro x
  obtain ⟨p,pos,le,rep⟩ := period S d keys read covered sufficesFor r x
  exact multiple S d rep (divides pos le)

end UHM.TraceDelay
