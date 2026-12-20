import TripleLeastSquares
import TripleChord

/-! Collision certificate for two equal exposures on seven sites.

The external parts of the argument are identified by two independent
premises of `joint_ceiling`: a common nonzero solution of the midpoint
equations with the corresponding sparse layout of the original response,
and the scalar coefficient inequalities checked by triple_joint_ceiling.py.
The pigeonhole argument, centring of rows, four-term square bound, assembly
and normalization of the two measured energies are proved here. -/
set_option autoImplicit false
namespace UHM.Triples.Collision
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast

private theorem repeat_value (n : Nat) (f : Fin (n+1) → Fin n) :
    ∃ i j, i ≠ j ∧ f i = f j := by
  induction n with
  | zero => exact Fin.elim0 (f 0)
  | succ n ih =>
    by_cases hit : ∃ i : Fin (n+1), f i.succ = f 0
    · obtain ⟨i, hi⟩ := hit
      exact ⟨i.succ, 0, Fin.succ_ne_zero i, hi⟩
    let compress (i : Fin (n+1)) : Fin n :=
      ⟨if (f i.succ).val < (f 0).val then (f i.succ).val else (f i.succ).val - 1,
       by have h : f i.succ ≠ f 0 := fun e => hit ⟨i, e⟩
          split <;> omega⟩
    obtain ⟨i, j, ne, eq⟩ := ih compress
    refine ⟨i.succ, j.succ, fun e => ne (Fin.succ_inj.mp e), ?_⟩
    have hi : f i.succ ≠ f 0 := fun e => hit ⟨i, e⟩
    have hj : f j.succ ≠ f 0 := fun e => hit ⟨j, e⟩
    have ev := congrArg Fin.val eq
    simp only [compress] at ev
    split at ev <;> split at ev <;> omega

theorem collision (p : Fin 7 → Fin 3) (q : Fin 7 → Fin 2) :
    ∃ u v, u ≠ v ∧ p u = p v ∧ q u = q v := by
  obtain ⟨u, v, ne, eq⟩ := repeat_value 6
    (fun i => ⟨2*(p i).val + (q i).val, by omega⟩)
  have ev : 2*(p u).val + (q u).val = 2*(p v).val + (q v).val := congrArg Fin.val eq
  exact ⟨u,v,ne,by omega,by omega⟩

variable {F : Type} [Field F]

def square (a : F) := a*a

def center (c S k : F) : F := (2*c+S) / (2*(c+S)*(c+k))

/-- The factorized cross numerator used by the integer checker. -/
theorem numerator (c S k h : F) :
    2*(c+S)*(c+k) - (2*c+S)*(c+(k+h)) = c*(S-2*h) + S*(k-h) := by
  rw [show (2 : F) = 1 + 1 from ofNat_add 1 1]
  blind_ring

def within (a b i j : F) : F := (b-a)*(i*j/((a+(i+j))*(b+(i+j))))

def cross (base : F → F → F → F) (t S c k s : F) : F :=
  (t-c)*(c*k*((1/(c+s)-base c S k)/(t+s)))

def charges (base : F → F → F → F) (a b t S i j : F) : F :=
  square (within a b i j) +
    (4*(square (cross base t S a i (i+j)) + square (cross base t S a j (i+j))) +
     4*(square (cross base t S b i (i+j)) + square (cross base t S b j (i+j))))

/-- Ten spectator edges. Each oriented incidence has one endpoint in
a row of four. Reindexing is only a sum identity, with no norm bound. -/
structure Layout (F : Type) [Field F] where
  i : Fin 10 → F
  j : Fin 10 → F
  mass : Fin 5 → F
  edge : Fin 5 → Fin 4 → Fin 10
  regroup : ∀ f : Fin 10 → F → F,
    total (fun r => total fun n => f (edge r n) (mass r)) =
      total fun e => f e (i e) + f e (j e)

def Layout.s (L : Layout F) (e : Fin 10) : F := L.i e + L.j e

def Layout.row (L : Layout F) (c : F) (x : Fin 10 → F) (r : Fin 5) : F :=
  c * L.mass r * total fun n => x (L.edge r n)/(c+L.s (L.edge r n))

def Layout.zeroAt (L : Layout F) (t : F) (x : Fin 10 → F) : Prop :=
  ∀ r, total (fun n => x (L.edge r n)/(t+L.s (L.edge r n))) = 0

private theorem difference {u v : F} (hu : u ≠ 0) (hv : v ≠ 0) (x : F) :
    x/u - x/v = (v-u)*(x/(u*v)) := by
  apply cancel (nzprod hu hv)
  rw [mul_sub, mul_comm u v, mul_assoc, div_out _ hu, mul_comm v u, mul_assoc,
    div_out _ hv, mul_comm (v-u), ← mul_assoc, div_out _ (nzprod hu hv)]
  blind_ring

theorem internal {a b i j : F} (ha : a+(i+j) ≠ 0) (hb : b+(i+j) ≠ 0) (x : F) :
    i*j*(x/(a+(i+j))-x/(b+(i+j))) = x * within a b i j := by
  rw [difference ha hb, show b+(i+j)-(a+(i+j)) = b-a by blind_ring]
  simp only [within, Field.div_eq_mul_inv]
  ac_rfl

