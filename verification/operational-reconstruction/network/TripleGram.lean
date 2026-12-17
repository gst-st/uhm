import TripleLeastSquares

/-! Convert a certificate for the Gram entries of a family of preparations
into an energy identity for the actual covariance operator. No symmetry
of the unknown weights or statistical independence is required. -/
set_option autoImplicit false

namespace UHM.Triples

open Lean.Grind Semiring CommRing
open scoped UHM.Triples.Blind

variable {F : Type} [Field F] {n m : Nat}

def rawCoeff (p : Fin 7 → F) (e : Fin 21) (b : Fin 35) : F :=
  if hits e b then p (pair e).1 * p (pair e).2 * (1 / mass p b) else 0

def incidence (e : Fin 21) (b : Fin 35) : F :=
  if hits e b then 1 else 0

def gram (d : Fin n → Fin 7 → F) (b c : Fin 35) : F :=
  total fun j => total fun e => rawCoeff (d j) e b * rawCoeff (d j) e c

/-- The Gram matrix splits into an isotropic component and the Gram
matrix of the unweighted pair incidences, both in summed-energy units. -/
def OrbitGram (d : Fin n → Fin 7 → F) (g h : F) : Prop :=
  ∀ b c, gram d b c = (if b = c then g else 0) +
    h * total (fun e => (incidence e b : F) * incidence e c)

theorem response_dot (p : Fin 7 → F) (z : Fin 35 → F) (e : Fin 21) :
    response p z e = total (fun b => z b * rawCoeff p e b) := by
  unfold response table pairSum
  rw [← sum_mul]
  apply sum_eq
  intro b
  unfold rawCoeff
  cases hits e b <;> simp only [↓reduceIte, Bool.false_eq_true, mul_zero,
    Field.div_eq_mul_inv, one_mul] <;> ac_rfl

theorem pair_dot (z : Fin 35 → F) (e : Fin 21) :
    pairSum z e = total (fun b => z b * incidence e b) := by
  apply sum_eq
  intro b
  unfold incidence
  cases hits e b <;> simp [mul_zero, mul_one]

private def quad (z : Fin 35 → F) (a : Fin 35 → Fin 35 → F) : F :=
  total (fun b => total fun c => z b * z c * a b c)

private theorem quad_sum (z : Fin 35 → F) (a : Fin m → Fin 35 → Fin 35 → F) :
    quad z (fun b c => total fun i => a i b c) = total (fun i => quad z (a i)) := by
  unfold quad
  rw [sum_swap (fun i b => total fun c => z b * z c * a i b c)]
  apply sum_eq
  intro b
  rw [sum_swap (fun i c => z b * z c * a i b c)]
  exact sum_eq fun c => (sum_mul (z b * z c) (fun i => a i b c)).symm

private theorem quad_gram (z : Fin 35 → F) (a : Fin m → Fin 35 → F) :
    quad z (fun b c => total fun i => a i b * a i c) =
    sqNorm (fun i => total fun b => z b * a i b) := by
  rw [quad_sum z (fun i b c => a i b * a i c)]
  apply sum_eq
  intro i
  unfold quad
  rw [← sum_mul]
  apply sum_eq
  intro b
  rw [mul_comm (total _), ← sum_mul]
  apply sum_eq
  intro c
  ac_rfl

theorem energy_gram (d : Fin n → Fin 7 → F) (z : Fin 35 → F) :
    energy d z = total (fun b => total fun c => z b * z c * gram d b c) := by
  change energy d z = quad z (gram d)
  unfold gram
  rw [quad_sum z (fun j b c => total fun e => rawCoeff (d j) e b * rawCoeff (d j) e c)]
  apply sum_eq
  intro j
  rw [quad_gram z (rawCoeff (d j))]
  exact congrArg sqNorm (funext (response_dot (d j) z))

private theorem quad_diagonal (g : F) (z : Fin 35 → F) :
    quad z (fun b c => if b = c then g else 0) = g * sqNorm z := by
  unfold quad sqNorm
  simp only
  rw [← sum_mul]
  apply sum_eq
  intro b
  rw [sum_only _ b (by
    intro c ne
    rw [ite_eq_right ne.symm, mul_zero])]
  rw [ite_eq_left rfl, mul_comm]

variable {d : Fin n → Fin 7 → F} {g h : F}

theorem orbit_energy (eq : OrbitGram d g h) (z : Fin 35 → F) :
    energy d z = g * sqNorm z + h * sqNorm (pairSum z) := by
  let a := fun b c => total fun e => (incidence e b : F) * incidence e c
  have diag := quad_diagonal g z
  have edges : quad z a = sqNorm (pairSum z) :=
    (quad_gram z incidence).trans (congrArg sqNorm (funext (pair_dot z)).symm)
  rw [energy_gram, ← diag, ← edges]
  unfold OrbitGram at eq
  unfold quad
  simp only [eq, left_distrib, sum_add]
  congr 1
  rw [← sum_mul]
  apply sum_eq
  intro b
  rw [← sum_mul]
  apply sum_eq
  intro c
  unfold a
  ac_rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [DecidableEq F]

theorem orbit_gain (eq : OrbitGram d g h) (hh : 0 ≤ h) : Gain d g := by
  intro z _
  rw [orbit_energy eq]
  have rem := nonneg_prod hh (sqNorm_nonneg (pairSum z))
  simpa only [add_zero] using (OrderedAdd.add_le_right_iff (g * sqNorm z)).mp rem

end UHM.Triples
