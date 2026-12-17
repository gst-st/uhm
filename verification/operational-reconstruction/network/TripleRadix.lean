import Std

/-! A packed comparison proves a pointwise inequality on *any*
nonnegative interpretation of the digit positions. Multiplicity lists
in this proof are logical objects. The checker never materialises them. -/
set_option autoImplicit false
namespace UHM.Triples.Radix
open Lean.Grind
abbrev B : Nat := 18446744073709551616
abbrev H : Nat := 9223372036854775808

def mask (n : Nat) := ((B^n-1)/(B-1))*H

theorem mask_step (n : Nat) : mask (n+1) = B * mask n + H := by
  have h : (B^n - 1) / (B-1) * (B-1) = B^n - 1 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      let q := (B^n - 1)/(B-1)
      have aux : B^(n+1) - 1 = (B*q+1)*(B-1) := by
        have p : 0 < B^n := Nat.pow_pos (by decide)
        rw [Nat.pow_succ', Nat.add_mul, Nat.mul_assoc B q, show q*(B-1) = _ from ih]
        unfold B at *; omega
      rw [aux, Nat.mul_div_cancel _ (by decide)]
  have a : B^(n+1)-1 = (B*((B^n-1)/(B-1))+1)*(B-1) := by
    have p : 0 < B^n := Nat.pow_pos (by decide)
    rw [Nat.pow_succ', Nat.add_mul, Nat.mul_assoc B _ (B-1), h]
    unfold B at *; omega
  unfold mask
  rw [a, Nat.mul_div_cancel _ (by decide), Nat.add_mul, Nat.one_mul, Nat.mul_assoc]

def pack : List Nat → Nat
  | [] => 0
  | i::xs => B^i + pack xs

def tail : List Nat → List Nat
  | [] => []
  | 0::xs => tail xs
  | (i+1)::xs => i :: tail xs

def heads : List Nat → Nat
  | [] => 0
  | 0::xs => heads xs + 1
  | (_+1)::xs => heads xs

theorem size (xs : List Nat) : heads xs + (tail xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    cases i <;> simp only [heads, tail, List.length_cons] <;> omega

theorem split (xs : List Nat) : pack xs = B * pack (tail xs) + heads xs := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    cases i with
    | zero => rw [pack, Nat.pow_zero, ih, tail, heads]; omega
    | succ i => rw [pack, Nat.pow_succ', ih, tail, heads, pack, Nat.mul_add]; omega

def Dominates (n a b : Nat) : Prop :=
  a < B^n ∧ b < B^n ∧ ((a + mask n - b) &&& mask n) = mask n

private theorem next {n a b i j : Nat} (hi : i < H) (hj : j < H)
    (h : Dominates (n+1) (B*a+i) (B*b+j)) :
    j ≤ i ∧ Dominates n a b := by
  unfold Dominates at *
  rw [mask_step, Nat.pow_succ'] at h
  obtain ⟨ha,hb,h⟩ := h
  have pos : 0 < B := by decide
  have ha' : a < B^n := by unfold B at *; omega
  have hb' : b < B^n := by unfold B at *; omega
  have diff : b ≤ a + mask n := by
    apply Decidable.byContradiction; intro bad
    have z : B*a+i+(B*mask n+H)-(B*b+j) = 0 := by unfold B H at *; omega
    rw [z, Nat.zero_and] at h
    unfold B H at *; omega
  have eq : B*a+i+(B*mask n+H)-(B*b+j) = B*(a+mask n-b) + (i+H-j) := by unfold B H at *; omega
  rw [eq] at h
  have lo : i+H-j < B := by unfold B H at *; omega
  have hm : H < B := by decide
  constructor
  · have ht := congrArg (fun x : Nat => x.testBit 63) h
    change ((2^64*(a + mask n - b) + (i+H-j)) &&& (2^64 * mask n + H)).testBit 63 = (2^64 * mask n + H).testBit 63 at ht
    simp only [Nat.testBit_and, Nat.testBit_two_pow_mul_add _ (show i+H-j < 2^64 from lo),
      Nat.testBit_two_pow_mul_add _ (show H < 2^64 from hm), ite_eq_left (by decide : 63 < 64),
      show H.testBit 63 = true by decide] at ht
    apply Decidable.byContradiction; intro neg
    rw [Nat.testBit_lt_two_pow (show i+H-j < 2^63 from (by unfold H at *; omega : i+9223372036854775808-j < 9223372036854775808))] at ht
    contradiction
  · refine ⟨ha',hb',?_⟩
    have ht := congrArg (fun x : Nat => x >>> 64) h
    simp only [Nat.shiftRight_and_distrib] at ht
    simp only [Nat.shiftRight_eq_div_pow, show 2^64 = B by decide, Nat.mul_add_div pos,
      Nat.div_eq_of_lt lo, Nat.div_eq_of_lt hm, Nat.add_zero] at ht
    exact ht

section
variable {F : Type} [Field F]
open Semiring
attribute [local instance] Semiring.natCast

def value (f : Nat → F) : List Nat → F
  | [] => 0
  | i::xs => f i + value f xs

theorem split_value (f : Nat → F) (xs : List Nat) :
    value f xs = (heads xs : F) * f 0 + value (fun i => f (i+1)) (tail xs) := by
  induction xs with
  | nil => simp only [value, heads, tail, Semiring.natCast_zero, zero_mul, add_zero]
  | cons i xs ih =>
    cases i with
    | zero =>
      rw [value, heads, tail, ih, Semiring.natCast_add, Semiring.natCast_one, right_distrib, one_mul,
        add_comm _ (f 0), add_assoc]
    | succ i => rw [value, heads, tail, ih, value, AddCommMonoid.add_left_comm]

variable [LE F] [LT F] [Std.IsLinearOrder F] [OrderedRing F]

private theorem mul_mono {i j : Nat} (h : j ≤ i) {x : F} (hx : 0 ≤ x) :
    (j : F)*x ≤ (i : F)*x := by
  induction h with
  | refl => exact Std.IsPreorder.le_refl _
  | @step k _ ih =>
    rw [Nat.succ_eq_add_one k, Semiring.natCast_add, Semiring.natCast_one, right_distrib, one_mul]
    exact Std.IsPreorder.le_trans _ _ _ ih (by
      simpa only [add_zero] using OrderedAdd.add_le_add (Std.IsPreorder.le_refl ((k : F)*x)) hx)

theorem lift {n : Nat} {xs ys : List Nat}
    (hx : xs.length < H) (hy : ys.length < H)
    (h : Dominates n (pack xs) (pack ys))
    {f : Nat → F} (hf : ∀ i, 0 ≤ f i) : value f ys ≤ value f xs := by
  induction n generalizing xs ys f with
  | zero =>
    have empty (z : List Nat) (hz : pack z < B^0) : z = [] := by
      cases z with
      | nil => rfl
      | cons i zs =>
        have pos : 0 < B^i := Nat.pow_pos (by decide)
        rw [pack, Nat.pow_zero] at hz
        omega
    rw [empty xs h.1, empty ys h.2.1]
    exact Std.IsPreorder.le_refl _
  | succ n ih =>
    have sx := size xs
    have sy := size ys
    rw [split xs, split ys] at h
    have d := next (by omega) (by omega) h
    rw [split_value f xs, split_value f ys]
    exact OrderedAdd.add_le_add (mul_mono d.1 (hf 0))
      (ih (by omega) (by omega) d.2 (fun i => hf (i+1)))

end
end UHM.Triples.Radix
