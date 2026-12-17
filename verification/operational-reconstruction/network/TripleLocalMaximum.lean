import TripleCeiling

/-!
A strict two-shot maximum from the Schur graph and negative second
variation. The level is the one used by the 500000-scaled Gram matrix.
The field arguments are constructive. The analytic input is specified
separately as scalar calculus on a segment.
-/
set_option autoImplicit false
namespace UHM.Triples.LocalMaximum
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind

structure Sym (F : Type) where
  a : F
  b : F
  c : F

variable {F : Type} [Field F]

private theorem sub_zero (a : F) : a - 0 = a := by rw [sub_eq_add_neg, neg_zero, add_zero]

def zero : Sym F := ⟨0, 0, 0⟩

def quad (s : Sym F) (x y : F) : F :=
  s.a*x*x + s.b*x*y + s.b*x*y + s.c*y*y

def tr (s d : Sym F) : F :=
  s.a*d.a + s.b*d.b + s.b*d.b + s.c*d.c

def effective (y : Sym F) (ρ : F) (s : Sym F) : Sym F :=
  ⟨y.a-ρ*s.a, y.b-ρ*s.b, y.c-ρ*s.c⟩

def PSD [LE F] (s : Sym F) := ∀ x y, 0 ≤ quad s x y
def PD [LT F] (s : Sym F) := ∀ x y, x ≠ 0 ∨ y ≠ 0 → 0 < quad s x y

/-- Twice the penalized trace. -/
def potential (y : Sym F) (ρ : F) (s : Sym F) : F :=
  tr y s + tr (effective y ρ s) s

abbrev Tail (F : Type) := Fin 26 → F
abbrev Pair (F : Type) := Fin 2 → Fin 7 → F

def lin (x y : F) (u v : Tail F) : Tail F := fun i => x*u i + y*v i
def diff (u v : Tail F) : Tail F := fun i => u i - v i

/-- H is the inactive block. Only solves for its two mixed columns
are required. No totalized inverse or eigenvector selection is used. -/
structure Blocks (F : Type) [Field F] where
  a : Sym F
  h : Tail F → Tail F → F
  b : Tail F → F
  c : Tail F → F
  u : Tail F
  v : Tail F
  symm : ∀ z w, h z w = h w z
  linear : ∀ x y z w r, h (lin x y z w) r = x*h z r + y*h w r
  sub : ∀ z w r, h (diff z w) r = h z r - h w r
  solveU : ∀ w, b w = 0 - h u w
  solveV : ∀ w, c w = 0 - h v w

def Blocks.form (b : Blocks F) (x y : F) (w : Tail F) : F :=
  let mixed := x*b.b w + y*b.c w
  quad b.a x y + mixed + mixed + b.h w w

def Blocks.schur (b : Blocks F) : Sym F :=
  ⟨b.a.a - b.h b.u b.u, b.a.b - b.h b.u b.v, b.a.c - b.h b.v b.v⟩

def Blocks.graph (b : Blocks F) (x y : F) := lin x y b.u b.v

theorem complete_square (b : Blocks F) (x y : F) (w : Tail F) :
    b.form x y w = quad b.schur x y +
      b.h (diff w (b.graph x y)) (diff w (b.graph x y)) := by
  have diag : b.h (b.graph x y) (b.graph x y) =
      quad ⟨b.h b.u b.u, b.h b.u b.v, b.h b.v b.v⟩ x y := by
    rw [Blocks.graph, b.linear, b.symm b.u, b.symm b.v, b.linear, b.linear,
      b.symm b.v b.u, quad]
    blind_ring
  let r := b.graph x y
  have split : b.h (diff w r) (diff w r) =
      (b.h w w - b.h r w) - (b.h r w - b.h r r) := by
    rw [b.sub, b.symm w, b.symm r (diff _ _), b.sub, b.sub, b.symm w r]
  rw [split, diag, Blocks.form, b.solveU, b.solveV]
  unfold r Blocks.graph
  rw [b.linear]
  simp only [Blocks.schur, quad]
  blind_ring

theorem at_graph (b : Blocks F) (x y : F) :
    b.form x y (b.graph x y) = quad b.schur x y := by
  rw [complete_square, b.sub, sub_self, add_zero]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F]

