import TripleGram

/-! A balanced orbit of 21 preparations. The preparation index nominates
a pair at population y, leaving the other five sites at population x.
Counts concern measured pairs and the two possible third sites of an
incident pair of triples. No weight is assumed to be symmetric. -/
set_option autoImplicit false

namespace UHM.Triples

open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast

variable {F : Type} [Field F] {n : Nat}

def marked (k : Fin 21) (i : Fin 7) : Bool :=
  i.val == (pair k).1.val || i.val == (pair k).2.val

def balanced (x y : F) (k : Fin 21) (j : Fin 7) : F :=
  if marked k j then y else x

namespace Balanced

private def third (e : Fin 21) (b : Fin 35) : Fin 7 :=
  let t := triple b
  if !marked e t.1 then t.1 else if !marked e t.2.1 then t.2.1 else t.2.2

private theorem incidence_order :
    ∀ (e : Fin 21) (b : Fin 35), hits e b = true →
      marked e (third e b) = false ∧
      (triple b = ((pair e).1, (pair e).2, third e b) ∨
       triple b = ((pair e).1, third e b, (pair e).2) ∨
       triple b = (third e b, (pair e).1, (pair e).2)) := by decide

private theorem both_marked : ∀ k e, marked k (pair e).1 = true →
    marked k (pair e).2 = true → k = e := by decide

private inductive Kind where
  | aa | ab | bb | cc | cd | dd | ee
  deriving DecidableEq

open Kind
private def kind (e : Fin 21) (b c : Fin 35) (k : Fin 21) : Kind :=
  let u := marked k (pair e).1
  let v := marked k (pair e).2
  let i := marked k (third e b)
  let j := marked k (third e c)
  if u && v then ee
  else if u || v then (if i && j then dd else if i || j then cd else cc)
  else (if i && j then bb else if i || j then ab else aa)

private def freq {α : Type} [DecidableEq α] (s : Fin n → α) (t : α) : Nat :=
  total (fun k => if s k = t then 1 else 0)

private def counts (s : Fin 21 → Kind) :=
  (freq s aa, freq s ab, freq s bb, freq s cc, freq s cd, freq s dd, freq s ee)

set_option synthInstance.maxSize 8192 in
set_option maxRecDepth 4096 in
set_option maxHeartbeats 12000000 in
private theorem census : ∀ e b c, hits e b = true → hits e c = true →
    counts (kind e b c) =
      if b = c then (6,0,4,8,0,2,1) else (3,6,1,6,4,0,1) := by
  decide +kernel

private theorem freq_mul {α : Type} [DecidableEq α] (s : Fin n → α) (t : α) (a : F) :
    total (fun k => if s k = t then a else 0) = (freq s t : F) * a := by
  induction n with
  | zero =>
    change (0 : F) = ((0 : Nat) : F) * a
    rw [natCast_zero, zero_mul]
  | succ n ih =>
    rw [step, ih (fun i => s i.succ)]
    have count : freq s t = (if s 0 = t then 1 else 0) + freq (fun i => s i.succ) t :=
      Fin.foldr_succ _ _
    rw [count, Semiring.natCast_add, right_distrib]
    by_cases h : s 0 = t
    · rw [ite_eq_left h, ite_eq_left h, natCast_one, one_mul]
    · rw [ite_eq_right h, ite_eq_right h, natCast_zero, zero_mul]

private def combine (v : Kind → F) (t : Nat × Nat × Nat × Nat × Nat × Nat × Nat) : F :=
  (t.1 : F) * v aa + (t.2.1 : F) * v ab + (t.2.2.1 : F) * v bb +
  (t.2.2.2.1 : F) * v cc + (t.2.2.2.2.1 : F) * v cd + (t.2.2.2.2.2.1 : F) * v dd +
  (t.2.2.2.2.2.2 : F) * v ee

private theorem evaluate (s : Fin 21 → Kind) (v : Kind → F) :
    total (fun k => v (s k)) = combine v (counts s) := by
  unfold counts combine
  simp only [← freq_mul, ← sum_add]
  apply sum_eq
  intro k
  cases s k <;> simp [add_zero, zero_add]

