import TripleChord
import TripleLeastSquares

/-! A direction depending on both endpoints. The row data are purely
incidence identities for a signed support with two opposite entries per
active row. Use the same block twice in an empty row. -/
set_option autoImplicit false
namespace UHM.Triples.Transversal
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
open Chord
attribute [local instance] Semiring.natCast

variable {F : Type} [Field F]
abbrev Sites (F : Type) := Fin 7 → F
abbrev Blocks (F : Type) := Fin 35 → F

def minor (p q : Sites F) (i j : Fin 35) :=
  mass p i * mass q j - mass p j * mass q i

def trial (p q : Sites F) (v : Blocks F) :=
  massAction (mix 1 1 p q) v

theorem clear (a b A B C D : F)
    (x : a*A+b*B ≠ 0) (y : a*C+b*D ≠ 0) :
    (a*A+b*B)*(a*C+b*D)*((A+B)/(a*A+b*B) - (C+D)/(a*C+b*D)) =
    (b-a)*(A*D-C*B) := by
  rw [mul_sub, mul_comm (a*A+b*B), mul_assoc, div_out _ x,
    mul_comm (a*C+b*D) (a*A+b*B), mul_assoc, div_out _ y]
  blind_ring

structure Support (v : Blocks F) where
  l : Fin 21 → Fin 35
  r : Fin 21 → Fin 35
  incidence : ∀ e (f : Blocks F), pairSum (fun t => f t * v t) e = f (l e) - f (r e)
  size : sqNorm v = 8

variable {p q : Sites F} {v : Blocks F}

theorem balanced (S : Support v) (e : Fin 21) : pairSum v e = 0 := by
  simpa only [one_mul, sub_self] using S.incidence e (fun _ => 1)

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F]

omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem add_nn {a b : F} (x : 0 ≤ a) (y : 0 ≤ b) : 0 ≤ a+b := by
  simpa only [add_zero] using OrderedAdd.add_le_add x y

theorem square_mono {a b : F} (x : 0 ≤ a) (y : a ≤ b) : a*a ≤ b*b := by
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [show b*b-a*a = (b-a)*(b+a) by blind_ring]
  exact nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr y)
    (add_nn (Std.IsPreorder.le_trans _ _ _ x y) x)

private theorem four (x y : F) : 4*(x*y) ≤ (x+y)*(x+y) := by
  apply OrderedAdd.sub_nonneg_iff.mp
  rw [show (4:F) = 2*2 from ofNat_mul 2 2, show (2:F) = 1+1 from ofNat_add 1 1,
      show (x+y)*(x+y)-(1+1)*(1+1)*(x*y) = (x-y)*(x-y) by blind_ring]
  exact square_nonneg _

private theorem row_bound {x y m n f d : F} (w : Weights F)
    (hx : 0 < x) (hy : 0 < y) (hm : x+y ≤ m) (hn : x+y ≤ n)
    (eq : m*n*f = (w.y-w.x)*d) :
    16*((x*y*f)*(x*y*f)) ≤ d*d := by
  have hxy := pos_sum hx hy
  have pm := Preorder.lt_of_lt_of_le hxy hm
  have pn := Preorder.lt_of_lt_of_le hxy hn
  have h : (x+y)*(x+y) ≤ m*n := by
    have k := scale_ineq hxy hm
    rw [mul_comm (x+y) m] at k
    exact Std.IsPreorder.le_trans _ _ _ k (scale_ineq pm hn)
  have u := Std.IsPreorder.le_trans _ _ _ (four x y) h
  have k := square_mono (nonneg_prod (by
    rw [show (4:F) = 2*2 from ofNat_mul 2 2]
    exact square_nonneg _) (Preorder.le_of_lt (OrderedRing.mul_pos hx hy))) u
  have b : (w.y-w.x)*(w.y-w.x) ≤ 1 := by
    apply OrderedAdd.sub_nonneg_iff.mp
    rw [show 1-(w.y-w.x)*(w.y-w.x) = (w.y+w.y)*(w.x+w.x) by
      calc
        _ = (w.x+w.y)*(w.x+w.y)-(w.y-w.x)*(w.y-w.x) := by rw [w.sum,one_mul]
        _ = _ := by blind_ring]
    exact nonneg_prod (add_nn w.hy w.hy) (add_nn w.hx w.hx)
  calc
    _ = (f*f)*(4*(x*y)*(4*(x*y))) := by
        rw [show (16:F) = 4*4 from ofNat_mul 4 4]; ac_rfl
    _ ≤ (f*f)*(m*n*(m*n)) := scale k (square_nonneg _)
    _ = (m*n*f)*(m*n*f) := by ac_rfl
    _ = (d*d)*((w.y-w.x)*(w.y-w.x)) := by rw [eq]; ac_rfl
    _ ≤ d*d := by simpa only [mul_one] using scale b (square_nonneg d)

