import TripleHessianBox
import TripleGrid

/-! Pull the sign back through BOTH changes of coordinates. Neither
matrix is presumed nonsingular. A kernel would contradict the tested
strict sign, and finite elimination then provides every preimage. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Curvature
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
open Variation
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] {n : Nat}

def form (A : Dense n n F) (x y : Col n F) := total fun i => x i * actCol A y i

def Positive [LT F] (A : Dense n n F) :=
  ∀ z : Col n F, z ≠ (fun _ => 0) → 0 < form A z z

def neg (A : Dense n n F) : Dense n n F := fun i j => A i j * (((-1 : Int)) : F)

def cong (U A : Dense n n F) := mm (mm U A) (tp U)

theorem expand (A : Dense n n F) (x y : Col n F) :
    form A x y = total (fun i => total (fun j => A i j * x i * y j)) := by
  simp only [form, actCol, ← sum_mul]
  apply sum_eq
  intro i
  apply sum_eq
  intro j
  ac_rfl

private theorem prod_act (A B : Dense n n F) (z : Col n F) :
    actCol (mm A B) z = actCol A (actCol B z) := funext (act_product A B z)

theorem pull (U A : Dense n n F) (x y : Col n F) :
    form (cong U A) x y = form A (actCol (tp U) x) (actCol (tp U) y) := by
  unfold form cong
  rw [prod_act, prod_act]
  generalize actCol A (actCol (tp U) y) = z
  simp only [actCol, tp, ← sum_mul]
  rw [sum_swap (fun i j => x i * (U i j * z j))]
  apply sum_eq
  intro i
  rw [mul_comm, ← sum_mul]
  apply sum_eq
  intro j
  ac_rfl

theorem symm {A : Dense n n F} (h : ∀ i j, A i j = A j i)
    (U : Dense n n F) (i j : Fin n) : cong U A i j = cong U A j i := by
  have desc (k l : Fin n) : cong U A k l =
      total (fun a => total fun b => U k b * A b a * U l a) := by
    apply sum_eq
    intro a
    unfold mm tp
    rw [mul_comm, ← sum_mul]
    apply sum_eq
    intro b
    ac_rfl
  rw [desc, desc, sum_swap (fun a b => U i b * A b a * U j a)]
  apply sum_eq
  intro a
  apply sum_eq
  intro b
  rw [h a b]
  ac_rfl

theorem neg_comm (A U : Dense n n F) : neg (cong U A) = cong U (neg A) := by
  funext i j
  simp only [neg,cong,mm,tp]
  rw [mul_comm, ← sum_mul]
  apply sum_eq
  intro k
  rw [mul_comm _ (U j k), mul_comm _ (U j k), ← mul_assoc, mul_comm _ (U j k), mul_assoc]
  simp only [← sum_mul]
  apply sum_eq
  intro l
  ac_rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
    [OrderedRing F] [DecidableEq F]

theorem checked {a : Mat n n} {A : Dense n n F} (ha : Boxes a A)
    (pass : pd a = true) (h : ∀ i j, A i j = A j i) : Positive A := by
  intro z hz
  rw [expand]
  exact pd_positive ha pass h z hz

omit [Std.IsLinearOrder F] [OrderedRing F] in
theorem reflect {A U : Dense n n F} (h : Positive (cong U A)) : Positive A := by
  have reg : Regular (tp U) := by
    intro x eq
    funext i
    apply Decidable.byContradiction
    intro hx
    have pos := h x fun z => hx (congrFun z i)
    rw [pull, eq] at pos
    simp only [form, zero_mul, sum_zero] at pos
    exact (nz pos) rfl
  obtain ⟨g,hg⟩ := solve_all _ reg
  intro z hz
  have hn : g z ≠ (fun _ => 0) := by
    intro e
    apply hz
    rw [← hg z, e]
    funext i
    simp only [actCol, mul_zero, sum_zero]
  have hp := h (g z) hn
  rw [pull, hg] at hp
  exact hp

theorem untilted {u a : Mat n n} {U A : Dense n n F} (hu : Boxes u U)
    (ha : Boxes a A) (hs : ∀ i j, A i j = A j i)
    (pass : pd (times (mul (mul u a) (tr u)) (-1)) = true) :
    Positive (neg A) := by
  have b : Boxes (times (mul (mul u a) (tr u)) (-1)) (neg (cong U A)) :=
    ((hu.mul ha).mul hu.tr).times (-1)
  rw [neg_comm] at b
  exact reflect (checked b pass (symm (fun i j => congrArg (· * (((-1 : Int)) : F)) (hs i j)) U))

def centre (a : Mat n n) : Dense n n F := fun i j => (a[i][j].m : F)/(unit : F)
def collapse (a : Mat n n) : Mat n n := make fun i j => ⟨a[i][j].m,0⟩

omit [DecidableEq F] in
theorem centre_box (a : Mat n n) : Boxes (collapse a) (centre (F := F) a) := by
  apply boxes_make
  intro i j
  simp only [B.Encloses, centre, Ring.intCast_zero, add_zero,
    div_out _ (nz scale_pos), sub_eq_add_neg, neg_zero]
  exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩

