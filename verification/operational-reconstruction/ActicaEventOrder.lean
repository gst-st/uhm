import Std
set_option autoImplicit false

/-! The same encounter in two records denotes one event. Edges are the
given local precedences. Only nonempty paths force a comparison. A
natural rank will certify an execution, with no unit of elapsed time. -/
namespace UHM.EventOrder
universe u
variable {X : Type u} {R S : X → X → Prop} {x y z : X} {n m : Nat}

inductive Walk (R : X → X → Prop) : X → X → Nat → Prop
  | nil {x : X} : Walk R x x 0
  | step {x y z : X} {n : Nat} : Walk R x y n → R y z → Walk R x z (n+1)

def Before (R : X → X → Prop) (x y : X) := ∃ n, Walk R x y (n+1)

def Acyclic (R : X → X → Prop) := ∀ x, ¬ Before R x x

def Strict (R : X → X → Prop) :=
  (∀ x, ¬ R x x) ∧ ∀ {x y z}, R x y → R y z → R x z

theorem Walk.append (p : Walk R x y n) (q : Walk R y z m) : Walk R x z (n+m) := by
  induction q with
  | nil => exact p
  | step _ e ih => exact ih.step e

theorem Before.edge (e : R x y) : Before R x y := ⟨0, .step .nil e⟩

theorem Before.trans (p : Before R x y) (q : Before R y z) : Before R x z := by
  obtain ⟨i, a⟩ := p
  obtain ⟨j, b⟩ := q
  exact ⟨i+1+j, a.append b⟩

theorem acyclic_iff_strict (R : X → X → Prop) : Acyclic R ↔ Strict (Before R) :=
  ⟨fun h => ⟨h, fun p q => p.trans q⟩, And.left⟩

/-- Every strict order respecting the records contains the generated order. -/
theorem Before.least (p : Before R x y) (s : Strict S) (ext : ∀ {a b}, R a b → S a b) :
    S x y := by
  have aux {a b k} (w : Walk R a b k) : (k = 0 ∧ a = b) ∨ S a b := by
    induction w with
    | nil => exact .inl ⟨rfl, rfl⟩
    | step _ e ih =>
      right
      rcases ih with ⟨_, rfl⟩ | h
      · exact ext e
      exact s.2 h (ext e)
  obtain ⟨_, w⟩ := p
  exact (aux w).resolve_left fun h => Nat.succ_ne_zero _ h.1

theorem acyclic_iff_extension (R : X → X → Prop) :
    Acyclic R ↔ ∃ S, Strict S ∧ ∀ {x y}, R x y → S x y := by
  constructor
  · exact fun h => ⟨Before R, (acyclic_iff_strict R).mp h, fun e => .edge e⟩
  rintro ⟨_, s, ext⟩ x p
  exact s.1 x (p.least s ext)

def Ranking (R : X → X → Prop) (f : X → Nat) := ∀ {x y}, R x y → f x < f y

variable {f : X → Nat}

theorem Walk.growth (p : Walk R x y n) (r : Ranking R f) : f x + n ≤ f y := by
  induction p with
  | nil => exact Nat.le_refl _
  | step _ e ih => exact Nat.lt_of_le_of_lt ih (r e)

theorem Before.lt (p : Before R x y) (r : Ranking R f) : f x < f y := by
  obtain ⟨_, w⟩ := p
  have := w.growth r
  omega

theorem Ranking.acyclic (r : Ranking R f) : Acyclic R :=
  fun x p => Nat.lt_irrefl (f x) (p.lt r)

