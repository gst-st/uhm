import TripleLeastSquares
import TripleMix

/-! Two independently variable shots. The trial direction may move with
both of them. We work with the original (unsquared) entries up to the
last Jensen step, so the interpolation remainder vanishes to second order. -/
set_option autoImplicit false
namespace UHM.Triples.Chord
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
variable {F : Type} [Field F]

def blend (x y a b : F) := x*a+y*b

/-- One endpoint coefficient, multiplied by its own triple mass.
Here r and s are the endpoint trial weights divided by their masses. -/
def coeff (a b c d m n r s : F) :=
  (a*b*n-c*d*m)*(s-r)-(c-a)*(d-b)*r*m

/-- Exact clearing in both evaluators. The first expression uses the
cross product of the endpoint data, the second uses a directional
derivative. Dividing by m*m*n gives the coefficient per unit mass. -/
theorem scaled_coeff (a b c d m n r s : F) :
    let z := m*r
    let w := n*s
    let v := (m*n)*coeff a b c d m n r s
    v = (a*b*n-c*d*m)*(w*m-z*n)-(c-a)*(d-b)*z*m*n ∧
    v = (a*d+b*c)*z*m*n + a*b*w*m*n - a*b*z*(m+n)*n - c*d*w*m*m := by
  dsimp only
  unfold coeff
  constructor <;> blind_ring

theorem remainder (a b c d m n r s x y : F) (h : x+y=1)
    (hm : blend x y m n ≠ 0) :
    blend x y m n *
      (blend x y a c * blend x y b d * (blend x y (m*r) (n*s) / blend x y m n)
        - blend x y (a*b*r) (c*d*s)) =
    x*y * blend x y (coeff a b c d m n r s) (coeff c d a b n m s r) := by
  rw [mul_sub, mul_comm _ (_ * (_ / _)), mul_assoc, mul_comm (_ / _), div_out _ hm]
  have eq : blend x y m n * blend x y (a*b*r) (c*d*s) =
      (x+y)*(blend x y m n * blend x y (a*b*r) (c*d*s)) := by rw [h,one_mul]
  rw [eq]
  unfold blend coeff
  blind_ring

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

variable [DecidableEq F]
theorem scale {a b c : F} (h : a ≤ b) (hc : 0 ≤ c) : c*a ≤ c*b := by
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [← mul_sub]
  exact nonneg_prod hc (OrderedAdd.sub_nonneg_iff.mpr h)

theorem blend_le {x y a b c d : F} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (h : a ≤ c) (k : b ≤ d) : blend x y a b ≤ blend x y c d :=
  OrderedAdd.add_le_add (scale h hx) (scale k hy)

private theorem unscale {a b m : F} (hm : 0 < m) (h : m*a ≤ m*b) : a ≤ b := by
  have positive := scale_ineq (pos_inv hm) h
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz hm), one_mul] using positive

/-- One-sided interval step. Both signs use the same bound. -/
theorem interpolate {x y m n f a b e d cap : F}
    (hx : 0 ≤ x) (hy : 0 ≤ y) (h : x+y=1) (hm : 0 < blend x y m n)
    (hc : 0 ≤ cap)
    (he : e ≤ m*((1+1)*(1+1)*cap)) (hd : d ≤ n*((1+1)*(1+1)*cap))
    (eq : blend x y m n*(f-blend x y a b)=x*y*blend x y e d) :
    f-blend x y a b ≤ cap := by
  have xy : x*y*((1+1)*(1+1)) ≤ 1 := by
    apply OrderedAdd.sub_nonneg_iff.mp
    have eq' : 1-x*y*((1+1)*(1+1)) = (x-y)*(x-y) := by
      calc
        _ = (x+y)*(x+y)-x*y*((1+1)*(1+1)) := by rw [h,one_mul]
        _ = _ := by blind_ring
    rw [eq']
    exact square_nonneg _
  apply unscale hm
  rw [eq]
  refine Std.IsPreorder.le_trans _ _ _ (scale (blend_le hx hy he hd) (nonneg_prod hx hy)) ?_
  have ub := scale xy (nonneg_prod (Preorder.le_of_lt hm) hc)
  rw [mul_one] at ub
  refine Eq.mp (congrArg (· ≤ blend x y m n*cap) ?_) ub
  unfold blend
  blind_ring

private theorem square_le {a b : F} (h : a ≤ b) (k : 0 ≤ b+a) : a*a ≤ b*b := by
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [show b*b-a*a = (b-a)*(b+a) by blind_ring]
  exact nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr h) k

