import TripleFamily

/-! Joint interpolation of BOTH endpoints and BOTH modes on a convex
hull of chords. No assumption of independence or eigenvector continuity.
Checking only the diagonal at the vertices would not suffice. -/
set_option autoImplicit false
namespace UHM.Triples.Coupled
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
open Chord Family
variable {F : Type} [Field F]

structure Mode (F : Type) where
  p : Point F
  q : Point F
  v : Vec F
  w : Vec F

def polar (p q : Point F) (v w : Vec F) :=
  plus (massAction p w) (massAction q v)

variable [LE F]

def join (a : Weights F) (i j : Mode F) : Mode F :=
  ⟨line a i.p j.p, line a i.q j.q, line a i.v j.v, line a i.w j.w⟩

inductive Span (S : Mode F → Prop) : Mode F → Prop
  | point {x} : S x → Span S x
  | segment {x y} (a : Weights F) : Span S x → Span S y → Span S (join a x y)

theorem polar_line (a : Weights F) (p q r : Point F) (v w u : Vec F) :
    polar (line a p q) r (line a v w) u = line a (polar p r v u) (polar q r w u) := by
  funext t
  simp only [polar, plus, massAction, line, mass_mix, mix]
  blind_ring

omit [LE F] in
theorem polar_swap (p q : Point F) (v w : Vec F) :
    polar p q v w = polar q p w v := by
  funext i
  exact add_comm _ _

omit [LE F] in
theorem polar_diag (p : Point F) (v : Vec F) :
    polar p p v v = massAction p (mix 1 1 v v) := by
  funext i
  simp only [polar, plus, massAction, mix, one_mul, left_distrib]

variable [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable {g : F} {r s : Point F} {h : Vec F} {S : Mode F → Prop} {i j k : Mode F}

def Cross (g : F) (r s : Point F) (h : Vec F) (i j : Mode F) : Prop :=
  0 ≤ dot h (polar i.p j.p i.w j.w) ∧ 0 ≤ dot h (polar i.q j.q i.v j.v) ∧
  Test g r s h (polar i.p j.p i.v j.v) (polar i.q j.q i.w j.w)

omit [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] in
theorem swap (x : Cross g r s h i j) : Cross g r s h j i := by
  unfold Cross
  rw [polar_swap j.p i.p j.w,polar_swap j.q i.q j.v,polar_swap j.p i.p j.v,
      polar_swap j.q i.q j.w]
  exact x

variable [DecidableEq F]

private theorem support (a : Weights F) {u v : Vec F}
    (x : 0 ≤ dot h u) (y : 0 ≤ dot h v) : 0 ≤ dot h (line a u v) := by
  have eq : dot h (line a u v) = a.x*dot h u + a.y*dot h v := by
    unfold dot
    rw [← sum_mul, ← sum_mul, ← sum_add]
    apply sum_eq
    intro e
    unfold line mix
    blind_ring
  rw [eq]
  simpa only [zero_add] using OrderedAdd.add_le_add (nonneg_prod a.hx x) (nonneg_prod a.hy y)


theorem interpolate (a : Weights F) (x : Cross g r s h i k) (y : Cross g r s h j k) :
    Cross g r s h (join a i j) k := by
  simp only [Cross,join,polar_line]
  exact ⟨support a x.1 y.1, support a x.2.1 y.2.1, test_line a x.2.2 y.2.2⟩

theorem extend (hi : Span S i) (hj : Span S j)
    (ok : ∀ x y, S x → S y → Cross g r s h x y) : Cross g r s h i j := by
  induction hi with
  | point a =>
    apply swap
    induction hj with
    | point b => exact swap (ok _ _ a b)
    | segment t _ _ x y => exact interpolate t x y
  | segment t _ _ x y => exact interpolate t x y

omit [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem kernels (hi : Span S i) (valid : ∀ x, S x → ker x.v ∧ ker x.w) :
    ker i.v ∧ ker i.w := by
  induction hi with
  | point a => exact valid _ a
  | segment t _ _ x y =>
    exact ⟨ker_mix x.1 y.1 t.x t.y, ker_mix x.2 y.2 t.x t.y⟩

/-- Positions on the actual chord are arbitrary. Every polarized
coefficient must pass at those same two positions, including coefficients
constructed from other lines. -/
theorem exclude [IsCharP F 0] (l m : Weights F) (hg : 0 < g)
    (hr : ∀ t, mass (line l i.p i.q) t ≠ 0) (hs : ∀ t, mass (line m i.p i.q) t ≠ 0)
    (hi : Span S i) (valid : ∀ x, S x → ker x.v ∧ ker x.w)
    (ok : ∀ x y, S x → S y →
      Cross g (line l i.p i.q) (line m i.p i.q) h x y) :
    ¬ Gain (shots (line l i.p i.q) (line m i.p i.q)) (g+g) := by
  have test := extend hi hi ok
  simp only [Cross, polar_diag] at test
  obtain ⟨v,w⟩ := kernels hi valid
  exact Family.exclude l m hg hr hs (ker_mix v v 1 1) (ker_mix w w 1 1)
    test.1 test.2.1 test.2.2

/-- The two-shot test spends a single squared budget at two different
centres. No bound at an unobserved interior setting is required. -/
theorem paired_transfer {x y : Vec F} {a b e f : F} (p q : Point F)
    (hr : ∀ i, 0 ≤ r i) (hs : ∀ i, 0 ≤ s i)
    (hp : ∀ i, 0 ≤ p i) (hq : ∀ i, 0 ≤ q i)
    (he : 0 ≤ e) (ha : 0 < a) (hb : 0 < b) (hf : 0 < f)
    (nearP : ∀ i, r i-p i ≤ e ∧ p i-r i ≤ e)
    (nearQ : ∀ i, s i-q i ≤ e ∧ q i-s i ≤ e)
    (ap : cost p (gap x y) ≤ a*a) (bq : cost q (gap x y) ≤ b*b)
    (err : 15*(e*e)*sqNorm (gap x y) ≤ f*f)
    (small : (a+f)*(a+f)+(b+f)*(b+f) < (g+g)*tangentNorm h (plus x y)) :
    Test g r s h x y := by
  exact Preorder.lt_of_le_of_lt (OrderedAdd.add_le_add
    (transfer hr hp he nearP ha hf ap err)
    (transfer hs hq he nearQ hb hf bq err)) small

/-- A separating measure on three settings rules out every fixed residual,
even if its supporting vector can be chosen after seeing the measure.
The two convex combinations encode arbitrary nonnegative relative weights.
This tests a sufficient certificate, not the gain of a three-shot plan. -/
theorem separator (u t : Weights F) (p m q : Point F) (x y : Vec F) (hg : 0 ≤ g)
    (lower : g * sqNorm (plus x y) ≤
      avg t (avg u (cost p (gap x y)) (cost m (gap x y))) (cost q (gap x y))) :
    ¬ (cost p (gap x y) < g*tangentNorm h (plus x y) ∧
       cost m (gap x y) < g*tangentNorm h (plus x y) ∧
       cost q (gap x y) < g*tangentNorm h (plus x y)) := by
  rintro ⟨a,b,c⟩
  have diag (w : Weights F) (z : F) : avg w z z = z := by
    unfold avg blend
    rw [← right_distrib,w.sum,one_mul]
  have upper := avg_lt t (avg_lt u a b) c
  rw [diag u,diag t] at upper
  have bad := Preorder.lt_of_le_of_lt lower upper
  exact (Std.not_lt_of_ge (scale (norm_le h (plus x y)) hg)) bad

end UHM.Triples.Coupled
