import TripleParabola

/-! A positive constant and three weighted squares certify strict positivity
of the sextic left after the four linear factors. Integer list arithmetic
is reduced in the kernel, evaluation is over any ordered field. -/
set_option autoImplicit false
namespace UHM.Triples.Parabola
open Lean.Grind Semiring CommRing
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
open Enclosure (positive_int)
attribute [local instance] Ring.intCast

def sextic : List Int :=
  [9851950080,-1480240160,92001364,-3007368,56651,-610,3]

variable {F : Type} [Field F]

def eval (x : F) : List Int → F
  | [] => 0
  | a :: p => (a : F) + x * eval x p

private def plus : List Int → List Int → List Int
  | [], q => q
  | a::p, [] => a::p
  | a::p, b::q => (a+b)::plus p q

private def scale (c : Int) (p : List Int) := p.map (c * ·)

private def times : List Int → List Int → List Int
  | [], _ => []
  | a::p, q => plus (scale a q) (0::times p q)

private theorem add_eval (x : F) (p q : List Int) :
    eval x (plus p q) = eval x p + eval x q := by
  induction p generalizing q with
  | nil => rw [plus,eval,zero_add]
  | cons a p ih =>
    cases q with
    | nil => rw [plus,show eval x [] = 0 from rfl,add_zero]
    | cons b q =>
      rw [plus, eval, Ring.intCast_add, ih, eval, eval]
      blind_ring

private theorem scale_eval (x : F) (c : Int) (p : List Int) :
    eval x (scale c p) = (c : F) * eval x p := by
  unfold scale
  induction p with
  | nil => rw [List.map_nil,eval,mul_zero]
  | cons a p ih =>
    rw [List.map_cons,eval, Ring.intCast_mul, ih, eval]
    blind_ring

private theorem mul_eval (x : F) (p q : List Int) :
    eval x (times p q) = eval x p * eval x q := by
  induction p with
  | nil => rw [times,eval,zero_mul]
  | cons a p ih =>
    rw [times,add_eval,scale_eval,eval, Ring.intCast_zero, zero_add,ih,eval]
    blind_ring

private def square (c : Int) (p : List Int) := scale c (times p p)
private def u : List Int := [-115344,10296,-305,3]
private def v : List Int := [15093648,-1024740,15152]
private def w : List Int := [-3783202244,45923585]
private def k : Int := 159192064962978266112
private def d : Int := 2087502479760

private theorem certificate :
    scale d sextic = plus [k] (plus (square 695834159920 u)
      (plus (square 45923585 v) (square 48 w))) := by decide +kernel

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
  [OrderedRing F] [DecidableEq F]

private theorem square_nn (x : F) (p : List Int) (c : Int) (hc : 0 < c) :
    0 ≤ eval x (square c p) := by
  rw [square, scale_eval, mul_eval]
  exact nonneg_prod (Preorder.le_of_lt (positive_int _ hc)) (square_nonneg _)

omit [DecidableEq F] [Std.LawfulOrderLT F] in
private theorem add_nn {a b : F} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a+b := by
  simpa only [add_zero] using OrderedAdd.add_le_add ha hb

theorem sextic_positive (x : F) : 0 < eval x sextic := by
  have eq := congrArg (eval x) certificate
  rw [scale_eval,add_eval,add_eval,add_eval,eval,eval,mul_zero,add_zero] at eq
  have pos : (0 : F) < (k : F) := positive_int _ (by decide)
  have h := add_nn (square_nn x u 695834159920 (by decide))
    (add_nn (square_nn x v 45923585 (by decide)) (square_nn x w 48 (by decide)))
  have h0 := OrderedAdd.add_le_add (Std.IsPreorder.le_refl (k : F)) h
  rw [add_zero, ← eq] at h0
  have pd : (0 : F) < (d : F) := positive_int _ (by decide)
  have none : ¬ eval x sextic ≤ 0 := by
    intro lo
    have bad := scale_ineq pd lo
    rw [mul_zero] at bad
    exact (Std.lt_iff_le_and_not_ge.mp pos).2 (Std.IsPreorder.le_trans _ _ _ h0 bad)
  exact Std.lt_iff_le_and_not_ge.mpr ⟨(Std.IsLinearPreorder.le_total 0 _).resolve_right none, none⟩