theorem centered (base : F → F → F → F) (L : Layout F) (t S c : F) (x : Fin 10 → F) (hz : L.zeroAt t x)
    (hc : ∀ e, c+L.s e ≠ 0) (ht : ∀ e, t+L.s e ≠ 0) (r : Fin 5) :
    L.row c x r = total (fun n =>
      x (L.edge r n)*cross base t S c (L.mass r) (L.s (L.edge r n))) := by
  let k := L.mass r
  let K := c*k + (t-c)*(c*k)*base c S k
  have eq (e : Fin 10) :
      x e * cross base t S c k (L.s e) =
      c*k*(x e/(c+L.s e))-K*(x e/(t+L.s e)) := by
    have h := difference (hc e) (ht e) (x e)
    rw [show t+L.s e-(c+L.s e) = t-c by blind_ring] at h
    have div : x e / ((c+L.s e)*(t+L.s e)) =
        x e * ((1/(c+L.s e))/(t+L.s e)) := by
      apply cancel (nzprod (hc e) (ht e))
      rw [div_out _ (nzprod (hc e) (ht e)), mul_comm (x e), ← mul_assoc,
        mul_assoc (c+L.s e), div_out _ (ht e), div_out _ (hc e), one_mul]
    rw [div] at h
    rw [sub_eq_iff] at h
    unfold K cross
    rw [h]
    simp only [Field.div_eq_mul_inv]
    blind_ring
  change _ = total (fun n => x (L.edge r n)*cross base t S c k (L.s (L.edge r n)))
  simp only [eq, sum_sub, sum_mul, hz r, mul_zero]
  rw [Eq.comm, sub_eq_iff, add_zero]
  rfl

def entry (base : F → F → F → F) (t S c k s : F) : F := c*k*((1/(c+s)-base c S k)/(t+s))

/-- Exactly the scalar B cleared in the integer certificate. -/
def B (a b t S i j : F) (base : F → F → F → F := center) : F :=
  square (b-a) * (square (i*j/((a+(i+j))*(b+(i+j)))) +
    ((square (entry base t S a i (i+j)) + square (entry base t S a j (i+j))) +
     (square (entry base t S b i (i+j)) + square (entry base t S b j (i+j)))))

theorem charges_eq (base : F → F → F → F) {a b t : F} (mid : t+t = a+b) (S i j : F) :
    charges base a b t S i j = B a b t S i j base := by
  have aux (c : F) (y : F) :
      4*square ((t-c)*y) = square ((a+b)-(c+c))*square y := by
    rw [← mid, show (4 : F) = 2*2 from ofNat_mul 2 2,
        show (2 : F) = 1+1 from ofNat_add 1 1]
    unfold square
    blind_ring
  have h : square (a-b) = square (b-a) := by unfold square; blind_ring
  unfold charges B cross entry
  rw [left_distrib 4, left_distrib 4, aux, aux, aux, aux,
    show a+b-(a+a) = b-a by blind_ring,
    show a+b-(b+b) = a-b by blind_ring, h]
  simp only [within, ← left_distrib]
  rw [show ∀ u v : F, square (u*v) = square u * square v from
    fun _ _ => by unfold square; ac_rfl, ← left_distrib (square (b-a))]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

omit [Std.LawfulOrderLT F] in
private theorem nn {u v : F} (hu : 0 ≤ u) (hv : 0 ≤ v) : 0 ≤ u+v := by
  simpa only [add_zero] using OrderedAdd.add_le_add hu hv

variable [DecidableEq F]

private theorem four (v : Fin 4 → F) :
    square (total v) ≤ 4 * total (fun n => square (v n)) := by
  have aux (a b c d : F) :
      square (a+(b+(c+d))) ≤ 4*(square a+(square b+(square c+square d))) := by
    apply OrderedAdd.sub_nonneg_iff.mp
    have eq : 4*(square a+(square b+(square c+square d))) - square (a+(b+(c+d))) =
        square (a-b) + square (a-c) + square (a-d) +
        square (b-c) + square (b-d) + square (c-d) := by
      rw [show (4 : F) = 2*2 from ofNat_mul 2 2, show (2 : F) = 1+1 from ofNat_add 1 1]
      unfold square
      blind_ring
    rw [eq]
    unfold square
    repeat' first | apply nn | exact square_nonneg _
  have z (f : Fin 0 → F) : total f = 0 := rfl
  simp only [step, z, add_zero]
  exact aux _ _ _ _

omit [Std.LawfulOrderLT F] [DecidableEq F] [Field F] [LT F] [OrderedRing F] in
private theorem byeq {a b : F} (e : a = b) : a ≤ b := by
  rw [e]; exact Std.IsPreorder.le_refl _

private theorem cross_charge (base : F → F → F → F) (L : Layout F) (t S c : F) (x : Fin 10 → F)
    (hz : L.zeroAt t x) (hc : ∀ e, c+L.s e ≠ 0) (ht : ∀ e, t+L.s e ≠ 0) :
    sqNorm (L.row c x) ≤ total fun e =>
      square (x e)*(4*(square (cross base t S c (L.i e) (L.s e)) +
        square (cross base t S c (L.j e) (L.s e)))) := by
  let f (e : Fin 10) (k : F) := square (x e*cross base t S c k (L.s e))
  have h := sum_mono fun r => four fun n =>
    x (L.edge r n)*cross base t S c (L.mass r) (L.s (L.edge r n))
  rw [sum_mul, L.regroup f, ← sum_mul] at h
  unfold sqNorm
  simp only [centered base L t S c x hz hc ht]
  refine Std.IsPreorder.le_trans _ _ _ h ?_
  apply sum_mono
  intro e
  apply byeq
  unfold f square
  blind_ring

