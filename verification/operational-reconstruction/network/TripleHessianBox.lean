import TripleJetBox
import TripleSystemBox

/-! Symmetry of the actual penalized matrix. Mixed response entries,
the inverse solve and both matrix actions are handled independently;
no symmetric enclosure or numerical symmetrization is required. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Curvature
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
open Variation Signal
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] {n m : Nat}

def evaluated (W : Dense 35 28 F) (x : Fin 15 → F) (X : Dense 26 26 F) :=
  let g := matrix W x
  let s := Schur.complement g X
  let t := Schur.graph g X
  let d := effective (x 13) (x 14) s 4
  let p := readings W x X 0
  let q := readings W x X 1
  let gt := gradients p q W t
  hessian (schurDerivative gt t) (derivativeBlock p q t d gt X) 4

private theorem self_adjoint {A : Dense n n F} (hs : ∀ i j, A i j = A j i)
    (x y : Col n F) :
    total (fun i => actCol A x i*y i) = total (fun i => actCol A y i*x i) := by
  have expand (p q : Col n F) : total (fun i => actCol A p i*q i) =
      total (fun i => total (fun j => q i*(A i j*p j))) := by
    apply sum_eq
    intro i
    rw [mul_comm, actCol, sum_mul]
  rw [expand, expand, sum_swap (fun i j => y i*(A i j*x j))]
  apply sum_eq
  intro i
  apply sum_eq
  intro j
  rw [hs j i]
  ac_rfl

theorem inverse_symm {A X : Dense n n F} (hs : ∀ i j, A i j = A j i)
    (inv : IsInverse A X) (i j : Fin n) : X i j = X j i := by
  have delta (k l : Fin n) : total (fun t => basisCol k t*X t l) = X k l := by
    rw [sum_only _ k, basisCol, ite_eq_left rfl, one_mul]
    intro t h
    rw [basisCol, ite_eq_right h, zero_mul]
  have h := self_adjoint hs (fun t => X t i) (fun t => X t j)
  rwa [inv.1, inv.1, delta, delta] at h

private theorem symmetric_left {X : Dense n n F} (hx : ∀ i j, X i j = X j i)
    (A B : Dense n m F) : dot (mm X A) B = dot A (mm X B) := by
  unfold dot
  rw [sum_swap (fun i j => mm X A i j*B i j), sum_swap (fun i j => A i j*mm X B i j)]
  apply sum_eq
  intro j
  have h := self_adjoint hx (fun i => A i j) (fun i => B i j)
  refine h.trans ?_
  apply sum_eq
  intro i
  exact mul_comm _ _

private theorem symmetric_right {D : Dense m m F} (hd : ∀ i j, D i j = D j i)
    (A B : Dense n m F) : dot (mm A D) B = dot (mm B D) A := by
  have act (C : Dense n m F) (i : Fin n) (j : Fin m) :
      mm C D i j = actCol D (C i) j := by
    apply sum_eq
    intro k
    rw [hd j k, mul_comm]
  apply sum_eq
  intro i
  simp only [act]
  exact self_adjoint hd (A i) (B i)

private theorem assoc (X : Dense n n F) (V : Dense n m F) (D : Dense m m F) :
    mm (mm X V) D = mm X (mm V D) := by
  funext i j
  simp only [mm, ← sum_mul]
  rw [sum_swap (fun k t => X i k * (V k t* D t j))]
  apply sum_eq
  intro k
  rw [mul_comm, ← sum_mul]
  apply sum_eq
  intro l
  ac_rfl

private theorem symmetric_correction {X : Dense 26 26 F} {D : Dense 2 2 F}
    (hx : ∀ i j, X i j = X j i) (hd : ∀ i j, D i j = D j i)
    (gt : Fin 13 → Dense 28 2 F) (i j : Fin 12) :
    correction gt X D i j.castSucc = correction gt X D j i.castSucc := by
  rw [correction, correction, symmetric_right hd, assoc, symmetric_left hx]


private theorem symmetric_second_term {D : Dense 2 2 F} {P : Data F}
    (hd : ∀ i j, D i j = D j i) (hp : ∀ i j, P.dd i j = P.dd j i)
    (T : Dense 28 2 F) (i j : Fin 6) : secondTerm P T D i j = secondTerm P T D j i := by
  rw [secondTerm, secondTerm, hp i j, symmetric_right hd]