/-- Each of the two blocks contains the measured pair. -/
def Contains (S : Support v) (t : Sites F) : Prop :=
  ∀ e, let k := t (pair e).1 + t (pair e).2
       k ≤ mass t (S.l e) ∧ k ≤ mass t (S.r e)

theorem per_shot (S : Support v) (w : Weights F)
    (ht : Prepared (line w p q)) (hc : Contains S (line w p q)) :
    16 * sqNorm (response (line w p q) (trial p q v)) ≤
      sqNorm (fun e => minor p q (S.l e) (S.r e)) := by
  let t := line w p q
  unfold sqNorm
  rw [← sum_mul]
  apply sum_mono
  intro e
  apply row_bound w (ht.1 _) (ht.1 _) (hc e).1 (hc e).2
  let f := fun i => (mass p i+mass q i)/mass t i
  have rep : table t (trial p q v) e = f (S.l e)-f (S.r e) := by
    rw [← S.incidence e f]
    unfold table
    apply congrArg (fun g => pairSum g e)
    funext i
    simp only [f,trial,massAction,mass_mix,one_mul,Field.div_eq_mul_inv]
    ac_rfl
  change mass t (S.l e)*mass t (S.r e)*table t (trial p q v) e = _
  rw [rep]
  have h (i) := nz (mass_pos ht i)
  simp only [f,t,line,mass_mix] at h ⊢
  exact clear _ _ _ _ _ _ (h _) (h _)

/-- Each of the six sites occurs four times in the support. -/
theorem norm_floor (S : Support v) {z : Blocks F} {h : F}
    (massSum : total (fun i => z i * v i) = 4*h) :
    2*(h*h) ≤ sqNorm z := by
  have s := sqNorm_nonneg (fun i => (z i+z i) - h*v i)
  have eq : sqNorm (fun i => (z i+z i) - h*v i) =
      4*sqNorm z - (4*h)*total (fun i => z i*v i) + (h*h)*sqNorm v := by
    unfold sqNorm
    rw [← sum_mul, ← sum_mul, ← sum_mul, ← sum_sub, ← sum_add]
    apply sum_eq
    intro i
    rw [show (4:F) = 2*2 from ofNat_mul 2 2, show (2:F) = 1+1 from ofNat_add 1 1]
    blind_ring
  rw [eq, massSum, S.size] at s
  have pos : (0:F) < 4 := by
    rw [show (4:F) = 2*2 from ofNat_mul 2 2, show (2:F) = 1+1 from ofNat_add 1 1]
    exact OrderedRing.mul_pos (pos_sum OrderedRing.zero_lt_one OrderedRing.zero_lt_one)
      (pos_sum OrderedRing.zero_lt_one OrderedRing.zero_lt_one)
  have diff : 4*sqNorm z-4*h*(4*h)+h*h*8 = 4*(sqNorm z-2*(h*h)) := by
    rw [show (8:F) = 4*2 from ofNat_mul 4 2, show (4:F) = 2*2 from ofNat_mul 2 2,
      show (2:F) = 1+1 from ofNat_add 1 1]
    blind_ring
  rw [diff] at s
  have out := scale_ineq (pos_inv pos) s
  rw [mul_zero, ← mul_assoc, Field.inv_mul_cancel (nz pos),one_mul] at out
  exact OrderedAdd.sub_nonneg_iff.mp out