private theorem norm (x y : F) (k : Fin 21) : total (balanced x y k) = 5 * x + 2 * y := by
  have h : ∀ i, (freq (marked i) false, freq (marked i) true) = (5,2) := by decide
  have e := h k
  have hx : freq (marked k) false = 5 := congrArg Prod.fst e
  have hy : freq (marked k) true = 2 := congrArg Prod.snd e
  rw [← natCast_eq_ofNat 5, ← natCast_eq_ofNat 2, ← hx, ← hy, ← freq_mul, ← freq_mul, ← sum_add]
  apply sum_eq
  intro j
  unfold balanced
  cases marked k j <;> simp [zero_add, add_zero]

private theorem mass_eq (p : Fin 7 → F) {e : Fin 21} {b : Fin 35} (hb : hits e b = true) :
    mass p b = p (pair e).1 + p (pair e).2 + p (third e b) := by
  unfold mass
  rcases (incidence_order e b hb).2 with h | h | h <;> simp only [h] <;> ac_rfl

def a (x : F) : F := x * x * (1 / (x + x + x))
def b (x y : F) : F := x * x * (1 / (x + x + y))
def c (x y : F) : F := x * y * (1 / (x + x + y))
def d (x y : F) : F := x * y * (1 / (x + y + y))
def f (x y : F) : F := y * y * (1 / (x + y + y))

private def value (x y : F) : Kind → F
  | aa => a x * a x
  | ab => a x * b x y
  | bb => b x y * b x y
  | cc => c x y * c x y
  | cd => c x y * d x y
  | dd => d x y * d x y
  | ee => f x y * f x y

private theorem product (x y : F) {e : Fin 21} {i j : Fin 35}
    (hi : hits e i = true) (hj : hits e j = true) (k : Fin 21) :
    rawCoeff (balanced x y k) e i * rawCoeff (balanced x y k) e j =
    value x y (kind e i j k) := by
  unfold rawCoeff
  rw [ite_eq_left hi, ite_eq_left hj, mass_eq _ hi, mass_eq _ hj]
  unfold balanced kind
  by_cases h : k = e
  · subst k
    have lh : marked e (pair e).1 = true := (show ∀ k, marked k (pair k).1 = true by decide) e
    have rh : marked e (pair e).2 = true := (show ∀ k, marked k (pair k).2 = true by decide) e
    simp only [lh, rh, (incidence_order e i hi).1, (incidence_order e j hj).1,
      ↓reduceIte, Bool.false_eq_true, Bool.true_and, value, f]
    ac_rfl
  generalize h1 : marked k (pair e).1 = u
  generalize h2 : marked k (pair e).2 = v
  cases u <;> cases v
  all_goals first | exact absurd (both_marked k e h1 h2) h | skip
  all_goals
    cases marked k (third e i) <;> cases marked k (third e j) <;>
      simp [value, a, b, c, d] <;> ac_rfl

def diagonal (x y : F) : F :=
  6 * (a x * a x) + 4 * (b x y * b x y) + 8 * (c x y * c x y) +
  2 * (d x y * d x y) + f x y * f x y

end Balanced

open Balanced

def balancedH (x y : F) : F :=
  3 * (a x * a x) + 6 * (a x * b x y) + b x y * b x y +
    6 * (c x y * c x y) + 4 * (c x y * d x y) + f x y * f x y

def balancedG (x y : F) : F := 3 * (diagonal x y - balancedH x y)

namespace Balanced

private theorem paired (x y : F) {e : Fin 21} {i j : Fin 35}
    (hi : hits e i = true) (hj : hits e j = true) :
    (total fun k => rawCoeff (balanced x y k) e i * rawCoeff (balanced x y k) e j) =
    if i = j then diagonal x y else balancedH x y := by
  rw [sum_eq (product x y hi hj), evaluate, census e i j hi hj]
  by_cases h : i = j <;>
    simp only [h, ↓reduceIte, combine, value, diagonal, balancedH,
      zero_mul, one_mul, add_zero, natCast_eq_ofNat]

private theorem edge_gram (x y : F) (e : Fin 21) (i j : Fin 35) :
    (total fun k => rawCoeff (balanced x y k) e i * rawCoeff (balanced x y k) e j) =
    (if i = j then (diagonal x y - balancedH x y) * incidence e i else 0) +
    balancedH x y * (incidence e i * incidence e j) := by
  by_cases hi : hits e i = true
  · by_cases hj : hits e j = true
    · rw [paired x y hi hj]
      unfold incidence
      rw [ite_eq_left hi, ite_eq_left hj, mul_one, mul_one]
      split
      · rw [mul_one, AddCommGroup.sub_add_cancel]
      · rw [zero_add, mul_one]
    · have ne : i ≠ j := by intro he; subst j; exact hj hi
      simp [ne, rawCoeff, hj, incidence, mul_zero, sum_zero, zero_add]
  · simp [rawCoeff, incidence, hi, mul_zero, zero_mul, sum_zero, add_zero]