theorem jensen {x y : F} (hx : 0 ≤ x) (hy : 0 ≤ y) (h : x+y=1) (a b : F) :
    blend x y a b * blend x y a b ≤ blend x y (a*a) (b*b) := by
  apply OrderedAdd.sub_nonneg_iff.mp
  have eq : blend x y (a*a) (b*b) - blend x y a b * blend x y a b =
      x*y*((a-b)*(a-b)) := by
    calc
      _ = (x+y)*blend x y (a*a) (b*b) - blend x y a b * blend x y a b := by rw [h,one_mul]
      _ = _ := by unfold blend; blind_ring
  rw [eq]
  exact nonneg_prod (nonneg_prod hx hy) (square_nonneg _)

/-- A line between two preparations and between two trial vectors. -/
structure Weights (F : Type) [Field F] [LE F] where
  x : F
  y : F
  hx : 0 ≤ x
  hy : 0 ≤ y
  sum : x+y=1

def avg (w : Weights F) (a b : F) := blend w.x w.y a b
def line {n : Nat} (w : Weights F) (a b : Fin n → F) := mix w.x w.y a b

def entry (p : Fin 7 → F) (z : Fin 35 → F) (e : Fin 21) (i : Fin 35) :=
  p (pair e).1 * p (pair e).2 * (z i / mass p i)

/-- Signed bound used twice, at the two signs of the trial vector. -/
def Endpoint (p q : Fin 7 → F) (z v : Fin 35 → F) (e : Fin 21) (i : Fin 35) (c : F) :=
  coeff (p (pair e).1) (p (pair e).2) (q (pair e).1) (q (pair e).2)
    (mass p i) (mass q i) (z i / mass p i) (v i / mass q i) ≤
      mass p i*((1+1)*(1+1)*c)

variable {p q : Fin 7 → F} {z v : Fin 35 → F} {e : Fin 21}

theorem entry_le (w : Weights F) (i : Fin 35) {c : F}
    (hm : 0 < mass p i) (hn : 0 < mass q i) (hs : 0 < mass (line w p q) i)
    (hc : 0 ≤ c) (h : Endpoint p q z v e i c) (k : Endpoint q p v z e i c) :
    entry (line w p q) (line w z v) e i -
      avg w (entry p z e i) (entry q v e i) ≤ c := by
  unfold line at hs
  rw [mass_mix] at hs
  apply interpolate w.hx w.hy w.sum (m := mass p i) (n := mass q i) hs hc h k
  have r := remainder (p (pair e).1) (p (pair e).2) (q (pair e).1) (q (pair e).2)
    (mass p i) (mass q i) (z i / mass p i) (v i / mass q i) w.x w.y w.sum (nz hs)
  rw [div_out _ (nz hm), div_out _ (nz hn)] at r
  simp only [entry, line, mass_mix]
  exact r

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem unfold_row (a : Fin 7 → F) (b : Fin 35 → F) (j : Fin 21) :
    response a b j = total fun i => if hits j i then entry a b j i else 0 := by
  unfold response table pairSum
  rw [← sum_mul]
  apply sum_eq
  intro i
  cases hits j i <;> simp [entry, mul_zero]

