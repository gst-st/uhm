import TripleCeiling

/-! Regroup raw pair rows into unlabelled quartets. The permutation check is
on indices only. Repeated populations therefore keep every multiplicity. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)
open scoped UHM.Triples.Blind

variable {F : Type} [Field F]

/-- Complements in reverse order enumerate the quartets lexicographically. -/
def quartet (i : Fin 35) : Blind.Quad := Blind.complement (Fin.rev i)

def qcoeff (a b c : F) : F := a*b*(1/(a+b+c))

def qdiff (a b c d : F) : F :=
  (qcoeff a b c - qcoeff a b d) * (qcoeff a b c - qcoeff a b d)

def qspread (a b c d : F) : F :=
  qdiff a b c d + qdiff a c b d + qdiff a d b c +
  qdiff b c a d + qdiff b d a c + qdiff c d a b

namespace Regroup
private def sumBy {α : Type} (f : α → F) (xs : List α) : F :=
  xs.foldr (fun a b => f a + b) 0

private theorem sumBy_perm {α : Type} (f : α → F) {xs ys : List α} (h : xs.Perm ys) :
    sumBy f xs = sumBy f ys := by
  induction h with
  | nil => rfl
  | cons x _ ih => exact congrArg (f x + ·) ih
  | swap x y l => exact add_left_comm (f y) (f x) (sumBy f l)
  | trans _ _ ih jh => exact ih.trans jh

private theorem sumBy_append {α : Type} (f : α → F) (a b : List α) :
    sumBy f (a ++ b) = sumBy f a + sumBy f b := by
  induction a with
  | nil => exact (zero_add _).symm
  | cons x xs ih =>
    change f x + sumBy f (xs ++ b) = (f x + sumBy f xs) + sumBy f b
    rw [ih, add_assoc]

private theorem flatten {α : Type} {n : Nat} (f : α → F) (rows : Fin n → List α) :
    sumBy f (List.ofFn rows).flatten = total (fun i => sumBy f (rows i)) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [List.ofFn_succ, List.flatten_cons, sumBy_append, step, ih]

private def row (e : Fin 21) : List Blind.Quad :=
  let x := (pair e).1
  let y := (pair e).2
  let (a,b,c,d,f) := Blind.outside e
  [(x,y,a,b),(x,y,a,c),(x,y,a,d),(x,y,a,f),(x,y,b,c),
   (x,y,b,d),(x,y,b,f),(x,y,c,d),(x,y,c,f),(x,y,d,f)]

private def column (i : Fin 35) : List Blind.Quad :=
  let (a,b,c,d) := quartet i
  [(a,b,c,d),(a,c,b,d),(a,d,b,c),(b,c,a,d),(b,d,a,c),(c,d,a,b)]

private def key (x : Blind.Quad) : Nat :=
  ((x.1.val * 7 + x.2.1.val)*7 + x.2.2.1.val)*7 + x.2.2.2.val

private def radix : Nat → List Blind.Quad → List Blind.Quad
  | 0, xs => xs
  | n+1, xs =>
    let ys := radix n xs
    let bit := fun x => (key x / 2^n) % 2 == 0
    ys.filter bit ++ ys.filter (fun x => !bit x)

private theorem radix_perm (n : Nat) (xs : List Blind.Quad) : (radix n xs).Perm xs := by
  induction n with
  | zero => exact List.Perm.refl xs
  | succ n ih => exact (List.filter_append_perm (fun x => (key x / 2^n) % 2 == 0) _).trans ih

/- The 210 terms coincide after twelve binary partitions (7⁴ < 2¹²).
The key only finds a permutation. Equality is checked on whole tuples. -/
set_option maxHeartbeats 10000000 in
set_option maxRecDepth 4096 in
private theorem transpose :
    (List.ofFn row).flatten.Perm (List.ofFn column).flatten := by
  have h : radix 12 (List.ofFn row).flatten = radix 12 (List.ofFn column).flatten := by
    decide +kernel
  apply (radix_perm 12 _).symm.trans
  rw [h]
  exact radix_perm _ _

def aligned (e : Fin 21) (b : Fin 35) (i : Fin 7) : Prop :=
  hits e b = true ∧
    (triple b = ((pair e).1, (pair e).2, i) ∨
     triple b = ((pair e).1, i, (pair e).2) ∨
     triple b = (i, (pair e).1, (pair e).2))

private instance (e b i) : Decidable (aligned e b i) := by unfold aligned; infer_instance

theorem alignment : ∀ e,
    aligned e (Blind.incident e).1 (Blind.outside e).1 ∧
    aligned e (Blind.incident e).2.1 (Blind.outside e).2.1 ∧
    aligned e (Blind.incident e).2.2.1 (Blind.outside e).2.2.1 ∧
    aligned e (Blind.incident e).2.2.2.1 (Blind.outside e).2.2.2.1 ∧
    aligned e (Blind.incident e).2.2.2.2 (Blind.outside e).2.2.2.2 := by decide

