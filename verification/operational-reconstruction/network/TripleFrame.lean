import TripleHull

/-! A common test frame controls a whole family of interpolated trial
subspaces. The coefficient vector is arbitrary and may have either sign. -/
set_option autoImplicit false
namespace UHM.Triples.Frame
open Lean.Grind Semiring CommRing AddCommGroup
open OrderedAdd (sub_nonneg_iff)
open scoped UHM.Triples.Blind
open Chord Hull

abbrev Columns (F : Type) (d : Nat) := Fin d → Trial F

variable {F : Type} [Field F] {n d m : Nat}

def applyFrame (Z : Columns F d) (a : Fin d → F) (b : Fin 35) :=
  Hull.mean a (fun j => Z j b)

def interpolate (w : Fin n → F) (Z : Fin n → Columns F d) : Columns F d :=
  fun j b => Hull.mean w (fun i => Z i j b)

theorem apply_interpolate (w : Fin n → F) (Z : Fin n → Columns F d) (a : Fin d → F) :
    applyFrame (interpolate w Z) a = fun b => Hull.mean w (fun i => applyFrame (Z i) a b) :=
  funext fun b => commute a w (fun j i => Z i j b)

theorem apply_sub (Z : Columns F d) (a b : Fin d → F) :
    applyFrame Z (fun j => a j-b j) = fun k => applyFrame Z a k-applyFrame Z b k := by
  funext k
  simp only [applyFrame,Hull.mean,sub_mul,sum_sub]

theorem apply_zero (Z : Columns F d) :
    applyFrame Z (fun _ => 0) = fun _ => 0 := by
  funext k
  simp only [applyFrame,Hull.mean,zero_mul,sum_zero]

theorem balanced (w : Fin n → F) (Z : Fin n → Columns F d) (a : Fin d → F)
    (ok : ∀ i j k, nodeSum (Z i j) k = 0) (k : Fin 7) :
    nodeSum (applyFrame (interpolate w Z) a) k = 0 := by
  rw [apply_interpolate]
  exact balance w (fun i => applyFrame (Z i) a) (fun i => balance a (Z i) (ok i)) k

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F] [DecidableEq F]

private theorem unscale {k x y : F} (pos : 0 < k) (h : k*x ≤ k*y) : x ≤ y := by
  have t := scale_ineq (pos_inv pos) h
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz pos),one_mul] using t

private theorem norm_pos {a : Fin m → F} (h : sqNorm a ≠ 0) : 0 < sqNorm a :=
  Std.lt_iff_le_and_not_ge.mpr ⟨sqNorm_nonneg _, fun le =>
    h (Std.IsPartialOrder.le_antisymm _ _ le (sqNorm_nonneg _))⟩

/-- Cauchy-Schwarz from a supporting plane, with the zero vector included. -/
theorem cauchy (x y : Fin m → F) :
    inner x y * inner x y ≤ sqNorm x * sqNorm y := by
  by_cases h : sqNorm x = 0
  · have ex : x = fun _ => 0 := funext (sqNorm_nonpos (u := x)
      (by rw [h]; exact Std.IsPreorder.le_refl _))
    rw [h,ex]
    simp only [inner,zero_mul,sum_zero]
    exact Std.IsPreorder.le_refl _
  apply unscale (norm_pos h)
  have p := plane (fun i => inner x y * x i) (fun i => sqNorm x * y i)
  have dot : inner (fun i => inner x y * x i) (fun i => sqNorm x * y i) =
      (inner x y * sqNorm x) * inner x y := by
    unfold inner
    rw [← sum_mul]
    apply sum_eq
    intro i
    dsimp only
    ac_rfl
  rw [dot,sqNorm_scale,sqNorm_scale,
    show inner x y*sqNorm x*inner x y + inner x y*sqNorm x*inner x y -
        inner x y*inner x y*sqNorm x = sqNorm x*(inner x y*inner x y) by blind_ring,
    mul_assoc (sqNorm x) (sqNorm x)] at p
  exact p

variable {w v : Fin n → F} {Z : Fin n → Columns F d} {H : Columns F d} {c L D : F}

/-- The same test columns work throughout the hull. -/
theorem pairing (p : ∀ i, 0 ≤ w i) (hw : total w = 1) (a : Fin d → F)
    (lo : ∀ i, c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (Z i) a)) :
    c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (interpolate w Z) a) := by
  have t := monotone p lo
  rw [constant hw,im] at t
  rw [apply_interpolate]
  exact t