private theorem symmetric_direct {D : Dense 2 2 F} {P Q : Data F}
    (hd : ∀ i j, D i j = D j i) (hp : ∀ i j, P.dd i j = P.dd j i)
    (hq : ∀ i j, Q.dd i j = Q.dd j i) (T : Dense 28 2 F) (i j : Fin 12) :
    direct P Q T D i j.castSucc = direct P Q T D j i.castSucc := by
  simp only [direct, Fin.val_castSucc]
  by_cases h : i.val < 6 ∧ j.val < 6
  · rw [dite_eq_left h, dite_eq_left (And.symm h)]
    exact symmetric_second_term hd hp T _ _
  rw [dite_eq_right h, dite_eq_right (show ¬(j.val < 6 ∧ i.val < 6) from
    fun s => h (And.symm s))]
  by_cases b : i.val ≥ 6 ∧ j.val ≥ 6
  · rw [dite_eq_left (show i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12 from ⟨b.1,b.2,j.isLt⟩),
        dite_eq_left (show j.val ≥ 6 ∧ i.val ≥ 6 ∧ i.val < 12 from ⟨b.2,b.1,i.isLt⟩)]
    exact symmetric_second_term hd hq T _ _
  rw [dite_eq_right (show ¬(i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12) from
        fun s => b ⟨s.1,s.2.1⟩),
      dite_eq_right (show ¬(j.val ≥ 6 ∧ i.val ≥ 6 ∧ i.val < 12) from
        fun s => b ⟨s.2.1,s.1⟩)]

private theorem symmetric_hessian {X : Dense 26 26 F} {D : Dense 2 2 F} {P Q : Data F}
    (hx : ∀ i j, X i j = X j i) (hd : ∀ i j, D i j = D j i)
    (hp : ∀ i j, P.dd i j = P.dd j i) (hq : ∀ i j, Q.dd i j = Q.dd j i)
    (T : Dense 28 2 F) (gt : Fin 13 → Dense 28 2 F) (ds : Fin 13 → Dense 2 2 F)
    (penalty : Int) (i j : Fin 12) :
    hessian ds (derivativeBlock P Q T D gt X) penalty i j =
    hessian ds (derivativeBlock P Q T D gt X) penalty j i := by
  simp only [hessian, derivativeBlock]
  rw [symmetric_direct hd hp hq T i j, symmetric_correction hx hd gt i j,
    mul_comm (ds i.castSucc 0 0) (ds j.castSucc 0 0),
    mul_comm (ds i.castSucc 0 1) (ds j.castSucc 0 1),
    mul_comm (ds i.castSucc 1 1) (ds j.castSucc 1 1)]

private theorem mixed (W : Dense 35 28 F) (x : Fin 15 → F) (X : Dense 26 26 F) (s : Fin 2)
    (i j : Fin 6) : (readings W x X s).dd i j = (readings W x X s).dd j i := by
  simp only [readings, data, symmetric_second _ _ _ i j]

private theorem dual_symm {S : Dense 2 2 F} (hs : ∀ i j, S i j = S j i)
    (x y : F) (p : Int) (i j : Fin 2) :
    effective x y S p i j = effective x y S p j i := by
  have h : multiplier x y i j = multiplier x y j i := by
    have two (k : Fin 2) : k = 0 ∨ k = 1 := by omega
    rcases two i with rfl|rfl <;> rcases two j with rfl|rfl <;> rfl
  rw [effective, effective, h, hs i j]

private theorem gram_symm (W : Dense 35 28 F) (x : Fin 15 → F) (i j : Fin 28) :
    matrix W x i j = matrix W x j i := by
  have h {m : Nat} (A : Dense m 28 F) : Signal.energy A i j = Signal.energy A j i :=
    sum_eq fun _ => mul_comm _ _
  simp only [matrix, h]

theorem evaluated_symm [LE F] [LT F] {g : Mat 28 28} {W : Dense 35 28 F}
    {x : Fin 15 → F} {X : Dense 26 26 F} (cert : Schur.Certificate g (matrix W x) X)
    (i j : Fin 12) : evaluated W x X i j = evaluated W x X j i := by
  have hx := inverse_symm (fun k l => gram_symm W x (lift2 k) (lift2 l)) cert.inv
  have hd := dual_symm cert.symmetric (x 13) (x 14) 4
  exact symmetric_hessian hx hd (mixed W x X 0) (mixed W x X 1)
    (Schur.graph (matrix W x) X)
    (gradients (readings W x X 0) (readings W x X 1) W (Schur.graph (matrix W x) X))
    (schurDerivative (gradients (readings W x X 0) (readings W x X 1) W
      (Schur.graph (matrix W x) X)) (Schur.graph (matrix W x) X)) 4 i j

end UHM.Triples.Enclosure.Curvature
