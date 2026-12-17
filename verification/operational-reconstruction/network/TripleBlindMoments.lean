import TripleBlindRing
set_option autoImplicit false

/-! Alternating minors annihilate cubics on five sites. Expanding a
minor by its highest-power column gives the recurrences step3, step4.
The three-site factor is quadratic in the free position. Multiplying
by the mass of that triple raises its degree to at most three. -/

namespace UHM.Triples.Blind
open Lean.Grind
variable {F : Type} [CommRing F]
def v3 (a b c : F) := (b-a)*(c-a)*(c-b)
def cube (a : F) := a*a*a
def v4 (a b c d : F) :=
  cube a*v3 b c d - cube b*v3 a c d + cube c*v3 a b d - cube d*v3 a b c
def v2 (a b : F) := b-a
def m2 (g : F → F) (a b c : F) := g a*v2 b c - g b*v2 a c + g c*v2 a b
def m3 (g : F → F) (a b c d : F) :=
  g a*v3 b c d - g b*v3 a c d + g c*v3 a b d - g d*v3 a b c
def m4 (g : F → F) (a b c d e : F) :=
  g a*v4 b c d e - g b*v4 a c d e + g c*v4 a b d e - g d*v4 a b c e + g e*v4 a b c d
theorem expand3 (a b c : F) :
    v3 a b c = a*a*v2 b c - b*b*v2 a c + c*c*v2 a b := by
  unfold v3 v2; blind_ring

set_option maxHeartbeats 600000
theorem step3 (g : F → F) (a b c d : F) :
    m3 g a b c d = -(a*a*m2 g b c d - b*b*m2 g a c d + c*c*m2 g a b d - d*d*m2 g a b c) := by
  unfold m3 m2
  simp only [expand3]
  blind_ring

theorem step4 (g : F → F) (a b c d e : F) :
    m4 g a b c d e = -(cube a*m3 g b c d e - cube b*m3 g a c d e + cube c*m3 g a b d e -
      cube d*m3 g a b c e + cube e*m3 g a b c d) := by
  unfold m4 m3
  unfold v4
  blind_ring

theorem m2const (a b c : F) : m2 (fun _ => 1) a b c = 0 := by
  unfold m2 v2; blind_ring

theorem m2id (a b c : F) : m2 (fun x => x) a b c = 0 := by
  unfold m2 v2; blind_ring

theorem m3sq (a b c d : F) : m3 (fun x => x*x) a b c d = 0 := by
  unfold m3
  simp only [expand3]
  blind_ring

theorem m4cube (a b c d e : F) : m4 cube a b c d e = 0 := by
  unfold m4 v4
  blind_ring

theorem m4comb (a b c d e u : F) (f g : F → F)
    (hf : m4 f a b c d e = 0) (hg : m4 g a b c d e = 0) :
    m4 (fun t => u * f t + g t) a b c d e = 0 := by
  have eq : m4 (fun t => u * f t + g t) a b c d e =
      u * m4 f a b c d e + m4 g a b c d e := by
    unfold m4
    blind_ring
  rw [eq, hf, hg, Semiring.mul_zero, Semiring.add_zero]

theorem cubic (a b c d e u v w y : F) :
    m4 (fun t => u*1 + (v*t + (w*(t*t) + (y*cube t + 0)))) a b c d e = 0 := by
  apply m4comb _ _ _ _ _ _ (fun _ => 1) (fun t => v*t + (w*(t*t) + (y*cube t + 0)))
  · rw [step4]
    simp only [step3, m2const, Semiring.mul_zero, AddCommGroup.sub_self,
      Semiring.add_zero, AddCommGroup.neg_zero]
  apply m4comb _ _ _ _ _ _ (fun t => t) (fun t => w*(t*t) + (y*cube t + 0))
  · rw [step4]
    simp only [step3, m2id, Semiring.mul_zero, AddCommGroup.sub_self,
      Semiring.add_zero, AddCommGroup.neg_zero]
  apply m4comb _ _ _ _ _ _ (fun t => t*t) (fun t => y*cube t + 0)
  · rw [step4]
    simp only [m3sq, Semiring.mul_zero, AddCommGroup.sub_self,
      Semiring.add_zero, AddCommGroup.neg_zero]
  apply m4comb _ _ _ _ _ _ cube (fun _ => 0) (m4cube ..)
  unfold m4
  simp only [Semiring.zero_mul, AddCommGroup.sub_self, Semiring.add_zero]

theorem moments (a b c d e x y : F) :
    m4 (v3 x y) a b c d e = 0 ∧ m4 (fun t => (x+y+t)*v3 x y t) a b c d e = 0 := by
  let u := (y-x)*x*y
  let v := -((y-x)*(x+y))
  let w := y-x
  have expand (t : F) : v3 x y t = u + (v*t + w*(t*t)) := by
    unfold v3 u v w
    blind_ring
  constructor
  · have eq : v3 x y = (fun t => u*1 + (v*t + (w*(t*t) + (0*cube t + 0)))) := by
      funext t; rw [expand]; blind_ring
    rw [eq]; exact cubic ..
  · have eq : (fun t => (x+y+t)*v3 x y t) =
        (fun t => ((x+y)*u)*1 + (((x+y)*v+u)*t + (((x+y)*w+v)*(t*t) + (w*cube t + 0)))) := by
      funext t; rw [expand]; unfold cube; blind_ring
    rw [eq]; exact cubic ..

end UHM.Triples.Blind
