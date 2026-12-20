import TripleChord

/-! Weighted estimates on two nested subspaces of invisible responses.
The rank calculation and trace inequalities are analytic inputs. The
maximum of the common cut cost is checked by TriplePackingReplay. -/
set_option autoImplicit false
namespace UHM.Triples.Nested
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast
variable {F : Type} [Field F]

def residual (x : F) := x*(1-x)
def load (x w : F) :=
  x*x*((w+2*(1-x))*(w+2*(1-x))) + (1-x)*(1-x)*((w+2*x)*(w+2*x))

theorem load_identity (x w : F) :
    (1+w)*(1+w)*(1-2*residual x)-load x w =
      (1-4*residual x)*(2*w+1+2*residual x) := by
  have u (a b : F) : a*a*((w+2*b)*(w+2*b)) =
      w*w*(a*a)+4*(a*b)*(w*a+a*b) := by
    rw [show (4:F)=2*2 from ofNat_mul 2 2, show (2:F)=1+1 from ofNat_add 1 1]
    blind_ring
  unfold load
  rw [u x (1-x), u (1-x) x, mul_comm (1-x) x,
    show ∀ a b c d : F, a+b+(c+d) = (a+c)+(b+d) by intros; ac_rfl,
    ← left_distrib, ← left_distrib, show x*x+(1-x)*(1-x) = 1-2*residual x by
      unfold residual; rw [show (2:F)=1+1 from ofNat_add 1 1]; blind_ring,
    show w*x+x*(1-x)+(w*(1-x)+x*(1-x)) = w+2*residual x by
      unfold residual; rw [show (2:F)=1+1 from ofNat_add 1 1]; blind_ring]
  change _ - (_ + 4*residual x*(w+2*residual x)) = _
  rw [show (4:F)=2*2 from ofNat_mul 2 2, show (2:F)=1+1 from ofNat_add 1 1]
  blind_ring

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F]
open OrderedAdd (add_le_add sub_nonneg_iff)

omit [Std.LawfulOrderLT F] in
private theorem nn {a b : F} (x : 0 ≤ a) (y : 0 ≤ b) : 0 ≤ a+b := by
  simpa only [add_zero] using add_le_add x y

private theorem np (n : Nat) (h : 0 < n) : (0:F) < OfNat.ofNat n :=
  by rw [← natCast_eq_ofNat n]; exact OrderedRing.pos_natCast_of_pos n h

private theorem nge (i j : Nat) (h : i ≤ j) :
    (OfNat.ofNat i : F) ≤ OfNat.ofNat j := by
  rw [← natCast_eq_ofNat, ← natCast_eq_ofNat]
  exact OrderedRing.natCast_le_natCast_of_le i j h

omit [Field F] [LT F] [Std.LawfulOrderLT F] [OrderedRing F] in
private theorem trans {a b c : F} (x : a ≤ b) (y : b ≤ c) : a ≤ c :=
  Std.IsPreorder.le_trans _ _ _ x y

private theorem cancel_lt {a b k : F} (pos : 0 < k) (h : k*a < k*b) : a < b := by
  have z := OrderedRing.mul_lt_mul_of_pos_left h (pos_inv pos)
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz pos), one_mul] using z

variable [DecidableEq F]

theorem residual_bounds {x : F} (lo : 0 ≤ x) (hi : x ≤ 1) :
    0 ≤ residual x ∧ 4 * residual x ≤ 1 := by
  refine ⟨nonneg_prod lo (sub_nonneg_iff.mpr hi), ?_⟩
  apply sub_nonneg_iff.mp
  rw [show 1-4*residual x = (1-2*x)*(1-2*x) by
        unfold residual
        rw [show (4:F) = 2*2 from ofNat_mul 2 2,
            show (2:F) = 1+1 from ofNat_add 1 1]
        blind_ring]
  exact square_nonneg _

theorem row_load {x w : F} (lo : 0 ≤ x) (hi : x ≤ 1) (hw : 0 ≤ w) :
    load x w ≤ (1+w)*(1+w)*(1-2*residual x) := by
  apply sub_nonneg_iff.mp
  rw [load_identity]
  obtain ⟨a,b⟩ := residual_bounds lo hi
  have p : (0:F) ≤ 2 := Preorder.le_of_lt (np 2 (by decide))
  exact nonneg_prod (sub_nonneg_iff.mpr b)
    (nn (nn (nonneg_prod p hw) OrderedRing.zero_le_one) (nonneg_prod p a))

