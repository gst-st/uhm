import TripleChord

/-! One correction shared by the two shots. The incidence realization,
row estimates and geometric enclosure are separate from these implications. -/
set_option autoImplicit false
namespace UHM.Triples.Transfer
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open OrderedAdd (add_le_add)
open scoped UHM.Triples.Blind
open Chord
attribute [local instance] Semiring.natCast
variable {F : Type} [Field F] {n : Nat}

/-- The two balanced arrays are the common solution divided by the
two doubled midpoint denominators, respectively. -/
theorem sum_balance (u v : Fin n → F) (hu : total u = 0) (hv : total v = 0)
    (c f d : F) :
    total (fun i => c*u i+f*v i-d*u i) = 0 := by
  rw [sum_sub,sum_add,sum_mul,sum_mul,sum_mul,hu,hv,mul_zero,mul_zero,mul_zero,
    add_zero,sub_self]

theorem ratio {x u v P Q r : F} (p : P*u=x) (q : Q*v=x)
    (h : Q*r=P) (pos : Q ≠ 0) : v=r*u := by
  apply cancel pos
  rw [q,←mul_assoc,h,p]

/-- A and B are the two incident triple masses a+s and b+s.
The last equality is the internal edge response after clearing A B. -/
theorem response_rows {A B x u v r : F} (hx : (A+B)*u=x)
    (hv : v=r*u) (c f : F) :
    let w := c*u+f*v
    let delta := A-B-c-f*r
    let h := w-(A-B)*u
    h = (0-delta)*u ∧ x+w = (1+1)*A*u+h ∧
    0-x+w = 0-(1+1)*B*u+h ∧ B*(x+w)+A*(0-x+w) = (0-delta)*x := by
  dsimp only
  rw [←hx,hv]
  exact ⟨by blind_ring,by blind_ring,by blind_ring,by blind_ring⟩

theorem pair_energy (x w : F) :
    (x+w)*(x+w)+(0-x+w)*(0-x+w) = (1+1)*(x*x+w*w) := by blind_ring

theorem rescale {a b r u : F} (h : a*r=b*u) (d c f : F) :
    a*(d-c-f*r)=a*d-a*c-b*f*u := by
  rw [mul_sub,mul_sub,show a*(f*r)=f*(a*r) by ac_rfl,h]
  ac_rfl

def loss (x y c f r s : F) :=
  (x-c-f*r)*(x-c-f*r)+(y-f-c*s)*(y-f-c*s)

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F] [DecidableEq F]

/-- Two residual components affine in an interpolation parameter. -/
theorem disk {u v a b x y d : F} (hu : 0 ≤ u) (hv : 0 ≤ v) (one : u+v=1)
    (lo : a*a+b*b ≤ d) (hi : x*x+y*y ≤ d) :
    blend u v a x * blend u v a x + blend u v b y * blend u v b y ≤ d := by
  have via := add_le_add (jensen hu hv one a x) (jensen hu hv one b y)
  have fin := blend_le hu hv lo hi
  rw [show blend u v d d = d by unfold blend; rw [← right_distrib, one, one_mul]] at fin
  rw [show blend u v (a*a+b*b) (x*x+y*y) =
    blend u v (a*a) (x*x)+blend u v (b*b) (y*y) by unfold blend; blind_ring] at fin
  exact Std.IsPreorder.le_trans _ _ _ via fin

/-- Transfer the witnesses along with the signed coordinates.
Both coefficients are allowed to be nonzero after interpolation. -/
theorem interpolate {u v a b x y c f g h r s d : F}
    (hu : 0 ≤ u) (hv : 0 ≤ v) (one : u+v=1)
    (lo : loss a b c f r s ≤ d) (hi : loss x y g h r s ≤ d) :
    loss (blend u v a x) (blend u v b y) (blend u v c g) (blend u v f h) r s ≤ d := by
  unfold loss at *
  rw [show blend u v a x-blend u v c g-blend u v f h*r =
      blend u v (a-c-f*r) (x-g-h*r) by unfold blend; blind_ring,
      show blend u v b y-blend u v f h-blend u v c g*s =
      blend u v (b-f-c*s) (y-h-g*s) by unfold blend; blind_ring]
  exact disk hu hv one lo hi

/-- At a corner with the second correction zero the operating ratio
suffices at its two extremes. Swap the two axes for the other case. -/
theorem endpoints {u v x y c r s t d : F}
    (hu : 0 ≤ u) (hv : 0 ≤ v) (one : u+v=1)
    (lo : loss x y c 0 r s ≤ d) (hi : loss x y c 0 r t ≤ d) :
    loss x y c 0 r (blend u v s t) ≤ d := by
  simp only [loss,zero_mul,show ∀ a : F, a-0=a from fun _ => by blind_ring] at *
  have h := disk hu hv one lo hi
  rw [show blend u v (x-c) (x-c)=x-c by unfold blend; rw [← right_distrib,one,one_mul],
    show blend u v (y-c*s) (y-c*t) = y-c*blend u v s t by
      unfold blend
      calc
        _ = (u+v)*y-c*(u*s+v*t) := by blind_ring
        _ = _ := by rw [one,one_mul]] at h
  exact h

/-- Summed gain g = 2 gamma^2. The supplied ten edge costs are in
unscaled population units. Bounds may use a different ratio per edge. -/
theorem ceiling {d : Fin 2 → Fin 7 → F} {g : F}
    (gain : Gain d g) (hg : 0 ≤ g)
    (z : Fin 35 → F) (balanced : ∀ k, nodeSum z k = 0)
    (x e : Fin 10 → F) (pos : 0 < sqNorm x)
    (length : 2*sqNorm x ≤ sqNorm z)
    (bound : 16*energy d z ≤ total (fun i => e i*(x i*x i)))
    (cost : ∀ i, 10000*e i ≤ 121) : 320000*g ≤ 121 := by
  have np (k : Nat) (pk : 0 < k) : (0:F) < OfNat.ofNat k := by
    rw [←natCast_eq_ofNat k]; exact OrderedRing.pos_natCast_of_pos k pk
  have lo := scale_ineq (np 16 (by decide)) (Std.IsPreorder.le_trans _ _ _
    (scale length hg) (gain z balanced))
  have mid := scale_ineq (np 10000 (by decide)) (Std.IsPreorder.le_trans _ _ _ lo bound)
  have term (i) : 10000*(e i*(x i*x i)) ≤ 121*(x i*x i) := by
    rw [←mul_assoc,mul_comm _ (x i*x i),mul_comm (121:F)]
    exact scale (cost i) (square_nonneg (x i))
  have hi := sum_mono term
  rw [sum_mul,sum_mul] at hi
  rw [show 10000*(16*(g*(2*sqNorm x)))=sqNorm x*(320000*g) by
    rw [show (320000:F) = 10000*32 from ofNat_mul 10000 32,
        show (32:F)=16*2 from ofNat_mul 16 2]
    ac_rfl] at mid
  have v : sqNorm x*(320000*g) ≤ 121*sqNorm x := Std.IsPreorder.le_trans _ _ _ mid hi
  rw [mul_comm 121] at v
  simpa only [←mul_assoc, Field.inv_mul_cancel (nz pos),one_mul] using scale_ineq (pos_inv pos) v

end UHM.Triples.Transfer