theorem incident_coeff (p : Fin 7 → F) {e b i} (h : aligned e b i) :
    rawCoeff p e b = qcoeff (p (pair e).1) (p (pair e).2) (p i) := by
  unfold rawCoeff qcoeff mass
  rw [ite_eq_left h.1]
  rcases h.2 with eq | eq | eq <;> rw [eq] <;> dsimp <;> ac_rfl

private def evaluate (p : Fin 7 → F) (x : Blind.Quad) : F :=
  qdiff (p x.1) (p x.2.1) (p x.2.2.1) (p x.2.2.2)

private def ten (a b c d f : F) : F :=
  let s := fun (x y : F) => (x-y)*(x-y)
  s a b + s a c + s a d + s a f + s b c + s b d + s b f + s c d + s c f + s d f

private theorem by_row (p : Fin 7 → F) (e : Fin 21) :
    rowDifferences p e = sumBy (evaluate p) (row e) := by
  change ten (rawCoeff p e (Blind.incident e).1) (rawCoeff p e (Blind.incident e).2.1)
      (rawCoeff p e (Blind.incident e).2.2.1) (rawCoeff p e (Blind.incident e).2.2.2.1)
      (rawCoeff p e (Blind.incident e).2.2.2.2) = _
  obtain ⟨a,b,c,d,f⟩ := alignment e
  rw [incident_coeff p a, incident_coeff p b, incident_coeff p c,
      incident_coeff p d, incident_coeff p f]
  simp only [ten, row, sumBy, List.foldr_cons, List.foldr_nil, evaluate, qdiff, add_zero, add_assoc]

private theorem by_column (p : Fin 7 → F) (i : Fin 35) :
    sumBy (evaluate p) (column i) =
      qspread (p (quartet i).1) (p (quartet i).2.1) (p (quartet i).2.2.1) (p (quartet i).2.2.2) := by
  simp only [column, sumBy, List.foldr_cons, List.foldr_nil, evaluate, qspread, add_zero, add_assoc]

end Regroup

open Regroup in
theorem spread_quartets (p : Fin 7 → F) :
    spread p = total (fun i =>
      qspread (p (quartet i).1) (p (quartet i).2.1) (p (quartet i).2.2.1) (p (quartet i).2.2.2)) := by
  rw [spread_differences, sum_eq (by_row p), ← flatten, sumBy_perm _ transpose, flatten]
  exact sum_eq (by_column p)

namespace Regroup

private def subsets {α : Type} : List α → Nat → List (List α)
  | [], 0 => [[]]
  | [], _+1 => []
  | _::_, 0 => [[]]
  | a::xs, n+1 => (subsets xs n).map (a :: ·) ++ subsets xs (n+1)

private theorem subsets_zero {α : Type} (xs : List α) : subsets xs 0 = [[]] := by
  cases xs <;> rfl

private theorem subsets_map {α β : Type} (f : α → β) (xs : List α) (n : Nat) :
    subsets (xs.map f) n = (subsets xs n).map (List.map f) := by
  induction xs generalizing n with
  | nil => cases n <;> rfl
  | cons a xs ih =>
    cases n with
    | zero => rfl
    | succ n =>
      simp only [List.map_cons, subsets, ih, List.map_append, List.map_map, Function.comp_def]

private theorem by_map {α β : Type} (f : α → β) (g : β → F) (xs : List α) :
    sumBy g (xs.map f) = sumBy (fun x => g (f x)) xs := by
  induction xs with
  | nil => rfl
  | cons a xs ih => exact congrArg (g (f a) + ·) ih

private theorem by_indices {α : Type} {n : Nat} (f : α → F) (t : Fin n → α) :
    sumBy f (List.ofFn t) = total (fun i => f (t i)) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [List.ofFn_succ, step]
    exact congrArg (f (t 0) + ·) (ih _)

private def keyList (i : Fin 35) : List (Fin 7) :=
  [(quartet i).1, (quartet i).2.1, (quartet i).2.2.1, (quartet i).2.2.2]

private theorem quartets_list :
    subsets (List.ofFn (fun i : Fin 7 => i)) 4 = List.ofFn keyList := by decide +kernel

private def value : List F → F
  | [a,b,c,d] => qspread a b c d
  | _ => 0

private theorem spread_subsets (p : Fin 7 → F) :
    spread p = sumBy value (subsets (List.ofFn p) 4) := by
  rw [spread_quartets]
  have eq : List.ofFn p = (List.ofFn (fun i : Fin 7 => i)).map p := List.map_ofFn.symm
  rw [eq, subsets_map, quartets_list, by_map, by_indices]
  rfl

private theorem flip_focal (a b c d : F) : qdiff b a c d = qdiff a b c d := by
  unfold qdiff qcoeff
  rw [add_comm b a, mul_comm b a]