/-- There are fewer edges on a path than entries in a list covering its
endpoint and its past. Split off one occurrence of the endpoint at a time.
Repeated entries are harmless and no equality test on events is required. -/
theorem Walk.length_lt (w : Walk R x y n) (h : Acyclic R) {xs : List X}
    (last : y ∈ xs) (past : ∀ a, Before R a y → a ∈ xs) : n < xs.length := by
  induction w generalizing xs with
  | nil => exact List.length_pos_of_mem last
  | @step b c k _ e ih =>
    obtain ⟨l, t, rfl⟩ := List.mem_iff_append.mp last
    have keep (v : X) (p : Before R v c) : v ∈ l ++ t := by
      have mem := past v p
      rw [List.mem_append, List.mem_cons] at mem
      rw [List.mem_append]
      rcases mem with left | eq | right
      · exact .inl left
      · subst v
        exact False.elim (h c p)
      exact .inr right
    have shorter := ih (keep b (.edge e)) (fun v p => keep v (p.trans (.edge e)))
    rw [List.length_append, List.length_cons]
    rw [List.length_append] at shorter
    omega

/-- An explicit finite list of immediate predecessors for each event.
The set of events itself can be infinite. -/
def Predecessors (R : X → X → Prop) (prev : X → List X) :=
  ∀ a b, a ∈ prev b ↔ R a b

def Bounded (R : X → X → Prop) (cap : X → Nat) :=
  ∀ {a b n}, Walk R a b n → n ≤ cap b

private def peak (g : X → Nat) : List X → Nat
  | [] => 0
  | a :: t => max (g a) (peak g t)

private theorem le_peak (g : X → Nat) {xs : List X} (mem : x ∈ xs) :
    g x ≤ peak g xs := by
  induction xs with
  | nil => cases mem
  | cons a t ih =>
    rw [peak]
    rcases List.mem_cons.mp mem with rfl | p
    · exact Nat.le_max_left _ _
    exact Nat.le_trans (ih p) (Nat.le_max_right _ _)

private theorem peak_cases (g : X → Nat) (xs : List X) :
    peak g xs = 0 ∨ ∃ x, x ∈ xs ∧ peak g xs = g x := by
  induction xs with
  | nil => exact .inl rfl
  | cons a t ih =>
    rw [peak]
    rcases Nat.le_total (peak g t) (g a) with h | h
    · exact .inr ⟨a, List.mem_cons_self, Nat.max_eq_left h⟩
    rw [Nat.max_eq_right h]
    rcases ih with zero | ⟨x, mem, eq⟩
    · exact .inl zero
    exact .inr ⟨x, List.mem_cons_of_mem a mem, eq⟩

/-- Longest incoming path explored to at most the given number of edges. -/
def explore (prev : X → List X) : Nat → X → Nat
  | 0, _ => 0
  | k+1, b => peak (fun a => explore prev k a + 1) (prev b)

variable {prev : X → List X} {cap : X → Nat}

theorem Predecessors.attained (p : Predecessors R prev) (k : Nat) (b : X) :
    ∃ a, Walk R a b (explore prev k b) := by
  induction k generalizing b with
  | zero => exact ⟨b, .nil⟩
  | succ k ih =>
    rw [explore]
    rcases peak_cases (fun a => explore prev k a + 1) (prev b) with eq | ⟨a, mem, eq⟩
    · rw [eq]
      exact ⟨b, .nil⟩
    rw [eq]
    obtain ⟨c, w⟩ := ih a
    exact ⟨c, w.step ((p a b).mp mem)⟩

theorem Walk.le_explore (w : Walk R x y n) (p : Predecessors R prev) (fuel : n ≤ m) :
    n ≤ explore prev m y := by
  induction w generalizing m with
  | nil => exact Nat.zero_le _
  | @step a b k _ e ih =>
    cases m with
    | zero => cases fuel
    | succ m =>
      rw [explore]
      exact Nat.le_trans (Nat.succ_le_succ (ih (Nat.le_of_succ_le_succ fuel)))
        (le_peak (fun v => explore prev m v + 1) ((p a b).mpr e))

theorem Predecessors.ranking (p : Predecessors R prev) (h : Bounded R cap) :
    Ranking R (fun b => explore prev (cap b) b) := by
  intro a b e
  obtain ⟨_, w⟩ := p.attained (cap a) a
  exact (w.step e).le_explore p (h (w.step e))

