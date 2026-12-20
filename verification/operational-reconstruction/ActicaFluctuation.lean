import Std
set_option autoImplicit false

/-! Reversible motion and a single fixed observation map. Count each
microstate exactly once. Conditional frequencies use uniform counting in
the starting fibre. The identities for the counts themselves require no
probabilistic interpretation, and the reverse experiment uses the inverse
motion. There is no assumption of mixing or of independent samples. -/

namespace UHM.Fluctuation

variable {X M : Type} {xs : List X} {f g : X → X} {n : Nat}

private theorem reorder {ys : List X} (unique : xs.Nodup) (sub : xs ⊆ ys)
    (same : xs.length = ys.length) : xs.Perm ys := by
  induction xs generalizing ys with
  | nil =>
    rw [List.length_eq_zero_iff.mp same.symm]
  | cons x xs ih =>
    obtain ⟨l, r, rfl⟩ := List.append_of_mem (sub List.mem_cons_self)
    obtain ⟨miss, rest⟩ := List.nodup_cons.mp unique
    apply List.perm_cons_append_cons x
    apply ih rest
    · intro y hy
      rcases List.mem_append.mp (sub (List.mem_cons_of_mem x hy)) with a | b
      · exact List.mem_append_left _ a
      exact List.mem_append_right _ ((List.mem_cons.mp b).resolve_left
        (fun eq => miss (eq ▸ hy)))
    · simp only [List.length_cons, List.length_append] at same ⊢
      omega

theorem retrace (undo : ∀ x, g (f x) = x) (x : X) (i : Nat) (le : i ≤ n) :
    Nat.repeat g i (Nat.repeat f n x) = Nat.repeat f (n-i) x := by
  induction i with
  | zero => rfl
  | succ i ih =>
    change g (Nat.repeat g i (Nat.repeat f n x)) = _
    rw [ih (Nat.le_of_succ_le le), show n-i = n-(i+1)+1 by omega]
    exact undo _

variable (once : xs.Nodup) (full : ∀ x, x ∈ xs) (undo : ∀ x, g (f x) = x)
include once full undo

/-- A left inverse suffices on a finite state space. -/
theorem transport (n : Nat) (p : X → Bool) :
    xs.countP (fun x => p (Nat.repeat f n x)) = xs.countP p := by
  have back (x : X) : Nat.repeat g n (Nat.repeat f n x) = x := by
    rw [retrace undo x n (Nat.le_refl n), Nat.sub_self]
    rfl
  have unique : (xs.map (Nat.repeat f n)).Nodup :=
    List.Pairwise.map _ (fun x y ne eq =>
      ne ((back x).symm.trans ((congrArg (Nat.repeat g n) eq).trans (back y)))) once
  have perm := reorder unique (ys := xs) (fun {_} _ => full _) (List.length_map _)
  exact List.countP_map.symm.trans (perm.countP_eq p)

variable [DecidableEq M] (o : X → M)

def cell (xs : List X) (o : X → M) (a : M) : List X :=
  xs.filter (fun x => decide (o x = a))

def volume (xs : List X) (o : X → M) (a : M) : Nat :=
  (cell xs o a).length

/-- Only the two endpoints are prescribed. -/
def transitions (xs : List X) (o : X → M) (f : X → X) (n : Nat) (a b : M) : Nat :=
  (cell xs o a).countP (fun x => decide (o (Nat.repeat f n x) = b))

theorem reverseTransitions (n : Nat) (a b : M) :
    transitions xs o f n a b = transitions xs o g n b a := by
  simp only [transitions, cell, List.countP_filter]
  rw [← transport once full undo n (fun y =>
    decide (o (Nat.repeat g n y) = a) && decide (o y = b))]
  apply List.countP_congr
  intro x _
  rw [retrace undo x n (Nat.le_refl n), Nat.sub_self, Bool.and_comm]
  rfl

/-- Compare the two uniform conditional transition frequencies
by cross multiplication for any pair with positive traffic. -/
theorem transitionOdds (n : Nat) (a b : M) (seen : 0 < transitions xs o f n a b)
    (u v : Nat) :
    u * (transitions xs o f n a b * volume xs o b) ≤
      v * (transitions xs o g n b a * volume xs o a) ↔
    u * volume xs o b ≤ v * volume xs o a := by
  rw [← reverseTransitions once full undo o n a b, Nat.mul_left_comm u, Nat.mul_left_comm v,
    Nat.mul_le_mul_left_iff seen]

/-- A word of n+1 readings along one actual trajectory. -/
def paths (xs : List X) (o : X → M) (f : X → X) (w : Fin (n+1) → M) : Nat :=
  xs.countP fun x => (List.finRange (n+1)).all fun i => decide (o (Nat.repeat f i.val x) = w i)