/-- An exact decomposition of the 21 rows into ten internal ones, five
cross rows from each chosen site and the remaining zero row. Signs of the
second set disappear on squaring. No inequality is assumed here. -/
def Rows (p : Fin 7 → F) (z : Fin 35 → F) (L : Layout F) (x : Fin 10 → F)
    (a b : F) : Prop :=
  sqNorm (response p z) =
    total (fun e => square (L.i e * L.j e *
      (x e/(a+L.s e)-x e/(b+L.s e)))) +
    (sqNorm (L.row a x) + sqNorm (L.row b x))

theorem shot (base : F → F → F → F) {p : Fin 7 → F} {z : Fin 35 → F} {L : Layout F} {x : Fin 10 → F}
    {a b t : F} (mid : t+t = a+b) (S : F) (hz : L.zeroAt t x)
    (ha : ∀ e, a+L.s e ≠ 0) (hb : ∀ e, b+L.s e ≠ 0) (ht : ∀ e, t+L.s e ≠ 0)
    (rows : Rows p z L x a b) :
    sqNorm (response p z) ≤ total fun e => square (x e)*B a b t S (L.i e) (L.j e) base := by
  rw [rows]
  have ab := OrderedAdd.add_le_add
    (cross_charge base L t S a x hz ha ht) (cross_charge base L t S b x hz hb ht)
  refine Std.IsPreorder.le_trans _ _ _ (OrderedAdd.add_le_add
    (Std.IsPreorder.le_refl _) ab) ?_
  rw [← sum_add, ← sum_add]
  apply sum_mono
  intro e
  apply byeq
  unfold Layout.s
  rw [internal (ha e) (hb e), ← charges_eq base mid]
  unfold charges square
  rw [left_distrib (x e * x e), left_distrib (x e * x e)]
  ac_rfl

/-- Scalar task for the integer coefficient checker. Both argument orders
are allowed, by exchange of the sites and of the two spectator endpoints. -/
def Scalar {n : Nat} (bin : F → Fin n) (limit : F) : Prop :=
  ∀ a b t i j, bin a = bin b → 0 < a → 0 < b → t+t = a+b →
    0 < i → 0 < j → i+j ≤ 1-a-b →
    16000000 * B a b t (1-a-b) i j ≤ limit*limit

/-- A witness for one shot supplies only midpoint equations and the
decomposition of the 21 measurements. The other shot must use the
same x and the same vector in the original 35-dimensional space. -/
def Frame (p : Fin 7 → F) (u v : Fin 7) (x : Fin 10 → F) (z : Fin 35 → F) : Prop :=
  ∃ (t : F) (L : Layout F), 0 < t ∧ t+t = p u+p v ∧
    (∀ e, 0 < L.i e ∧ 0 < L.j e ∧ L.s e ≤ 1-p u-p v) ∧
    L.zeroAt t x ∧ Rows p z L x (p u) (p v)

private theorem frame_scaled (base : F → F → F → F) {scale limit : F}
    {p : Fin 7 → F} {u v : Fin 7} {x : Fin 10 → F} {z : Fin 35 → F}
    (m : 0 < scale) (ok : ∀ i, 0 < p i)
    (check : ∀ t i j, t+t = p u+p v → 0 < i → 0 < j → i+j ≤ 1-p u-p v →
      scale * B (p u) (p v) t (1-p u-p v) i j base ≤ limit)
    (w : Frame p u v x z) :
    scale * sqNorm (response p z) ≤ limit*sqNorm x := by
  obtain ⟨t,L,ht,mid,valid,hz,rows⟩ := w
  have pos (e) : 0 < L.s e := pos_sum (valid e).1 (valid e).2.1
  have upper := shot base mid (1-p u-p v) hz (fun e => nz (pos_sum (ok u) (pos e)))
    (fun e => nz (pos_sum (ok v) (pos e))) (fun e => nz (pos_sum ht (pos e))) rows
  refine Std.IsPreorder.le_trans _ _ _ (scale_ineq m upper) ?_
  unfold sqNorm
  rw [← sum_mul, ← sum_mul]
  apply sum_mono
  intro e
  have edge := check _ _ _ mid (valid e).1
    (valid e).2.1 (valid e).2.2
  unfold square
  rw [← mul_assoc, mul_comm (scale : F), mul_assoc, mul_comm limit]
  by_cases h : x e = 0
  · rw [h, zero_mul, zero_mul, zero_mul]
    exact Std.IsPreorder.le_refl _
  · exact scale_ineq (positive_square h) edge

private theorem frame_bound {n : Nat} {bin : F → Fin n} {limit : F}
    {p : Fin 7 → F} {u v : Fin 7} {x : Fin 10 → F} {z : Fin 35 → F}
    (check : Scalar bin limit) (ok : Prepared p) (same : bin (p u) = bin (p v))
    (w : Frame p u v x z) :
    16000000 * sqNorm (response p z) ≤ (limit*limit)*sqNorm x := by
  have m : (0 : F) < 16000000 := by
    rw [← natCast_eq_ofNat 16000000]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  exact frame_scaled center m ok.1 (fun t i j => check _ _ _ _ _ same (ok.1 u) (ok.1 v)) w

