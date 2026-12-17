import TripleInverseBox
import TripleDominance

/-! The actual two-column basis and its projected interval matrix.
The inverse input is merely a proposal. The proof recovers the exact
inactive solve, elimination equations and the Schur complement. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Schur
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast

variable {F : Type} [Field F]

def front (i : Fin 2) : Fin 28 := ⟨i.val, by omega⟩
def inactive (G : Dense 28 28 F) : Dense 26 26 F := fun i j => G (lift2 i) (lift2 j)
def coupling (G : Dense 28 28 F) : Dense 26 2 F := fun i j => G (lift2 i) (front j)
def lower (G : Dense 28 28 F) (X : Dense 26 26 F) : Dense 26 2 F :=
  fun i j => actCol X (fun k => coupling G k j) i

def graph (G : Dense 28 28 F) (X : Dense 26 26 F) : Dense 28 2 F :=
  fun i j => if h : i.val < 2 then
      if i.val = j.val then 1 else 0
    else -lower G X ⟨i.val-2, by omega⟩ j

def applied (G : Dense 28 28 F) (T : Dense 28 2 F) : Dense 28 2 F :=
  fun i j => total fun k => G i k * T k j

def projected (G : Dense 28 28 F) (T : Dense 28 2 F) : Dense 2 2 F :=
  fun i j => total fun k => T k i * applied G T k j

def complement (G : Dense 28 28 F) (X : Dense 26 26 F) : Dense 2 2 F :=
  fun i j => G (front i) (front j) - total fun k => G (front i) (lift2 k)*lower G X k j

def evaluated (g : Mat 28 28) : Mat 2 2 :=
  mul (tr (basis g).1) (mul g (basis g).1)

omit [Field F] in
private theorem split_index (i : Fin 2) : i = 0 ∨ i = 1 := by omega

private theorem split_sum (f : Fin 28 → F) :
    total f = f 0 + f 1 + total (fun i => f (lift2 i)) := by
  rw [step, step (n := 26), add_assoc]
  rfl

variable {G : Dense 28 28 F} {X : Dense 26 26 F}

theorem graph_lower (i : Fin 26) (j : Fin 2) :
    graph G X (lift2 i) j = -lower G X i j := by
  rw [graph, dite_eq_right (show ¬ (lift2 i).val < 2 by unfold lift2; simp only; omega)]
  rfl

private theorem front_right (i : Fin 28) (j : Fin 2) :
    G i 0 * graph G X 0 j + G i 1 * graph G X 1 j = G i (front j) := by
  rcases split_index j with rfl|rfl
  · change G i 0 * 1 + G i 1 * 0 = G i 0
    rw [mul_one,mul_zero,add_zero]
  · change G i 0 * 0 + G i 1 * 1 = G i 1
    rw [mul_zero,mul_one,zero_add]

private theorem front_left (i : Fin 2) (v : Col 28 F) :
    graph G X 0 i * v 0 + graph G X 1 i * v 1 = v (front i) := by
  rcases split_index i with rfl|rfl
  · change 1 * v 0 + 0 * v 1 = v 0
    rw [one_mul,zero_mul,add_zero]
  · change 0 * v 0 + 1 * v 1 = v 1
    rw [zero_mul,one_mul,zero_add]

theorem applied_eq (i : Fin 28) (j : Fin 2) :
    applied G (graph G X) i j =
      G i (front j) - total (fun k => G i (lift2 k) * lower G X k j) := by
  rw [applied, split_sum, front_right, sub_eq_add_neg]
  simp only [graph_lower, Ring.mul_neg]
  rw [show (fun k => -(G i (lift2 k) * lower G X k j)) =
    (fun k => (-1 : F) * (G i (lift2 k) * lower G X k j)) from
      funext fun _ => by rw [Ring.neg_mul, one_mul], sum_mul, Ring.neg_mul, one_mul]

private theorem solve (inv : IsInverse (inactive G) X) (i : Fin 26) (j : Fin 2) :
    total (fun k => G (lift2 i) (lift2 k) * lower G X k j) = G (lift2 i) (front j) := by
  change total (fun k => inactive G i k * total (fun l => X k l * coupling G l j)) =
    coupling G i j
  simp only [← sum_mul]
  rw [sum_swap (fun k l => inactive G i k * (X k l * coupling G l j))]
  have h (l : Fin 26) : total (fun k => inactive G i k * (X k l * coupling G l j)) =
      basisCol l i * coupling G l j := by
    rw [mul_comm (basisCol _ _), ← congrFun (inv.1 l) i, actCol, ← sum_mul]
    apply sum_eq
    intro k
    ac_rfl
  simp only [h, basisCol]
  rw [sum_only _ i, ite_eq_left rfl, one_mul]
  intro k hk
  rw [ite_eq_right hk.symm, zero_mul]