private theorem joint {u b c : F} (a : 0 ≤ u) (d : 4*u ≤ 1)
    (cuts : 4*(4*b+3*c) ≤ 45) :
    16*(10*(u*u)+(1-2*u)*b) + 12*(10*(u*u)+(1-2*u)*c) ≤ 45 := by
  have k := Chord.scale cuts (sub_nonneg_iff.mpr (trans
    (show 2*u ≤ 4*u by simpa only [mul_comm u] using Chord.scale (nge 2 4 (by decide)) a) d))
  have q := scale_ineq (np 70 (by decide)) (Chord.scale d a)
  rw [mul_one, mul_comm u (4*u), mul_assoc, ← mul_assoc 70, ← ofNat_mul 70 4] at q
  have r : 280*(u*u) ≤ 90*u :=
    trans q (by simpa only [mul_comm u] using Chord.scale (nge 70 90 (by decide)) a)
  have h := add_le_add r k
  rw [show 90*u + (1-2*u)*45 = 45 by
        rw [show (90:F) = 2*45 from ofNat_mul 2 45]; blind_ring] at h
  refine trans (b := 280*(u*u)+(1-2*u)*(4*(4*b+3*c))) ?_ h
  have e : 16*(10*(u*u)+(1-2*u)*b) + 12*(10*(u*u)+(1-2*u)*c) =
      280*(u*u)+(1-2*u)*(4*(4*b+3*c)) := by
    rw [show (280:F)=28*10 from ofNat_mul 28 10, show (28:F)=16+12 from ofNat_add 16 12,
        show (16:F)=4*4 from ofNat_mul 4 4, show (12:F)=4*3 from ofNat_mul 4 3]
    simp only [mul_assoc]
    blind_ring
  rw [e]
  exact Std.IsPreorder.le_refl _

/-- g is the mean squared gain. b and c are the sums of F_i(0)
over the first two and the first three bright labels, respectively. -/
theorem nested {x s g b c : F} (lo : 0 ≤ x) (hi : x ≤ 1)
    (two : 4*g ≤ s*s*(10*(residual x * residual x)+(1-2*residual x)*b))
    (three : 8*g ≤ s*s*(10*(residual x * residual x)+(1-2*residual x)*c))
    (cuts : 4*(4*b+3*c) ≤ 45) : 32*g ≤ 9*(s*s) := by
  obtain ⟨a,d⟩ := residual_bounds lo hi
  have h := add_le_add (scale_ineq (np 16 (by decide)) two)
    (scale_ineq (np 12 (by decide)) three)
  have j := Chord.scale (joint a d cuts) (square_nonneg s)
  rw [left_distrib (s*s), ← mul_assoc, mul_comm (s*s) 16, mul_assoc, ← mul_assoc (s*s) 12,
      mul_comm (s*s) 12, mul_assoc 12] at j
  have r := trans h j
  rw [← mul_assoc 16, ← mul_assoc 12, ← right_distrib,
    ← ofNat_mul 16 4, ← ofNat_mul 12 8, ← ofNat_add 64 96,
    show (160:F)=5*32 from ofNat_mul 5 32, mul_assoc,
    show (45:F)=5*9 from ofNat_mul 5 9, mul_comm (s*s), mul_assoc 5 9] at r
  have p : (0:F) < 5 := np 5 (by decide)
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz p), one_mul] using scale_ineq (pos_inv p) r

private theorem cancel_le {a b k : F} (pos : 0 < k) (h : k*a ≤ k*b) : a ≤ b := by
  simpa only [← mul_assoc,Field.inv_mul_cancel (nz pos),one_mul] using scale_ineq (pos_inv pos) h

