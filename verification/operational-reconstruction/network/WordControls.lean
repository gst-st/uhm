import WordResponse
set_option autoImplicit false

/-! The same ordered-pair experiment separates the two extra hypotheses
of WordResponse.Experiment. Each occurrence of a first-axis command
is paired with all strictly later second-axis commands. -/
namespace OperationalNetwork.WordControls
open WordResponse

variable {A : Type}

def weight (v : A → Int) : List A → Int
  | [] => 0
  | a :: w => v a + weight v w

def pairs (u v : A → Int) : List A → Int
  | [] => 0
  | a :: w => u a * weight v w + pairs u v w

theorem weight_last (v : A → Int) (w : List A) (b : A) :
    weight v (w ++ [b]) = weight v w + v b := by
  induction w with
  | nil => simp [weight]
  | cons a w ih => simp only [List.cons_append, weight, ih, Int.add_assoc]

/-- The endpoint test measures exactly one pair, whatever the middle word. -/
theorem pairLaw (u v : A → Int) : PairLaw (pairs u v) := by
  refine ⟨rfl, fun a b w => ?_⟩
  simp only [effect, List.cons_append, List.nil_append, pairs, weight_last, weight,
    Int.add_zero, Int.mul_zero, Int.mul_add]
  omega

/-- Both controls distinguish the orders after every continuation, even
though the two orders have identical rows of future pair corrections. -/
theorem orderPersists {q : List A → Int} (h : PairLaw q) (a b : A)
    (different : effect q [a] [b] ≠ effect q [b] [a]) :
    (∀ t, effect q [a,b] t = effect q [b,a] t) ∧
    ∀ t, q ([a,b] ++ t) ≠ q ([b,a] ++ t) := by
  have rows (t : List A) : effect q [a,b] t = effect q [b,a] t := by
    change effect q ([a] ++ [b]) t = effect q ([b] ++ [a]) t
    rw [h.left,h.left,Int.add_comm]
  refine ⟨rows,fun t same => ?_⟩
  have k := rows t
  simp only [effect, List.cons_append, List.nil_append] at different k same
  omega

namespace Forward

-- false denotes X, true denotes Y. Each ordered XY pair contributes one.
def x : Bool → Int := fun b => if b then 0 else 1
def y : Bool → Int := fun b => if b then 1 else 0
def read := pairs x y

private theorem lower (w : List Bool) : 0 ≤ weight y w ∧ 0 ≤ read w := by
  unfold read
  induction w with
  | nil => decide
  | cons a w ih =>
    have hx : 0 ≤ x a := by cases a <;> decide
    have hy : 0 ≤ y a := by cases a <;> decide
    exact ⟨Int.add_nonneg hy ih.1, Int.add_nonneg (Int.mul_nonneg hx ih.1) ih.2⟩

/-- Even a single initial X cannot be erased. Appending Y exposes it. -/
theorem noEraser (w : List Bool) : ¬ Erases read (false :: w) := by
  intro h
  have e := h.2.2 true
  have l := (lower w).1
  have r := (lower (w ++ [true])).2
  unfold read at e r
  simp only [List.cons_append, pairs, weight_last] at e
  change 1 * (weight y w + 1) + pairs x y (w ++ [true]) = 0 at e
  omega

theorem withoutCancel :
    PairLaw read ∧ (∃ floor, ∀ w, floor ≤ read w) ∧
    ¬ (∀ a, ∃ u, Erases read (a :: u)) ∧
    effect read [false] [true] ≠ effect read [true] [false] ∧
    effect read [false] [false] = 0 ∧ read [false,true] ≠ read [true] := by
  refine ⟨pairLaw x y, ⟨0, fun w => (lower w).2⟩, ?_, by decide⟩
  intro h
  obtain ⟨w, e⟩ := h false
  exact noEraser w e

theorem order :
    (∀ t, effect read [false,true] t = effect read [true,false] t) ∧
    ∀ t, read ([false,true] ++ t) ≠ read ([true,false] ++ t) :=
  orderPersists withoutCancel.1 false true (by decide)

end Forward

namespace Signed

inductive Command where
  | x | y | negX | negY
open Command

def first : Command → Int
  | x => 1
  | negX => -1
  | _ => 0

def second : Command → Int
  | y => 1
  | negY => -1
  | _ => 0

def opposite : Command → Command
  | x => negX
  | y => negY
  | negX => x
  | negY => y

def read := pairs first second

/-- The same one-letter eraser works in both calibrations. -/
theorem eraser (a : Command) : Erases read [a, opposite a] := by
  refine ⟨?_, fun b => ?_, fun b => ?_⟩
  · cases a <;> decide
  · cases a <;> cases b <;> decide
  · cases a <;> cases b <;> decide

theorem descending (n : Nat) :
    read (List.replicate n negX ++ [y]) = -(n : Int) := by
  have constant (k : Nat) : weight second (List.replicate k negX ++ [y]) = 1 := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [List.replicate_succ, List.cons_append, weight, ih]
      rfl
  unfold read
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ, List.cons_append, pairs, constant, ih]
    change -1 * 1 + -(n : Int) = _
    omega

theorem withoutBound :
    PairLaw read ∧ (∀ a, ∃ u, Erases read (a :: u)) ∧
    ¬ (∃ floor, ∀ w, floor ≤ read w) ∧
    effect read [x] [y] ≠ effect read [y] [x] ∧
    effect read [negX,y] [negX,y] < 0 := by
  refine ⟨pairLaw first second, fun a => ⟨[opposite a], eraser a⟩, ?_, by decide⟩
  rintro ⟨floor, bound⟩
  have h := bound (List.replicate ((-floor).toNat + 1) negX ++ [y])
  rw [descending] at h
  omega

theorem order :
    (∀ t, effect read [x,y] t = effect read [y,x] t) ∧
    ∀ t, read ([x,y] ++ t) ≠ read ([y,x] ++ t) :=
  orderPersists withoutBound.1 x y (by decide)

end Signed

#print axioms Forward.withoutCancel
#print axioms Forward.order
#print axioms Signed.withoutBound
#print axioms Signed.order

end OperationalNetwork.WordControls
