import Std

/-! A packing bound for adaptive binary reports with at most one flipped
answer. An arbitrary binary question may be repeated at any node. -/
set_option autoImplicit false
namespace UHM.ReportBound

inductive Tree (α : Type) : Nat → Type where
  | done : Tree α 0
  | ask {n : Nat} (question : α → Bool) (next : Bool → Tree α n) : Tree α (n + 1)

variable {α : Type} {n : Nat}

/-- Index zero means no flip. Index k > 0 flips the answer when k
questions remain. The next question always follows the reported bit. -/
def run : {n : Nat} → Tree α n → α → Nat → List Bool
  | _, .done, _, _ => []
  | _, .ask (n := m) q next, x, e =>
    if e = m + 1 then
      (!(q x)) :: run (next (!(q x))) x 0
    else
      q x :: run (next (q x)) x e

def Recovers (t : Tree α n) (decode : List Bool → α) (x : α) : Prop :=
  ∀ e, e ≤ n → decode (run t x e) = x

def Correct (t : Tree α n) (decode : List Bool → α) : Prop :=
  ∀ x, Recovers t decode x

theorem run_length (t : Tree α n) (x : α) (e : Nat) : (run t x e).length = n := by
  induction t generalizing e with
  | done => rfl
  | ask q next ih =>
    rw [run]
    split <;> simp only [List.length_cons, ih]

/-- The earliest discrepancy distinguishes two schedules even if all
later questions on the two paths differ. -/
theorem distinct (t : Tree α n) (x : α) {e f : Nat}
    (he : e ≤ n) (hf : f ≤ n) (same : run t x e = run t x f) : e = f := by
  induction t generalizing e f with
  | done => omega
  | @ask m q next ih =>
    rw [run, run] at same
    by_cases a : e = m + 1
    · by_cases b : f = m + 1
      · exact a.trans b.symm
      rw [ite_eq_left a, ite_eq_right b] at same
      exact False.elim ((Bool.eq_not_self _).mp (List.cons.inj same).1.symm)
    by_cases b : f = m + 1
    · rw [ite_eq_right a, ite_eq_left b] at same
      exact False.elim ((Bool.eq_not_self _).mp (List.cons.inj same).1)
    rw [ite_eq_right a, ite_eq_right b] at same
    exact ih (q x) (by omega) (by omega) (List.cons.inj same).2

private def histories (t : Tree α n) (x : α) : List (List Bool) :=
  (List.finRange (n + 1)).map (fun e => run t x e.val)

private theorem distinct_histories (t : Tree α n) (x : α) : (histories t x).Nodup := by
  apply List.pairwise_map.mpr
  apply List.Pairwise.imp _ (List.nodup_finRange _)
  intro e f ne same
  exact ne (Fin.ext (distinct t x (Nat.le_of_lt_succ e.isLt) (Nat.le_of_lt_succ f.isLt) same))

private theorem readback {t : Tree α n} {decode : List Bool → α}
    {x : α} (h : Recovers t decode x) {w : List Bool} (hw : w ∈ histories t x) : decode w = x := by
  obtain ⟨e, _, rfl⟩ := List.mem_map.mp hw
  exact h e.val (Nat.le_of_lt_succ e.isLt)

private theorem disjoint_histories {t : Tree α n} {decode : List Bool → α}
    {xs : List α} (hx : xs.Nodup) (h : ∀ x ∈ xs, Recovers t decode x) :
    (xs.flatMap (histories t)).Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x xs ih =>
    obtain ⟨fresh, rest⟩ := List.nodup_cons.mp hx
    have tail : ∀ y ∈ xs, Recovers t decode y := fun y hy => h y (List.mem_cons_of_mem x hy)
    rw [List.flatMap_cons]
    refine List.nodup_append.mpr ⟨distinct_histories t x, ih rest tail, ?_⟩
    rintro u hu v hv rfl
    obtain ⟨y, hy, hv⟩ := List.mem_flatMap.mp hv
    have e : x = y :=
      (readback (h x List.mem_cons_self) hu).symm.trans (readback (tail y hy) hv)
    exact fresh (e.symm ▸ hy)