/-- The numerators agree for every word, including impossible words. -/
theorem reversePaths (w : Fin (n+1) → M) :
    paths xs o f w = paths xs o g (w ∘ Fin.rev) := by
  unfold paths
  rw [← transport once full undo n (fun y => (List.finRange (n+1)).all fun i =>
    decide (o (Nat.repeat g i.val y) = (w ∘ Fin.rev) i))]
  apply List.countP_congr
  intro x _
  have rev (i : Fin (n+1)) :
      Nat.repeat g i.val (Nat.repeat f n x) = Nat.repeat f i.rev.val x := by
    rw [retrace undo x _ (Nat.le_of_lt_succ i.isLt), Fin.val_rev, Nat.succ_sub_succ_eq_sub]
  simp only [List.all_eq_true, decide_eq_true_eq, Function.comp_apply, rev]
  constructor
  · exact fun h i _ => h i.rev (List.mem_finRange _)
  intro h i _
  simpa only [Fin.rev_rev] using h i.rev (List.mem_finRange _)

omit once undo in
theorem pathSupport (w : Fin (n+1) → M) (seen : 0 < paths xs o f w) (i : Fin (n+1)) :
    0 < volume xs o (w i) := by
  obtain ⟨x, _, readings⟩ := List.countP_pos_iff.mp seen
  exact List.length_pos_of_mem (List.mem_filter.mpr
    ⟨full (Nat.repeat f i.val x), List.all_eq_true.mp readings i (List.mem_finRange i)⟩)

/-- For a realized word from a to b, compare u times its conditional
frequency with v times the reverse frequency. Cross multiplication gives
the exact ratio |b| / |a| without division or rounding. -/
theorem pathOdds (w : Fin (n+1) → M) (seen : 0 < paths xs o f w) (u v : Nat) :
    u * (paths xs o f w * volume xs o (w (Fin.last n))) ≤
      v * (paths xs o g (w ∘ Fin.rev) * volume xs o (w 0)) ↔
    u * volume xs o (w (Fin.last n)) ≤ v * volume xs o (w 0) := by
  rw [← reversePaths once full undo o w, Nat.mul_left_comm u, Nat.mul_left_comm v,
    Nat.mul_le_mul_left_iff seen]

theorem transitionBound (n : Nat) (a b : M) :
    transitions xs o f n a b ≤ volume xs o b := by
  rw [reverseTransitions once full undo o]
  exact List.countP_le_length

theorem transitionSharp (n : Nat) (a b : M) :
    transitions xs o f n a b = volume xs o b ↔ ∀ y, o y = b → o (Nat.repeat g n y) = a := by
  rw [reverseTransitions once full undo o]
  simp only [transitions, volume, List.countP_eq_length, cell, List.mem_filter, full,
    true_and, decide_eq_true_eq]

omit once full undo in
private theorem unionCount (states : List X) (p q : X → Bool) :
    states.countP (fun x => p x || q x) + states.countP (fun x => p x && q x) =
      states.countP p + states.countP q := by
  induction states with
  | nil => rfl
  | cons x tail ih =>
    cases hp : p x <;> cases hq : q x <;> simp [hp, hq] <;> omega

omit once full undo in
private theorem never {states : List X} {p : X → Bool}
    (off : ∀ x ∈ states, p x ≠ true) : states.countP p = 0 := by
  apply Nat.eq_zero_of_not_pos
  intro pos
  obtain ⟨x, hx, on⟩ := List.countP_pos_iff.mp pos
  exact off x hx on

omit once full undo in
private theorem unionBound {I : Type} (states : List X) (items : List I) (p : I → X → Bool)
    (k bound : Nat) (each : ∀ i ∈ items, k * states.countP (p i) ≤ bound) :
    k * states.countP (fun x => items.any fun i => p i x) ≤ items.length * bound := by
  induction items with
  | nil =>
    simp only [List.any_nil]
    rw [never (fun _ _ => Bool.false_ne_true), Nat.mul_zero]
    exact Nat.zero_le _
  | cons i rest ih =>
    have sub := unionCount states (p i) (fun x => rest.any fun j => p j x)
    have le := Nat.le_trans (Nat.le_add_right _ _) (Nat.le_of_eq sub)
    simp only [List.any_cons, List.length_cons]
    apply Nat.le_trans (Nat.mul_le_mul_left k le)
    rw [Nat.mul_add, Nat.succ_mul, Nat.add_comm _ bound]
    exact Nat.add_le_add (each i List.mem_cons_self)
      (ih (fun j hj => each j (List.mem_cons_of_mem _ hj)))

/-- Count starts in a whose state at time n lies in one of the target cells. -/
def arrivals (xs : List X) (o : X → M) (f : X → X) (n : Nat) (a : M)
    (targets : List M) : Nat :=
  (cell xs o a).countP fun x => targets.any fun b => decide (o (Nat.repeat f n x) = b)