theorem chord_bound [IsCharP F 0] (S : Support v) (r : Fin 2 → Weights F) {g h : F}
    (massSum : total (fun i => trial p q v i * v i) = 4*h)
    (ok : ∀ k, Prepared (line (r k) p q)) (hc : ∀ k, Contains S (line (r k) p q))
    (ng : 0 ≤ g) (gain : Gain (fun k => line (r k) p q) (2*g)) :
    32*g*(h*h) ≤ sqNorm (fun e => minor p q (S.l e) (S.r e)) := by
  have lower := gain (trial p q v) (node_mass_kernel _ (balanced S))
  have aux := scale (norm_floor S massSum) (add_nn ng ng)
  rw [show g+g=2*g by rw [show (2:F)=1+1 from ofNat_add 1 1,right_distrib,one_mul]] at aux
  have both := sum_mono fun k => per_shot S (r k) (ok k) (hc k)
  rw [sum_mul, sum_const] at both
  have cast : ((Nat.cast 2) : F) = 2 := Semiring.natCast_eq_ofNat 2
  rw [cast] at both
  have pp : (0:F) < 2 := by
    rw [show (2:F)=1+1 from ofNat_add 1 1]; exact pos_sum OrderedRing.zero_lt_one OrderedRing.zero_lt_one
  have pos16 : (0:F) < 16 := by
    rw [show (16:F) = 4*4 from ofNat_mul 4 4,show (4:F)=2*2 from ofNat_mul 2 2]
    exact OrderedRing.mul_pos (OrderedRing.mul_pos pp pp) (OrderedRing.mul_pos pp pp)
  have u := Std.IsPreorder.le_trans _ _ _ (scale_ineq pos16
    (Std.IsPreorder.le_trans _ _ _ aux lower)) both
  rw [show (16:F)*(2*g*(2*(h*h))) =
    2*(32*g*(h*h)) by rw [show (32:F)=16*2 from ofNat_mul 16 2]; ac_rfl] at u
  have t := scale_ineq (pos_inv pp) u
  simp only [← mul_assoc (2:F)⁻¹ 2, Field.inv_mul_cancel (nz pp),one_mul] at t
  exact t

/-- For a matching, u_i is the minor vector at two pure sites.
This weighted Cauchy inequality is division-free, including zero total. -/
private theorem weighted_square {n : Nat} (c f : Fin n → F) (nn : ∀ i, 0 ≤ c i) :
    let m := total (fun i => c i*f i)
    m*m ≤ total c * total (fun i => c i*(f i*f i)) := by
  let m := total (fun i => c i*f i)
  let r := total (fun i => c i*(f i*f i))
  have each (i : Fin n) : 0 ≤ f i*f i*total c - (f i+f i)*m + r := by
    have a := total_nonneg (fun j => nonneg_prod (nn j) (square_nonneg (f i-f j)))
    unfold m r
    rw [← sum_mul,← sum_mul,← sum_sub,← sum_add]
    refine Eq.mp (congrArg (fun z : F => 0 ≤ z) (sum_eq ?_)) a
    intro j
    blind_ring
  have b := total_nonneg fun i => nonneg_prod (nn i) (each i)
  have eq : (total fun i => c i*(f i*f i*total c - (f i+f i)*m + r)) =
      (total c*r-m*m)+(total c*r-m*m) := by
    calc
      _ = total fun i => total c*(c i*(f i*f i)) - (m+m)*(c i*f i) + r*c i := by
        apply sum_eq
        intro i
        blind_ring
      _ = _ := by rw [sum_add,sum_sub,sum_mul,sum_mul,sum_mul]; unfold r m; blind_ring
  rw [eq] at b
  apply OrderedAdd.sub_nonneg_iff.mp
  change 0 ≤ total c*r-m*m
  rcases Std.IsLinearPreorder.le_total 0 (total c*r-m*m) with yes | neg
  · exact yes
  · have h := OrderedAdd.add_le_add (Std.IsPreorder.le_refl (total c*r-m*m)) neg
    rw [add_zero] at h
    exact Std.IsPreorder.le_trans _ _ _ b h