/-- Signed coefficient checks for the five summands of a measured row. -/
def Upper (p q : Fin 7 → F) (z v : Fin 35 → F) (e : Fin 21) (a b : F) : Prop :=
  ∃ c : Fin 35 → F, (∀ i, hits e i → 0 ≤ c i ∧ Endpoint p q z v e i (c i) ∧
       Endpoint q p v z e i (c i)) ∧
    response p z e + pairSum c e ≤ a ∧ response q v e + pairSum c e ≤ b

theorem row_le (w : Weights F)
    (hm : ∀ i, 0 < mass p i) (hn : ∀ i, 0 < mass q i)
    (hs : ∀ i, 0 < mass (line w p q) i)
    {a b : F} (cert : Upper p q z v e a b) :
    response (line w p q) (line w z v) e ≤ avg w a b := by
  obtain ⟨c,h,h₀,h₁⟩ := cert
  refine Std.IsPreorder.le_trans _ _ _ ?_ (blend_le w.hx w.hy h₀ h₁)
  have split : blend w.x w.y (response p z e + pairSum c e) (response q v e + pairSum c e)
      = pairSum c e + blend w.x w.y (response p z e) (response q v e) := by
    have t : (w.x+w.y)*pairSum c e = pairSum c e := by rw [w.sum,one_mul]
    unfold blend
    apply Eq.trans _ (congrArg (· + (w.x*response p z e+w.y*response q v e)) t)
    blind_ring
  rw [split]
  suffices h : response (line w p q) (line w z v) e -
      blend w.x w.y (response p z e) (response q v e) ≤ pairSum c e by
    simpa only [sub_add_cancel] using OrderedAdd.add_le_add h
      (Std.IsPreorder.le_refl (blend w.x w.y (response p z e) (response q v e)))
  simp only [unfold_row, blend, ← sum_mul, ← sum_add, ← sum_sub, pairSum]
  apply sum_mono
  intro i
  by_cases hit : hits e i
  · rw [ite_eq_left hit,ite_eq_left hit,ite_eq_left hit,ite_eq_left hit]
    exact entry_le w i (hm i) (hn i) (hs i) (h i hit).1 (h i hit).2.1 (h i hit).2.2
  · simp only [ite_eq_right hit,mul_zero,add_zero,sub_self]
    exact Std.IsPreorder.le_refl _


def opposite {n : Nat} (z : Fin n → F) (i : Fin n) := 0 - z i

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem response_opp (p : Fin 7 → F) (z : Fin 35 → F) (i : Fin 21) :
    response p (opposite z) i = 0 - response p z i := by
  have eq : opposite z = fun i => (0-1 : F)*z i := by funext i; unfold opposite; blind_ring
  rw [eq]
  unfold response
  rw [table_scale]
  blind_ring

/-- For one variable shot the two endpoint vectors include the padding
from interpolation. No condition on the signs of individual responses. -/
def Band (p q : Fin 7 → F) (z v : Fin 35 → F) (a b : Fin 21 → F) : Prop :=
  ∀ e, Upper p q z v e (a e) (b e) ∧
    Upper p q (opposite z) (opposite v) e (a e) (b e)

def Masses (w : Weights F) (p q : Fin 7 → F) :=
  (∀ t, 0 < mass p t) ∧ (∀ t, 0 < mass q t) ∧ (∀ t, 0 < mass (line w p q) t)

def cost (p : Fin 7 → F) (z : Fin 35 → F) := sqNorm (response p z)

theorem cost_le (w : Weights F) (h : Masses w p q)
    {a b : Fin 21 → F} (cert : Band p q z v a b) :
    cost (line w p q) (line w z v) ≤ avg w (sqNorm a) (sqNorm b) := by
  unfold cost sqNorm avg blend
  rw [← sum_mul, ← sum_mul, ← sum_add]
  apply sum_mono
  intro i
  have h₀ := row_le w h.1 h.2.1 h.2.2 (cert i).1
  have h₁ := row_le w h.1 h.2.1 h.2.2 (cert i).2
  have eq : line w (opposite z) (opposite v) = opposite (line w z v) := by
    funext j
    unfold opposite line mix
    blind_ring
  rw [eq,response_opp] at h₁
  have nn := OrderedAdd.sub_nonneg_iff.mpr h₁
  rw [show ∀ c d : F, c-(0-d)=c+d by intros; blind_ring] at nn
  exact Std.IsPreorder.le_trans _ _ _ (square_le h₀ nn) (jensen w.hx w.hy w.sum (a i) (b i))