/-- A single pair can use its own quartet budgets in both preparations.
Only its two frames must share x and the node-balanced vector z. -/
def Witness (d : Fin 2 → Fin 7 → F) (u v : Fin 7) : Prop :=
  ∃ (x : Fin 10 → F) (z : Fin 35 → F),
    (∃ e, x e ≠ 0) ∧ (∀ i, nodeSum z i = 0) ∧ sqNorm z = 2*sqNorm x ∧
    ∀ k, Frame (d k) u v x z

/-- Common solutions at one fixed scale for every pair of labels. -/
def Witnesses (d : Fin 2 → Fin 7 → F) : Prop :=
  ∀ u v, u ≠ v → Witness d u v

private theorem cancel_pos {x y a : F} (ha : 0 < a) (h : a*x ≤ a*y) : x ≤ y := by
  have mul := scale_ineq (pos_inv ha) h
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz ha), one_mul] using mul

/-- Gain sums both exposures, so g denotes the *mean* squared gain.
The two constant factors of two are independent: one for exposure and
one for the two copies of the edge vector with opposite signs. -/
theorem joint_ceiling {d : Fin 2 → Fin 7 → F} {g : F}
    {p : F → Fin 3} {q : F → Fin 2}
    (first : Scalar p 85) (second : Scalar q 123)
    (ok : ∀ k, Prepared (d k)) (w : Witnesses d) (gain : Gain d (2*g)) :
    32000000 * g ≤ 11177 := by
  obtain ⟨u,v,ne,hp,hq⟩ := collision (fun i => p (d 0 i)) (fun i => q (d 1 i))
  obtain ⟨x,z,⟨e,hx⟩,node,norm,frames⟩ := w u v ne
  have pos : 0 < sqNorm x := Std.lt_iff_le_and_not_ge.mpr
    ⟨sqNorm_nonneg x, fun h => hx (sqNorm_nonpos h e)⟩
  have upper := OrderedAdd.add_le_add (frame_bound first (ok 0) hp (frames 0))
    (frame_bound second (ok 1) hq (frames 1))
  have two : energy d z = sqNorm (response (d 0) z) + sqNorm (response (d 1) z) := by
    have emp (f : Fin 0 → F) : total f = 0 := rfl
    unfold energy
    simp only [step, emp, add_zero]
    rfl
  have m : (0 : F) < 16000000 := by
    rw [← natCast_eq_ofNat 16000000]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  rw [← left_distrib, ← two, ← right_distrib, ← ofNat_mul 85 85,
    ← ofNat_mul 123 123, ← ofNat_add 7225 15129] at upper
  have raw := Std.IsPreorder.le_trans _ _ _ (scale_ineq m (gain z node)) upper
  rw [norm] at raw
  apply cancel_pos (pos_sum pos pos)
  have left : (sqNorm x + sqNorm x)*(32000000*g) =
      16000000*(2*g*(2*sqNorm x)) := by
    rw [show (32000000 : F) = 16000000 * 2 from ofNat_mul 16000000 2,
      show (2 : F) = 1+1 from ofNat_add 1 1]
    blind_ring
  have right : (sqNorm x + sqNorm x)*11177 = 22354 * sqNorm x := by
    rw [show (22354 : F) = 11177 + 11177 from ofNat_add 11177 11177]
    blind_ring
  rw [left,right]
  exact raw


/-- The exact interval tasks given to the polynomial checker, with the
same ordering of a,b and i,j as in its five triangulations. -/
def Interval (lo hi limit : F) : Prop :=
  ∀ a b t i j, lo ≤ 1000*a → 1000*b ≤ hi → a ≤ b → i ≤ j →
    0 < a → 0 < b → t+t = a+b → 0 < i → 0 < j → i+j ≤ 1-a-b →
    16000000 * B a b t (1-a-b) i j ≤ limit*limit

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] in
theorem site_swap (a b t i j : F) (base : F → F → F → F := center) :
    B a b t (1-a-b) i j base = B b a t (1-b-a) i j base := by
  have h : square (b-a) = square (a-b) := by unfold square; blind_ring
  unfold B
  rw [show 1-a-b = 1-b-a by blind_ring, h, mul_comm (a+(i+j))]
  ac_rfl

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] in
theorem spectator_swap (a b t S i j : F) (base : F → F → F → F := center) : B a b t S i j base = B a b t S j i base := by
  unfold B
  rw [add_comm i j, mul_comm i j]
  ac_rfl

