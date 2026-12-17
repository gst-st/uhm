import TripleRegroup
import TriplePositive

/-! Replace the seven populations by their successive gaps. Sorting is
performed on labelled entries, so equal populations are never merged. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring AddCommGroup
open AddCommMonoid (add_left_comm)
open Poly

def populations {R : Type} [Add R] (v : Vec R) : Fin 7 → R
  | 0 => v .a + (v .b + (v .c + (v .d + (v .e + (v .f + v .g)))))
  | 1 => v .b + (v .c + (v .d + (v .e + (v .f + v .g))))
  | 2 => v .c + (v .d + (v .e + (v .f + v .g)))
  | 3 => v .d + (v .e + (v .f + v .g))
  | 4 => v .e + (v .f + v .g)
  | 5 => v .f + v .g
  | 6 => v .g

variable {F : Type} [Field F] {p q : Fin 7 → F}

private theorem total_list {n : Nat} (x : Fin n → F) :
    total x = (List.ofFn x).foldr (· + ·) 0 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [step, List.ofFn_succ, List.foldr_cons, ih]

private theorem total_perm {xs ys : List F} (h : xs.Perm ys) :
    xs.foldr (· + ·) 0 = ys.foldr (· + ·) 0 := by
  induction h with
  | nil => rfl
  | cons x _ ih => exact congrArg (x + ·) ih
  | swap x y l => exact add_left_comm y x (l.foldr (· + ·) 0)
  | trans _ _ ih jh => exact ih.trans jh

private def gaps (x : Fin 7 → F) : Vec F :=
  vec (x 0 - x 1) (x 1 - x 2) (x 2 - x 3) (x 3 - x 4)
    (x 4 - x 5) (x 5 - x 6) (x 6)

private theorem from_gaps (x : Fin 7 → F) : populations (gaps x) = x := by
  funext i
  match i with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 => simp only [populations, gaps, vec, sub_add_cancel]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

omit [LE F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] in
theorem prepared_perm (hp : Prepared p) (h : (List.ofFn p).Perm (List.ofFn q)) :
    Prepared q := by
  constructor
  · intro j
    have hj := h.mem_iff.mpr (List.mem_ofFn.mpr (show ∃ i, q i = q j from ⟨j,rfl⟩))
    obtain ⟨i,hi⟩ := List.mem_ofFn.mp hj
    rw [← hi]
    exact hp.1 i
  · rw [total_list, ← total_perm h, ← total_list]
    exact hp.2

theorem prepared_sorted [DecidableLE F] (hp : Prepared p) :
    ∃ v : Vec F, (∀ i, 0 ≤ v i) ∧ Prepared (populations v) ∧
      spread p = spread (populations v) := by
  obtain ⟨q,h,hq⟩ := sort_input p
  have ok := prepared_perm hp h
  refine ⟨gaps q, ?_, ?_⟩
  · intro i
    cases i with
    | a => exact OrderedAdd.sub_nonneg_iff.mpr (hq 0 1 (by decide))
    | b => exact OrderedAdd.sub_nonneg_iff.mpr (hq 1 2 (by decide))
    | c => exact OrderedAdd.sub_nonneg_iff.mpr (hq 2 3 (by decide))
    | d => exact OrderedAdd.sub_nonneg_iff.mpr (hq 3 4 (by decide))
    | e => exact OrderedAdd.sub_nonneg_iff.mpr (hq 4 5 (by decide))
    | f => exact OrderedAdd.sub_nonneg_iff.mpr (hq 5 6 (by decide))
    | g => exact Preorder.le_of_lt (ok.1 6)
  · rw [from_gaps]
    exact ⟨ok, spread_perm h⟩

end UHM.Triples