private theorem count (t : Tree α n) (xs : List α) :
    (xs.flatMap (histories t)).length = xs.length * (n + 1) := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rw [List.flatMap_cons, List.length_append, ih, List.length_cons, Nat.succ_mul]
    simp only [histories, List.length_map, List.length_finRange, Nat.add_comm]

private def words : Nat → List (List Bool)
  | 0 => [[]]
  | m + 1 => (words m).map (false :: ·) ++ (words m).map (true :: ·)

private theorem count_words (m : Nat) : (words m).length = 2 ^ m := by
  induction m with
  | zero => rfl
  | succ m ih =>
    rw [words, List.length_append, List.length_map, List.length_map, ih, Nat.pow_succ,
      Nat.mul_two]

private theorem in_words (w : List Bool) : w ∈ words w.length := by
  induction w with
  | nil => simp [words]
  | cons b w ih =>
    rw [List.length_cons, words, List.mem_append]
    cases b
    · exact Or.inl (List.mem_map.mpr ⟨w, ih, rfl⟩)
    · exact Or.inr (List.mem_map.mpr ⟨w, ih, rfl⟩)

/-- Remove one occurrence of the head by splitting the target list.
This uses neither decidable equality on objects nor a choice of indices. -/
private theorem fit {xs ys : List α} (hx : xs.Nodup) (sub : xs ⊆ ys) :
    xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => exact Nat.zero_le _
  | cons x xs ih =>
    obtain ⟨fresh, rest⟩ := List.nodup_cons.mp hx
    obtain ⟨left, right, rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    have tail : xs ⊆ left ++ right := by
      intro y hy
      apply List.mem_append.mpr
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem x hy)) with h | h
      · exact Or.inl h
      · exact Or.inr ((List.mem_cons.mp h).resolve_left (fun eq => fresh (eq ▸ hy)))
    have smaller := ih rest tail
    rw [List.length_append] at smaller
    rw [List.length_cons, List.length_append, List.length_cons]
    omega

/-- For any list of distinct objects, the decoder must assign n+1
different length-n histories to each object. -/
theorem packing {t : Tree α n} {decode : List Bool → α} {xs : List α}
    (hx : xs.Nodup) (h : ∀ x ∈ xs, Recovers t decode x) :
    xs.length * (n + 1) ≤ 2 ^ n := by
  rw [← count t xs, ← count_words]
  apply fit (disjoint_histories hx h)
  intro w hw
  obtain ⟨x, _, hxw⟩ := List.mem_flatMap.mp hw
  obtain ⟨e, _, rfl⟩ := List.mem_map.mp hxw
  simpa only [run_length] using in_words (run t x e.val)

theorem finite_packing {m : Nat} {t : Tree (Fin m) n} {decode : List Bool → Fin m}
    (h : Correct t decode) : m * (n + 1) ≤ 2 ^ n := by
  simpa only [List.length_finRange] using packing (List.nodup_finRange m) (fun x _ => h x)

private theorem depth (bound : 16 * (n + 1) ≤ 2 ^ n) : 7 ≤ n := by
  by_cases hsmall : n < 7
  · have impossible : ∀ i : Fin 7, 2 ^ i.val < 16 * (i.val + 1) := by decide
    exact False.elim (Nat.not_lt_of_ge bound (impossible ⟨n, hsmall⟩))
  omega

theorem seven_required {t : Tree (Fin 16) n} {decode : List Bool → Fin 16}
    (h : Correct t decode) : 7 ≤ n :=
  depth (finite_packing h)

/-- A family may sit inside a larger type, for example a set of sign
tables. The decoder need only recover the sixteen specified objects. -/
theorem seven_required_on {t : Tree α n} {decode : List Bool → α}
    {objects : Fin 16 → α} (inj : Function.Injective objects)
    (h : ∀ i, Recovers t decode (objects i)) : 7 ≤ n := by
  have unique : ((List.finRange 16).map objects).Nodup := by
    apply List.pairwise_map.mpr
    exact List.Pairwise.imp (fun ne eq => ne (inj eq)) (List.nodup_finRange 16)
  have recovers : ∀ x ∈ (List.finRange 16).map objects, Recovers t decode x := by
    intro x hx
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
    exact h i
  apply depth
  simpa only [List.length_map, List.length_finRange] using packing unique recovers

end UHM.ReportBound