private theorem by_bins {n : Nat} {bin : F → Fin n} {limit : F}
    (cover : ∀ a b, bin a = bin b → a ≤ b → 0 ≤ 1000*a → 1000*b ≤ 1000 →
      ∃ lo hi, lo ≤ 1000*a ∧ 1000*b ≤ hi ∧ Interval lo hi limit) :
    Scalar bin limit := by
  have ordered (a b t i j : F) (same : bin a = bin b) (ab : a ≤ b)
      (ha : 0 < a) (hb : 0 < b) (ht : t+t = a+b) (hi : 0 < i) (hj : 0 < j)
      (sz : i+j ≤ 1-a-b) :
      16000000 * B a b t (1-a-b) i j ≤ limit*limit := by
    have pos : (0 : F) < 1000 := by
      rw [← natCast_eq_ofNat 1000]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
    have top : b ≤ 1 := by
      have h := OrderedAdd.sub_nonneg_iff.mp
        (Std.IsPreorder.le_trans _ _ _ (Preorder.le_of_lt (pos_sum hi hj)) sz)
      have right : 1-a ≤ 1 := by
        apply OrderedAdd.sub_nonneg_iff.mp
        rw [show 1-(1-a) = a by blind_ring]
        exact Preorder.le_of_lt ha
      exact Std.IsPreorder.le_trans _ _ _ h right
    have ub := scale_ineq pos top
    rw [mul_one] at ub
    obtain ⟨lo,hi',hl,hu,h⟩ := cover _ _ same ab
      (Preorder.le_of_lt (OrderedRing.mul_pos pos ha)) ub
    rcases Std.IsLinearPreorder.le_total i j with ij | ji
    · exact h _ _ _ _ _ hl hu ab ij ha hb ht hi hj sz
    · rw [spectator_swap]
      rw [add_comm i j] at sz
      exact h _ _ _ _ _ hl hu ab ji ha hb ht hj hi sz
  intro a b t i j same ha hb ht hi hj sz
  rcases Std.IsLinearPreorder.le_total a b with ab | ba
  · exact ordered _ _ _ _ _ same ab ha hb ht hi hj sz
  · rw [site_swap]
    rw [show 1-a-b = 1-b-a by blind_ring] at sz
    rw [add_comm a b] at ht
    exact ordered _ _ _ _ _ same.symm ba hb ha ht hi hj sz

variable [DecidableLE F]

/-- Five coefficient checks suffice. No search over order sectors of
seven sites, and no assumption about which pair collides, is needed. -/
theorem checked_intervals {d : Fin 2 → Fin 7 → F} {g : F}
    (p0 : Interval (0 : F) 93 85) (p1 : Interval (93 : F) 220 85)
    (p2 : Interval (220 : F) 1000 85) (q0 : Interval (0 : F) 143 123)
    (q1 : Interval (143 : F) 1000 123) (ok : ∀ k, Prepared (d k))
    (w : Witnesses d) (gain : Gain d (2*g)) : 32000000 * g ≤ 11177 := by
  let p (a : F) : Fin 3 := if 1000*a ≤ 93 then 0 else if 1000*a ≤ 220 then 1 else 2
  let q (a : F) : Fin 2 := if 1000*a ≤ 143 then 0 else 1
  apply joint_ceiling (p := p) (q := q) _ _ ok w gain
  · apply by_bins
    intro a b same _ ha hb
    unfold p at same
    split at same
    · split at same
      · exact ⟨0,93,ha,by assumption,p0⟩
      · split at same <;> contradiction
    · rename_i na
      have ge := (Std.IsLinearPreorder.le_total _ _).resolve_left na
      split at same
      · split at same
        · contradiction
        · split at same
          · exact ⟨93,220,ge,by assumption,p1⟩
          · contradiction
      · rename_i na'
        exact ⟨220,1000,(Std.IsLinearPreorder.le_total _ _).resolve_left na',hb,p2⟩
  · apply by_bins
    intro a b same _ ha hb
    unfold q at same
    split at same
    · split at same
      · exact ⟨0,143,ha,by assumption,q0⟩
      · contradiction
    · rename_i na
      exact ⟨143,1000,(Std.IsLinearPreorder.le_total _ _).resolve_left na,hb,q1⟩


/-- The centre must be the same for an entire row. The scalar certificate
can use any map of the population, including equal populations. -/
def EdgeBound (base : F → F → F → F) (φ : F → F) : Prop :=
  ∀ a b t i j : F, a ≤ b → i ≤ j → 0 < a → 0 < b → t+t = a+b →
    0 < i → 0 < j → i+j ≤ 1-a-b →
    16 * B a b t (1-a-b) i j base ≤ square (φ b-φ a)

abbrev Contrast (F : Type) [Field F] [LE F] [LT F] := EdgeBound (F := F) center id

omit [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] [DecidableLE F] in
private theorem contrast_any (base : F → F → F → F) (φ : F → F) (check : EdgeBound base φ)
    (a b t i j : F) (ha : 0 < a) (hb : 0 < b) (ht : t+t = a+b)
    (hi : 0 < i) (hj : 0 < j) (sz : i+j ≤ 1-a-b) :
    16 * B a b t (1-a-b) i j base ≤ square (φ b-φ a) := by
  have ordered (a b : F) (ab : a ≤ b) (pa : 0 < a) (pb : 0 < b)
      (mid : t+t = a+b) (size : i+j ≤ 1-a-b) :
      16 * B a b t (1-a-b) i j base ≤ square (φ b-φ a) := by
    rcases Std.IsLinearPreorder.le_total i j with ij | ji
    · exact check a b t i j ab ij pa pb mid hi hj size
    · rw [spectator_swap _ _ _ _ _ _ base]
      rw [add_comm i j] at size
      exact check a b t j i ab ji pa pb mid hj hi size
  rcases Std.IsLinearPreorder.le_total a b with ab | ba
  · exact ordered a b ab ha hb ht sz
  · rw [site_swap _ _ _ _ _ base, show square (φ b-φ a) = square (φ a-φ b) by unfold square; blind_ring]
    rw [show 1-a-b = 1-b-a by blind_ring] at sz
    rw [add_comm a b] at ht
    exact ordered b a ba hb ha ht sz