/-- A lower bound on the squared length of every interpolated trial. -/
theorem lower (p : ∀ i, 0 ≤ w i) (hw : total w = 1) (hc : 0 ≤ c) (a : Fin d → F)
    (lo : ∀ i, c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (Z i) a))
    (hi : sqNorm (applyFrame H a) ≤ L*sqNorm a) :
    c*c*sqNorm a ≤ L*sqNorm (applyFrame (interpolate w Z) a) := by
  by_cases h : sqNorm a = 0
  · have ea : a = fun _ => 0 := funext (sqNorm_nonpos (u := a)
      (by rw [h]; exact Std.IsPreorder.le_refl _))
    rw [h,ea,apply_zero]
    simp only [sqNorm,mul_zero,sum_zero]
    exact Std.IsPreorder.le_refl _
  let x := applyFrame H a
  let y := applyFrame (interpolate w Z) a
  have test : c*sqNorm a ≤ inner x y := pairing p hw a lo
  have nn := nonneg_prod hc (sqNorm_nonneg a)
  apply unscale (norm_pos h)
  calc
    _ = (c*sqNorm a)*(c*sqNorm a) := by ac_rfl
    _ ≤ (c*sqNorm a)*inner x y := scale test nn
    _ = inner x y*(c*sqNorm a) := mul_comm _ _
    _ ≤ inner x y*inner x y := scale test (Std.IsPreorder.le_trans _ _ _ nn test)
    _ ≤ sqNorm x*sqNorm y := cauchy x y
    _ = sqNorm y*sqNorm x := mul_comm _ _
    _ ≤ sqNorm y*(L*sqNorm a) := scale hi (sqNorm_nonneg _)
    _ = sqNorm a*(L*sqNorm y) := by ac_rfl

/-- Injectivity only needs the positive pairing. -/
theorem injective (p : ∀ i, 0 ≤ w i) (hw : total w = 1) (hc : 0 < c)
    (lo : ∀ i a, c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (Z i) a)) :
    Function.Injective (applyFrame (interpolate w Z)) := by
  intro a b eq
  have h := pairing p hw (fun j => a j-b j) (fun i => lo i _)
  rw [apply_sub (interpolate w Z),eq] at h
  simp only [inner,sub_self,mul_zero,sum_zero] at h
  have hp : sqNorm (fun j => a j-b j) ≤ 0 := unscale hc (by rwa [mul_zero])
  exact funext fun j => sub_eq_zero_iff.mp (sqNorm_nonpos hp j)

theorem nonzero (p : ∀ i, 0 ≤ w i) (hw : total w = 1) (hc : 0 < c)
    (lo : ∀ i a, c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (Z i) a))
    {a : Fin d → F} (ha : a ≠ fun _ => 0) :
    applyFrame (interpolate w Z) a ≠ fun _ => 0 :=
  fun eq => ha (injective p hw hc lo (eq.trans (apply_zero _).symm))

/-- Use the same coefficients at the two points. No division by the
trial norm occurs, even at the origin. -/
theorem variation (p : ∀ i, 0 ≤ w i) (hw : total w = 1) (hc : 0 ≤ c) (hD : 0 ≤ D)
    (a : Fin d → F)
    (lo : ∀ i, c*sqNorm a ≤ inner (applyFrame H a) (applyFrame (Z i) a))
    (hi : sqNorm (applyFrame H a) ≤ L*sqNorm a)
    (move : sqNorm (fun k => applyFrame (interpolate w Z) a k -
      applyFrame (interpolate v Z) a k) ≤ D*sqNorm a) :
    c*c*sqNorm (fun k => applyFrame (interpolate w Z) a k -
      applyFrame (interpolate v Z) a k) ≤ D*L*sqNorm (applyFrame (interpolate w Z) a) := by
  calc
    _ ≤ c*c*(D*sqNorm a) := scale move (square_nonneg _)
    _ = D*(c*c*sqNorm a) := by ac_rfl
    _ ≤ D*(L*sqNorm (applyFrame (interpolate w Z) a)) := scale (lower p hw hc a lo hi) hD
    _ = _ := (mul_assoc _ _ _).symm

