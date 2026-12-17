import TripleBase
set_option autoImplicit false

/-! Small constructive normalization for polynomial identities. Move
subtractions to the outside, distribute and compare the two sides by
associativity and commutativity. The proof uses no field inversions. -/

namespace UHM.Triples.Blind
open Lean.Grind Semiring CommSemiring AddCommGroup AddCommMonoid
variable {F : Type} [CommRing F]
theorem neg (a : F) : -a = 0 - a := by rw [Ring.sub_eq_add_neg, zero_add]
theorem addSub (a b c : F) : a+(b-c) = a+b-c := by
  rw [Ring.sub_eq_add_neg, Ring.sub_eq_add_neg, Semiring.add_assoc]
theorem subAdd (a b c : F) : (a-b)+c = a+c-b := by
  rw [Semiring.add_comm, addSub, Semiring.add_comm c a]
theorem subSub (a b c : F) : (a-b)-c = a-(b+c) := by
  rw [Ring.sub_eq_add_neg, Ring.sub_eq_add_neg, Ring.sub_eq_add_neg,
    neg_add, Semiring.add_assoc]
theorem subSub' (a b c : F) : a-(b-c) = a+c-b := by
  rw [Ring.sub_eq_add_neg, neg_sub, addSub]
theorem subMul (a b c : F) : (a-b)*c = a*c - b*c := by
  rw [Ring.sub_eq_add_neg, right_distrib, Ring.neg_mul, Ring.sub_eq_add_neg]
theorem mulSub (a b c : F) : a*(b-c) = a*b - a*c := by
  rw [Ring.sub_eq_add_neg, left_distrib, Ring.mul_neg, Ring.sub_eq_add_neg]
theorem eqSub {a b c : F} : a = b-c ↔ a+c=b := by
  rw [Eq.comm, sub_eq_iff, Eq.comm]
scoped instance : Std.Associative ((· + ·) : F → F → F) := ⟨Semiring.add_assoc⟩
scoped instance : Std.Commutative ((· + ·) : F → F → F) := ⟨Semiring.add_comm⟩
scoped instance : Std.Associative ((· * ·) : F → F → F) := ⟨Semiring.mul_assoc⟩
scoped instance : Std.Commutative ((· * ·) : F → F → F) := ⟨CommSemiring.mul_comm⟩
macro "blind_ring" : tactic => `(tactic| (
    simp only [neg, addSub, subAdd, subSub, subSub', subMul, mulSub, left_distrib,
      right_distrib, mul_one, one_mul, mul_zero, zero_mul,
      Semiring.add_zero, zero_add, sub_eq_iff, eqSub] <;> ac_rfl))
end UHM.Triples.Blind
