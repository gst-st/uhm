import TripleIncidence
import TripleBlindRing

/-! The instrument is defined from its block probabilities and normalized
posterior jumps. The pair table is derived below, not assumed as data. -/
set_option autoImplicit false
namespace UHM.Triples
open scoped UHM.Triples.Blind
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]

def Prepared [LT F] (p : Fin 7 → F) : Prop := (∀ i, 0 < p i) ∧ total p = 1

def Cover [LE F] (w : Fin 35 → F) : Prop :=
  (∀ b, 0 ≤ w b) ∧ ∀ i, nodeSum w i = 1

def posterior (p : Fin 7 → F) (b : Fin 35) (i : Fin 7) : F :=
  if has b i then p i / mass p b else 0

def probability (p : Fin 7 → F) (w : Fin 35 → F) (b : Fin 35) : F :=
  w b * mass p b

def covariance (rate : F) (p : Fin 7 → F) (w : Fin 35 → F) (i j : Fin 7) : F :=
  rate * total (fun b => probability p w b * (posterior p b i - p i) * (posterior p b j - p j))

def table (p : Fin 7 → F) (w : Fin 35 → F) : Fin 21 → F :=
  pairSum (fun b => w b / mass p b)

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

omit [Std.IsLinearOrder F] [OrderedRing F] in
theorem nz {x : F} (h : 0 < x) : x ≠ 0 := (Preorder.ne_of_lt h).symm

theorem pos_inv {x : F} (h : 0 < x) : 0 < x⁻¹ := by
  have notle : ¬ x⁻¹ ≤ 0 := by
    intro hle
    have hl : x⁻¹ < 0 := Std.lt_iff_le_and_not_ge.mpr ⟨hle, fun ge => by
      have eq := Std.IsPartialOrder.le_antisymm _ _ hle ge
      have hh := Field.mul_inv_cancel (nz h)
      rw [eq, mul_zero] at hh
      exact Field.zero_ne_one hh⟩
    have hbad := OrderedRing.mul_lt_mul_of_pos_left hl h
    rw [Field.mul_inv_cancel (nz h), mul_zero] at hbad
    exact (Std.lt_iff_le_and_not_ge.mp hbad).2 (Preorder.le_of_lt OrderedRing.zero_lt_one)
  exact Std.lt_iff_le_and_not_ge.mpr
    ⟨(Std.IsLinearPreorder.le_total _ _).resolve_right notle, notle⟩

theorem pos_sum {x y : F} (hx : 0 < x) (hy : 0 < y) : 0 < x + y := by
  simpa only [add_zero] using OrderedAdd.add_lt_add hx hy

theorem mass_pos {p : Fin 7 → F} (hp : Prepared p) (b : Fin 35) : 0 < mass p b :=
  pos_sum (pos_sum (hp.1 _) (hp.1 _)) (hp.1 _)

variable {p : Fin 7 → F} {w v : Fin 35 → F} {r : F}

omit [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] in
theorem normalized (hp : Prepared p) (hw : Cover w) : total (probability p w) = 1 := by
  have expansion (b : Fin 35) : probability p w b =
      total (fun i => p i * (if has b i then w b else 0)) := by
    unfold probability
    rw [← gate_sum, ← sum_mul]
    apply sum_eq
    intro i
    cases has b i <;> simp [mul_zero, mul_comm]
  rw [sum_eq expansion, sum_swap]
  refine Eq.trans (sum_eq ?_) hp.2
  intro i
  rw [sum_mul]
  exact (congrArg (p i * ·) (hw.2 i)).trans (mul_one _)

theorem local_mean (hp : Prepared p) (w : Fin 35 → F) (b : Fin 35) (i : Fin 7) :
    probability p w b * posterior p b i = p i * (if has b i then w b else 0) := by
  unfold probability posterior
  cases has b i
  · simp [mul_zero]
  · simp only [↓reduceIte, mul_assoc, div_out _ (nz (mass_pos hp b)), mul_comm (w b) (p i)]

theorem mean (hp : Prepared p) (hw : Cover w) (i : Fin 7) :
    total (fun b => probability p w b * posterior p b i) = p i := by
  rw [sum_eq (fun b => local_mean hp w b i), sum_mul]
  exact (congrArg (p i * ·) (hw.2 i)).trans (mul_one _)

theorem raw_second (hp : Prepared p) (w : Fin 35 → F) (i j : Fin 7) :
    total (fun b => probability p w b * posterior p b i * posterior p b j) =
      (p i * p j) * joint (fun b => w b / mass p b) i j := by
  unfold joint
  rw [← sum_mul]
  apply sum_eq
  intro b
  rw [local_mean hp]
  unfold posterior
  cases has b i <;> cases has b j <;> simp only [Bool.false_eq_true, ↓reduceIte,
    mul_zero, zero_mul, Field.div_eq_mul_inv] <;> ac_rfl

theorem covariance_formula (r : F) (hp : Prepared p) (hw : Cover w) (i j : Fin 7) :
    covariance r p w i j =
      (r * (p i * p j)) * (joint (fun b => w b / mass p b) i j - 1) := by
  have centered (a u v x y : F) :
      a * (u - x) * (v - y) = a * u * v - x * (a * v) - y * (a * u) + (x * y) * a := by
    blind_ring
  unfold covariance
  simp only [centered, sum_add, sum_sub, sum_mul, normalized hp hw, mean hp hw, raw_second hp]
  blind_ring

theorem edge_formula (r : F) (hp : Prepared p) (hw : Cover w) (e : Fin 21) :
    covariance r p w (pair e).1 (pair e).2 =
      (r * (p (pair e).1 * p (pair e).2)) * (table p w e - 1) := by
  rw [covariance_formula r hp hw, joint_edge]
  rfl

theorem observable [IsCharP F 0] (hr : 0 < r) (hp : Prepared p)
    (hw : Cover w) (hv : Cover v) :
    covariance r p w = covariance r p v ↔ table p w = table p v := by
  constructor
  · intro h
    funext e
    have eq := congrFun (congrFun h (pair e).1) (pair e).2
    rw [edge_formula r hp hw e, edge_formula r hp hv e] at eq
    have ht := cancel (nz (OrderedRing.mul_pos hr
      (OrderedRing.mul_pos (hp.1 _) (hp.1 _)))) eq
    exact (add_left_inj (-1 : F)).mp (by simpa only [sub_eq_add_neg] using ht)
  · intro h
    let z := fun b => w b / mass p b - v b / mass p b
    have hz (e : Fin 21) : pairSum z e = 0 := by
      unfold z
      rw [pair_sub, sub_eq_zero_iff]
      exact congrFun h e
    funext i j
    rw [covariance_formula r hp hw, covariance_formula r hp hv]
    have hj : joint (fun b => w b / mass p b) i j = joint (fun b => v b / mass p b) i j := by
      rw [← sub_eq_zero_iff]
      refine Eq.trans ?_ (complete_pairs hz i j)
      unfold joint
      rw [← sum_sub]
      apply sum_eq
      intro b
      cases has b i <;> cases has b j <;> simp [z, sub_self]
    rw [hj]

end UHM.Triples