/-- Separate a common part of the weights. When all mass is common,
the original probability vector also witnesses the zero remainder. -/
private theorem residual (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    {t : Fin n → F} (le : ∀ i, t i ≤ w i) :
    ∃ u : Fin n → F, (∀ i, 0 ≤ u i) ∧ total u = 1 ∧
      ∀ i, w i-t i = (1-total t)*u i := by
  let r := fun i => w i-t i
  have nn : ∀ i, 0 ≤ r i := fun i => sub_nonneg_iff.mpr (le i)
  have mass : total r = 1-total t := by unfold r; rw [sum_sub,hw]
  rw [← mass]
  by_cases h : total r = 0
  · refine ⟨w,p,hw,fun i => ?_⟩
    have b : total (fun j => if j=i then r j else 0) ≤ total r := by
      apply sum_mono
      intro j
      by_cases hj : j = i
      · rw [ite_eq_left hj]
        exact Std.IsPreorder.le_refl _
      · rw [ite_eq_right hj]
        exact nn j
    rw [sum_delta,h] at b
    rw [h,zero_mul]
    exact Std.IsPartialOrder.le_antisymm _ _ b (nn i)
  have pos : 0 < total r := Std.lt_iff_le_and_not_ge.mpr ⟨total_nonneg nn,fun e =>
    h (Std.IsPartialOrder.le_antisymm _ _ e (total_nonneg nn))⟩
  refine ⟨fun i => (total r)⁻¹*r i,
    fun i => nonneg_prod (Preorder.le_of_lt (pos_inv pos)) (nn i),?_,?_⟩
  · rw [sum_mul,Field.inv_mul_cancel h]
  · intro i
    rw [← mul_assoc,mul_comm (total r),Field.inv_mul_cancel h,one_mul]

private theorem diameter (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (q : ∀ i, 0 ≤ v i) (hv : total v = 1)
    (x : Fin n → Fin m → F) {B : F}
    (cap : ∀ i j, sqNorm (fun k => x i k-x j k) ≤ B) :
    sqNorm (fun k => Hull.mean w (fun i => x i k)-Hull.mean v (fun j => x j k)) ≤ B := by
  let y := fun i j k => x i k-x j k
  have row (i : Fin n) : sqNorm (fun k => Hull.mean v (fun j => y i j k)) ≤ B := by
    have b := average_energy q hv (y i) (fun _ => B) (cap i)
    rwa [constant hv] at b
  have b := average_energy p hw (fun i k => Hull.mean v (fun j => y i j k)) (fun _ => B) row
  simpa only [y,mean_sub,constant hv,constant hw] using b

/-- Any common subweight t can be removed before taking the diameter
of the remaining vertex trials. Choosing the pointwise minimum gives
the square of the total variation distance as the prefactor. -/
theorem common_mass (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (q : ∀ i, 0 ≤ v i) (hv : total v = 1)
    (t : Fin n → F) (tw : ∀ i, t i ≤ w i) (tv : ∀ i, t i ≤ v i)
    (x : Fin n → Fin m → F) {B : F}
    (cap : ∀ i j, sqNorm (fun k => x i k-x j k) ≤ B) :
    sqNorm (fun k => Hull.mean w (fun i => x i k)-Hull.mean v (fun j => x j k)) ≤
      (1-total t)*(1-total t)*B := by
  obtain ⟨u,pu,hu,eu⟩ := residual p hw tw
  obtain ⟨s,ps,hs,es⟩ := residual q hv tv
  have eq (f : Fin n → F) : Hull.mean w f-Hull.mean v f =
      (1-total t)*(Hull.mean u f-Hull.mean s f) := by
    unfold Hull.mean
    rw [← sum_sub,← sum_sub,← sum_mul]
    apply sum_eq
    intro i
    rw [← sub_mul,show w i-v i = (w i-t i)-(v i-t i) by blind_ring,eu,es]
    blind_ring
  simp only [eq,sqNorm_scale]
  exact scale (diameter pu hu ps hs x cap) (square_nonneg _)

/-- A vertex-pair bound B supplies the displacement budget in variation. -/
theorem displacement (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (q : ∀ i, 0 ≤ v i) (hv : total v = 1)
    (t : Fin n → F) (tw : ∀ i, t i ≤ w i) (tv : ∀ i, t i ≤ v i)
    (a : Fin d → F) {B : F}
    (cap : ∀ i j, sqNorm (fun k => applyFrame (Z i) a k-applyFrame (Z j) a k) ≤ B*sqNorm a) :
    sqNorm (fun k => applyFrame (interpolate w Z) a k-applyFrame (interpolate v Z) a k) ≤
      ((1-total t)*(1-total t)*B)*sqNorm a := by
  rw [apply_interpolate,apply_interpolate,mul_assoc _ B]
  exact common_mass p hw q hv t tw tv (fun i => applyFrame (Z i) a) cap

end UHM.Triples.Frame