end UHM.Triples.Parabola

namespace UHM.Triples.Parabola
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open Blind (Degree)
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] {n : Nat} {f g : F → F}

private theorem agree [IsCharP F 0] (hf : Degree n f) (hg : Degree n g)
    (m : Nat) (samples : ∀ i : Nat, m ≤ i → i ≤ m+n → f (OfNat.ofNat i) = g (OfNat.ofNat i))
    (x : F) : f x = g x := by
  induction n generalizing f g m with
  | zero => rw [hf x, hg x, ← hf (OfNat.ofNat m), ← hg (OfNat.ofNat m)]
            exact samples m (by omega) (by omega)
  | succ n ih =>
    obtain ⟨a,ha,ea⟩ := hf (OfNat.ofNat m)
    obtain ⟨b,hb,eb⟩ := hg (OfNat.ofNat m)
    have at0 := samples m (by omega) (by omega)
    have eq : a x = b x := by
      refine ih ha hb (m+1) ?_
      intro i lo hi
      have v := samples i (by omega) (by omega)
      rw [ea,eb,at0] at v
      apply cancel (a := (OfNat.ofNat i : F)-OfNat.ofNat m)
      · intro e
        exact Blind.distinct (x := i) (y := m) (by omega) (sub_eq_zero_iff.mp e)
      · have w := congrArg (fun y => -g (OfNat.ofNat m) + y) v
        simpa only [← add_assoc,neg_add_cancel,zero_add] using w
    rw [ea,eb,eq,at0]

private theorem horner (p : List Int) (h : p.length ≤ n) :
    Degree n (fun x : F => eval x p) := by
  induction n generalizing p with
  | zero =>
    cases p with
    | nil => exact Degree.constant 0 0
    | cons => simp at h
  | succ n ih =>
    cases p with
    | nil => exact Degree.constant 0 _
    | cons a p =>
      have e := (ih p (by simpa using h)).affineMul 0 1
      simp only [one_mul,zero_add] at e
      exact (Degree.constant (a : F) _).add e

private theorem factor (hf : Degree n f) (c : F) :
    Degree (n+1) (fun x => (x-c)*f x) := by
  have h := hf.affineMul (-c) 1
  simpa only [one_mul,sub_eq_add_neg,add_comm (-c)] using h

def candidate (x : F) :=
  (x-28)*((x-34)*((x-52)*((x-322)*eval x sextic)))

private theorem nonzero {x y : F} (h : x ≠ y) : x-y ≠ 0 :=
  fun he => h (sub_eq_zero_iff.mp he)

/-- The determinant interface uses only its degree and 15 scalar values.
Normalize by the nonzero determinant scale before applying this lemma. -/
theorem complete [IsCharP F 0] [LE F] [LT F] [Std.IsLinearOrder F]
    [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]
    (hf : Degree 14 f)
    (samples : ∀ i : Nat, i ≤ 14 → f (OfNat.ofNat i) = candidate (OfNat.ofNat i))
    (x : F) : f x = 0 ↔ x = 28 ∨ x = 34 ∨ x = 52 ∨ x = 322 := by
  have hs := horner (F := F) (n := 10) sextic (by decide)
  have hg : Degree 14 (candidate (F := F)) := factor (factor (factor (factor hs 322) 52) 34) 28
  rw [agree hf hg 0 (fun i _ h => samples i h) x]
  unfold candidate
  constructor
  · intro e
    by_cases h1 : x = 28
    · exact .inl h1
    by_cases h2 : x = 34
    · exact .inr (.inl h2)
    by_cases h3 : x = 52
    · exact .inr (.inr (.inl h3))
    by_cases h4 : x = 322
    · exact .inr (.inr (.inr h4))
    exact False.elim ((nzprod (nonzero h1) (nzprod (nonzero h2) (nzprod (nonzero h3)
      (nzprod (nonzero h4) (nz (sextic_positive x)))))) e)
  · rintro (rfl|rfl|rfl|rfl) <;> simp only [sub_self,zero_mul,mul_zero]

end UHM.Triples.Parabola
