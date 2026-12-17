import TripleLocalMaximum
import TripleIntervalArithmetic

/-! Four tilted Schur potentials give two necessary affine strips.
The argument does not require the centre to be a stationary point. -/
set_option autoImplicit false
namespace UHM.Triples.LocalMaximum
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind

variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]
variable {s u v : F → Sym F} {y : Sym F} {ρ : F} {c : Segment F}

def tilt (y d : Sym F) : Sym F := ⟨y.a+d.a,y.b+d.b,y.c+d.c⟩
def opposite (d : Sym F) : Sym F := ⟨-d.a,-d.b,-d.c⟩
def tangent (y : Sym F) (ρ : F) (s u : Sym F) := potential y ρ s + slope y ρ s u
def change (d s u : Sym F) := tr d s + tr d u + (tr d s + tr d u)

structure Test (y : Sym F) (ρ : F) (s u v : F → Sym F) : Prop where
  dual : PD y
  effectivePD : PD (effective y ρ (s 1))
  variation : (s 0 = s 1 ∧ u 0 = zero) ∨
    ∀ t, 0 < t → t < 1 → curvature y ρ (s t) (u t) (v t) < 0

theorem tangent_nonnegative (hs : Jet c s u) (hu : Jet c u v)
    (test : Test y ρ s u v) (target : PSD (s 1)) :
    0 ≤ tangent y ρ (s 0) (u 0) := by
  have hn := potential_nonneg test.dual test.effectivePD target
  rcases test.variation with same|fall
  · simpa only [tangent,same.1,same.2,slope,tr,zero,mul_zero,add_zero] using hn
  exact Std.IsPreorder.le_trans _ _ _ hn (Preorder.le_of_lt (potential_tangent c hs hu fall))

theorem strip (hs : Jet c s u) (hu : Jet c u v) (target : PSD (s 1))
    (d : Sym F) (plus : Test (tilt y d) ρ s u v)
    (minus : Test (tilt y (opposite d)) ρ s u v) :
    Enclosure.Bound (change d (s 0) (u 0)) (tangent y ρ (s 0) (u 0)) := by
  have h₁ := tangent_nonnegative hs hu plus target
  have h₂ := tangent_nonnegative hs hu minus target
  constructor
  · rw [show tangent y ρ (s 0) (u 0) - change d (s 0) (u 0) =
      tangent (tilt y (opposite d)) ρ (s 0) (u 0) by
        unfold tangent change potential slope tr effective tilt opposite
        blind_ring]
    exact h₂
  · rw [show tangent y ρ (s 0) (u 0) + change d (s 0) (u 0) =
      tangent (tilt y d) ρ (s 0) (u 0) by
        unfold tangent change potential slope tr effective tilt
        blind_ring]
    exact h₁

theorem gain_strip {p : Pair F} {b : Blocks F} {level : F}
    (m : Measured p level b) (target : Gain p (level/500000))
    (hs : Jet c s u) (hu : Jet c u v) (last : s 1 = b.schur)
    (d : Sym F) (plus : Test (tilt y d) ρ s u v)
    (minus : Test (tilt y (opposite d)) ρ s u v) :
    Enclosure.Bound (change d (s 0) (u 0)) (tangent y ρ (s 0) (u 0)) :=
  strip hs hu (by rw [last]; exact (gain_iff m).mp target) d plus minus

end UHM.Triples.LocalMaximum