theorem trace_nonneg {s y : Sym F} (hy : PD y) (hs : PSD s) : 0 ≤ tr y s := by
  have ha := hy 1 0 (.inl Field.zero_ne_one.symm)
  simp only [quad, mul_one, mul_zero, add_zero] at ha
  have hdet := hy (0-y.b) y.a (.inr (nz ha))
  rw [show quad y (0-y.b) y.a = y.a*(y.a*y.c-y.b*y.b) by
    unfold quad; blind_ring] at hdet
  have det : 0 ≤ y.a*y.c - y.b*y.b :=
    cancel_order ha (by rw [mul_zero]; exact Preorder.le_of_lt hdet)
  have sc := hs 0 1
  simp only [quad, mul_one, mul_zero, add_zero, zero_add] at sc
  apply cancel_order ha
  rw [mul_zero, show y.a*tr y s = quad s y.a y.b + (y.a*y.c-y.b*y.b)*s.c by
    unfold tr quad; blind_ring]
  simpa only [add_zero] using OrderedAdd.add_le_add (hs y.a y.b) (nonneg_prod det sc)

theorem potential_nonneg {s y : Sym F} {ρ : F} (hy : PD y)
    (he : PD (effective y ρ s)) (hs : PSD s) : 0 ≤ potential y ρ s := by
  simpa only [potential, add_zero] using OrderedAdd.add_le_add
    (trace_nonneg hy hs) (trace_nonneg he hs)
attribute [local instance] Semiring.natCast

omit [DecidableEq F] in
theorem scaling : (0 : F) < 500000 := by
  rw [← natCast_eq_ofNat 500000]
  exact OrderedRing.pos_natCast_of_pos _ (by decide)

/-- A frame for all 28 tangent directions and agreement with the raw
measured quadratic form, not just with a proposed numerical eigenpair. -/
structure Measured (d : Pair F) (level : F) (b : Blocks F) where
  frame : F → F → Tail F → Fin 35 → F
  tangent : ∀ x y w i, nodeSum (frame x y w) i = 0
  span : ∀ z, (∀ i, nodeSum z i = 0) → ∃ x y w, z = frame x y w
  nonzero : ∀ w, 0 < sqNorm (frame 1 0 w)
  input : ∀ x y w, b.form x y w =
    500000 * energy d (frame x y w) - level * sqNorm (frame x y w)
  inactive : ∀ w, 0 ≤ b.h w w

variable {d : Pair F} {level : F} {b : Blocks F}

theorem gain_iff (m : Measured d level b) :
    Gain d (level/500000) ↔ PSD b.schur := by
  have scaled (z : Fin 35 → F) :
      level/500000 * sqNorm z ≤ energy d z ↔
      0 ≤ 500000 * energy d z - level * sqNorm z := by
    rw [OrderedAdd.sub_nonneg_iff]
    have eq : 500000 * (level/500000 * sqNorm z) = level * sqNorm z := by
      rw [← mul_assoc, div_out level (nz scaling)]
    constructor
    · intro h; rw [← eq]; exact scale_ineq scaling h
    · intro h; apply cancel_order scaling; rw [eq]; exact h
  constructor
  · intro gain x y
    rw [← at_graph, m.input]
    exact (scaled _).mp (gain _ (m.tangent _ _ _))
  · intro pos z hz
    obtain ⟨x, y, w, rfl⟩ := m.span z hz
    rw [scaled, ← m.input, complete_square]
    simpa only [add_zero] using OrderedAdd.add_le_add (pos x y)
      (m.inactive (diff w (b.graph x y)))

/-- At a zero of the entire Schur block the witness on the graph rules
out all larger levels, including in a non-orthonormal frame. -/
theorem exact_gain (m : Measured d level b) (hs : b.schur = zero) :
    Gain d (level/500000) ∧ ∀ g, Gain d g → g ≤ level/500000 := by
  constructor
  · apply (gain_iff m).mpr
    rw [hs]
    intro x y
    simp only [quad, zero, zero_mul, add_zero]
    exact Std.IsPreorder.le_refl _
  · intro g hg
    let w := b.graph 1 0
    have h := hg _ (m.tangent 1 0 w)
    have h1 : 500000 * energy d (m.frame 1 0 w) = level * sqNorm (m.frame 1 0 w) := by
      apply sub_eq_zero_iff.mp
      rw [← m.input, at_graph, hs]
      simp only [quad, zero, zero_mul, add_zero]
    apply cancel_order (m.nonzero w)
    apply cancel_order scaling
    rw [mul_comm (sqNorm _), mul_comm (sqNorm _), ← mul_assoc _ (_/_),
      div_out level (nz scaling), ← h1]
    exact scale_ineq scaling h


