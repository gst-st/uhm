import TripleResponseBox
import TripleVariationBox
import TripleGram

/-! The interval evaluator stores only entries on the incidence list. The
masked sum theorem accounts also for all the zero entries off the list. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure.Signal
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]
open Variation
variable {n : Nat}

private theorem lookup {k : Nat} {A : Type} (f : Fin k → A) (i : Fin k) :
    (Vector.ofFn f)[i] = f i := vector_lookup f i

omit [Std.LawfulOrderLT F] [DecidableEq F] in
private theorem fold (mask : Fin n → Bool) (b : Fin n → B) (v : Fin n → F)
    (h : ∀ i, (b i).Encloses (v i)) {acc : B} {a : F} (ha : acc.Encloses a) :
    ((List.finRange n).foldl (fun z i => if mask i then z + b i else z) acc).Encloses
      (a + total (fun i => if mask i then v i else 0)) := by
  induction n generalizing acc a with
  | zero =>
    change acc.Encloses (a + 0)
    rw [add_zero]
    exact ha
  | succ n ih =>
    rw [List.finRange_succ, List.foldl_cons, List.foldl_map, step, ← add_assoc]
    apply ih (fun i => mask i.succ) (fun i => b i.succ) (fun i => v i.succ) (fun i => h i.succ)
    cases mask 0 <;> simp only [Bool.false_eq_true, ↓reduceIte, add_zero]
    · exact ha
    · exact ha.add (h 0)

def applyRow (c : Fin 21 → Fin 35 → F) (W : Dense 35 n F) : Dense 21 n F :=
  fun e j => total fun t => if hits e t then c e t * W t j else 0

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem applyRow_eq (p : Fin 7 → F) (W : Dense 35 n F) (e : Fin 21) (j : Fin n) :
    applyRow (coeff p) W e j = response p (fun t => W t j) e := by
  rw [response_dot]
  apply sum_eq
  intro t
  unfold rawCoeff coeff
  cases hits e t <;> simp only [↓reduceIte, Bool.false_eq_true, mul_zero,
    Field.div_eq_mul_inv, one_mul] <;> ac_rfl

variable {w : Mat 35 n} {W : Dense 35 n F} {p : Vector B 7} {v : Fin 7 → F}

theorem act_box (hw : Boxes w W) (f : Term → B) (c : Fin 21 → Fin 35 → F)
    (h : ∀ e t, (f (entry p e t)).Encloses (c e t)) :
    Boxes (act (Vector.ofFn (terms p)) f w) (applyRow c W) := by
  apply boxes_make
  intro i j
  simp only [lookup, terms_eq, List.foldl_map, List.foldl_filter]
  have hh := fold (hits i) (fun t => f (entry p i t) * w[t][j])
    (fun t => c i t * W t j) (fun t => (h i t).mul (hw t j)) zero_box
  rw [zero_add] at hh
  exact hh

def data (v : Fin 7 → F) (W : Dense 35 28 F) (Z : Dense 35 2 F) : Data F :=
  ⟨applyRow (coeff v) W, fun k => applyRow (fun e t => first v e t k) W,
   fun k l => applyRow (fun e t => second v e t k l) Z⟩

theorem shot_box {w : Mat 35 28} {W : Dense 35 28 F} {z : Mat 35 2} {Z : Dense 35 2 F}
    (hv : Represents p v) (hw : Boxes w W) (hz : Boxes z Z) :
    Covers (shot p w) z (data v W Z) := by
  constructor
  · exact act_box hw Term.val (coeff v) fun e t => (entry_box hv e t).1
  · intro k
    simp only [shot, lookup]
    exact act_box hw (fun a => a.d[k]) (fun e t => first v e t k)
      fun e t => (entry_box hv e t).2.1 k
  · intro k l
    exact act_box hz (fun a => a.dd[k][l]) (fun e t => second v e t k l)
      fun e t => (entry_box hv e t).2.2 k l

end UHM.Triples.Enclosure.Signal
