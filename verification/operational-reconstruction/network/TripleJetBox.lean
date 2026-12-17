import TripleResponseBox

/-! Second-order jets of the rational response on the normalized
six-coordinate chart. A polynomial identity fixes all mixed entries.
An exact finite-increment identity checks their second-order meaning
independently of a differentiability postulate. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Signal
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind

structure Jet (F : Type) where
  value : F
  d : Fin 6 → F
  dd : Fin 6 → Fin 6 → F

variable {F : Type} [Field F]

/-- Mixed derivatives, including both product terms when k = l. -/
def Jet.product (x y : Jet F) : Jet F :=
  ⟨x.value*y.value,
   fun k => x.d k*y.value + x.value*y.d k,
   fun k l => x.dd k l*y.value + x.d k*y.d l + x.d l*y.d k + x.value*y.dd k l⟩

def siteJet (p : Fin 7 → F) (i : Fin 7) : Jet F :=
  ⟨p i, fun k => stepAt k i, fun _ _ => 0⟩

def massJet (p : Fin 7 → F) (t : Fin 35) : Jet F :=
  ⟨mass p t, fun k => mass (stepAt k) t, fun _ _ => 0⟩

def numeratorJet (p : Fin 7 → F) (e : Fin 21) : Jet F :=
  (siteJet p (pair e).1).product (siteJet p (pair e).2)

def signalJet (p : Fin 7 → F) (e : Fin 21) (t : Fin 35) : Jet F :=
  ⟨coeff p e t, first p e t, second p e t⟩

omit [Field F] in
private theorem equal_jet {x y : Jet F}
    (v : x.value = y.value) (d : ∀ k, x.d k = y.d k)
    (dd : ∀ k l, x.dd k l = y.dd k l) : x = y := by
  cases x
  cases y
  have p := funext d
  have q := funext (fun i => funext (dd i))
  simp only at v p q
  rw [v,p,q]

theorem Jet.cancel_left {m x y : Jet F} (nz : m.value ≠ 0)
    (h : m.product x = m.product y) : x = y := by
  have value := cancel nz (congrArg Jet.value h)
  have d (k : Fin 6) : x.d k = y.d k := by
    have eq := congrArg (fun a => a.d k) h
    simp only [Jet.product, value] at eq
    exact cancel nz ((add_right_inj _ _ _).mp eq)
  refine equal_jet value d ?_
  intro k l
  have eq := congrArg (fun a => a.dd k l) h
  simp only [Jet.product, value, d] at eq
  exact cancel nz ((add_right_inj _ _ _).mp eq)

private theorem clear {m : F} (hm : m ≠ 0) (r : F) : m*(r*m⁻¹) = r := by
  rw [mul_comm r, ← mul_assoc, Field.mul_inv_cancel hm, one_mul]

variable {p : Fin 7 → F} {t : Fin 35}

theorem signal_product (h : mass p t ≠ 0) (e : Fin 21) :
    (massJet p t).product (signalJet p e t) = numeratorJet p e := by
  apply equal_jet
  · exact clear h _
  · intro k
    simp only [Jet.product, massJet, signalJet, numeratorJet, siteJet, first]
    rw [clear h]
    blind_ring
  · intro k l
    simp only [Jet.product, massJet, signalJet, numeratorJet, siteJet, second]
    rw [clear h]
    blind_ring

theorem symmetric_second (p : Fin 7 → F) (e : Fin 21) (t : Fin 35) (i j : Fin 6) :
    second p e t i j = second p e t j i := by
  simp only [second]
  rw [add_comm]

section Positivity
variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
  [OrderedRing F] [DecidableEq F] {b : Vector B 7}

theorem Represents.mass_pos (h : Represents b p) (t : Fin 35) : 0 < mass p t := by
  have pos (i : Fin 7) := (h.1 i).pos (by have := h.2 i; omega)
  exact pos_sum (pos_sum (pos _) (pos _)) (pos _)

theorem unique_jet (h : Represents b p) (e : Fin 21) (t : Fin 35) (j : Jet F) :
    (massJet p t).product j = numeratorJet p e ↔ j = signalJet p e t := by
  have nonzero := nz (h.mass_pos t)
  have product := signal_product nonzero e
  constructor
  · intro eq
    exact Jet.cancel_left (m := massJet p t) nonzero (eq.trans product.symm)
  · intro eq; rw [eq]; exact product
