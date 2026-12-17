import TripleBlindRing
import TripleSums
set_option autoImplicit false

/-! Specializing a moving null vector at a singular parameter.
Degree ≤ n is expressed by divisibility of every first difference by
its linear factor, with quotient of degree ≤ n−1. This lets us divide
a whole family by a common parameter even for coincident input values. -/

namespace UHM.Triples.Blind
open Lean.Grind
variable {F : Type} [Field F]

def Degree : Nat → (F → F) → Prop
  | 0, f => ∀ t, f t = f 0
  | n + 1, f => ∀ a, ∃ g, Degree n g ∧ ∀ t, f t = f a + (t - a) * g t

theorem Degree.constant (c : F) (n : Nat) : Degree n (fun _ => c) := by
  induction n generalizing c with
  | zero => intro t; rfl
  | succ n ih => exact fun a => ⟨_, ih 0, fun t => by blind_ring⟩

theorem Degree.add {n : Nat} {f g : F → F} (hf : Degree n f) (hg : Degree n g) :
    Degree n (fun t => f t + g t) := by
  induction n generalizing f g with
  | zero => intro t; dsimp only; rw [hf t, hg t]
  | succ n ih =>
    intro a
    obtain ⟨f',hf',ef⟩ := hf a
    obtain ⟨g',hg',eg⟩ := hg a
    refine ⟨_, ih hf' hg', fun t => ?_⟩
    dsimp only; rw [ef t, eg t]; blind_ring

theorem Degree.affineMul {n : Nat} {f : F → F} (hf : Degree n f) (c b : F) :
    Degree (n + 1) (fun t => (c + b * t) * f t) := by
  induction n generalizing f with
  | zero =>
    intro a
    refine ⟨_, Degree.constant (b * f 0) 0, fun t => ?_⟩
    dsimp only; rw [hf t, hf a]; blind_ring
  | succ n ih =>
    intro a
    obtain ⟨g,hg,eg⟩ := hf a
    refine ⟨_, (Degree.constant (b * f a) _).add (ih hg), fun t => ?_⟩
    dsimp only; rw [eg t]; blind_ring

section
variable [IsCharP F 0]

theorem distinct {x y : Nat} (h : x ≠ y) : (OfNat.ofNat x : F) ≠ OfNat.ofNat y := by
  exact fun e => h (by simpa using (IsCharP.ofNat_ext_iff (α := F) 0).mp e)

theorem Degree.zero {n m : Nat} {f : F → F} (hf : Degree n f)
    (hr : ∀ x : Nat, x ≥ m → f (OfNat.ofNat x) = 0) (t : F) : f t = 0 := by
  induction n generalizing m f with
  | zero => rw [hf t, ← hf (OfNat.ofNat m), hr m (Nat.le_refl _)]
  | succ n ih =>
    obtain ⟨g,hg,eg⟩ := hf (OfNat.ofNat m)
    have r := hr m (Nat.le_refl _)
    have gzero : ∀ x : Nat, x ≥ m + 1 → g (OfNat.ofNat x) = 0 := by
      intro x hx
      have e : ((OfNat.ofNat x : F) - OfNat.ofNat m) * g (OfNat.ofNat x) = 0 := by
        have a := eg (OfNat.ofNat x)
        rw [r, hr x (by omega)] at a
        rw [AddCommMonoid.zero_add] at a
        exact a.symm
      exact vanishes (fun eq => distinct (F := F) (x := x) (y := m)
        (by omega) (AddCommGroup.sub_eq_zero_iff.mp eq)) e
    rw [eg t,r,ih hg gzero]; blind_ring

end

theorem Degree.totalDegree {n m : Nat} {f : Fin m → F → F} (hf : ∀ i, Degree n (f i)) :
    Degree n (fun t => total fun i => f i t) := by
  induction m with
  | zero => exact Degree.constant 0 n
  | succ m ih =>
    unfold total
    simp only [Fin.foldr_succ]
    exact (hf 0).add (ih (f := fun i => f i.succ) fun i => hf i.succ)

theorem Degree.pairDegree {n : Nat} {f : Fin 35 → F → F} (hf : ∀ i, Degree n (f i)) (e : Fin 21) :
    Degree n (fun t => pairSum (fun i => f i t) e) := by
  apply Degree.totalDegree (f := fun i t => if hits e i then f i t else 0)
  intro i
  by_cases h : hits e i
  · simp only [h, ite_true]; exact hf i
  · simp only [h]; exact Degree.constant 0 n

theorem Degree.congr {n : Nat} {f g : F → F} (hf : Degree n f) (h : ∀ t, g t = f t) :
    Degree n g := by rw [funext h]; exact hf