/-- Moving only the trial vector, at a fixed shot, costs no padding. -/
theorem fixed (w : Weights F) (p : Fin 7 → F) (z v : Fin 35 → F) :
    cost p (line w z v) ≤ avg w (cost p z) (cost p v) := by
  unfold cost sqNorm avg blend
  rw [← sum_mul, ← sum_mul, ← sum_add]
  apply sum_mono
  intro i
  have eq : response p (line w z v) i = blend w.x w.y (response p z i) (response p v i) := by
    have rep : line w z v = fun j => w.x*z j - (0-w.y)*v j := by
      funext j
      unfold line mix
      blind_ring
    unfold response blend
    rw [rep,table_sub,table_scale,table_scale]
    blind_ring
  rw [eq]
  exact jensen w.hx w.hy w.sum _ _

theorem avg_lt (w : Weights F) {a b c d : F} (h : a < c) (k : b < d) :
    avg w a b < avg w c d := by
  have eq : avg w c d - avg w a b = avg w (c-a) (d-b) := by unfold avg blend; blind_ring
  have mono (u : F) (hu : u ≤ c-a) (hv : u ≤ d-b) : u ≤ avg w (c-a) (d-b) := by
    have e : blend w.x w.y u u = u := by unfold blend; rw [← right_distrib,w.sum,one_mul]
    exact Std.IsPreorder.le_trans _ _ _ (Std.le_of_eq e.symm) (blend_le w.hx w.hy hu hv)
  apply OrderedAdd.sub_pos_iff.mp
  rw [eq]
  rcases Std.IsLinearPreorder.le_total (c-a) (d-b) with le | le
  · exact Preorder.lt_of_lt_of_le (OrderedAdd.sub_pos_iff.mpr h) (mono _ (Std.IsPreorder.le_refl _) le)
  · exact Preorder.lt_of_lt_of_le (OrderedAdd.sub_pos_iff.mpr k) (mono _ le (Std.IsPreorder.le_refl _))

def tangentNorm (r z : Fin 35 → F) := total fun i => r i*(z i+z i-r i)

theorem norm_le (r z : Fin 35 → F) : tangentNorm r z ≤ sqNorm z := by
  apply sum_mono
  intro i
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [show z i*z i - r i*(z i+z i-r i) = (z i-r i)*(z i-r i) by blind_ring]
  exact square_nonneg _

