import TripleChord
import TripleContinuity

/-! Excluding a whole family of lines by one residual.
The squared threshold g is the mean per shot. The two-shot Gain uses
summed energies. All results use the original node kernel and response. -/
set_option autoImplicit false
namespace UHM.Triples.Family
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
open Chord
variable {F : Type} [Field F]
abbrev Point (F : Type) := Fin 7 → F
abbrev Vec (F : Type) := Fin 35 → F

def dot (h z : Vec F) : F := total fun i => h i * z i
def plus (x y : Vec F) (i : Fin 35) := x i + y i
def gap (x y : Vec F) (i : Fin 35) := x i - y i
def ker (v : Vec F) := ∀ e, pairSum v e = 0

variable {p q : Point F} {v w : Vec F}

theorem ker_mix (hv : ker v) (hw : ker w) (a b : F) : ker (mix a b v w) := by
  have rep : mix a b v w = fun j => a*v j - (0-b)*w j := by
    funext j
    unfold mix
    blind_ring
  intro e
  rw [rep, pair_sub, pair_scale, pair_scale, hv, hw, mul_zero, mul_zero, sub_self]

theorem cancel_response (hp : ∀ t, mass p t ≠ 0) (hv : ker v) (e : Fin 21) :
    response p (massAction p v) e = 0 := by
  have rep : (fun i => massAction p v i / mass p i) = v := by
    funext i
    apply cancel (hp i)
    rw [div_out _ (hp i)]
    rfl
  unfold response table
  rw [rep, hv, mul_zero]

theorem transported (r : Point F) (x y R : Vec F) (d : F)
    (hx : ∀ e, response r x e = 0) (res : ∀ t, x t-y t = d * R t) :
    cost r (plus x y) = d*d*cost r R := by
  have eq : response r (plus x y) = fun e => (0-d)*response r R e := by
    funext e
    have expr : plus x y = fun t => (1+1)*x t - d*R t := by
      funext t
      rw [← res]
      unfold plus
      blind_ring
    have h := hx e
    unfold response at h ⊢
    rw [expr,table_sub,table_scale,table_scale]
    calc
      _ = (1+1)*(r (pair e).1 * r (pair e).2 * table r x e) -
        d*(r (pair e).1 * r (pair e).2 * table r R e) := by blind_ring
      _ = _ := by rw [h]; blind_ring
  unfold cost
  rw [eq, sqNorm_scale, show (0-d)*(0-d) = d*d by blind_ring]

/-- The norm certificate is affine in the mixed endpoint terms. -/
theorem cross_tangent (a b c d : F) (p q : Point F) (v w h : Vec F) :
    let k := a*d+b*c
    let x := massAction (mix a b p q) (mix d c v w)
    let y := massAction (mix c d p q) (mix b a v w)
    tangentNorm (fun i => k*h i) (plus x y) =
      k*k*tangentNorm h (plus (massAction p v) (massAction q w)) +
      ((k+k)+(k+k))*(a*c*dot h (massAction p w) + b*d*dot h (massAction q v)) := by
  dsimp only
  unfold tangentNorm dot
  rw [← sum_mul, ← sum_mul, ← sum_mul, ← sum_add, ← sum_mul, ← sum_add]
  apply sum_eq
  intro i
  simp only [plus, massAction, mass_mix, mix]
  blind_ring

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F]

/-- A vertex test for fixed probe positions r,s. They need not be vertices. -/
def Test (g : F) (r s : Point F) (h x y : Vec F) : Prop :=
  cost r (gap x y) + cost s (gap x y) < (g+g)*tangentNorm h (plus x y)