omit [DecidableLE F] [DecidableEq F] in
/-- Scaling one shot scales its original response linearly. -/
theorem response_scale {c : F} {p : Fin 7 → F} (hc : 0 < c)
    (hp : ∀ i, 0 < p i) (z : Fin 35 → F) :
    response (fun i => c*p i) z = fun e => c*response p z e := by
  have div (b) : c*(z b / mass (fun i => c*p i) b) = z b / mass p b := by
    have hm : 0 < mass p b := pos_sum (pos_sum (hp _) (hp _)) (hp _)
    have eq : mass (fun i => c*p i) b = c * mass p b := by
      unfold mass
      rw [left_distrib,left_distrib]
    apply cancel (nz hm)
    rw [eq,← mul_assoc,mul_comm _ c,div_out _ (nz (OrderedRing.mul_pos hc hm)),div_out _ (nz hm)]
  have tab (e) : c * table (fun i => c*p i) z e = table p z e := by
    unfold table
    rw [← pair_scale]
    simp only [div]
  funext e
  unfold response
  rw [← tab]
  dsimp only
  ac_rfl

omit [DecidableLE F] in
/-- Distinct positive scales in the two shots. Apply each frame bound
at its own scale, then undo the scaling before adding the energies. -/
theorem mapped_local (base : F → F → F → F) (φ : F → F) {d : Fin 2 → Fin 7 → F}
    {g : F} {c : Fin 2 → F} (u v : Fin 7) (check : EdgeBound base φ)
    (ok : ∀ k i, 0 < d k i) (hc : ∀ k, 0 < c k)
    (w : Witness (fun k i => c k*d k i) u v) (gain : Gain d (2*g)) :
    64*g ≤ square ((φ (c 0*d 0 v)-φ (c 0*d 0 u))/c 0) +
           square ((φ (c 1*d 1 v)-φ (c 1*d 1 u))/c 1) := by
  obtain ⟨x,z,⟨e,hx⟩,node,norm,frames⟩ := w
  have pos : 0 < sqNorm x := Std.lt_iff_le_and_not_ge.mpr
    ⟨sqNorm_nonneg x, fun h => hx (sqNorm_nonpos h e)⟩
  have m : (0 : F) < 16 := by
    rw [← natCast_eq_ofNat 16]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have bound (k : Fin 2) : 16*sqNorm (response (d k) z) ≤
      square ((φ (c k*d k v)-φ (c k*d k u))/c k)*sqNorm x := by
    have posRow (i) := OrderedRing.mul_pos (hc k) (ok k i)
    have h := frame_scaled base m posRow (fun t i j => contrast_any base φ check _ _ _
      i j (posRow u) (posRow v)) (frames k)
    rw [response_scale (hc k) (ok k), sqNorm_scale] at h
    have unscale (t : F) : c k*c k*(square (t/c k)*sqNorm x) = square t*sqNorm x := by
      unfold square
      rw [show c k*c k*(t/c k*(t/c k)*sqNorm x) =
        (c k*(t/c k))*(c k*(t/c k))*sqNorm x by ac_rfl, div_out _ (nz (hc k))]
    apply cancel_pos (OrderedRing.mul_pos (hc k) (hc k))
    rw [unscale, show c k*c k*(16*sqNorm (response (d k) z)) =
      16*(c k*c k*sqNorm (response (d k) z)) by ac_rfl]
    exact h
  have upper := OrderedAdd.add_le_add (bound 0) (bound 1)
  have two : energy d z = sqNorm (response (d 0) z) + sqNorm (response (d 1) z) := by
    have emp (f : Fin 0 → F) : total f = 0 := rfl
    unfold energy
    simp only [step, emp, add_zero]
    rfl
  rw [← left_distrib, ← two, ← right_distrib] at upper
  have raw := Std.IsPreorder.le_trans _ _ _ (scale_ineq m (gain z node)) upper
  rw [norm, show (16 : F)*(2*g*(2*sqNorm x)) = sqNorm x*(64*g) by
    rw [show (64 : F) = 16 * 4 from ofNat_mul 16 4,
        show (4 : F) = 2 * 2 from ofNat_mul 2 2]
    ac_rfl, mul_comm (_ + _) (sqNorm x)] at raw
  exact cancel_pos pos raw

omit [DecidableLE F] in
/-- Any pair of site labels yields an upper bound on the RMS gain.
There is no finite grid and no sorting of the seven sites. -/
theorem mapped_positive (base : F → F → F → F) (φ : F → F) {d : Fin 2 → Fin 7 → F} {g : F}
    (u v : Fin 7) (ne : u ≠ v) (check : EdgeBound base φ)
    (ok : ∀ k i, 0 < d k i) (w : Witnesses d) (gain : Gain d (2*g)) :
    64*g ≤ square (φ (d 0 v)-φ (d 0 u)) + square (φ (d 1 v)-φ (d 1 u)) := by
  have pos : (0 : F) < 1 := by
    rw [← natCast_eq_ofNat 1]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have unit (x : F) : x / 1 = x := by simpa only [one_mul] using div_out x (nz pos)
  have frame : Witness (fun k i => 1*d k i) u v := by
    simpa only [one_mul] using w u v ne
  simpa only [one_mul, unit] using mapped_local base φ u v check ok
    (c := fun _ => 1) (fun _ => pos) frame gain