/-- Scalar calculus needed on [0,1]. The integral is a relation, so there
is no assumption of integrability for arbitrary functions. The strict
sign only concerns the open interval. No matrix Taylor or extremum
principle is included in this interface. -/
structure Segment (F : Type) [Field F] [LT F] where
  D : (F → F) → (F → F) → Prop
  integral : (F → F) → F → Prop
  const : ∀ c, D (fun _ => c) (fun _ => 0)
  identity : D (fun t => t) (fun _ => 1)
  add : ∀ {f g u v}, D f u → D g v → D (fun t => f t + g t) (fun t => u t + v t)
  sub : ∀ {f g u v}, D f u → D g v → D (fun t => f t - g t) (fun t => u t - v t)
  mul : ∀ {f g u v}, D f u → D g v →
    D (fun t => f t * g t) (fun t => u t * g t + f t * v t)
  fundamental : ∀ {f u}, D f u → integral u (f 1 - f 0)
  sign : ∀ {u z}, integral u z → (∀ t, 0 < t → t < 1 → u t < 0) → z < 0

section Calculus
variable (c : Segment F)
variable {s u v : F → Sym F} {y : Sym F} {ρ : F}

def Jet (s u : F → Sym F) : Prop :=
  c.D (fun t => (s t).a) (fun t => (u t).a) ∧
  c.D (fun t => (s t).b) (fun t => (u t).b) ∧
  c.D (fun t => (s t).c) (fun t => (u t).c)

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem jet_trace {s' u' : F → Sym F} (hs : Jet c s s') (hu : Jet c u u') :
    c.D (fun t => tr (s t) (u t))
      (fun t => tr (s' t) (u t) + tr (s t) (u' t)) := by
  have p := c.mul hs.2.1 hu.2.1
  have d := c.add (c.add (c.add (c.mul hs.1 hu.1) p) p) (c.mul hs.2.2 hu.2.2)
  refine Eq.mp (congrArg (c.D _) ?_) d
  funext t
  unfold tr
  ac_rfl

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem jet_effective (hs : Jet c s u) :
    Jet c (fun t => effective y ρ (s t)) (fun t => effective zero ρ (u t)) := by
  have d {f g : F → F} (k : F) (h : c.D f g) :
      c.D (fun t => k-ρ*f t) (fun t => 0-ρ*g t) := by
    simpa only [zero_mul, zero_add] using c.sub (c.const k) (c.mul (c.const ρ) h)
  exact ⟨d _ hs.1, d _ hs.2.1, d _ hs.2.2⟩

def slope (y : Sym F) (ρ : F) (s u : Sym F) :=
  tr (effective y ρ s) u + tr (effective y ρ s) u

def curvature (y : Sym F) (ρ : F) (s u v : Sym F) :=
  tr (effective y ρ s) v - ρ*tr u u

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem first_variation (hs : Jet c s u) :
    c.D (fun t => potential y ρ (s t)) (fun t => slope y ρ (s t) (u t)) := by
  have dy : Jet c (fun _ => y) (fun _ => zero) :=
    ⟨c.const _, c.const _, c.const _⟩
  have d := c.add (jet_trace c dy hs) (jet_trace c (jet_effective c (y := y) (ρ := ρ) hs) hs)
  refine Eq.mp (congrArg (c.D _) ?_) d
  funext t
  simp only [slope, tr, effective, zero]
  blind_ring

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem second_variation (hs : Jet c s u) (hu : Jet c u v) :
    c.D (fun t => slope y ρ (s t) (u t))
      (fun t => curvature y ρ (s t) (u t) (v t) + curvature y ρ (s t) (u t) (v t)) := by
  have d := jet_trace c (jet_effective c (y := y) (ρ := ρ) hs) hu
  refine Eq.mp (congrArg (c.D _) ?_) (c.add d d)
  funext t
  simp only [curvature, tr, effective, zero]
  blind_ring

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
/-- Integrate the derivative of f(t) + (1-t)f'(t). This establishes the
weighted second-order secant identity without a Taylor remainder axiom. -/
theorem integral_secant {f g h : F → F} (df : c.D f g) (dg : c.D g h) :
    c.integral (fun t => (1-t)*h t) (f 1 - (f 0 + g 0)) := by
  have d := c.add df (c.mul (c.sub (c.const 1) c.identity) dg)
  have change : (fun t => g t + ((0-1)*g t + (1-t)*h t)) =
      (fun t => (1-t)*h t) := by
    funext t
    blind_ring
  rw [change] at d
  simpa only [sub_self, zero_mul, add_zero, sub_zero, one_mul] using c.fundamental d