/-- The second pass uses the exact midpoint of 3I-G as a change of basis. -/
theorem tilted {u a : Mat n n} {U A : Dense n n F} (hu : Boxes u U)
    (ha : Boxes a A) (hs : ∀ i j, A i j = A j i)
    (pass : let g := times (mul (mul u a) (tr u)) (-1)
            let c := collapse (minus (times (eye n) 3) g)
            pd (mul (mul c g) (tr c)) = true) :
    Positive (neg A) := by
  let g := times (mul (mul u a) (tr u)) (-1)
  have b : Boxes g (neg (cong U A)) := ((hu.mul ha).mul hu.tr).times (-1)
  rw [neg_comm] at b
  have h := centre_box (F := F) (minus (times (eye n) 3) g)
  have h0 (i j) : neg A i j = neg A j i := congrArg (· * (((-1 : Int)) : F)) (hs i j)
  exact reflect (reflect (checked ((h.mul b).mul h.tr) pass (symm (symm h0 U) _)))

def decoded (arr : Array Nat) (m n : Nat) : Dense m n F :=
  fun i j => (Enclosure.read arr i j : F) / (unit : F)

omit [DecidableEq F] in
theorem decoded_box (arr : Array Nat) (m n : Nat) :
    Boxes (input arr m n) (decoded (F := F) arr m n) := by
  apply boxes_make
  intro i j
  simp only [B.Encloses, decoded, Ring.intCast_zero, add_zero,
    div_out _ (nz scale_pos), sub_eq_add_neg, neg_zero]
  exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩

open Signal

/-- Both tilt axes and both signs, starting from the evaluator flag. -/
theorem grid_sign {w : Mat 35 28} {W : Dense 35 28 F} {x : Fin 15 → F}
    {k : Nat} {sg : Int} (hw : Boxes w W)
    (hx : ∀ i : Fin 15, (Grid.tilt k sg)[i].Encloses (x i))
    (pass : Grid.tiltedOK w k sg = true) :
    ∃ X, Schur.Certificate (sourceGram w (Grid.tilt k sg)) (matrix W x) X ∧
      Positive (neg (evaluated W x X)) := by
  let y := Grid.tilt k sg
  have ok : (system w y 4).ok = true := by
    unfold Grid.tiltedOK at pass
    simp only [Bool.and_eq_true] at pass
    exact pass.1
  obtain ⟨X,cert,a⟩ := assembly hw hx ok
  refine ⟨X,cert,?_⟩
  apply tilted (decoded_box (F := F) Witness.transform 12 12) a.hessianBox (evaluated_symm cert)
  unfold Grid.tiltedOK at pass
  simp only [Bool.and_eq_true] at pass
  exact pass.2

def around (point : Vector B 15) (size : Int) : Vector B 15 :=
  Vector.ofFn fun i : Fin 15 =>
    point[i] + ⟨0, if i.val < 12 then size + radius else radius⟩

def Contains (y : Vector B 15) (x : Fin 15 → F) := ∀ i : Fin 15, y[i].Encloses (x i)

/-- A single passing summary covers three independently quantified
locations. No guessed inverse or congruence is assumed to be regular. -/
theorem region_sign {w : Mat 35 28} {W : Dense 35 28 F} {u : Mat 12 12}
    {U : Dense 12 12 F} {point : Vector B 15} {r : Mat 15 15}
    (hw : Boxes w W) (hu : Boxes u U)
    (pass : (compute w point r u).summary.pass = true) :
    (∀ x : Fin 15 → F, Contains point x →
      ∃ X, Schur.Certificate (sourceGram w point) (matrix W x) X ∧
        Boxes (compute w point r u).residual
          (residual (Schur.complement (matrix W x) X)
            (schurDerivative (gradients (readings W x X 0) (readings W x X 1) W
              (Schur.graph (matrix W x) X)) (Schur.graph (matrix W x) X))
            (effective (x 13) (x 14) (Schur.complement (matrix W x) X) 0))) ∧
    (∀ x : Fin 15 → F, Contains (around point 0) x →
      ∃ X, Schur.Certificate (sourceGram w (around point 0)) (matrix W x) X ∧
        let p := readings W x X 0
        let q := readings W x X 1
        let t := Schur.graph (matrix W x) X
        let gt := gradients p q W t
        let d := effective (x 13) (x 14) (Schur.complement (matrix W x) X) 0
        Boxes (compute w point r u).jac
          (jacobian (schurDerivative gt t) (derivativeBlock p q t d gt X))) ∧
    (∀ x : Fin 15 → F, Contains (around point extent) x →
      ∃ X, Schur.Certificate (sourceGram w (around point extent)) (matrix W x) X ∧
        Positive (neg (evaluated W x X))) := by
  have h := pass_conditions pass
  have ok := h.2.1
  have sign := h.2.2
  simp only [Matrices.summary, compute, Bool.and_eq_true] at ok
  simp only [Matrices.summary, compute] at sign
  simp only [compute, around]
  refine ⟨?_,?_,?_⟩
  · intro x hx
    obtain ⟨X,c,a⟩ := assembly hw hx ok.1.1
    exact ⟨X,c,a.residualBox⟩
  · intro x hx
    obtain ⟨X,c,a⟩ := assembly hw hx ok.1.2
    exact ⟨X,c,a.jacobianBox⟩
  · intro x hx
    obtain ⟨X,c,a⟩ := assembly hw hx ok.2
    exact ⟨X,c,untilted hu a.hessianBox (evaluated_symm c) sign⟩

end UHM.Triples.Enclosure.Curvature