omit [DecidableLE F] in
theorem mapped_bound (base : F → F → F → F) (φ : F → F) {d : Fin 2 → Fin 7 → F} {g : F}
    (u v : Fin 7) (ne : u ≠ v) (check : EdgeBound base φ)
    (ok : ∀ k, Prepared (d k)) (w : Witnesses d) (gain : Gain d (2*g)) :
    64*g ≤ square (φ (d 0 v)-φ (d 0 u)) + square (φ (d 1 v)-φ (d 1 u)) :=
  mapped_positive base φ u v ne check (fun k => (ok k).1) w gain

omit [DecidableLE F] in
theorem contrast_bound {d : Fin 2 → Fin 7 → F} {g : F}
    (u v : Fin 7) (ne : u ≠ v) (check : Contrast F)
    (ok : ∀ k, Prepared (d k)) (w : Witnesses d) (gain : Gain d (2*g)) :
    64*g ≤ square (d 0 v-d 0 u) + square (d 1 v-d 1 u) :=
  mapped_bound center id u v ne check ok w gain

def warp (x : F) := x*(1-x)
def shifted (c S k : F) := (2*c + (if S ≤ k+k then k+k else S))/(2*(c+S)*(c+k))

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] [DecidableLE F] in
theorem difference_warp (a b : F) :
    warp b - warp a = (b-a)*(1-a-b) := by unfold warp; blind_ring

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] [DecidableLE F] in
theorem local_difference (a b : F) {c : F} (hc : c ≠ 0) :
    (warp (c*b)-warp (c*a))/c = (b-a)*(1-c*(a+b)) := by
  apply cancel hc
  rw [div_out _ hc, difference_warp]
  blind_ring

/-- The local packing replay selects one pair and two inverse quartet
budgets. Only that pair needs a sparse witness at the selected scales.
The premise is required only above the target mean squared gain. -/
theorem local_ceiling {d : Fin 2 → Fin 7 → F} {g : F}
    (ok : ∀ k, Prepared (d k)) (gain : Gain d (2*g))
    (check : EdgeBound (shifted (F := F)) warp)
    (pack : 49 < 250000*g → ∃ (u v : Fin 7) (c : Fin 2 → F), u ≠ v ∧
      (∀ k, 0 < c k) ∧ Witness (fun k i => c k*d k i) u v ∧
      250000*(square ((d 0 v-d 0 u)*(1-c 0*(d 0 u+d 0 v))) +
              square ((d 1 v-d 1 u)*(1-c 1*(d 1 u+d 1 v)))) ≤ 64*49) :
    250000*g ≤ 49 := by
  by_cases low : 250000*g ≤ 49
  · exact low
  have high := Std.lt_iff_le_and_not_ge.mpr
    ⟨(Std.IsLinearPreorder.le_total _ _).resolve_left low,low⟩
  obtain ⟨u,v,c,_,hc,w,dist⟩ := pack high
  have via := mapped_local shifted warp u v check (fun k => (ok k).1) hc w gain
  rw [local_difference _ _ (nz (hc 0)), local_difference _ _ (nz (hc 1))] at via
  have pos : (0 : F) < 250000 := by
    rw [← natCast_eq_ofNat 250000]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have factor : (0 : F) < 64 := by
    rw [← natCast_eq_ofNat 64]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  apply cancel_pos factor
  rw [show 64*(250000*g) = 250000*(64*g) by ac_rfl]
  exact Std.IsPreorder.le_trans _ _ _ (scale_ineq pos via) dist

/-- The upper bound on squared distance is expressed in the warped
coordinates, with no extra factor of four on either axis. -/
theorem warp_ceiling {d : Fin 2 → Fin 7 → F} {g : F}
    (check : EdgeBound (shifted (F := F)) warp)
    (ok : ∀ k, Prepared (d k)) (w : Witnesses d) (gain : Gain d (2*g))
    (pack : ∃ u v, u ≠ v ∧
      64*(square (warp (d 0 v)-warp (d 0 u)) + square (warp (d 1 v)-warp (d 1 u))) ≤ 1) :
    4096*g ≤ 1 := by
  obtain ⟨u,v,ne,gap⟩ := pack
  have pos : (0 : F) < 64 := by
    rw [← natCast_eq_ofNat 64]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have h := scale_ineq pos (mapped_bound shifted warp u v ne check ok w gain)
  rw [← mul_assoc, ← ofNat_mul 64 64] at h
  exact Std.IsPreorder.le_trans _ _ _ h gap

/-- To use the second cover it suffices that a gain above the target
would force every pair of sites to carry the stated minimum budget. -/
theorem ranked_ceiling {d : Fin 2 → Fin 7 → F} {g : F}
    (check : EdgeBound (shifted (F := F)) warp)
    (ok : ∀ k, Prepared (d k)) (w : Witnesses d) (gain : Gain d (2*g))
    (floor : 9 < 40000*g → ∀ k u v, u ≠ v →
      1 ≤ 48*(warp (d k u)+warp (d k v)))
    (pack : (∀ k u v, u ≠ v → 1 ≤ 48*(warp (d k u)+warp (d k v))) →
      ∃ u v, u ≠ v ∧
      625*(square (warp (d 0 v)-warp (d 0 u)) + square (warp (d 1 v)-warp (d 1 u))) ≤ 9) :
    40000*g ≤ 9 := by
  rcases Std.IsLinearPreorder.le_total (40000*g) 9 with lo | hi
  · exact lo
  by_cases same : 40000*g ≤ 9
  · exact same
  obtain ⟨u,v,ne,h⟩ := pack (floor (Std.lt_iff_le_and_not_ge.mpr ⟨hi,same⟩))
  have pos : (0 : F) < 625 := by
    rw [← natCast_eq_ofNat 625]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have via := scale_ineq pos (mapped_bound shifted warp u v ne check ok w gain)
  rw [← mul_assoc, ← ofNat_mul 625 64] at via
  exact Std.IsPreorder.le_trans _ _ _ via h

