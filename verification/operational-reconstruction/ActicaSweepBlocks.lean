import Std
set_option autoImplicit false

/-! Finite contact schedules with replacement. A repeated entry in the
alphabet is a separate ticket, even when both tickets act identically. -/
namespace UHM.SweepBlocks

universe u v
variable {X : Type u} {A : Type v}

def words (alphabet : List A) : Nat → List (List A)
  | 0 => [[]]
  | n + 1 => alphabet.flatMap fun a => (words alphabet n).map (a :: ·)

theorem length_words (alphabet : List A) (n : Nat) :
    (words alphabet n).length = alphabet.length ^ n := by
  induction n with
  | zero => simp [words]
  | succ n ih =>
    simp only [words, List.length_flatMap, List.length_map, ih, List.map_const',
      List.sum_replicate_nat, Nat.pow_succ, Nat.mul_comm]

theorem mem_words {alphabet word : List A} {n : Nat} :
    word ∈ words alphabet n ↔ word.length = n ∧ ∀ a ∈ word, a ∈ alphabet := by
  induction n generalizing word with
  | zero =>
    rw [words, List.mem_singleton, List.length_eq_zero_iff]
    exact ⟨by rintro rfl; exact ⟨rfl, fun _ h => (List.not_mem_nil h).elim⟩, And.left⟩
  | succ n ih =>
    rw [words, List.mem_flatMap]
    constructor
    · rintro ⟨a, ha, mem⟩
      obtain ⟨w, hw, rfl⟩ := List.mem_map.mp mem
      obtain ⟨len, allowed⟩ := ih.mp hw
      exact ⟨congrArg Nat.succ len, List.forall_mem_cons.mpr ⟨ha, allowed⟩⟩
    · rintro ⟨len, allowed⟩
      cases word with
      | nil => cases len
      | cons a w =>
        obtain ⟨ha, hw⟩ := List.forall_mem_cons.mp allowed
        exact ⟨a, ha, List.mem_map.mpr ⟨w, ih.mpr ⟨Nat.succ.inj len, hw⟩, rfl⟩⟩

/-- Exact splitting, preserving order and all ticket multiplicities. -/
theorem words_add (alphabet : List A) (m n : Nat) :
    words alphabet (m + n) =
      (words alphabet m).flatMap fun w => (words alphabet n).map (w ++ ·) := by
  induction m with
  | zero => simp [words]
  | succ m ih =>
    simp only [Nat.succ_add, words, ih, List.map_flatMap, List.flatMap_assoc,
      List.flatMap_map, List.map_map, Function.comp_def, List.cons_append]

/-- Under absorption, a final failure means no prefix reached Good. -/
def misses (step : X → A → X) (Good : X → Prop) [DecidablePred Good]
    (alphabet : List A) (x : X) (n : Nat) : Nat :=
  (words alphabet n).countP fun w => decide (¬ Good (w.foldl step x))

theorem misses_add (step : X → A → X) (Good : X → Prop) [DecidablePred Good]
    (alphabet : List A) (x : X) (m n : Nat) :
    misses step Good alphabet x (m + n) =
      ((words alphabet m).map fun w => misses step Good alphabet (w.foldl step x) n).sum := by
  simp only [misses, words_add, List.countP_flatMap, Function.comp_def, List.countP_map,
    List.foldl_append]

variable {step : X → A → X} {Good : X → Prop} {alphabet word : List A} {m : Nat}

