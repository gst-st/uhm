import TripleSparseBox
import TripleStationary

/-! End-to-end soundness of the interval system, from the 15 raw coordinates
and a frame to the residual, Jacobian and curvature assembled by system.
The basis and both positivity tests are read from the evaluator flag. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Signal
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]
open Variation
open LocalMaximum (pairOf)

-- Use the pointwise lookup proof to avoid choice in the library's
-- equivalence between a vector and its list enumeration.
private theorem enumerate {n : Nat} (f : Fin n → B) :
    (Vector.ofFn f).toList = List.ofFn f := by
  apply List.ext_getElem (by rw [Vector.length_toList, List.length_ofFn])
  intro i hi _
  rw [Vector.getElem_toList, List.getElem_ofFn]
  rw [Vector.length_toList] at hi
  exact vector_lookup f ⟨i,hi⟩

private theorem fold_eq {n : Nat} (f : Fin n → B) (a : B) :
    (List.ofFn f).foldl (·+·) a = Fin.foldl n (fun x i => x+f i) a := by
  induction n generalizing a with
  | zero => rfl
  | succ n ih =>
    rw [List.ofFn_succ, List.foldl_cons, Fin.foldl_succ]
    exact ih (fun i => f i.succ) _

def Valid (p : Vector B 7) := p.all (fun v => 0 ≤ v.r && v.r < v.m)

def coord (last : Bool) : Fin 2 := if last then 1 else 0

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem primal_box {y : Vector B 15} {x : Fin 15 → F} (last : Bool)
    (hx : ∀ i : Fin 15, y[i].Encloses (x i)) (h : Valid (primal y last) = true) :
    Represents (primal y last) (pairOf x (coord last)) := by
  constructor
  · let b := fun i : Fin 6 => if last then y[i.val+6] else y[i.val]
    let f := fun k : Fin 6 => x ⟨6*(coord last).val+k.val, by omega⟩
    have hb : ∀ i : Fin 6, (b i).Encloses (f i) := by
      intro i
      cases last
      · have eq : 6*(coord false).val+i.val = i.val := by
          change 6*0+i.val = i.val
          omega
        unfold f
        simp only [eq]
        exact hx ⟨i.val,by omega⟩
      · have eq : 6*(coord true).val+i.val = i.val+6 := by
          change 6*1+i.val = i.val+6
          omega
        unfold f
        simp only [eq]
        exact hx ⟨i.val+6,by omega⟩
    intro i
    change B.Encloses (primal y last)[i.val] _
    unfold primal pairOf
    simp only [vector_lookup]
    split
    · rename_i hi
      change B.Encloses (Vector.ofFn b)[(⟨i.val,hi⟩ : Fin 6).val] _
      rw [vector_lookup]
      exact hb _
    · rw [← Vector.foldl_toList, enumerate, fold_eq]
      exact one_box.sub (summ_encloses hb)
  · intro i
    have pass := Vector.all_eq_true.mp h i.val i.isLt
    simp only [Bool.and_eq_true, decide_eq_true_eq] at pass
    exact pass.2

def energy {n : Nat} (a : Dense n 28 F) : Dense 28 28 F := mm (tp a) a

def matrix (W : Dense 35 28 F) (x : Fin 15 → F) : Dense 28 28 F :=
  let A := applyRow (coeff (pairOf x 0)) W
  let C := applyRow (coeff (pairOf x 1)) W
  fun i j => (energy A i j + energy C i j)*((500000 : Int) : F) - x 12 * energy W i j

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem symmetric {n : Nat} (a : Dense n 28 F) (i j : Fin 28) :
    energy a i j = energy a j i := sum_eq fun _ => mul_comm _ _

variable {w : Mat 35 28} {y : Vector B 15} {W : Dense 35 28 F} {x : Fin 15 → F}

theorem matrix_box (hw : Boxes w W)
    (hp : Represents (primal y false) (pairOf x 0))
    (hq : Represents (primal y true) (pairOf x 1))
    (hl : y[12].Encloses (x 12)) : Boxes (sourceGram w y) (matrix W x) := by
  have p := act_box hw Term.val (coeff (pairOf x 0)) (fun e t => (entry_box hp e t).1)
  have q := act_box hw Term.val (coeff (pairOf x 1)) (fun e t => (entry_box hq e t).1)
  have g := (p.tr.mul p).plus (q.tr.mul q)
  apply boxes_make
  intro i j
  exact ((g i j).times 500000).sub (hl.mul ((hw.tr.mul hw) i j))

def readings (W : Dense 35 28 F) (x : Fin 15 → F) (X : Dense 26 26 F) (i : Fin 2) :=
  data (pairOf x i) W (mm W (Schur.graph (matrix W x) X))

theorem assembly (hw : Boxes w W) (hx : ∀ i : Fin 15, y[i].Encloses (x i))
    {penalty : Int} (pass : (system w y penalty).ok = true) :
    ∃ X, Schur.Certificate (sourceGram w y) (matrix W x) X ∧
      Assembly (system w y penalty) (readings W x X 0) (readings W x X 1)
        W (Schur.graph (matrix W x) X) X (Schur.complement (matrix W x) X)
        (effective (x 13) (x 14) (Schur.complement (matrix W x) X) penalty) penalty := by
  have hb : (basis (sourceGram w y)).2.2 = true ∧ Valid (primal y false) = true ∧
      Valid (primal y true) = true := by
    unfold system at pass
    simp only [Bool.and_eq_true] at pass
    exact ⟨pass.1.1.1.1, pass.1.2, pass.2⟩
  have p := primal_box false hx hb.2.1
  have q := primal_box true hx hb.2.2
  have hg := matrix_box hw p q (hx 12)
  have symm (i j : Fin 28) : matrix W x i j = matrix W x j i := by
    unfold matrix
    simp only [symmetric _ i j]
  obtain ⟨X,cert⟩ := Schur.basis_sound hg hb.1 symm
  have hz := hw.mul cert.graphBox
  exact ⟨X,cert,system_sound hw cert (shot_box p hw hz) (shot_box q hw hz)
    (hx 13) (hx 14) penalty⟩

end UHM.Triples.Enclosure.Signal