omit [DecidableEq F] in
theorem potential_tangent (hs : Jet c s u) (hu : Jet c u v)
    (hn : ∀ t, 0 < t → t < 1 → curvature y ρ (s t) (u t) (v t) < 0) :
    potential y ρ (s 1) < potential y ρ (s 0) + slope y ρ (s 0) (u 0) := by
  have eq := integral_secant c (first_variation c (y := y) (ρ := ρ) hs)
    (second_variation c hs hu)
  apply OrderedAdd.sub_pos_iff.mp
  rw [show potential y ρ (s 0) + slope y ρ (s 0) (u 0) - potential y ρ (s 1) =
    0 - (potential y ρ (s 1) - (potential y ρ (s 0) + slope y ρ (s 0) (u 0))) by blind_ring]
  apply OrderedAdd.sub_pos_iff.mpr
  apply c.sign eq
  intro t ht ht'
  have neg := hn t ht ht'
  exact OrderedRing.mul_neg_of_pos_of_neg (OrderedAdd.sub_pos_iff.mpr ht')
    (by simpa only [add_zero] using OrderedAdd.add_lt_add neg neg)

omit [DecidableEq F] in
theorem potential_drop (hs : Jet c s u) (hu : Jet c u v) (h0 : s 0 = zero)
    (stationary : tr y (u 0) = 0)
    (hn : ∀ t, 0 < t → t < 1 → curvature y ρ (s t) (u t) (v t) < 0) :
    potential y ρ (s 1) < 0 := by
  have start : potential y ρ (s 0) = 0 := by
    simp only [h0, potential, tr, zero, mul_zero, add_zero]
  have stop : slope y ρ (s 0) (u 0) = 0 := by
    rw [h0, slope, show effective y ρ zero = y by
      simp only [effective, zero, mul_zero, sub_zero], stationary, add_zero]
  have bound := potential_tangent c hs hu hn
  rwa [start,stop,add_zero] at bound

end Calculus

abbrev Direction (F : Type) := Fin 2 → Fin 6 → F

def velocity (p q : Pair F) : Direction F := fun j i => q j i.castSucc - p j i.castSucc

def cube (p q : Pair F) (r : F) : Prop :=
  ∀ j i, velocity p q j i ≤ r ∧ velocity q p j i ≤ r

omit [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] [LE F] in
theorem movement {p q : Pair F} (hp : ∀ j, Prepared (p j)) (hq : ∀ j, Prepared (q j))
    (different : q ≠ p) : velocity p q ≠ (fun _ _ => 0) := by
  intro h
  apply different
  funext j i
  have first (k : Fin 7) (hk : k ≠ 6) : q j k - p j k = 0 := by
    let k' : Fin 6 := ⟨k.val, by omega⟩
    have eq := congrFun (congrFun h j) k'
    exact eq
  apply sub_eq_zero_iff.mp
  by_cases hi : i = 6
  · rw [hi, ← sum_only (fun k => q j k - p j k) 6 first, sum_sub, (hq j).2,
      (hp j).2, sub_self]
  · exact first i hi

def weighted {n : Nat} (u : Fin n → F) (h : Fin n → Sym F) : Sym F :=
  ⟨total fun i => u i*(h i).a, total fun i => u i*(h i).b, total fun i => u i*(h i).c⟩

omit [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] [LE F] [LT F] in
theorem trace_weighted {n : Nat} (y : Sym F) (u : Fin n → F) (h : Fin n → Sym F) :
    tr y (weighted u h) = total (fun i => u i * tr y (h i)) := by
  unfold tr weighted
  simp only [← sum_mul, ← sum_add]
  apply sum_eq
  intro i
  blind_ring

abbrev Gradient (F : Type) := Fin 2 → Fin 6 → Sym F
abbrev Hessian (F : Type) := Fin 2 → Fin 6 → Gradient F

def along (u : Direction F) (h : Gradient F) : Sym F :=
  weighted (fun _ => 1) (fun j => weighted (u j) (h j))

def twice (u : Direction F) (h : Hessian F) : Sym F :=
  along u (fun j i => along u (h j i))

omit [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] [LE F] [LT F] in
theorem kkt {y : Sym F} {h : Gradient F} (stationary : ∀ j i, tr y (h j i) = 0)
    (u : Direction F) : tr y (along u h) = 0 := by
  simp only [along, trace_weighted, stationary, mul_zero, sum_zero]


def ray (p q : Pair F) (t : F) : Pair F :=
  fun j i => (1-t)*p j i + t*q j i

/-- The penalty contributes both the effective multiplier in the
direct term and the squared norm of the first Schur variation. -/
def Negative (y : Sym F) (ρ : F) (s : Sym F) (g : Gradient F) (h : Hessian F) :=
  ∀ w : Direction F, w ≠ (fun _ _ => 0) →
    curvature y ρ s (along w g) (twice w h) < 0

def Feasible (p q : Pair F) (r : F) := (∀ j, Prepared (q j)) ∧ cube p q r

/-- The same level and dual are held fixed over the whole region.
The gradients and Hessians supplied by the certificate must be jets
of the actual Schur complement on each segment. No inequality on a
competing gain, nor a sign for the change of potential, is assumed. -/
structure ChartData (c : Segment F) (p : Pair F) (r level ρ : F) (y : Sym F) where
  blocks : Pair F → Blocks F
  first : Pair F → Gradient F
  second : Pair F → Hessian F
  radius : 0 < r
  prepared : ∀ j, Prepared (p j)
  measured : ∀ q, Feasible p q r → Measured q level (blocks q)
  dual : PD y
  corrected : ∀ q, Feasible p q r → PD (effective y ρ (blocks q).schur)
  firstJet : ∀ q, Feasible p q r →
    Jet c (fun t => (blocks (ray p q t)).schur)
          (fun t => along (velocity p q) (first (ray p q t)))
  secondJet : ∀ q, Feasible p q r →
    Jet c (fun t => along (velocity p q) (first (ray p q t)))
          (fun t => twice (velocity p q) (second (ray p q t)))

structure Chart (c : Segment F) (p : Pair F) (r level ρ : F) (y : Sym F)
    extends ChartData c p r level ρ y where
  hessian : ∀ q, Feasible p q r → ∀ t, 0 < t → t < 1 →
    Negative y ρ (blocks (ray p q t)).schur (first (ray p q t)) (second (ray p q t))

structure Region (c : Segment F) (p : Pair F) (r level ρ : F) (y : Sym F)
    extends Chart c p r level ρ y where
  active : (blocks p).schur = zero
  stationary : ∀ j i, tr y (first p j i) = 0

variable {p q : Pair F} {r ρ : F} {y : Sym F} {c : Segment F}

omit [DecidableEq F] in
theorem regional_drop (a : Region c p r level ρ y) (hq : Feasible p q r) (different : q ≠ p) :
    potential y ρ (a.blocks q).schur < 0 := by
  have z : ray p q 0 = p := by
    funext j i
    simp only [ray, sub_zero, one_mul, zero_mul, add_zero]
  have e : ray p q 1 = q := by
    funext j i
    simp only [ray, sub_self, zero_mul, one_mul, zero_add]
  have move := movement a.prepared hq.1 different
  have drop := potential_drop c (y := y) (ρ := ρ) (a.firstJet q hq) (a.secondJet q hq)
    (by rw [z, a.active]) (by rw [z]; exact kkt a.stationary _)
    (fun t ht ht' => a.hessian q hq t ht ht' _ move)
  rwa [e] at drop

/-- Exact summed squared gain at the centre. For every different
admissible pair in the twelve-coordinate cube, every valid gain bound
is strictly smaller. RMS squared gain is half the summed value. -/
theorem strict_local_maximum (a : Region c p r level ρ y) :
    Gain p (level/500000) ∧
    (∀ g, Gain p g → g ≤ level/500000) ∧
    (∀ q, Feasible p q r → q ≠ p → ∀ g, Gain q g → g < level/500000) := by
  have center : Feasible p p r := by
    refine ⟨a.prepared, fun j i => ?_⟩
    simp only [velocity, sub_self]
    exact ⟨Preorder.le_of_lt a.radius, Preorder.le_of_lt a.radius⟩
  have exactLevel := exact_gain (a.measured p center) a.active
  refine ⟨exactLevel.1, exactLevel.2, ?_⟩
  intro q hq different g hg
  have impossible : ¬ level/500000 ≤ g := by
    intro le
    have lower : Gain q (level/500000) := by
      intro z hz
      have cmp := nonneg_prod (OrderedAdd.sub_nonneg_iff.mpr le) (sqNorm_nonneg z)
      rw [sub_mul, OrderedAdd.sub_nonneg_iff] at cmp
      exact Std.IsPreorder.le_trans _ _ _ cmp (hg z hz)
    have psd := (gain_iff (a.measured q hq)).mp lower
    exact (Std.lt_iff_le_and_not_ge.mp (regional_drop a hq different)).2
      (potential_nonneg a.dual (a.corrected q hq) psd)
  exact Std.lt_iff_le_and_not_ge.mpr
    ⟨(Std.IsLinearPreorder.le_total g (level/500000)).resolve_right impossible, impossible⟩

end UHM.Triples.LocalMaximum
