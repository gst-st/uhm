import Std
set_option autoImplicit false

/-! An exact single-time test. Clear one common positive denominator in
    the measured real correlation kernel f(x XOR y). The integer quadratic
    tests below are equivalent to rational tests by clearing denominators.
    No semigroup, derivative or preferred sign distribution is assumed. -/
namespace OperationalNetwork.SharedSigns

abbrev Word := Fin 8
abbrev Vec := Word → Int

def total (f : Vec) : Int := f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7

def sign (a x : Word) : Int :=
  let i := a.val &&& x.val
  if (i % 2 + i / 2 % 2 + i / 4 % 2) % 2 = 0 then 1 else -1

theorem character : ∀ a x y, sign a (x ^^^ y) = sign a x * sign a y := by decide
theorem symmetric : ∀ x y, sign x y = sign y x := by decide
theorem signSq : ∀ a x, sign a x * sign a x = 1 := by decide

def spectrum (f : Vec) (a : Word) := total fun x => sign a x * f x
def quadratic (f v : Vec) := total fun x => v x * total fun y => f (x ^^^ y) * v y
def Positive (f : Vec) : Prop := ∀ v, 0 ≤ quadratic f v

theorem invert (f : Vec) : ∀ k, spectrum (spectrum f) k = 8 * f k := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [spectrum, total, sign, Int.neg_mul, Int.one_mul]
  all_goals repeat' apply And.intro
  all_goals omega

private theorem shift (v : Vec) : ∀ x, total (fun y => v (x ^^^ y)) = total v := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [total]
  all_goals repeat' apply And.intro
  all_goals omega

private theorem factor (a : Int) (f : Vec) :
    total (fun x => a * f x) = a * total f := by simp only [total, Int.mul_add]

private theorem swap (f : Word → Word → Int) :
    (total fun x => total (f x)) = total fun y => total fun x => f x y := by
  simp only [total]
  ac_rfl

theorem mode (f : Vec) (a : Word) : quadratic f (sign a) = 8 * spectrum f a := by
  have h (x : Word) :
      sign a x * (total fun y => f (x ^^^ y) * sign a y) = spectrum f a := by
    unfold spectrum
    rw [← factor, ← shift (fun y => sign a y * f y) x]
    apply congrArg total
    funext y
    rw [character]
    ac_rfl
  unfold quadratic
  simp only [h]
  simp only [total]
  omega

private theorem square (a : Int) : 0 ≤ a * a := by
  by_cases h : 0 ≤ a
  · exact Int.mul_nonneg h h
  · have e := Int.mul_nonneg (a := -a) (b := -a) (by omega) (by omega)
    rwa [Int.neg_mul_neg] at e

private theorem sumPositive {f : Vec} (h : ∀ x, 0 ≤ f x) : 0 ≤ total f := by
  simp only [total]
  repeat' first | apply Int.add_nonneg | apply h

private theorem rankOne (w v : Vec) (x : Word) :
    v x * (total fun y => spectrum w (x ^^^ y) * v y) =
    total fun a => (w a * spectrum v a) * (sign a x * v x) := by
  have h (y : Word) : spectrum w (x ^^^ y) * v y =
      total fun a => sign a x * w a * (sign a y * v y) := by
    rw [Int.mul_comm, spectrum, ← factor]
    apply congrArg total
    funext a
    rw [symmetric, character]
    ac_rfl
  simp only [h]
  rw [swap (fun y a => sign a x * w a * (sign a y * v y)), ← factor]
  apply congrArg total
  funext a
  rw [factor, spectrum]
  ac_rfl

theorem diagonal (w v : Vec) :
    quadratic (spectrum w) v =
    total fun a => w a * (spectrum v a * spectrum v a) := by
  unfold quadratic
  simp only [rankOne]
  rw [swap (fun x a => (w a * spectrum v a) * (sign a x * v x))]
  apply congrArg total
  funext a
  rw [factor, Int.mul_assoc]
  rfl

theorem positive_iff (f : Vec) : Positive f ↔ ∀ a, 0 ≤ spectrum f a := by
  constructor
  · intro h a
    have e := h (sign a)
    rw [mode] at e
    omega
  · intro h v
    have e : 0 ≤ quadratic (spectrum (spectrum f)) v := by
      rw [diagonal]
      exact sumPositive (fun a => Int.mul_nonneg (h a) (square _))
    have scale (x : Word) : v x * (total fun y => (8 * f (x ^^^ y)) * v y) =
        8 * (v x * (total fun y => f (x ^^^ y) * v y)) := by
      simp only [Int.mul_assoc, factor]
      rw [Int.mul_left_comm]
    unfold quadratic at *
    simp only [invert, scale, factor] at e
    omega

theorem mass (f : Vec) : total (spectrum f) = 8 * f 0 := by
  have e := invert f 0
  have hz : ∀ x, sign 0 x = 1 := by decide
  change (total fun x => sign 0 x * spectrum f x) = _ at e
  simpa only [hz, Int.one_mul] using e

/-- At t = 6 log(100/99), the two rates 4 and 17/6 give the
    multipliers (99/100)^24 and (99/100)^17 respectively. -/
def witness (x : Word) : Int :=
  if x = 0 then 100^24 else if x.val < 4 then 99^24 else 99^17 * 100^7

theorem witnessRejected : ¬ Positive witness := by
  intro h
  exact absurd ((positive_iff witness).mp h 4) (by decide)

end OperationalNetwork.SharedSigns