private theorem degree (i : Fin 35) : total (fun e => incidence e i) = (3 : F) := by
  have h : ∀ b, freq (fun e => hits e b) true = 3 := by decide
  unfold incidence
  rw [freq_mul (fun e => hits e i), h, mul_one]
  exact natCast_eq_ofNat 3

end Balanced

theorem balanced_gram (x y : F) : OrbitGram (balanced x y) (balancedG x y) (balancedH x y) := by
  intro i j
  unfold gram
  rw [sum_swap, sum_eq (fun e => edge_gram x y e i j), sum_add, sum_mul (balancedH x y)]
  by_cases he : i = j
  · simp only [he, ↓reduceIte, sum_mul, degree, balancedG]
    rw [mul_comm (diagonal x y - balancedH x y)]
  · simp only [he, ↓reduceIte, sum_zero]

private theorem multiplicities (a b c d f : F) :
    6*(a*a)+4*(b*b)+8*(c*c)+2*(d*d)+f*f -
      (3*(a*a)+6*(a*b)+b*b+6*(c*c)+4*(c*d)+f*f) =
      3*((a-b)*(a-b)) + 2*((c-d)*(c-d)) := by
  have two : (2 : F) = 1 + 1 := ofNat_add 1 1
  have three : (3 : F) = 1 + 2 := ofNat_add 1 2
  have four : (4 : F) = 2 + 2 := ofNat_add 2 2
  have six : (6 : F) = 3 + 3 := ofNat_add 3 3
  have eight : (8 : F) = 4 + 4 := ofNat_add 4 4
  simp only [two, three, four, six, eight]
  blind_ring

theorem balancedG_squares (x y : F) :
    balancedG x y =
      9 * ((a x - b x y) * (a x - b x y)) +
      6 * ((c x y - d x y) * (c x y - d x y)) := by
  unfold balancedG diagonal balancedH
  rw [multiplicities, left_distrib, ← mul_assoc (3 : F) 3, ← mul_assoc (3 : F) 2,
    ← ofNat_mul 3 3, ← ofNat_mul 3 2]

variable [LT F]
variable {x y : F}

theorem balanced_prepared (hx : 0 < x) (hy : 0 < y) (hn : 5*x + 2*y = 1) (k : Fin 21) :
    Prepared (balanced x y k) := by
  refine ⟨fun j => ?_, (Balanced.norm x y k).trans hn⟩
  unfold balanced
  split
  · exact hy
  · exact hx

variable [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

theorem balancedH_nonneg (hx : 0 < x) (hy : 0 < y) : 0 ≤ balancedH x y := by
  have positive (k : Fin 21) (j : Fin 7) : 0 < balanced x y k j := by
    unfold balanced
    split
    · exact hy
    · exact hx
  have entry (k : Fin 21) (e : Fin 21) (i : Fin 35) :
      0 ≤ rawCoeff (balanced x y k) e i := by
    have pm : 0 < mass (balanced x y k) i :=
      pos_sum (pos_sum (positive k _) (positive k _)) (positive k _)
    unfold rawCoeff
    split
    · rw [Field.div_eq_mul_inv, one_mul]
      exact Preorder.le_of_lt (OrderedRing.mul_pos
        (OrderedRing.mul_pos (positive k _) (positive k _)) (pos_inv pm))
    · exact Std.IsPreorder.le_refl _
  have cert := paired x y (e := 0) (i := 0) (j := 1) (by decide) (by decide)
  rw [ite_eq_right (show (0 : Fin 35) ≠ 1 by decide)] at cert
  rw [← cert]
  exact total_nonneg (fun k => nonneg_prod (entry k _ _) (entry k _ _))

theorem balanced_gain (hx : 0 < x) (hy : 0 < y) :
    Gain (balanced x y) (balancedG x y) :=
  orbit_gain (balanced_gram x y) (balancedH_nonneg hx hy)

end UHM.Triples