theorem eliminated (inv : IsInverse (inactive G) X) (i : Fin 26) (j : Fin 2) :
    applied G (graph G X) (lift2 i) j = 0 := by
  rw [applied_eq, solve inv, sub_self]

theorem projection (inv : IsInverse (inactive G) X) :
    projected G (graph G X) = complement G X := by
  funext i j
  rw [projected, split_sum, front_left i (fun k => applied G (graph G X) k j)]
  simp only [eliminated inv, mul_zero, sum_zero, add_zero]
  exact applied_eq _ _

theorem projected_symm (symm : ∀ i j, G i j = G j i) (T : Dense 28 2 F) (i j : Fin 2) :
    projected G T i j = projected G T j i := by
  simp only [projected, applied, ← sum_mul]
  rw [sum_swap (fun k l => T k i * (G k l * T l j))]
  apply sum_eq
  intro l
  apply sum_eq
  intro k
  rw [symm k l]
  ac_rfl


private def inactiveBox (g : Mat 28 28) : Mat 26 26 :=
  make fun i j => g[lift2 i][lift2 j]
private def couplingBox (g : Mat 28 28) : Mat 26 2 :=
  make fun i j => g[lift2 i][j.val]

private def guess : Dense 26 26 F := fun i j =>
  (Enclosure.read Witness.blockInverse i.val j.val : F) / (unit : F)

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable {g : Mat 28 28}

private theorem guess_inside :
    Boxes (input Witness.blockInverse 26 26) (guess (F := F)) := by
  apply boxes_make
  intro i j
  simp only [B.Encloses, guess, Ring.intCast_zero, add_zero,
    div_out _ (nz scale_pos), sub_eq_add_neg, neg_zero]
  exact ⟨Std.IsPreorder.le_refl _, Std.IsPreorder.le_refl _⟩

variable [DecidableEq F]

private theorem graph_box (hg : Boxes g G) (hi : Boxes (basis g).2.1 X) :
    Boxes (basis g).1 (graph G X) := by
  have c : Boxes (couplingBox g) (coupling G) :=
    boxes_make fun i j => hg (lift2 i) (front j)
  have l : Boxes (mul (basis g).2.1 (couplingBox g)) (lower G X) := hi.mul c
  apply boxes_make
  intro i j
  by_cases h : i.val < 2
  · rw [graph, dite_eq_left h, dite_eq_left h]
    by_cases eq : i.val = j.val
    · rw [ite_eq_left eq, ite_eq_left eq]; exact one_box
    · rw [ite_eq_right eq, ite_eq_right eq]; exact zero_box
  · rw [graph, dite_eq_right h, dite_eq_right h]
    exact (l ⟨i.val-2, by omega⟩ j).neg

structure Certificate (g : Mat 28 28) (G : Dense 28 28 F) (X : Dense 26 26 F) : Prop where
  inv : IsInverse (inactive G) X
  inverseBox : Boxes (basis g).2.1 X
  positive : ∀ z : Col 26 F, z ≠ (fun _ => 0) →
    0 < total (fun i => total (fun j => inactive G i j * z i * z j))
  graphBox : Boxes (basis g).1 (graph G X)
  eliminated : ∀ i j, applied G (graph G X) (lift2 i) j = 0
  projection : projected G (graph G X) = complement G X
  symmetric : ∀ i j, complement G X i j = complement G X j i
  schurBox : Boxes (evaluated g) (complement G X)

private theorem basis_flags (g : Mat 28 28) (ok : (basis g).2.2 = true) :
    (inverse (inactiveBox g) (input Witness.blockInverse 26 26)).2 = true ∧
      pd (inactiveBox g) = true := by
  simp only [basis, inverse, inactiveBox, Bool.and_eq_true] at ok ⊢
  exact ok

/-- Both flags are consumed. The interval inverse and diagonal test
yield, respectively, the exact two-sided solve and the inactive minimum.
Projection encloses the subtracted complement itself. -/
theorem basis_sound (hg : Boxes g G) (ok : (basis g).2.2 = true)
    (symm : ∀ i j, G i j = G j i) : ∃ X, Certificate g G X := by
  have hh : Boxes (inactiveBox g) (inactive G) :=
    boxes_make fun i j => hg (lift2 i) (lift2 j)
  have hs : ∀ i j, inactive G i j = inactive G j i :=
    fun i j => symm (lift2 i) (lift2 j)
  have ok := basis_flags g ok
  obtain ⟨X,inv,inside⟩ := inverse_sound hh guess_inside ok.1
  have ht := graph_box hg inside
  have eq := projection inv
  have s : Boxes (evaluated g) (projected G (graph G X)) := ht.tr.mul (hg.mul ht)
  refine ⟨X, inv, inside, pd_positive hh ok.2 hs, ht, eliminated inv, eq, ?_, ?_⟩
  · rw [← eq]
    exact projected_symm symm _
  · rw [← eq]
    exact s

end UHM.Triples.Enclosure.Schur
