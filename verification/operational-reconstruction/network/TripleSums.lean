import TripleBase

/-! Constructive scalar and incidence identities for the seven-site instrument. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]
variable {n m : Nat}

theorem step (f : Fin (n + 1) → F) :
    total f = f 0 + total (fun i : Fin n => f i.succ) := Fin.foldr_succ _ _

theorem sum_eq {f g : Fin n → F} (h : ∀ i, f i = g i) : total f = total g :=
  congrArg total (funext h)

theorem sum_zero (n : Nat) : total (fun _ : Fin n => (0 : F)) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [step, zero_add, ih]

theorem sum_add (f g : Fin n → F) :
    total (fun i => f i + g i) = total f + total g := by
  induction n with
  | zero => exact (add_zero (0 : F)).symm
  | succ n ih =>
    rw [step, step f, step g, ih, add_assoc, add_left_comm (g 0), add_assoc]

theorem sum_mul (c : F) (f : Fin n → F) :
    total (fun i => c * f i) = c * total f := by
  induction n with
  | zero => exact (mul_zero c).symm
  | succ n ih => rw [step, step f, ih, left_distrib]

theorem sum_sub (f g : Fin n → F) :
    total (fun i => f i - g i) = total f - total g := by
  simp only [sub_eq_add_neg, sum_add]
  rw [show (fun i => -g i) = (fun i => (-1 : F) * g i) from
    funext fun _ => by rw [Ring.neg_mul, one_mul], sum_mul, Ring.neg_mul, one_mul]

theorem sum_swap (f : Fin n → Fin m → F) :
    total (fun i => total (f i)) = total (fun j => total (fun i => f i j)) := by
  induction n with
  | zero => exact (sum_zero m).symm
  | succ n ih =>
    rw [step, ih (fun i => f i.succ)]
    simp only [step (n := n), sum_add]

theorem sum_only (f : Fin n → F) (j : Fin n) (h : ∀ i, i ≠ j → f i = 0) :
    total f = f j := by
  induction n with
  | zero => exact Fin.elim0 j
  | succ n ih =>
    rw [step]
    cases j using Fin.cases with
    | zero =>
      rw [sum_eq (g := fun _ => 0) (fun i => h _ (Fin.succ_ne_zero i)), sum_zero, add_zero]
    | succ j =>
      rw [h 0 (Fin.succ_ne_zero j).symm, zero_add]
      exact ih _ j (fun i hij => h _ (fun he => hij (Fin.succ_inj.mp he)))

theorem sum_delta (p : Fin n → F) (j : Fin n) :
    total (fun i => if i = j then p i else 0) = p j := by
  rw [sum_only _ j (fun _ h => ite_eq_right h), ite_eq_left rfl]

theorem sum_const (c : F) (n : Nat) : total (fun _ : Fin n => c) = ((Nat.cast n) : F) * c := by
  induction n with
  | zero => rw [natCast_zero, zero_mul]; rfl
  | succ n ih => rw [step, ih, natCast_succ, right_distrib, one_mul, add_comm]

theorem cancel {a x y : F} (ha : a ≠ 0) (eq : a * x = a * y) : x = y := by
  have h := congrArg (a⁻¹ * ·) eq
  simpa only [← mul_assoc, Field.inv_mul_cancel ha, one_mul] using h

theorem vanishes {a x : F} (ha : a ≠ 0) (eq : a * x = 0) : x = 0 :=
  cancel ha (eq.trans (mul_zero _).symm)

theorem nzprod {a b : F} (ha : a ≠ 0) (hb : b ≠ 0) : a * b ≠ 0 :=
  fun h => hb (vanishes ha h)

theorem mul_sub (a b c : F) : a * (b - c) = a * b - a * c := by
  rw [sub_eq_add_neg, left_distrib, Ring.mul_neg, sub_eq_add_neg]

theorem sub_mul (a b c : F) : (a - b) * c = a * c - b * c := by
  rw [sub_eq_add_neg, right_distrib, Ring.neg_mul, sub_eq_add_neg]

theorem div_out {y : F} (x : F) (hy : y ≠ 0) : y * (x / y) = x := by
  rw [mul_comm, Field.div_mul_cancel hy]

def nodeSum (w : Fin 35 → F) (i : Fin 7) : F :=
  total fun b => if has b i then w b else 0

theorem gate_sum (p : Fin 7 → F) (b : Fin 35) :
    total (fun i => if has b i then p i else 0) = mass p b := by
  let a := (triple b).1
  let c := (triple b).2.1
  let d := (triple b).2.2
  have ac : a ≠ c := Fin.ne_of_lt (triple_order b).1
  have cd : c ≠ d := Fin.ne_of_lt (triple_order b).2
  have ad : a ≠ d := Fin.ne_of_lt (Fin.lt_trans (triple_order b).1 (triple_order b).2)
  change _ = p a + p c + p d
  rw [← sum_delta p a, ← sum_delta p c, ← sum_delta p d, ← sum_add, ← sum_add]
  apply sum_eq
  intro i
  have hh : has b i = true ↔ i = a ∨ i = c ∨ i = d := by
    simp [has, a, c, d, Fin.ext_iff, _root_.or_assoc]
  by_cases ha : i = a
  · subst i; simp [hh, ac, ad, add_zero]
  by_cases hc : i = c
  · subst i; simp [hh, ha, cd, zero_add, add_zero]
  simp [hh, ha, hc, zero_add]

end UHM.Triples