theorem test_line (u : Weights F) {g : F} {r s : Point F} {h x y X Y : Vec F}
    (one : Test g r s h x y) (two : Test g r s h X Y) :
    Test g r s h (line u x X) (line u y Y) := by
  have eq : gap (line u x X) (line u y Y) = line u (gap x y) (gap X Y) := by
    funext i
    unfold line mix gap
    blind_ring
  have add : plus (line u x X) (line u y Y) = line u (plus x y) (plus X Y) := by
    funext i
    unfold line mix plus
    blind_ring
  unfold Test
  rw [eq, add, tangent_line]
  have bnd := OrderedAdd.add_le_add (fixed u r (gap x y) (gap X Y)) (fixed u s (gap x y) (gap X Y))
  have strict := avg_lt u one two
  refine Preorder.lt_of_le_of_lt bnd ?_
  unfold avg blend at *
  exact Preorder.lt_of_le_of_lt (Std.le_of_eq (by blind_ring))
    (Preorder.lt_of_lt_of_le strict (Std.le_of_eq (by blind_ring)))


omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem add_nn {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a+b := by
  simpa only [zero_add] using OrderedAdd.add_le_add ha hb

/-- The determinant pays for the entire energy, but only its absolute
majorant k occurs in the lower bound. This avoids dividing near a diagonal. -/
theorem budget {u v m n E g : F} (hu : 0 ≤ u) (hv : 0 ≤ v) (hk : u+v ≠ 0)
    (he : 0 ≤ E) (hg : 0 ≤ g) (h : E < g*m) (hn : (u+v)*(u+v)*m ≤ n) :
    (u-v)*(u-v)*E < g*n := by
  have cmp : (u-v)*(u-v) ≤ (u+v)*(u+v) := by
    apply OrderedAdd.sub_nonneg_iff.mp
    rw [show (u+v)*(u+v)-(u-v)*(u-v) = (u+u)*(v+v) by blind_ring]
    exact nonneg_prod (add_nn hu hu) (add_nn hv hv)
  have le := scale cmp he
  rw [mul_comm E,mul_comm E] at le
  have lt := OrderedRing.mul_lt_mul_of_pos_left h (positive_square hk)
  rw [← mul_assoc, mul_comm _ g, mul_assoc g] at lt
  exact Preorder.lt_of_le_of_lt le (Preorder.lt_of_lt_of_le lt (scale hn hg))

variable [IsCharP F 0]

private theorem diagonal {g : F} (hp : ∀ t, mass p t ≠ 0) (hg : 0 < g) :
    ¬ Gain (shots p p) g := by
  obtain ⟨u, ⟨j,hj⟩, hu⟩ := blind p
  have hk : ker u := fun e => (hu e).1
  intro gain
  have h := gain (massAction p u) (node_mass_kernel p hk)
  have z : response p (massAction p u) = fun _ => 0 := funext (cancel_response hp hk)
  have es : energy (shots p p) (massAction p u) = 0 := by
    have t : shots p p = fun _ => p := by funext i; simp [shots]
    rw [t]
    simp only [energy, z, sqNorm, mul_zero, sum_zero]
  rw [es] at h
  have b := scale_ineq (pos_inv hg) h
  rw [← mul_assoc, Field.inv_mul_cancel (nz hg), one_mul, mul_zero] at b
  exact nzprod (hp j) hj (sqNorm_nonpos b j)

theorem exclude (l m : Weights F) {g : F} (hg : 0 < g)
    (hr : ∀ i, mass (line l p q) i ≠ 0) (hs : ∀ i, mass (line m p q) i ≠ 0)
    (hv : ker v) (hw : ker w) {h : Vec F}
    (pos : 0 ≤ dot h (massAction p w)) (neg : 0 ≤ dot h (massAction q v))
    (ok : Test g (line l p q) (line m p q) h (massAction p v) (massAction q w)) :
    ¬ Gain (shots (line l p q) (line m p q)) (g+g) := by
  let r := line l p q
  let s := line m p q
  let x := massAction r (mix m.y m.x v w)
  let y := massAction s (mix l.y l.x v w)
  let k := l.x*m.y+l.y*m.x
  let d := l.x*m.y-l.y*m.x
  let R := gap (massAction p v) (massAction q w)
  have hx := ker_mix hv hw m.y m.x
  have hy := ker_mix hv hw l.y l.x
  have hu := nonneg_prod l.hx m.hy
  have ht := nonneg_prod l.hy m.hx
  have hh := add_nn hu ht
  by_cases hzero : k = 0
  · have low : l.x*m.y ≤ k := by simpa only [add_zero] using OrderedAdd.add_le_add (Std.IsPreorder.le_refl (l.x*m.y)) ht
    have eq := Std.IsPartialOrder.le_antisymm _ _ (Std.IsPreorder.le_trans _ _ _ low (Std.le_of_eq hzero)) hu
    have e : l.y*m.x = 0 := by simpa only [k,eq,zero_add] using hzero
    have same : line m p q = line l p q := by
      funext i
      calc
        _ = (l.x+l.y)*line m p q i := by rw [l.sum,one_mul]
        _ = (m.x+m.y)*line l p q i +
            (l.x*m.y-l.y*m.x)*(q i-p i) := by unfold line mix; blind_ring
        _ = _ := by rw [eq,e,m.sum,one_mul,sub_self,zero_mul,add_zero]
    rw [same]
    exact diagonal hr (pos_sum hg hg)
  have delta (i) : x i - y i = d * R i := mixture_determinant _ _ _ _ p q v w i
  have rx := transported r x y R d (cancel_response hr hx) delta
  have sy := transported s y x R (0-d) (cancel_response hs hy) (by
    intro i
    rw [sub_mul,zero_mul,← delta]
    blind_ring)
  rw [show (0-d)*(0-d) = d*d by blind_ring,
      show plus y x = plus x y by funext i; exact add_comm _ _] at sy
  have norm : k*k*tangentNorm h (plus (massAction p v) (massAction q w)) ≤
      sqNorm (plus x y) := by
    refine Std.IsPreorder.le_trans _ _ _ ?_ (norm_le (fun i => k*h i) (plus x y))
    unfold x y r s line k
    rw [cross_tangent]
    have extra := nonneg_prod (add_nn (add_nn hh hh) (add_nn hh hh))
      (add_nn (nonneg_prod (nonneg_prod l.hx m.hx) pos)
              (nonneg_prod (nonneg_prod l.hy m.hy) neg))
    simpa only [add_zero] using OrderedAdd.add_le_add (Std.IsPreorder.le_refl
      (k*k*tangentNorm h (plus (massAction p v) (massAction q w)))) extra
  have lt := budget hu ht hzero (add_nn (sqNorm_nonneg (response r R)) (sqNorm_nonneg (response s R)))
    (Preorder.le_of_lt (pos_sum hg hg)) ok norm
  intro gain
  have bal (i) : nodeSum (plus x y) i = 0 := by
    have rep : plus x y = fun j => x j - (0-1)*y j := by funext j; unfold plus; blind_ring
    rw [rep,node_sub,node_scale,node_mass_kernel r hx,node_mass_kernel s hy,mul_zero,sub_self]
  have ge := gain (plus x y) bal
  have eq : energy (shots r s) (plus x y) = d*d*(cost r R + cost s R) := by
    rw [left_distrib,← rx,← sy]
    simp [energy,cost,total,Fin.foldr_succ,shots,add_zero]
  rw [eq] at ge
  exact (Std.lt_iff_le_and_not_ge.mp lt).2 ge


/-- Finite iterated convex combinations, with no closure or division rule. -/
inductive Hull (S : Point F → Prop) : Point F → Prop
  | point {x} : S x → Hull S x
  | segment {x y} (u : Weights F) : Hull S x → Hull S y → Hull S (line u x y)

omit [IsCharP F 0] in
private theorem support {S : Point F → Prop} {h : Vec F}
    (a : Hull S p) (b : ∀ i, S i → 0 ≤ dot h (massAction i w)) :
    0 ≤ dot h (massAction p w) := by
  induction a with
  | point e => exact b _ e
  | @segment x y u _ _ ix iy =>
    have eq : dot h (massAction (line u x y) w) =
        u.x*dot h (massAction x w)+u.y*dot h (massAction y w) := by
      unfold dot
      rw [← sum_mul,← sum_mul,← sum_add]
      apply sum_eq
      intro i
      unfold massAction line
      rw [mass_mix]
      blind_ring
    rw [eq]
    exact add_nn (nonneg_prod u.hx ix) (nonneg_prod u.hy iy)

omit [IsCharP F 0] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
  [DecidableEq F] in
private theorem same (l : Weights F) (x : Vec F) : line l x x = x := by
  funext i
  unfold line mix
  rw [← right_distrib, l.sum, one_mul]

omit [IsCharP F 0] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
  [DecidableEq F] in
private theorem act (l : Weights F) (p q : Point F) (v : Vec F) :
    massAction (line l p q) v = line l (massAction p v) (massAction q v) := by
  funext i
  simp only [massAction, line, mass_mix, mix]
  blind_ring

/-- Two independent convex endpoint sets. Only the residual directions
are tested at vertex pairs. The positions of the probes must still range
over the whole segment in those tests. -/
theorem exclude_family {S T : Point F → Prop} (l m : Weights F) {g : F} (hg : 0 < g)
    (hp : Hull S p) (hq : Hull T q)
    (hr : ∀ i, mass (line l p q) i ≠ 0) (hs : ∀ i, mass (line m p q) i ≠ 0)
    (hv : ker v) (hw : ker w) {h : Vec F}
    (pa : ∀ i, S i → 0 ≤ dot h (massAction i w))
    (qb : ∀ j, T j → 0 ≤ dot h (massAction j v))
    (ok : ∀ i j, S i → T j →
      Test g (line l p q) (line m p q) h (massAction i v) (massAction j w)) :
    ¬ Gain (shots (line l p q) (line m p q)) (g+g) := by
  apply exclude l m hg hr hs hv hw (support hp pa) (support hq qb)
  generalize line l p q = r, line m p q = s at ok ⊢
  clear hr hs
  induction hp with
  | @point i a =>
    induction hq with
    | point b => exact ok _ _ a b
    | @segment j k u _ _ ij ik =>
      have t := test_line u ij ik
      rwa [same, ← act] at t
  | @segment i j u _ _ ii ij =>
    have t := test_line u ii ij
    rwa [same, ← act] at t

omit [IsCharP F 0] in
/-- Moving a measured shot from the nominal line to the family costs
in proportion to the small residual, not to the full trial direction. -/
theorem transfer {r s : Point F} {R : Vec F} {a b e : F}
    (hr : ∀ i, 0 ≤ r i) (hs : ∀ i, 0 ≤ s i) (he : 0 ≤ e)
    (near : ∀ i, r i-s i ≤ e ∧ s i-r i ≤ e)
    (ha : 0 < a) (hb : 0 < b)
    (base : cost s R ≤ a*a) (err : 15*(e*e)*sqNorm R ≤ b*b) :
    cost r R ≤ (a+b)*(a+b) := by
  have le := Std.IsPreorder.le_trans _ _ _ (response_perturbation_closed hr hs he near R) err
  have bound : a*b*cost r R ≤ (a+b)*b*cost s R +
      (a+b)*a*sqNorm (fun i => response r R i-response s R i) := by
    unfold cost sqNorm
    rw [← sum_mul, ← sum_mul, ← sum_mul, ← sum_add]
    apply sum_mono
    intro i
    apply OrderedAdd.sub_nonneg_iff.mp
    have pos := square_nonneg (b*response s R i-a*(response r R i-response s R i))
    exact Eq.mp (congrArg (fun x => 0 ≤ x) (by blind_ring)) pos
  have up := OrderedAdd.add_le_add (scale_ineq (OrderedRing.mul_pos (pos_sum ha hb) hb) base)
    (scale_ineq (OrderedRing.mul_pos (pos_sum ha hb) ha) le)
  have scaled := scale_ineq (pos_inv (OrderedRing.mul_pos ha hb))
    (Std.IsPreorder.le_trans _ _ _ bound up)
  rw [show (a+b)*b*(a*a)+(a+b)*a*(b*b) = a*b*((a+b)*(a+b)) by blind_ring,
      ← mul_assoc _ (a*b),← mul_assoc _ (a*b), Field.inv_mul_cancel (nz (OrderedRing.mul_pos ha hb)),
      one_mul,one_mul] at scaled
  exact scaled

end UHM.Triples.Family
