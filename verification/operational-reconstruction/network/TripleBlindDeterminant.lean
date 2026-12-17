import TripleBlindMoments
import TripleBlindIndex
import TripleBlindPolynomial
set_option autoImplicit false

/-! Assemble the signed product of minors on each triple and its
complement. For any fixed pair the five summands are exactly the
alternating cofactors of the two moments. The degree of the product
along an affine path is bounded by 3 + 6. -/

namespace UHM.Triples.Blind
open Lean.Grind
variable {F : Type} [Field F]

def minor (p : Fin 7 → F) (n : Fin 35) : F :=
  let r := oriented n
  let s := complement n
  v3 (p r.1) (p r.2.1) (p r.2.2) * v4 (p s.1) (p s.2.1) (p s.2.2.1) (p s.2.2.2)

theorem massOriented (p : Fin 7 → F) (n : Fin 35) :
    mass p n = p (oriented n).1 + p (oriented n).2.1 + p (oriented n).2.2 := by
  unfold oriented mass
  dsimp only
  split <;> first | rfl | exact congrArg (· + p (triple n).2.2) (Semiring.add_comm _ _)

theorem rotate (a b c : F) : v3 b c a = v3 a b c := by unfold v3; blind_ring

theorem swap (a b c : F) : v3 b a c = -v3 a b c := by unfold v3; blind_ring

theorem entry (p : Fin 7 → F) {n : Fin 35} {x y t a b c d : Fin 7}
    (h : aligned n x y t (a,b,c,d)) :
    minor p n = v3 (p x) (p y) (p t) * v4 (p a) (p b) (p c) (p d) ∧
    mass p n = p x + p y + p t := by
  unfold minor
  rw [massOriented, h.2]
  rcases h.1 with h | h | h <;> rw [h] <;> dsimp only
  · exact ⟨rfl,rfl⟩
  · exact ⟨congrArg (· * _) (rotate ..), by ac_rfl⟩
  · exact ⟨congrArg (· * _) (Eq.symm (rotate ..)), by ac_rfl⟩

theorem negativeEntry (p : Fin 7 → F) {n : Fin 35} {x y t a b c d : Fin 7}
    (h : aligned n y x t (a,b,c,d)) :
    minor p n = -(v3 (p x) (p y) (p t) * v4 (p a) (p b) (p c) (p d)) ∧
    mass p n = p x + p y + p t := by
  obtain ⟨m,s⟩ := entry p h
  rw [m, swap, Ring.neg_mul, s, Semiring.add_comm (p y) (p x)]
  exact ⟨rfl,rfl⟩

set_option maxHeartbeats 900000 in
theorem minorKernel (p : Fin 7 → F) : Kernel p (minor p) := by
  intro e
  obtain ⟨ha,hb,hc,hd,hf⟩ := orientation e
  obtain ⟨ma,sa⟩ := entry p ha
  obtain ⟨mb,sb⟩ := negativeEntry p hb
  obtain ⟨mc,sc⟩ := entry p hc
  obtain ⟨md,sd⟩ := negativeEntry p hd
  obtain ⟨mf,sf⟩ := entry p hf
  have h := moments (p (outside e).1) (p (outside e).2.1) (p (outside e).2.2.1)
    (p (outside e).2.2.2.1) (p (outside e).2.2.2.2) (p (ends e).1) (p (ends e).2)
  simp only [expand, ma,mb,mc,md,mf,sa,sb,sc,sd,sf, Ring.mul_neg]
  simpa only [m4, Ring.sub_eq_add_neg, Semiring.mul_assoc] using h

variable {n : Nat} {f : F → F}
theorem Degree.diff (hf : Degree n f) (p q : Fin 7 → F) (i j : Fin 7) :
    Degree (n+1) (fun t => (path p q t i - path p q t j) * f t) := by
  apply (hf.affineMul (p i - p j) ((q i - p i) - (q j - p j))).congr
  intro t
  unfold path
  blind_ring

theorem Degree.v3Mul (hf : Degree n f) (p q : Fin 7 → F) (i j k : Fin 7) :
    Degree (n+3) (fun t => v3 (path p q t i) (path p q t j) (path p q t k) * f t) := by
  simp only [v3, Semiring.mul_assoc]
  exact (((hf.diff p q k j).diff p q k i).diff p q j i)

theorem Degree.cubeMul (hf : Degree n f) (p q : Fin 7 → F) (i : Fin 7) :
    Degree (n+3) (fun t => cube (path p q t i) * f t) := by
  simp only [cube, Semiring.mul_assoc]
  exact (((hf.affineMul (p i) (q i - p i)).affineMul (p i) (q i - p i)).affineMul (p i) (q i - p i))

theorem Degree.v4Degree (p q : Fin 7 → F) (i j k l : Fin 7) :
    Degree 6 (fun t => v4 (path p q t i) (path p q t j) (path p q t k) (path p q t l)) := by
  have d (a b c e : Fin 7) (u : F) :=
    ((Degree.constant u 0).v3Mul p q b c e).cubeMul p q a
  apply ((((d i j k l 1).add (d j i k l (-1))).add (d k i j l 1)).add (d l i j k (-1))).congr
  intro t
  unfold v4
  blind_ring

theorem minorDegree (p q : Fin 7 → F) (b : Fin 35) :
    Degree 9 (fun t => minor (path p q t) b) :=
  (Degree.v4Degree p q _ _ _ _).v3Mul p q _ _ _

variable [IsCharP F 0]

theorem anchor :
    (v3 0 1 2 : F) * v4 0 1 2 3 ≠ 0 := by
  have s : (2 : F) - 1 = 1 := (Ring.ofNat_sub (α := F) (x := 2) (y := 1) (by decide)).symm
  have t : (3 : F) - 1 = 2 := (Ring.ofNat_sub (α := F) (x := 3) (y := 1) (by decide)).symm
  have u : (3 : F) - 2 = 1 := (Ring.ofNat_sub (α := F) (x := 3) (y := 2) (by decide)).symm
  have h : (v3 0 1 2 : F) * v4 0 1 2 3 = -24 := by
    unfold v4 v3 cube
    simp only [s,t,u, Ring.sub_eq_add_neg, AddCommGroup.neg_zero, Semiring.add_zero,
      AddCommMonoid.zero_add, Semiring.one_mul, Semiring.mul_one, Semiring.zero_mul]
    have mul (x y : Nat) : (OfNat.ofNat x : F) * OfNat.ofNat y = OfNat.ofNat (x*y) :=
      (Semiring.ofNat_mul x y).symm
    rw [mul 2 3, mul 2 2, mul 4 2, mul 3 2, mul 8 6, mul 3 3, mul 9 3, mul 27 2]
    change (2 : F) * (-6 + 48 + -54) = -24
    have h₁ : (48 : F) - 6 = 42 := (Ring.ofNat_sub (α := F) (x := 48) (y := 6) (by decide)).symm
    have h₂ : (42 : F) - 54 = -12 := (Ring.neg_ofNat_sub (α := F) (x := 54) (y := 42) (by decide)).symm
    rw [Semiring.add_comm (-6 : F), ← Ring.sub_eq_add_neg (48 : F) 6, h₁, ← Ring.sub_eq_add_neg, h₂, Ring.mul_neg, mul 2 12]
  rw [h]
  exact fun eq => distinct (F := F) (x := 24) (y := 0) (by decide) ((AddCommGroup.neg_eq_zero _).mp eq)

end UHM.Triples.Blind