theorem minor_average {n : Nat} (c : Fin n → F) (u : Fin n → Fin 21 → F)
    (nn : ∀ i, 0 ≤ c i) (cap : ∀ i, sqNorm (u i) ≤ 4) :
    sqNorm (fun e => total fun i => c i*u i e) ≤ 4*(total c * total c) := by
  have b := sum_mono fun e => weighted_square c (fun i => u i e) nn
  rw [sum_mul, sum_swap (fun e i => c i * (u i e * u i e))] at b
  have le := sum_mono (fun i => scale (cap i) (nn i))
  simp only [mul_comm _ (4:F),sum_mul] at le
  simp only [sum_mul] at b
  refine Std.IsPreorder.le_trans _ _ _ b ?_
  rw [show (4:F)*(total c * total c) = total c*(4*total c) by ac_rfl]
  exact scale le (total_nonneg nn)

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] in
theorem expand (a b : F) (p q x y : Sites F) (i j : Fin 35)
    (zero : minor p q i j = 0) :
    minor (mix a b p x) (mix a b q y) i j =
      a*b*(minor p y i j + minor x q i j) + b*b*minor x y i j := by
  calc
    _ = a*a*minor p q i j +
        (a*b*(minor p y i j + minor x q i j) + b*b*minor x y i j) := by
          simp only [minor, mass_mix]
          blind_ring
    _ = _ := by rw [zero,mul_zero,AddCommMonoid.zero_add]

theorem tube_budget {a b s t x y : F} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : 0 ≤ s) (ht : 0 ≤ t) (hx : 0 ≤ x) (hy : 0 ≤ y) (lx : x ≤ 1) (ly : y ≤ 1) :
    a*b*(s*y+x*t) + b*b*(x*y) ≤ b*((a*s+b*x)+(a*t+b*y)) := by
  have sy := scale ly hs
  have xt := scale lx ht
  have xy := scale ly hx
  rw [mul_one] at sy xt xy
  rw [mul_comm t x] at xt
  have l := scale (OrderedAdd.add_le_add sy xt) (nonneg_prod ha hb)
  have k := scale xy (nonneg_prod hb hb)
  have extra := nonneg_prod (nonneg_prod hb hb) hy
  have out := OrderedAdd.add_le_add (OrderedAdd.add_le_add l k) extra
  rw [add_zero, show a*b*(s+t)+b*b*x+b*b*y = b*((a*s+b*x)+(a*t+b*y)) by blind_ring] at out
  exact out

theorem tube_limit {g h b m : F} (hh : 0 < h) (hm : 0 ≤ m)
    (budget : m ≤ b*h) (bound : 32*g*(h*h) ≤ 4*(m*m)) :
    8*g ≤ b*b := by
  have le := scale (square_mono hm budget) (square_nonneg (2:F))
  rw [← ofNat_mul 2 2] at le
  have last := Std.IsPreorder.le_trans _ _ _ bound le
  have k : (0:F) < 4*(h*h) := by
    rw [← natCast_eq_ofNat 4]
    exact OrderedRing.mul_pos (OrderedRing.pos_natCast_of_pos _ (by decide))
      (OrderedRing.mul_pos hh hh)
  rw [show (32:F)*g*(h*h) = 4*(h*h)*(8*g) by
        rw [show (32:F)=4*8 from ofNat_mul 4 8]; ac_rfl,
      show (4:F)*(b*h*(b*h)) = 4*(h*h)*(b*b) by ac_rfl] at last
  have res := scale_ineq (pos_inv k) last
  simpa only [← mul_assoc _ (4*(h*h)),Field.inv_mul_cancel (nz k),one_mul] using res

/-- After expansion, c are the nonnegative coefficients at pure-site pairs.
The zero minor at the centre has dropped out. The coefficient sum need
only be bounded, so pure terms at the omitted site may be discarded. -/
theorem uniform_tube [IsCharP F 0] {n : Nat}
    (S : Support v) (r : Fin 2 → Weights F) {g h b : F}
    (massSum : total (fun i => trial p q v i * v i) = 4*h)
    (ok : ∀ k, Prepared (line (r k) p q)) (hc : ∀ k, Contains S (line (r k) p q))
    (ng : 0 ≤ g) (gain : Gain (fun k => line (r k) p q) (2*g))
    (c : Fin n → F) (u : Fin n → Fin 21 → F)
    (nn : ∀ i, 0 ≤ c i) (cap : ∀ i, sqNorm (u i) ≤ 4)
    (decomp : ∀ e, minor p q (S.l e) (S.r e) = total fun i => c i*u i e)
    (hh : 0 < h) (budget : total c ≤ b*h) :
    8*g ≤ b*b := by
  have le := chord_bound S r massSum ok hc ng gain
  rw [funext decomp] at le
  exact tube_limit hh (total_nonneg nn) budget
    (Std.IsPreorder.le_trans _ _ _ le (minor_average c u nn cap))

end UHM.Triples.Transversal