end Positivity


def linear (u f : Fin 6 → F) : F := total fun i => u i*f i
def quadratic (u : Fin 6 → F) (f : Fin 6 → Fin 6 → F) : F :=
  linear u (fun i => linear u (f i))

def changeAt (u : Fin 6 → F) (i : Fin 7) := linear u (fun k => stepAt k i)
def shifted (p : Fin 7 → F) (u : Fin 6 → F) : Fin 7 → F :=
  fun i => p i + changeAt u i

variable (u : Fin 6 → F)

private theorem lin_add (f g : Fin 6 → F) :
    linear u (fun i => f i+g i) = linear u f + linear u g := by
  simp only [linear, left_distrib, sum_add]

private theorem lin_mul (f : Fin 6 → F) (c : F) :
    linear u (fun i => f i*c) = linear u f*c := by
  rw [linear, linear, mul_comm _ c, ← sum_mul]
  apply sum_eq
  intro i
  ac_rfl

private theorem mul_lin (c : F) (f : Fin 6 → F) :
    linear u (fun i => c*f i) = c*linear u f := by
  rw [linear, linear, ← sum_mul]
  apply sum_eq
  intro i
  ac_rfl

private theorem lin_zero : linear u (fun _ => 0) = 0 := by
  simp only [linear, mul_zero, sum_zero]

theorem shift_mass (p : Fin 7 → F) (t : Fin 35) :
    mass (shifted p u) t = mass p t + linear u (fun i => mass (stepAt i) t) := by
  simp only [mass, shifted, changeAt, lin_add]
  ac_rfl

/-- A directional product rule derived from the full mixed jet rule.
There is no independence requirement on the two free directions. -/
theorem product_direction (x y : Jet F) :
    linear u (x.product y).d = linear u x.d*y.value + x.value*linear u y.d ∧
    quadratic u (x.product y).dd = quadratic u x.dd*y.value +
      linear u x.d*linear u y.d + linear u x.d*linear u y.d + x.value*quadratic u y.dd := by
  simp only [Jet.product, quadratic, lin_add, lin_mul, mul_lin, and_self]

private theorem first_shift (h : mass p t ≠ 0) (e : Fin 21) :
    linear u (fun i => mass (stepAt i) t) * coeff p e t +
      mass p t * linear u (first p e t) =
      changeAt u (pair e).1 * p (pair e).2 + p (pair e).1 * changeAt u (pair e).2 := by
  have hp := signal_product h e
  have h1 := (product_direction u (massJet p t) (signalJet p e t)).1
  rw [hp, numeratorJet, (product_direction u _ _).1] at h1
  exact h1.symm

private theorem second_shift (h : mass p t ≠ 0) (e : Fin 21) :
    linear u (fun i => mass (stepAt i) t) * linear u (first p e t) +
    linear u (fun i => mass (stepAt i) t) * linear u (first p e t) +
    mass p t * quadratic u (second p e t) =
    changeAt u (pair e).1 * changeAt u (pair e).2 +
    changeAt u (pair e).1 * changeAt u (pair e).2 := by
  have hp := signal_product h e
  have h2 := (product_direction u (massJet p t) (signalJet p e t)).2
  rw [hp, numeratorJet, (product_direction u _ _).2] at h2
  simp only [massJet, siteJet, signalJet, quadratic, lin_zero, zero_mul, mul_zero, zero_add,
    add_zero] at h2
  exact h2.symm

private theorem rational_remainder {a b x y m n f q d h : F}
    (value : m*f = a*b)
    (gradient : n*f + m*d = x*b+a*y)
    (curve : n*d+n*d+m*h = x*y+x*y)
    (endpoint : (m+n)*q = (a+x)*(b+y)) :
    (m+n)*((q-f-d)+(q-f-d)-h) = 0-n*h := by
  have e : (m+n)*(q-f-d) = x*y-n*d := by
    rw [mul_sub, mul_sub, endpoint,
      show (m+n)*f = m*f+n*f by blind_ring,
      show (m+n)*d = m*d+n*d by blind_ring, value]
    rw [show (a+x)*(b+y)-(a*b+n*f)-(m*d+n*d) =
      x*b+a*y+x*y-(n*f+m*d)-n*d by blind_ring, gradient]
    blind_ring
  rw [mul_sub, left_distrib, e, right_distrib]
  rw [show x*y-n*d+(x*y-n*d)-(m*h+n*h) =
    x*y+x*y-(n*d+n*d+m*h)-n*h by blind_ring, curve, sub_self]