theorem Ranking.bounds (r : Ranking R f) : Bounded R f := by
  intro a b k w
  have := w.growth r
  omega

/-- The cap may vary from event to event. No uniform horizon is required. -/
theorem bounded_iff (p : Predecessors R prev) :
    (∃ cap, Bounded R cap) ↔ ∃ f, Ranking R f :=
  ⟨fun ⟨_, h⟩ => ⟨_, p.ranking h⟩, fun ⟨_, r⟩ => ⟨_, r.bounds⟩⟩

theorem Ranking.dominates (r : Ranking R f) (p : Predecessors R prev) (k : Nat) (b : X) :
    explore prev k b ≤ f b := by
  obtain ⟨_, w⟩ := p.attained k b
  exact r.bounds w

section Finite

variable [DecidableRel R] {xs : List X}

private def incoming (R : X → X → Prop) [DecidableRel R] (xs : List X) (y : X) :=
  xs.filter fun x => decide (R x y)

private theorem incoming_exact (R : X → X → Prop) [DecidableRel R]
    (cover : ∀ x, x ∈ xs) : Predecessors R (incoming R xs) := by
  intro x y
  simp only [incoming, List.mem_filter, decide_eq_true_eq, cover x, true_and]

def depth (R : X → X → Prop) [DecidableRel R] (xs : List X) (x : X) :=
  explore (incoming R xs) xs.length x

theorem depth_attained (R : X → X → Prop) [DecidableRel R] (cover : ∀ x, x ∈ xs) (y : X) :
    ∃ x, Walk R x y (depth R xs y) :=
  (incoming_exact R cover).attained xs.length y

theorem depth_lt (cover : ∀ x, x ∈ xs) (h : Acyclic R) (y : X) :
    depth R xs y < xs.length := by
  obtain ⟨_, w⟩ := depth_attained R cover y
  exact w.length_lt h (cover y) (fun a _ => cover a)

theorem depth_ranking (cover : ∀ x, x ∈ xs) (h : Acyclic R) :
    Ranking R (depth R xs) := by
  have cap : Bounded R (fun _ => xs.length) :=
    fun {_ b _} w => Nat.le_of_lt (w.length_lt h (cover b) (fun a _ => cover a))
  intro a b e
  exact (incoming_exact R cover).ranking cap e

theorem depth_least (cover : ∀ x, x ∈ xs) (r : Ranking R f) (y : X) :
    depth R xs y ≤ f y := r.dominates (incoming_exact R cover) xs.length y

/-- Enumeration order and repetitions do not affect the least rank. -/
theorem depth_independent {ys : List X} (cover : ∀ x, x ∈ xs) (other : ∀ x, x ∈ ys)
    (h : Acyclic R) (y : X) : depth R xs y = depth R ys y :=
  Nat.le_antisymm (depth_least (f := depth R ys) cover (depth_ranking other h) y)
    (depth_least (f := depth R xs) other (depth_ranking cover h) y)

/-- An execution can be scheduled in at most the size of the event list.
The least feasible rank at each event is the length of an actual path. -/
theorem finite_iff (R : X → X → Prop) [DecidableRel R] (xs : List X) (cover : ∀ x, x ∈ xs) :
    Acyclic R ↔ ∃ f, Ranking R f :=
  ⟨fun h => ⟨_, depth_ranking cover h⟩, fun ⟨_, r⟩ => r.acyclic⟩

/-- Test all given edges against the computed rank. -/
def checkOrder (R : X → X → Prop) [DecidableRel R] (xs : List X) : Bool :=
  decide (∀ a, a ∈ xs → ∀ b, b ∈ xs → R a b → depth R xs a < depth R xs b)

theorem checkOrder_iff (R : X → X → Prop) [DecidableRel R] (cover : ∀ x, x ∈ xs) :
    checkOrder R xs = true ↔ Acyclic R := by
  rw [checkOrder, decide_eq_true_eq]
  constructor
  · intro ok
    have r : Ranking R (depth R xs) := fun {a b} e => ok a (cover a) b (cover b) e
    exact r.acyclic
  exact fun h _ _ _ _ e => depth_ranking cover h e