private theorem flip_others (a b c d : F) : qdiff a b d c = qdiff a b c d := by
  unfold qdiff
  blind_ring

private theorem swap_first (a b c d : F) : qspread b a c d = qspread a b c d := by
  unfold qspread
  rw [flip_focal a b c d, flip_others c d a b]
  ac_rfl

private theorem swap_middle (a b c d : F) : qspread a c b d = qspread a b c d := by
  unfold qspread
  rw [flip_focal b c a d, flip_others a d b c]
  ac_rfl

private theorem swap_last (a b c d : F) : qspread a b d c = qspread a b c d := by
  unfold qspread
  rw [flip_focal c d a b, flip_others a b c d]
  ac_rfl

private def Symmetric (f : List F → F) : Prop :=
  ∀ (pre : List F) (a b : F) (post : List F),
    f (pre ++ a::b::post) = f (pre ++ b::a::post)

private theorem value_symm : Symmetric (value : List F → F) := by
  intro pre a b post
  cases pre with
  | nil =>
    cases post with
    | nil => rfl
    | cons x xs =>
      cases xs with
      | nil => rfl
      | cons y ys =>
        cases ys with
        | nil => exact swap_first b a x y
        | cons => rfl
  | cons x xs =>
    cases xs with
    | nil =>
      cases post with
      | nil => rfl
      | cons y ys =>
        cases ys with
        | nil => exact swap_middle x b a y
        | cons => rfl
    | cons y ys =>
      cases ys with
      | nil =>
        cases post with
        | nil => exact swap_last x y b a
        | cons => rfl
      | cons z zs =>
        cases zs with
        | nil => rfl
        | cons w ws => cases ws <;> rfl

private theorem sums_perm {xs ys : List F} (h : xs.Perm ys) (n : Nat)
    {f : List F → F} (hf : Symmetric f) :
    sumBy f (subsets xs n) = sumBy f (subsets ys n) := by
  induction h generalizing n f with
  | nil => rfl
  | trans _ _ hi hj => exact (hi n hf).trans (hj n hf)
  | cons x _ ih =>
    cases n with
    | zero => rfl
    | succ n =>
      simp only [subsets, sumBy_append, by_map]
      rw [ih n (f := fun z => f (x::z))
        (fun pre a b post => hf (x::pre) a b post), ih _ hf]
  | swap x y l =>
    cases n with
    | zero => rfl
    | succ n =>
      cases n with
      | zero =>
        simp only [subsets, subsets_zero, sumBy_append, by_map]
        exact add_left_comm _ _ _
      | succ n =>
        have hs : (fun z => f (y::x::z)) = (fun z => f (x::y::z)) :=
          funext (fun z => hf [] y x z)
        simp only [subsets, sumBy_append, by_map, hs]
        ac_rfl

end Regroup

open Regroup in
theorem spread_perm {p q : Fin 7 → F} (h : (List.ofFn p).Perm (List.ofFn q)) :
    spread p = spread q := by
  rw [spread_subsets, spread_subsets, sums_perm h 4 value_symm]

omit [Field F] in
/-- Sort an arbitrary input in descending order, including ties. -/
theorem sort_input [LE F] [Std.IsLinearOrder F] [DecidableLE F] (p : Fin 7 → F) :
    ∃ q, (List.ofFn p).Perm (List.ofFn q) ∧ ∀ i j : Fin 7, i ≤ j → q j ≤ q i := by
  let rel := fun a b : F => decide (b ≤ a)
  let sorted := (List.ofFn p).mergeSort rel
  have hlen : sorted.length = 7 := (List.length_mergeSort _).trans List.length_ofFn
  let q : Fin 7 → F := fun i => sorted[i.val]'(hlen.symm ▸ i.isLt)
  have eq : List.ofFn q = sorted := by
    apply List.ext_getElem (List.length_ofFn.trans hlen.symm)
    intro i hi hj
    rw [List.getElem_ofFn]
  refine ⟨q, eq.symm ▸ (List.mergeSort_perm _ rel).symm, ?_⟩
  have hs : sorted.Pairwise (fun a b => rel a b = true) := by
    apply List.pairwise_mergeSort
    · intro a b c h k
      exact decide_eq_true (Std.IsPreorder.le_trans c b a (of_decide_eq_true k) (of_decide_eq_true h))
    · intro a b
      rw [Bool.or_eq_true]
      exact (Std.IsLinearPreorder.le_total b a).imp _root_.decide_eq_true _root_.decide_eq_true
  intro i j hij
  rcases Nat.le_iff_lt_or_eq.mp (Fin.le_def.mp hij) with hlt | he
  · exact of_decide_eq_true (List.pairwise_iff_getElem.mp hs i.val j.val
      (hlen.symm ▸ i.isLt) (hlen.symm ▸ j.isLt) hlt)
  · rw [Fin.ext he]
    exact Std.IsPreorder.le_refl _

end UHM.Triples