theorem shift_free (i : Fin 6) : changeAt u i.castSucc = u i := by
  rw [changeAt, linear, sum_only _ i]
  · have ne : i.castSucc.val ≠ 6 := by change i.val ≠ 6; omega
    rw [stepAt, ite_eq_right ne, ite_eq_left (show i.castSucc.val = i.val from rfl), mul_one]
  intro j hj
  have ne : i.castSucc.val ≠ 6 := by change i.val ≠ 6; omega
  have diff : i.castSucc.val ≠ j.val := fun h => hj (Fin.ext h.symm)
  rw [stepAt, ite_eq_right ne, ite_eq_right diff, mul_zero]

theorem shift_last : changeAt u 6 = 0-total u := by
  have eq : (fun k : Fin 6 => (stepAt k 6 : F)) = fun _ => -1 := by
    funext k; rw [stepAt, ite_eq_left (show (6:Fin 7).val = 6 from rfl)]
  rw [changeAt, eq, linear]
  rw [sum_eq (g := fun i => (-1 : F)*u i) (fun i => mul_comm (u i) (-1)), sum_mul]
  blind_ring

theorem shift_normalized (p : Fin 7 → F) : total (shifted p u) = total p := by
  have step_sum (k : Fin 6) : total (stepAt (F := F) k) = 0 := by
    have shape : stepAt (F := F) k = fun i =>
        (if i=k.castSucc then (1:F) else 0) - (if i=6 then (1:F) else 0) := by
      funext i
      by_cases last : i = 6
      · have diff : i ≠ k.castSucc := by
          intro h
          have e : 6 = k.val := congrArg Fin.val (last.symm.trans h)
          omega
        subst i
        rw [stepAt, ite_eq_left (show (6:Fin 7).val = 6 from rfl), ite_eq_right diff, ite_eq_left rfl]
        blind_ring
      by_cases first : i = k.castSucc
      · subst i
        rw [stepAt, ite_eq_right (show k.castSucc.val ≠ 6 by change k.val ≠ 6; omega),
          ite_eq_left (show k.castSucc.val = k.val from rfl),
          ite_eq_left rfl, ite_eq_right last]
        blind_ring
      rw [stepAt, ite_eq_right (show i.val ≠ 6 by omega),
        ite_eq_right (show i.val ≠ k.val from fun e => first (Fin.ext e)), ite_eq_right first, ite_eq_right last, sub_self]
    rw [shape, sum_sub, sum_delta (fun _ => (1:F)), sum_delta (fun _ => (1:F)), sub_self]
  unfold shifted
  rw [sum_add]
  have eq : total (changeAt u) = 0 := by
    unfold changeAt linear
    rw [sum_swap (fun i k => u k * stepAt k i)]
    simp only [sum_mul, step_sum, mul_zero, sum_zero]
  rw [eq, add_zero]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
  [OrderedRing F] [DecidableEq F] {b b' : Vector B 7}

/-- For any finite displacement of the six probabilities, write d for
the first variation and h for the second. Twice the Taylor error is
exactly minus the relative denominator change times h. This uses just
the two endpoint preparations and no derivative or asymptotic bound. -/
theorem exact_remainder (hp : Represents b p) (hq : Represents b' (shifted p u))
    (e : Fin 21) (t : Fin 35) :
    let d := linear u (first p e t)
    let h := quadratic u (second p e t)
    let r := coeff (shifted p u) e t - coeff p e t - d
    r + r - h = (0 - linear u (fun k => mass (stepAt k) t)*h) / mass (shifted p u) t := by
  have src := nz (hp.mass_pos t)
  have dst := nz (hq.mass_pos t)
  have a := congrArg Jet.value (signal_product src e)
  have b := congrArg Jet.value (signal_product dst e)
  change mass (shifted p u) t * coeff (shifted p u) e t = shifted p u (pair e).1 *
    shifted p u (pair e).2 at b
  rw [shift_mass] at b
  apply cancel dst
  rw [div_out _ dst, shift_mass]
  exact rational_remainder a (first_shift u src e) (second_shift u src e) b

end UHM.Triples.Enclosure.Signal