/-- Any unfinished state has an enabled event. In particular the choice of
which enabled event to execute next cannot introduce a deadlock. -/
theorem no_deadlock (cover : ∀ x, x ∈ xs) (h : Acyclic R)
    (done : X → Prop) [DecidablePred done] (pending : ∃ x, ¬ done x) :
    ∃ y, ¬ done y ∧ ∀ x, R x y → done x := by
  obtain ⟨y, waiting⟩ := pending
  generalize eq : depth R xs y = k
  induction k using Nat.strongRecOn generalizing y with
  | ind k ih =>
    by_cases earlier : ∃ a, a ∈ xs ∧ R a y ∧ ¬ done a
    · obtain ⟨a, _, e, ha⟩ := earlier
      exact ih _ (eq ▸ depth_ranking cover h e) a ha rfl
    refine ⟨y, waiting, fun a e => ?_⟩
    exact Decidable.byContradiction fun ha => earlier ⟨a, cover a, e, ha⟩

end Finite

/-- Add one requested precedence. If a walk uses the extra edge, the part
before its first use and the part after its last use are original walks. -/
theorem acyclic_insert (h : Acyclic R) (ne : x ≠ y) (no : ¬ Before R y x) :
    Acyclic (fun a b => R a b ∨ a = x ∧ b = y) := by
  have split {a b k} (w : Walk (fun a b => R a b ∨ a = x ∧ b = y) a b k) :
      Walk R a b k ∨ ∃ i j, Walk R a x i ∧ Walk R y b j := by
    induction w with
    | nil => exact .inl .nil
    | step _ edge ih =>
      rcases ih with p | ⟨i, j, left, right⟩
      · rcases edge with e | ⟨rfl, rfl⟩
        · exact .inl (p.step e)
        exact .inr ⟨_, 0, p, .nil⟩
      rcases edge with e | ⟨_, rfl⟩
      · exact .inr ⟨_, _, left, right.step e⟩
      exact .inr ⟨_, 0, left, .nil⟩
  rintro a ⟨n, w⟩
  rcases split w with p | ⟨i, j, left, right⟩
  · exact h a ⟨n, p⟩
  have back := right.append left
  generalize j + i = k at back
  cases back with
  | nil => exact ne rfl
  | step p e => exact no ⟨_, p.step e⟩

/-- For incomparable events either priority can be realized. A comparison
of ranks in any single execution does not create a causal path. -/
theorem schedule_before [DecidableEq X] [DecidableRel R] {xs : List X}
    (cover : ∀ x, x ∈ xs) (h : Acyclic R) (ne : x ≠ y) (no : ¬ Before R y x) :
    ∃ f, Ranking R f ∧ f x < f y := by
  obtain ⟨f, r⟩ := (finite_iff _ xs cover).mp (acyclic_insert h ne no)
  exact ⟨f, fun e => r (.inl e), r (.inr ⟨rfl, rfl⟩)⟩

/-- A single predecessor at each event still allows an endless past. In
this chain every finite path descends in Nat and paths to zero are unbounded. -/
theorem endless_past :
    Acyclic (fun a b : Nat => a = b+1) ∧
    ¬ ∃ f, Ranking (fun a b : Nat => a = b+1) f := by
  constructor
  · apply (acyclic_iff_extension _).mpr
    exact ⟨fun a b => b < a, ⟨Nat.lt_irrefl, fun p q => Nat.lt_trans q p⟩,
      fun e => by omega⟩
  rintro ⟨f, r⟩
  have desc (n : Nat) : f n + n ≤ f 0 := by
    induction n with
    | zero => exact Nat.le_refl _
    | succ n ih =>
      have step : f (n+1) < f n := r rfl
      omega
  have := desc (f 0 + 1)
  omega

end UHM.EventOrder
