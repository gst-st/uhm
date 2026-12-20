import TripleHull

/-! Polarized response of a moving family of node-balanced trials.
Separate the measured coefficient identity, the Jensen estimate on
the whole family, and the implication for the original two-shot Gain. -/
set_option autoImplicit false
namespace UHM.Triples.Pencil
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open OrderedAdd (add_le_add)
open scoped UHM.Triples.Blind
open Chord Hull
variable {F : Type} [Field F] {n d m : Nat} {w : Fin n → F}

def polar (a b m f u v : Fin n → F) (r t : F) (i j : Fin n) :=
  f i*u j+f j*u i+(a i*b j+a j*b i-m i*f j-m j*f i)*r+(m i*v j+m j*v i)*t

/-- The scalar identity is cleared at zero masses. The coefficient
on the right is doubled, exactly as in the integer test. -/
theorem reconstruct (a b m f u v : Fin n → F) (r t g : F)
    (hm : Hull.mean w m * g = Hull.mean w a * Hull.mean w b)
    (hr : Hull.mean w m * r = Hull.mean w u) (ht : Hull.mean w m * t = g) :
    Hull.mean w (fun i => Hull.mean w (polar a b m f u v r t i)) =
      (1+1)*(g*(Hull.mean w u+Hull.mean w v)) := by
  unfold polar
  simp only [mean_add,mean_sub,mean_left,mean_right]
  rw [← hm, ← hr, ← ht]
  blind_ring

theorem vanished (a b m f u v : Fin n → F) (r t : F) (i j : Fin n)
    (ha : a i=0) (hb : b i=0) (hm : m i=0) (hf : f i=0) (hu : u i=0) :
    polar a b m f u v r t i j = m j*v i*t := by
  unfold polar
  rw [ha,hb,hm,hf,hu]
  blind_ring

/-- Factor used in the outward integer evaluation, with x,y the masses. -/
theorem mixed {a b c d f g x y : F} (hf : x*f=a*b) (hg : y*g=c*d) :
    (a*d+c*b-x*g-y*f)*(x*y)=(a*y-c*x)*(d*x-b*y) := by
  rw [Blind.subMul,Blind.subMul,
    show x*g*(x*y)=x*x*(y*g) by ac_rfl,
    show y*f*(x*y)=y*y*(x*f) by ac_rfl,hf,hg]
  blind_ring

theorem gram (z : Fin n → Fin m → F) :
    Hull.mean w (fun i => Hull.mean w (fun j => inner (z i) (z j))) =
    sqNorm (fun k => Hull.mean w (fun i => z i k)) := by
  simp only [im]
  let t := fun k => Hull.mean w (fun i => z i k)
  have flip (i) : inner (z i) t = inner t (z i) := sum_eq fun _ => mul_comm _ _
  change Hull.mean w (fun i => inner (z i) t) = _
  simp only [flip,im]
  rfl

theorem commute_total (x : Fin n → Fin m → F) :
    total (fun k => Hull.mean w (fun i => x i k)) =
    Hull.mean w (fun i => total (x i)) := by
  unfold Hull.mean
  simp only [← sum_mul]
  rw [sum_swap]

theorem double_total (x : Fin n → Fin n → Fin d → F) :
    total (fun k => Hull.mean w (fun i => Hull.mean w (fun j => x i j k))) =
    Hull.mean w (fun i => Hull.mean w (fun j => total (x i j))) := by
  rw [commute_total (fun i k => Hull.mean w (fun j => x i j k))]
  simp only [commute_total]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F] [DecidableEq F]

theorem twice (p : ∀ i, 0 ≤ w i) (hw : total w=1)
    (x : Fin n → Fin n → Fin m → F) :
    sqNorm (fun k => Hull.mean w (fun i => Hull.mean w (fun j => x i j k))) ≤
      Hull.mean w (fun i => Hull.mean w (fun j => sqNorm (x i j))) := by
  apply average_energy p hw (fun i k => Hull.mean w (fun j => x i j k))
  exact fun i => average_energy p hw (x i) _ fun _ => Std.IsPreorder.le_refl _

abbrev Row (F : Type) := Fin 21 → F
abbrev Rows (F : Type) (d : Nat) := Fin d → Row F
abbrev Basis (F : Type) (d : Nat) := Fin d → Trial F

/-- a and b contain the half-polarized responses of each trial
in the two shots. Their entries can depend on the mixture ratios.
Only the sum over modes and shots needs a positive margin. -/
theorem exclude (p : ∀ i, 0 ≤ w i) (hw : total w=1)
    (r s : Fin 7 → F) (z : Fin n → Basis F d)
    (a b : Fin n → Fin n → Rows F d) {g e : F} (he : 0 < e)
    (ok : ∀ i h k, nodeSum (z i h) k = 0)
    (left : ∀ h k, response r (fun u => Hull.mean w (fun i => z i h u)) k =
      Hull.mean w (fun i => Hull.mean w (fun j => a i j h k)))
    (right : ∀ h k, response s (fun u => Hull.mean w (fun i => z i h u)) k =
      Hull.mean w (fun i => Hull.mean w (fun j => b i j h k)))
    (cap : ∀ i j, total (fun h => sqNorm (a i j h)+sqNorm (b i j h))+e ≤
      g*total (fun h => inner (z i h) (z j h))) :
    ¬ Gain (shots r s) g := by
  let t := fun h k => Hull.mean w (fun i => z i h k)
  intro gain
  have low (h) := gain (t h) (balance w (fun i => z i h) (fun i => ok i h))
  have via (h) : g*sqNorm (t h) ≤
      Hull.mean w (fun i => Hull.mean w (fun j => sqNorm (a i j h)+sqNorm (b i j h))) := by
    simp only [mean_add]
    apply Std.IsPreorder.le_trans _ _ _ (low h)
    rw [show energy (shots r s) (t h) =
        sqNorm (response r (t h)) + sqNorm (response s (t h)) by
          simp [energy,total,Fin.foldr_succ,shots,add_zero],
        show response r (t h) = _ from funext (left h),
        show response s (t h) = _ from funext (right h)]
    exact add_le_add (twice p hw (fun i j => a i j h)) (twice p hw (fun i j => b i j h))
  have lo := sum_mono via
  rw [sum_mul, double_total (fun i j h => sqNorm (a i j h)+sqNorm (b i j h))] at lo
  have hi := monotone p fun i => monotone p (cap i)
  have ident : total (fun h => sqNorm (t h)) =
      Hull.mean w (fun i => Hull.mean w (fun j => total (fun h => inner (z i h) (z j h)))) := by
    rw [← double_total (fun i j h => inner (z i h) (z j h))]
    exact sum_eq fun h => (gram (w:=w) (fun i => z i h)).symm
  simp only [mean_add,constant hw,mean_left,← ident] at hi
  have bad := Std.IsPreorder.le_trans _ _ _ (add_le_add lo (Std.IsPreorder.le_refl e)) hi
  exact (Std.lt_iff_le_and_not_ge.mp he).2 (by
    apply (OrderedAdd.add_le_right_iff (g*total (fun h => sqNorm (t h)))).mpr
    simpa only [add_zero] using bad)

end UHM.Triples.Pencil