/-- For k > 0 and |a| > 0 the conditional fraction is at most d/k,
where d is the number of listed targets. Duplicate targets are allowed. -/
theorem arrivalBound (n k : Nat) (a : M) (targets : List M)
    (small : ∀ b ∈ targets, k * volume xs o b ≤ volume xs o a) :
    k * arrivals xs o f n a targets ≤ targets.length * volume xs o a := by
  apply unionBound _ targets (fun b x => decide (o (Nat.repeat f n x) = b))
  exact fun b hb => Nat.le_trans
    (Nat.mul_le_mul_left k (transitionBound once full undo o n a b)) (small b hb)

/-- Equality holds for distinct targets exactly at the size threshold
when every point in each of them comes from a. -/
theorem arrivalSharp (n k : Nat) (a : M) (targets : List M) (unique : targets.Nodup)
    (size : ∀ b ∈ targets, k * volume xs o b = volume xs o a)
    (reached : ∀ y, o y ∈ targets → o (Nat.repeat g n y) = a) :
    k * arrivals xs o f n a targets = targets.length * volume xs o a := by
  induction targets with
  | nil =>
    unfold arrivals
    simp only [List.any_nil]
    rw [never (fun _ _ => Bool.false_ne_true), Nat.mul_zero, List.length_nil, Nat.zero_mul]
  | cons b rest ih =>
    obtain ⟨miss, uniq⟩ := List.nodup_cons.mp unique
    have disjoint := unionCount (cell xs o a) (fun x => decide (o (Nat.repeat f n x) = b))
      (fun x => rest.any fun c => decide (o (Nat.repeat f n x) = c))
    rw [never (p := fun x => decide (o (Nat.repeat f n x) = b) &&
        rest.any fun c => decide (o (Nat.repeat f n x) = c)), Nat.add_zero] at disjoint
    · have step := (transitionSharp once full undo o n a b).mpr
        (fun y h => reached y (List.mem_cons.mpr (.inl h)))
      have tail := ih uniq (fun c hc => size c (List.mem_cons_of_mem _ hc))
        (fun y hy => reached y (List.mem_cons_of_mem _ hy))
      simp only [arrivals, List.any_cons, List.length_cons, disjoint, Nat.mul_add, Nat.succ_mul]
      rw [Nat.add_comm _ (volume xs o a)]
      unfold transitions at step
      unfold arrivals at tail
      rw [step, size b List.mem_cons_self, tail]
    intro x _ h
    obtain ⟨eq, any⟩ := Bool.and_eq_true_iff.mp h
    obtain ⟨c, hc, h⟩ := List.any_eq_true.mp any
    exact miss (((of_decide_eq_true h).symm.trans (of_decide_eq_true eq)) ▸ hc)

/-- For k positive, select all occupied cells at most 1/k as large as a, using the
observation map alone. The catalogue is independent of the motion. -/
def smallCells (xs : List X) (o : X → M) (a : M) (k : Nat) : List M :=
  (xs.map o).eraseDups.filter (fun b => decide (k * volume xs o b ≤ volume xs o a))

/-- Count each start at most once, even if it drops repeatedly.
The comparison is always to the original cell a. -/
def drops (xs : List X) (o : X → M) (f : X → X) (a : M) (k : Nat)
    (times : List Nat) : Nat :=
  (cell xs o a).countP fun x => times.any fun t =>
    decide (k * volume xs o (o (Nat.repeat f t x)) ≤ volume xs o a)

/-- For H observation times and d small cells the uniform conditional
fraction with at least one drop is at most H*d/k when |a| and k are
positive. A singleton list gives the single-time bound. -/
theorem dropBound (a : M) (k : Nat) (times : List Nat) :
    k * drops xs o f a k times ≤ times.length * (smallCells xs o a k).length * volume xs o a := by
  rw [Nat.mul_assoc]
  apply unionBound _ times (fun t x =>
    decide (k * volume xs o (o (Nat.repeat f t x)) ≤ volume xs o a))
  intro t _
  have small (b : M) (hb : b ∈ smallCells xs o a k) : k * volume xs o b ≤ volume xs o a :=
    of_decide_eq_true (List.mem_filter.mp hb).2
  apply Nat.le_trans _ (arrivalBound once full undo o t k a _ small)
  apply Nat.mul_le_mul_left
  apply Nat.le_of_eq
  apply List.countP_congr
  intro x _
  simp only [List.any_eq_true, decide_eq_true_eq]
  constructor
  · intro h
    refine ⟨o (Nat.repeat f t x), List.mem_filter.mpr ⟨?_, decide_eq_true h⟩, rfl⟩
    exact List.mem_eraseDups.mpr (List.mem_map.mpr ⟨_, full _, rfl⟩)
  rintro ⟨b, hb, eq⟩
  rw [eq]
  exact small b hb

end UHM.Fluctuation