omit [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem tangent_line (w : Weights F) (r z v : Fin 35 → F) :
    tangentNorm r (line w z v) = avg w (tangentNorm r z) (tangentNorm r v) := by
  unfold tangentNorm avg blend
  rw [← sum_mul, ← sum_mul, ← sum_add]
  apply sum_eq
  intro i
  unfold line mix
  calc
    _ = r i * ((w.x*z i+w.y*v i)+(w.x*z i+w.y*v i)-(w.x+w.y)*r i) := by rw [w.sum,one_mul]
    _ = _ := by blind_ring

omit [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem balanced (w : Weights F) (h : ∀ i, nodeSum z i=0) (k : ∀ i, nodeSum v i=0)
    (i : Fin 7) : nodeSum (line w z v) i=0 := by
  have rep : line w z v = fun j => w.x*z j - (0-w.y)*v j := by
    funext j
    unfold line mix
    blind_ring
  rw [rep,node_sub,node_scale,node_scale,h,k,mul_zero,mul_zero,sub_self]

def shots (p q : Fin 7 → F) (j : Fin 2) := if j = 0 then p else q

/-- A certificate for one rectangle. The trial direction is allowed to
change at all four corners. A bound at the corners alone would not work:
each Band accounts for the full rational variation over a moving shot.
g is the threshold for summed squared gain, twice the RMS square. -/
theorem exclude (x y : Weights F) {p₀ p₁ q₀ q₁ : Fin 7 → F}
    {r z₀₀ z₀₁ z₁₀ z₁₁ : Fin 35 → F}
    {a₀₀ a₀₁ a₁₀ a₁₁ b₀₀ b₀₁ b₁₀ b₁₁ : Fin 21 → F}
    {g : F} (hg : 0 ≤ g)
    (mp : Masses x p₀ p₁) (mq : Masses y q₀ q₁)
    (h₀₀ : ∀ i, nodeSum z₀₀ i=0) (h₀₁ : ∀ i, nodeSum z₀₁ i=0)
    (h₁₀ : ∀ i, nodeSum z₁₀ i=0) (h₁₁ : ∀ i, nodeSum z₁₁ i=0)
    (a₀ : Band p₀ p₁ z₀₀ z₁₀ a₀₀ a₁₀) (a₁ : Band p₀ p₁ z₀₁ z₁₁ a₀₁ a₁₁)
    (b₀ : Band q₀ q₁ z₀₀ z₀₁ b₀₀ b₀₁) (b₁ : Band q₀ q₁ z₁₀ z₁₁ b₁₀ b₁₁)
    (c₀₀ : sqNorm a₀₀ + sqNorm b₀₀ < g*tangentNorm r z₀₀)
    (c₀₁ : sqNorm a₀₁ + sqNorm b₀₁ < g*tangentNorm r z₀₁)
    (c₁₀ : sqNorm a₁₀ + sqNorm b₁₀ < g*tangentNorm r z₁₀)
    (c₁₁ : sqNorm a₁₁ + sqNorm b₁₁ < g*tangentNorm r z₁₁) :
    ¬ Gain (shots (line x p₀ p₁) (line y q₀ q₁)) g := by
  let z := line x (line y z₀₀ z₀₁) (line y z₁₀ z₁₁)
  have swap : z = line y (line x z₀₀ z₁₀) (line x z₀₁ z₁₁) := by
    funext i
    unfold z line mix
    blind_ring
  have ap := Std.IsPreorder.le_trans _ _ _ (fixed y (line x p₀ p₁)
    (line x z₀₀ z₁₀) (line x z₀₁ z₁₁))
    (blend_le y.hx y.hy (cost_le x mp a₀) (cost_le x mp a₁))
  rw [← swap] at ap
  have aq := Std.IsPreorder.le_trans _ _ _ (fixed x (line y q₀ q₁)
    (line y z₀₀ z₀₁) (line y z₁₀ z₁₁))
    (blend_le x.hx x.hy (cost_le y mq b₀) (cost_le y mq b₁))
  have lt : cost (line x p₀ p₁) z + cost (line y q₀ q₁) z < g*tangentNorm r z := by
    refine Preorder.lt_of_le_of_lt (OrderedAdd.add_le_add ap aq) ?_
    have h := avg_lt x (avg_lt y c₀₀ c₀₁) (avg_lt y c₁₀ c₁₁)
    unfold z
    rw [tangent_line,tangent_line,tangent_line]
    unfold avg blend at *
    exact Preorder.lt_of_le_of_lt (Std.le_of_eq (by blind_ring))
      (Preorder.lt_of_lt_of_le h (Std.le_of_eq (by blind_ring)))
  intro gain
  have h := gain z (balanced x (balanced y h₀₀ h₀₁) (balanced y h₁₀ h₁₁))
  have eq : energy (shots (line x p₀ p₁) (line y q₀ q₁)) z =
      cost (line x p₀ p₁) z + cost (line y q₀ q₁) z := by
    simp [energy, cost, total, Fin.foldr_succ, shots, add_zero]
  rw [eq] at h
  exact (Std.lt_iff_le_and_not_ge.mp lt).2
    (Std.IsPreorder.le_trans _ _ _ (scale (norm_le r z) hg) h)

end UHM.Triples.Chord