def path (p q : Fin 7 → F) (t : F) (j : Fin 7) := p j + (q j - p j) * t

theorem Degree.massMul {n : Nat} {f : F → F} (hf : Degree n f) (p q : Fin 7 → F) (i : Fin 35) :
    Degree (n + 1) (fun t => mass (path p q t) i * f t) := by
  apply (hf.affineMul (mass p i) (mass q i - mass p i)).congr
  intro t
  unfold path mass
  blind_ring

theorem pairScale (z : Fin 35 → F) (e : Fin 21) (a : F) :
    pairSum (fun i => a * z i) e = a * pairSum z e := by
  unfold pairSum
  rw [← sum_mul]
  congr 1
  funext i
  split <;> blind_ring

def Kernel (p : Fin 7 → F) (z : Fin 35 → F) :=
  ∀ e : Fin 21, pairSum z e = 0 ∧ pairSum (fun i => mass p i * z i) e = 0

theorem Kernel.unscale {p : Fin 7 → F} {z : Fin 35 → F} {a : F} (h : a ≠ 0)
    (k : Kernel p (fun i => a * z i)) : Kernel p z := by
  intro e
  obtain ⟨l,r⟩ := k e
  rw [pairScale] at l
  simp only [CommSemiring.mul_left_comm _ a] at r
  rw [pairScale] at r
  exact ⟨vanishes h l, vanishes h r⟩

theorem finChoice {α : Type} {m : Nat} (R : Fin m → α → Prop)
    (h : ∀ i, ∃ x, R i x) : ∃ g : Fin m → α, ∀ i, R i (g i) := by
  induction m with
  | zero => exact ⟨Fin.elim0,fun i => Fin.elim0 i⟩
  | succ m ih =>
    obtain ⟨x,hx⟩ := h 0
    obtain ⟨g,hg⟩ := ih (fun i => R i.succ) (fun i => h i.succ)
    refine ⟨Fin.cases (motive := fun _ => α) x g, ?_⟩
    intro i
    cases i using Fin.cases with
    | zero => exact hx
    | succ i => exact hg i

variable [IsCharP F 0]

/-- A polynomial section can vanish at the target. Strip *common* powers
of the curve parameter. The equations at the exceptional point follow by
polynomial identity, without cancellation by a possibly zero coordinate. -/
theorem specialize [DecidableEq F] (p q : Fin 7 → F) {n : Nat}
    (z : Fin 35 → F → F) (hd : ∀ i, Degree n (z i)) (hn : z 0 1 ≠ 0)
    (hk : ∀ t, Kernel (path p q t) (fun i => z i t)) :
    ∃ w, (∃ i, w i ≠ 0) ∧ Kernel p w := by
  have atZero : path p q 0 = p := by
    funext i; unfold path; rw [Semiring.mul_zero, Semiring.add_zero]
  induction n generalizing z with
  | zero =>
    have h := hk 0
    rw [atZero] at h
    exact ⟨_, ⟨0,fun e => hn ((hd 0 1).trans e)⟩,h⟩
  | succ n ih =>
    by_cases h : ∃ i, z i 0 ≠ 0
    · have k := hk 0
      rw [atZero] at k
      exact ⟨fun i => z i 0,h,k⟩
    obtain ⟨g,hg⟩ := finChoice (fun i g =>
      Degree n g ∧ ∀ t, z i t = z i 0 + (t - 0) * g t) (fun i => hd i 0)
    have d : ∀ i, Degree n (g i) := fun i => (hg i).1
    have rel (t : F) : (fun i => z i t) = (fun i => t * g i t) := by
      funext i
      have zero : z i 0 = 0 := Decidable.byContradiction fun ne => h ⟨i,ne⟩
      rw [(hg i).2 t, zero]
      blind_ring
    have nzero : g 0 1 ≠ 0 := by
      intro e
      apply hn
      have r := congrFun (rel 1) 0
      rw [r, e, Semiring.mul_zero]
    have kp (x : Nat) (hx : x ≥ 1) :
        Kernel (path p q (OfNat.ofNat x)) (fun i => g i (OfNat.ofNat x)) := by
      have k := hk (OfNat.ofNat x)
      rw [rel] at k
      exact Kernel.unscale (distinct (x := x) (y := 0) (by omega)) k
    refine ih g d nzero (fun t e => ⟨?_,?_⟩)
    · exact (Degree.pairDegree d e).zero (m := 1) (fun x hx => (kp x hx e).1) t
    · exact (Degree.pairDegree (f := fun i s => mass (path p q s) i * g i s)
        (fun i => (d i).massMul p q i) e).zero (m := 1) (fun x hx => (kp x hx e).2) t

end UHM.Triples.Blind