omit [DecidableLE F] in
/-- The measurement scale is linear even though every individual
coefficient contains a denominator. No normalization at the new scale. -/
theorem dilate {d : Fin 2 → Fin 7 → F} {g c : F} (hc : 0 < c)
    (hd : ∀ k, Prepared (d k)) (gain : Gain d (2*g)) :
    Gain (fun k i => c*d k i) (2*(c*c*g)) := by
  intro z hz
  have resp (k) := response_scale hc (hd k).1 z
  have eq : energy (fun k i => c*d k i) z = (c*c)*energy d z := by
    unfold energy
    simp only [resp,sqNorm_scale,sum_mul]
  rw [eq,show 2*(c*c*g)*sqNorm z = (c*c)*(2*g*sqNorm z) by ac_rfl]
  exact scale_ineq (OrderedRing.mul_pos hc hc) (gain z hz)

/-- Invoke the packing bound at the scale of the largest quartet.
The size, rank and layout premises are needed only above the target.
A row of the dilated design can have total mass greater than one. -/
theorem quartet_ceiling {d : Fin 2 → Fin 7 → F} {g c : F}
    (hc : 0 < c) (factor : 24*c = 25)
    (ok : ∀ k, Prepared (d k)) (gain : Gain d (2*g))
    (check : EdgeBound (shifted (F := F)) warp)
    (layout : 81 < 390625*g → Witnesses (fun k i => c*d k i))
    (pack : 81 < 390625*g → ∃ u v, u ≠ v ∧
      625*(square (warp (c*d 0 v)-warp (c*d 0 u)) +
           square (warp (c*d 1 v)-warp (c*d 1 u))) ≤ 9) :
    390625*g ≤ 81 := by
  by_cases same : 390625*g ≤ 81
  · exact same
  have high := Std.lt_iff_le_and_not_ge.mpr
    ⟨(Std.IsLinearPreorder.le_total _ _).resolve_left same,same⟩
  obtain ⟨u,v,ne,h⟩ := pack high
  have pos : (0 : F) < 625 := by
    rw [← natCast_eq_ofNat 625]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have via := scale_ineq pos (mapped_positive shifted warp u v ne check
    (fun k i => OrderedRing.mul_pos hc ((ok k).1 i)) (layout high) (dilate hc ok gain))
  rw [← mul_assoc, ← ofNat_mul 625 64] at via
  have p : (0 : F) < 576 := by
    rw [← natCast_eq_ofNat 576]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have r := scale_ineq p (Std.IsPreorder.le_trans _ _ _ via h)
  have eq : 576*(40000*(c*c*g)) = 64*(390625*g) := by
    calc
      _ = (24*c)*(24*c)*40000*g := by rw [ofNat_mul 24 24]; ac_rfl
      _ = _ := by rw [factor,← ofNat_mul 25 25,← ofNat_mul 625 40000,
                       ← mul_assoc,← ofNat_mul 64 390625]
  rw [eq,← ofNat_mul 576 9,ofNat_mul 64 81] at r
  have m : (0 : F) < 64 := by
    rw [← natCast_eq_ofNat 64]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  exact cancel_pos m r

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F] [DecidableLE F] in
theorem floor_identity (a b c : F) :
    warp a+warp b-warp c = (a+b-c)*(1-c-(a+b)) + (a*b+a*b) := by
  unfold warp
  blind_ring

omit [DecidableLE F] in
/-- The endpoint tests exclude every placement of the two probes.
Only the measured rows must be positive, not the original endpoints. -/
theorem contrast_segment (p q : Fin 7 → F) (r : Fin 2 → Chord.Weights F)
    {g h : F} (u v : Fin 7) (ne : u ≠ v) (check : Contrast F)
    (a : square (p v-p u) ≤ h) (b : square (q v-q u) ≤ h)
    (ok : ∀ k, Prepared (Chord.line (r k) p q))
    (w : Witnesses (fun k => Chord.line (r k) p q))
    (gain : Gain (fun k => Chord.line (r k) p q) (2*g)) :
    64*g ≤ h+h := by
  have bound (t : Chord.Weights F) :
      square (Chord.line t p q v - Chord.line t p q u) ≤ h := by
    rw [show Chord.line t p q v - Chord.line t p q u =
        Chord.blend t.x t.y (p v-p u) (q v-q u) by
          unfold Chord.line Chord.blend mix
          blind_ring]
    have le := Chord.blend_le t.hx t.hy a b
    rw [show Chord.blend t.x t.y h h = h by
          unfold Chord.blend
          rw [← right_distrib, t.sum, one_mul]] at le
    exact Std.IsPreorder.le_trans _ _ _ (Chord.jensen t.hx t.hy t.sum _ _) le
  exact Std.IsPreorder.le_trans _ _ _ (contrast_bound u v ne check ok w gain)
    (OrderedAdd.add_le_add (bound (r 0)) (bound (r 1)))

end UHM.Triples.Collision