theorem fold_good (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    (allowed : ∀ a ∈ word, a ∈ alphabet) {x : X} (start : Good x) :
    Good (word.foldl step x) := by
  induction word generalizing x with
  | nil => exact start
  | cons a w ih =>
    exact ih (fun b hb => allowed b (.tail a hb)) (absorb x start a (allowed a (.head w)))

theorem missed_iff (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    (allowed : ∀ a ∈ word, a ∈ alphabet) (x : X) :
    ¬ Good (word.foldl step x) ↔ ∀ w, List.IsPrefix w word → ¬ Good (w.foldl step x) := by
  refine ⟨?_, fun h => h word (List.prefix_refl _)⟩
  rintro miss w ⟨suffix, rfl⟩ hit
  rw [List.foldl_append] at miss
  exact miss (fold_good absorb (word := suffix)
    (fun a ha => allowed a (List.mem_append_right w ha)) hit)

variable [DecidablePred Good]

-- A direct induction keeps the zero-count argument constructive.
private theorem count_zero {p : A → Bool} {l : List A} (none : ∀ a ∈ l, p a ≠ true) :
    l.countP p = 0 := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    obtain ⟨head, tail⟩ := List.forall_mem_cons.mp none
    rw [List.countP_cons, ite_eq_right head, ih tail]

theorem misses_of_good (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    {x : X} (start : Good x) (n : Nat) : misses step Good alphabet x n = 0 := by
  apply count_zero
  intro w hw miss
  exact of_decide_eq_true miss (fold_good absorb (mem_words.mp hw).2 start)

private theorem sum_omit_zero {f : X → Nat} {l : List X} {x : X} {b : Nat}
    (inside : x ∈ l) (zero : f x = 0) (bound : ∀ y, f y ≤ b) :
    (l.map f).sum ≤ (l.length - 1) * b := by
  have total (ys : List X) : (ys.map f).sum ≤ ys.length * b := by
    induction ys with
    | nil => simp
    | cons y ys ih =>
      rw [List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul, Nat.add_comm]
      exact Nat.add_le_add ih (bound y)
  obtain ⟨left, right, rfl⟩ := List.append_of_mem inside
  simp only [List.map_append, List.map_cons, List.sum_append, List.sum_cons, zero,
    Nat.zero_add, List.length_append, List.length_cons, ← Nat.add_assoc, Nat.add_sub_cancel,
    Nat.add_mul]
  exact Nat.add_le_add (total left) (total right)

/-- One successful first block contributes no failures for any suffix.
The other blocks may lead to arbitrary, different starting states. -/
theorem misses_le_tail (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    (allowed : ∀ a ∈ word, a ∈ alphabet) (len : word.length = m)
    (sweep : ∀ x, Good (word.foldl step x)) (x : X) (t r : Nat) :
    misses step Good alphabet x (m * t + r) ≤
      (alphabet.length ^ m - 1) ^ t * alphabet.length ^ r := by
  induction t generalizing x with
  | zero =>
    simp only [Nat.mul_zero, Nat.zero_add, Nat.pow_zero, Nat.one_mul, ← length_words]
    exact List.countP_le_length
  | succ t ih =>
    rw [Nat.mul_succ, Nat.add_comm (m * t), Nat.add_assoc, misses_add, Nat.pow_succ,
      Nat.mul_comm _ (alphabet.length ^ m - 1), Nat.mul_assoc, ← length_words alphabet m]
    exact sum_omit_zero (mem_words.mpr ⟨len, allowed⟩)
      (misses_of_good absorb (sweep x) _)
      (fun w => by simpa only [length_words] using ih (w.foldl step x))

theorem misses_le (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    (allowed : ∀ a ∈ word, a ∈ alphabet) (len : word.length = m)
    (sweep : ∀ x, Good (word.foldl step x)) (x : X) (t : Nat) :
    misses step Good alphabet x (m * t) ≤ (alphabet.length ^ m - 1) ^ t := by
  simpa using misses_le_tail absorb allowed len sweep x t 0

/-- Integer form of a geometric decay estimate, including b = 1. -/
private theorem geometric {b : Nat} (hb : 0 < b) (k : Nat) :
    k * (b - 1) ^ (b * k) < b ^ (b * k) := by
  have decay (t : Nat) : (b + t) * (b - 1) ^ t ≤ b * b ^ t := by
    induction t with
    | zero => simp
    | succ t ih =>
      have grow : (b + t.succ) * (b - 1) ≤ (b + t) * b := by
        rw [Nat.add_succ, Nat.succ_mul, Nat.mul_sub, Nat.mul_one]
        have := Nat.le_mul_of_pos_right (b + t) hb
        omega
      rw [Nat.pow_succ', ← Nat.mul_assoc, Nat.pow_succ, ← Nat.mul_assoc]
      refine Nat.le_trans (Nat.mul_le_mul_right _ grow) ?_
      rw [Nat.mul_right_comm]
      exact Nat.mul_le_mul_right b ih
  have h : (k + 1) * (b - 1) ^ (b * k) ≤ b ^ (b * k) := by
    apply Nat.le_of_mul_le_mul_left _ hb
    rw [← Nat.mul_assoc, Nat.mul_succ, Nat.add_comm (b * k)]
    exact decay (b * k)
  rw [Nat.succ_mul] at h
  have pos : 0 < b ^ (b * k) := Nat.pow_pos hb
  by_cases hz : (b - 1) ^ (b * k) = 0
  · simpa [hz] using pos
  omega

/-- For every positive k the fraction of failures is strictly below
1/k from the displayed length onward, uniformly in the initial state. -/
theorem misses_small (absorb : ∀ x, Good x → ∀ a ∈ alphabet, Good (step x a))
    (allowed : ∀ a ∈ word, a ∈ alphabet) (len : word.length = m)
    (sweep : ∀ x, Good (word.foldl step x)) (nonempty : 0 < alphabet.length)
    (x : X) (k n : Nat) (hn : m * (alphabet.length ^ m * k) ≤ n) :
    k * misses step Good alphabet x n < alphabet.length ^ n := by
  obtain ⟨r, rfl⟩ := Nat.exists_eq_add_of_le hn
  refine Nat.lt_of_le_of_lt (Nat.mul_le_mul_left k
    (misses_le_tail absorb allowed len sweep x _ r)) ?_
  rw [← Nat.mul_assoc, Nat.pow_add, Nat.pow_mul alphabet.length m]
  exact Nat.mul_lt_mul_of_pos_right (geometric (Nat.pow_pos nonempty) k) (Nat.pow_pos nonempty)

end UHM.SweepBlocks