/-- Every pair must exceed 2/75 if the gain exceeds 9/625. -/
theorem mass_floor {g s : F} (gain : 81 < 390625*g) (low : 0 ≤ s)
    (cap : 32*g ≤ 9*(s*s)) : 2 < 75*s := by
  have no : ¬75*s ≤ 2 := by
    intro le
    have hh := Chord.scale le (nonneg_prod (Preorder.le_of_lt (np 75 (by decide))) low)
    rw [mul_comm _ (2:F)] at hh
    have q := trans hh (scale_ineq (np 2 (by decide)) le)
    rw [show (75:F)*s*(75*s) = (75*75)*(s*s) by ac_rfl,
      ← ofNat_mul 75 75, ← ofNat_mul 2 2] at q
    have r := scale_ineq (np 5625 (by decide)) cap
    rw [← mul_assoc 5625 9,mul_comm (5625:F) 9,mul_assoc 9] at r
    have f := trans r (scale_ineq (np 9 (by decide)) q)
    rw [← mul_assoc,← ofNat_mul 5625 32,← ofNat_mul 9 4] at f
    apply Preorder.not_ge_of_lt gain
    apply cancel_le (np 180000 (by decide))
    have v := scale_ineq (np 390625 (by decide)) f
    rw [← mul_assoc,mul_comm (390625:F) 180000,mul_assoc,← ofNat_mul 390625 36] at v
    rw [← ofNat_mul 180000 81]
    exact trans v (nge 14062500 14580000 (by decide))
  exact Std.lt_iff_le_and_not_ge.mpr ⟨(Std.IsLinearPreorder.le_total _ _).resolve_right no,no⟩

omit [DecidableEq F] in
theorem quartet {a b c z : F} (ab : 2 < 75*(a+b))
    (bc : 2 < 75*(b+c)) (ca : 2 < 75*(c+a))
    (tot : z+(a+b+c) = 1) : 25*z < 24 := by
  have h := OrderedAdd.add_lt_add (OrderedAdd.add_lt_add ab bc) ca
  rw [← ofNat_add 2 2,← ofNat_add 4 2, ← left_distrib, ← left_distrib,
    show a+b+(b+c)+(c+a) = 2*(a+b+c) by
      rw [show (2:F)=1+1 from ofNat_add 1 1]; blind_ring,
    ← mul_assoc, ← ofNat_mul 75 2] at h
  have d : 1 < 25*(a+b+c) := by
    apply cancel_lt (np 6 (by decide))
    rw [mul_one, ← mul_assoc, ← ofNat_mul 6 25]
    exact h
  apply OrderedAdd.sub_pos_iff.mp
  rw [show 24-25*z = 25*(a+b+c)-1 by
    calc
      _ = 25*(z+(a+b+c))-1-25*z := by
        rw [tot,mul_one,show (25:F) = 24+1 from ofNat_add 24 1]; blind_ring
      _ = _ := by blind_ring]
  exact OrderedAdd.sub_pos_iff.mpr d

theorem axis_floor {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (lo : 1 ≤ 36*(a+b)) (hi : 36*(a+b) ≤ 35) :
    129 ≤ 4800*(residual a + residual b) := by
  have h := nonneg_prod (sub_nonneg_iff.mpr lo) (sub_nonneg_iff.mpr hi)
  have e (s : F) : (36*s-1)*(35-36*s) = 1296*residual s - 35 := by
    unfold residual
    rw [show (1296:F)=36*36 from ofNat_mul 36 36, show (36:F)=35+1 from ofNat_add 35 1]
    simp only [Blind.subMul, Blind.mulSub, Blind.addSub, Blind.subAdd, Blind.subSub,
      left_distrib, right_distrib, mul_one, one_mul, sub_eq_iff, Blind.eqSub, show s*35 = 35*s from mul_comm _ _]
    ac_rfl
  rw [e] at h
  have up : residual (a+b) ≤ residual a+residual b := by
    apply sub_nonneg_iff.mp
    rw [show residual a+residual b-residual (a+b) = a*b+a*b by unfold residual; blind_ring]
    exact nn (nonneg_prod ha hb) (nonneg_prod ha hb)
  apply cancel_le (np 1296 (by decide))
  have k := scale_ineq (np 4800 (by decide)) (trans (sub_nonneg_iff.mp h)
    (scale_ineq (np 1296 (by decide)) up))
  rw [← ofNat_mul 4800 35, ← mul_assoc,mul_comm (4800:F) 1296,mul_assoc] at k
  rw [← ofNat_mul 1296 129]
  exact trans (nge 167184 168000 (by decide)) k

/-- Ten times F on the four neighbours. -/
def cost (a : Fin 4 → F) := 10 * sqNorm a - (total a)*(total a)

def sq (x : F) := x*x

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] in
theorem cost_split (a : Fin 4 → F) :
    cost a = 6*(sq (a 0)+sq (a 1)+sq (a 2)+sq (a 3)) +
      sq (a 0-a 1)+sq (a 0-a 2)+sq (a 0-a 3)+
      sq (a 1-a 2)+sq (a 1-a 3)+sq (a 2-a 3) := by
  have emp (f : Fin 0 → F) : total f = 0 := rfl
  have h (x y z t : F) :
      10*(x*x+(y*y+(z*z+t*t))) - (x+(y+(z+t)))*(x+(y+(z+t))) =
      6*(sq x+sq y+sq z+sq t) + sq (x-y)+sq (x-z)+sq (x-t)+
        sq (y-z)+sq (y-t)+sq (z-t) := by
    unfold sq
    rw [show (10:F)=6+4 from ofNat_add 6 4,
        show (4:F)=2*2 from ofNat_mul 2 2, show (2:F)=1+1 from ofNat_add 1 1]
    blind_ring
  simp only [cost,sqNorm,step,emp,add_zero]
  exact h (a 0) (a 1) (a 2) (a 3)

private theorem contracts {a b k : F} (base : 1 ≤ k) (eq : b*k = a) :
    sq b ≤ sq a := by
  have above := Chord.scale base (trans OrderedRing.zero_le_one base)
  rw [mul_one] at above
  have hh := Chord.scale (trans base above) (square_nonneg b)
  rw [mul_one, show (b*b)*(k*k)=a*a by rw [←eq]; ac_rfl] at hh
  exact hh

theorem cost_mono {a b : Fin 4 → F} {d : F} (hd : 0 ≤ d)
    (ha : ∀ i, 0 ≤ a i) (shift : ∀ i, b i*(1+d*a i) = a i) :
    cost b ≤ cost a := by
  have ge (i) : 1 ≤ 1+d*a i := by
    simpa only [add_zero] using add_le_add (Std.IsPreorder.le_refl (1:F)) (nonneg_prod hd (ha i))
  have hs (i) := contracts (ge i) (shift i)
  have pair (i j) : sq (b i-b j) ≤ sq (a i-a j) := by
    apply contracts (k := (1+d*a i)*(1+d*a j))
    · have m := Chord.scale (ge j) (trans OrderedRing.zero_le_one (ge i))
      rw [mul_one] at m
      exact trans (ge i) m
    · calc
        _ = b i*(1+d*a i)*(1+d*a j) - b j*(1+d*a j)*(1+d*a i) := by
              rw [Blind.subMul]; ac_rfl
        _ = _ := by rw [shift i, shift j]; blind_ring
  rw [cost_split, cost_split]
  have terms := add_le_add (add_le_add (add_le_add (hs 0) (hs 1)) (hs 2)) (hs 3)
  repeat' first | apply add_le_add | exact pair _ _ | exact scale_ineq (np 6 (by decide)) terms

theorem cost_convex (w : Chord.Weights F) (a b : Fin 4 → F) :
    cost (Chord.line w a b) ≤ Chord.avg w (cost a) (cost b) := by
  have each (i) : sq (Chord.line w a b i) ≤ Chord.avg w (sq (a i)) (sq (b i)) :=
    Chord.jensen w.hx w.hy w.sum (a i) (b i)
  have both (i j) : sq (Chord.line w a b i-Chord.line w a b j) ≤
      Chord.avg w (sq (a i-a j)) (sq (b i-b j)) := by
    rw [show Chord.line w a b i-Chord.line w a b j =
            Chord.blend w.x w.y (a i-a j) (b i-b j) by
          unfold Chord.line Chord.blend mix; blind_ring]
    exact Chord.jensen w.hx w.hy w.sum _ _
  have combine (i j k l : F) :
      Chord.avg w (i+j) (k+l) = Chord.avg w i k + Chord.avg w j l := by
    unfold Chord.avg Chord.blend
    blind_ring
  have mul (i j : F) : Chord.avg w (6*i) (6*j) = 6*Chord.avg w i j := by
    unfold Chord.avg Chord.blend
    rw [left_distrib 6]
    ac_rfl
  rw [cost_split,cost_split,cost_split]
  simp only [combine,mul]
  have m := add_le_add (add_le_add (add_le_add (each 0) (each 1)) (each 2)) (each 3)
  repeat' first | apply add_le_add | exact both _ _ | exact scale_ineq (np 6 (by decide)) m

end UHM.Triples.Nested
