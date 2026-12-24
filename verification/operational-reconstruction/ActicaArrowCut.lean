import InquiryWaiting
set_option autoImplicit false

/-! A permanent difference in the current reading. The graph on readings may
stitch edges with different hidden witnesses. An observed path need not lift.
Only forward *physical* paths are used to count progress. -/
namespace UHM.ArrowCut
open OperationalNetwork.Inquiry.Waiting (Path)

variable {X O V : Type} {G : X → X → Prop} {o : X → O} {x y : X}

def Image (G : X → X → Prop) (o : X → O) (u v : O) : Prop :=
  ∃ a b, G a b ∧ o a = u ∧ o b = v

def Persistent (G : X → X → Prop) (o : X → O) (P : O → Prop) : Prop :=
  ∀ ⦃a b⦄, G a b → P (o a) → P (o b)

def Signal (G : X → X → Prop) (o : X → O) (x y : X) : Prop :=
  ∃ P, Persistent G o P ∧ ¬ P (o x) ∧ P (o y)

theorem project (o : X → O) (p : Path G x y) : Path (Image G o) (o x) (o y) := by
  induction p with
  | nil => exact .nil
  | cons e _ ih => exact .cons ⟨_, _, e, rfl, rfl⟩ ih

theorem propagate {P : O → Prop} (h : Persistent G o P) {u v : O}
    (p : Path (Image G o) u v) : P u → P v := by
  induction p with
  | nil => exact id
  | cons e _ ih =>
    obtain ⟨_, _, edge, rfl, rfl⟩ := e
    exact fun a => ih (h edge a)

/-- The future of the new reading is the least persistent mark containing it.
For the arrow interpretation, apply the criterion to a traversed segment. -/
theorem visible : Signal G o x y ↔ ¬ Path (Image G o) (o y) (o x) := by
  constructor
  · rintro ⟨P, h, off, on⟩ p
    exact off (propagate h p on)
  · intro blocked
    refine ⟨Path (Image G o) (o y), ?_, blocked, .nil⟩
    exact fun _ _ e p => p.cat (.single ⟨_, _, e, rfl, rfl⟩)

theorem full : Signal G id x y ↔ ¬ Path G y x := by
  constructor
  · exact fun s p => visible.mp s (project id p)
  · exact fun h => ⟨Path G y, fun _ _ e p => p.cat (.single e), h, .nil⟩

theorem refineSignal {v : X → V} (f : V → O) (h : ∀ a, f (v a) = o a)
    (s : Signal G o x y) : Signal G v x y := by
  obtain ⟨P, keep, off, on⟩ := s
  refine ⟨fun a => P (f a), ?_, ?_, ?_⟩
  · intro a b e
    simpa only [h] using (keep e)
  · simpa only [h] using off
  · simpa only [h] using on

def ladder (n : Nat) (i j : Fin (n+1)) : Prop := i.val + 1 = j.val

/-- A deterministic three-state chain. The end is terminal. A different
state with the same reading as the end creates a spurious return. -/
abbrev chain := ladder 2
def lamp (i : Fin 3) : Bool := decide (i.val = 1)

theorem hidden : chain 1 2 ∧ lamp 1 ≠ lamp 2 ∧ (∀ j, ¬ chain 2 j) ∧
    Signal chain id 1 2 ∧ ¬ Signal chain lamp 1 2 := by
  refine ⟨rfl, by decide, ?_, ⟨fun i => 2 ≤ i.val, ?_, by decide, by decide⟩, ?_⟩
  · intro j e
    exact Nat.not_le_of_gt j.isLt (show 3 ≤ j.val from Nat.le_of_eq e)
  · intro a b e h
    exact Nat.le_trans h (show a.val ≤ b.val from e ▸ Nat.le_succ a.val)
  · exact fun s => visible.mp s (.single ⟨0, 1, rfl, rfl, rfl⟩)

section Finite

variable {H : O → O → Prop} {hits : O → O → Bool} {u v w : O}

/-- Close the given table under composition through the listed pivots.
`closure` supplies the reflexive entries. -/
def via (adj : O → O → Bool) : List O → O → O → Bool
  | [], a, b => adj a b
  | i :: rest, a, b =>
    via adj rest a b || (via adj rest a i && via adj rest i b)

variable {adj : O → O → Bool} {pivots : List O}

theorem viaInclude (pivots : List O) (e : adj u v = true) :
    via adj pivots u v = true := by
  induction pivots with
  | nil => exact e
  | cons i rest ih => simp only [via, ih, Bool.true_or]

/-- Once a pivot has been processed, the relation is closed under
composition through that pivot even after processing all further pivots. -/
theorem viaCompose (mem : w ∈ pivots) (a : via adj pivots u w = true)
    (b : via adj pivots w v = true) : via adj pivots u v = true := by
  induction pivots generalizing u v with
  | nil => simp at mem
  | cons i rest ih =>
    simp only [via, Bool.or_eq_true, Bool.and_eq_true] at a b ⊢
    rcases List.mem_cons.mp mem with rfl | prior
    · right
      exact ⟨a.elim id And.left, b.elim id And.right⟩
    · rcases a with l | ⟨l, m⟩ <;> rcases b with r | ⟨r, n⟩
      · exact .inl (ih prior l r)
      · exact .inr ⟨ih prior l r, n⟩
      · exact .inr ⟨l, ih prior m r⟩
      · exact .inr ⟨l, n⟩

def Exact (H : O → O → Prop) (hits : O → O → Bool) : Prop :=
  ∀ a b, hits a b = true ↔ Path H a b

theorem viaSound (pivots : List O)
    (row : ∀ a b, adj a b = true ↔ a = b ∨ H a b) (a b : O) :
    via adj pivots a b = true → Path H a b := by
  induction pivots generalizing a b with
  | nil =>
    intro e
    rcases (row a b).mp e with rfl | h
    · exact .nil
    · exact .single h
  | cons i rest ih =>
    simp only [via, Bool.or_eq_true, Bool.and_eq_true]
    rintro (e | ⟨l, r⟩)
    · exact ih _ _ e
    · exact (ih _ _ l).cat (ih _ _ r)

theorem viaExact (all : ∀ a, a ∈ pivots)
    (row : ∀ a b, adj a b = true ↔ a = b ∨ H a b) : Exact H (via adj pivots) := by
  intro a b
  refine ⟨viaSound _ row a b,?_⟩
  · intro p
    induction p with
    | nil => exact viaInclude _ ((row _ _).mpr (.inl rfl))
    | cons e _ ih =>
      exact viaCompose (all _) (viaInclude _ ((row _ _).mpr (.inr e))) ih

/-- For any finite presentation, only decidable equality and decidable
one-step adjacency are used. -/
def closure [DecidableEq O] (edge : O → O → Bool) (pivots : List O) :=
  via (fun u v => decide (u = v) || edge u v) pivots

theorem closureExact [DecidableEq O] (all : ∀ a, a ∈ pivots)
    (row : ∀ a b, adj a b = true ↔ H a b) : Exact H (closure adj pivots) := by
  apply viaExact all
  intro a b
  simp only [Bool.or_eq_true, decide_eq_true_eq, row]

/-- Construct a table of visible returns directly from physical edges. -/
def returns [DecidableEq O] (o : X → O) (edges : List (X × X)) (pivots : List O) :=
  closure (fun a b => edges.any (fun e => decide (o e.1 = a ∧ o e.2 = b))) pivots

theorem returnsExact [DecidableEq O] (o : X → O) {edges : List (X × X)}
    (all : ∀ a, a ∈ pivots) (listed : ∀ x y, (x,y) ∈ edges ↔ G x y) :
    Exact (Image G o) (returns o edges pivots) := by
  apply closureExact all
  intro a b
  simp only [List.any_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨s,t⟩, mem, e⟩
    exact ⟨s, t, (listed s t).mp mem, e⟩
  · rintro ⟨s, t, h, e⟩
    exact ⟨(s,t), (listed s t).mpr h, e⟩

/-- A catalogue may contain one representative per component of mutual
reachability, or simply all readings. Repetitions affect the scale only. -/
def Cover (H : O → O → Prop) (slots : List O) : Prop :=
  ∀ a, ∃ r ∈ slots, Path H r a ∧ Path H a r

theorem coverAll {slots : List O} (all : ∀ a, a ∈ slots) : Cover H slots :=
  fun a => ⟨a, all a, .nil, .nil⟩

/-- Number of catalogued predecessors, including the current component.
Comparisons across unrelated readings need not express accessibility. -/
def rank (slots : List O) (hits : O → O → Bool) (a : O) : Nat :=
  (slots.filter fun r => hits r a).length

variable {slots : List O}

private theorem countMono {p q : O → Bool} (sub : ∀ i, p i = true → q i = true)
    (l : List O) : (l.filter p).length ≤ (l.filter q).length := by
  induction l with
  | nil => exact Nat.le_refl _
  | cons a rest ih =>
    cases h : p a with
    | true => simpa only [List.filter_cons, h, sub _ h, ite_true, List.length_cons]
        using Nat.succ_le_succ ih
    | false =>
      cases k : q a with
      | false => simpa [h, k] using ih
      | true => simpa [h, k] using Nat.le_succ_of_le ih

private theorem countStrict {p q : O → Bool} (sub : ∀ i, p i = true → q i = true)
    (l : List O) (mem : w ∈ l) (off : p w ≠ true) (on : q w = true) :
    (l.filter p).length < (l.filter q).length := by
  induction l with
  | nil => simp at mem
  | cons a rest ih =>
    rcases List.mem_cons.mp mem with rfl | prior
    · have le := countMono sub rest
      simpa [off, on] using Nat.lt_succ_of_le le
    · have lt := ih prior
      cases h : p a with
      | true => simp [h, sub _ h, lt]
      | false =>
        cases k : q a with
        | false => simpa [h, k] using lt
        | true => simpa [h, k] using Nat.lt_succ_of_lt lt

theorem rankBounds (ok : Exact H hits) (cover : Cover H slots) (a : O) :
    1 ≤ rank slots hits a ∧ rank slots hits a ≤ slots.length := by
  obtain ⟨r, mem, p, _⟩ := cover a
  refine ⟨?_, List.length_filter_le _ _⟩
  have h : r ∈ slots.filter (fun i => hits i a) := List.mem_filter.mpr ⟨mem, (ok _ _).mpr p⟩
  exact List.length_pos_of_mem h

theorem rankMono (ok : Exact H hits) (p : Path H u v) (slots : List O) :
    rank slots hits u ≤ rank slots hits v :=
  countMono (p := fun i => hits i u) (q := fun i => hits i v)
    (fun i h => (ok i v).mpr (((ok i u).mp h).cat p)) slots

theorem rankStrict (ok : Exact (Image G o) hits) (cover : Cover (Image G o) slots)
    (p : Path G x y) :
    rank slots hits (o x) < rank slots hits (o y) ↔ Signal G o x y := by
  rw [visible]
  constructor
  · exact fun lt back => Nat.not_lt_of_ge (rankMono ok back slots) lt
  · intro blocked
    obtain ⟨r, mem, toward, back⟩ := cover (o y)
    exact countStrict (p := fun i => hits i (o x)) (q := fun i => hits i (o y))
      (fun i h => (ok _ _).mpr (((ok i _).mp h).cat (project o p))) slots mem
      (fun h => blocked (back.cat ((ok r _).mp h))) ((ok _ _).mpr toward)

theorem rankEqual (ok : Exact (Image G o) hits) (cover : Cover (Image G o) slots)
    (p : Path G x y) :
    rank slots hits (o x) = rank slots hits (o y) ↔ Path (Image G o) (o y) (o x) := by
  constructor
  · intro eq
    apply (ok _ _).mp
    cases h : hits (o y) (o x) with
    | true => rfl
    | false =>
      have s : Signal G o x y := visible.mpr
        (fun back => Bool.false_ne_true (h.symm.trans ((ok _ _).mpr back)))
      exact False.elim (Nat.ne_of_lt ((rankStrict ok cover p).mpr s) eq)
  · exact fun back => Nat.le_antisymm (rankMono ok (project o p) slots) (rankMono ok back slots)

/-- Count visible irreversible steps, including on histories with intervening
reversible or silent steps. This is a path count, unlike rank. -/
def rises (o : X → O) (hits : O → O → Bool) (trace : Nat → X) : Nat → Nat
  | 0 => 0
  | n + 1 => rises o hits trace n +
      if hits (o (trace (n+1))) (o (trace n)) then 0 else 1

theorem riseIff (ok : Exact (Image G o) hits) (trace : Nat → X) (n : Nat) :
    rises o hits trace (n+1) = rises o hits trace n + 1 ↔
    Signal G o (trace n) (trace (n+1)) := by
  rw [rises, visible, ← ok]
  cases hits (o (trace (n+1))) (o (trace n)) with
  | false => exact ⟨fun _ => Bool.false_ne_true, fun _ => rfl⟩
  | true => exact ⟨fun e => False.elim ((Nat.ne_of_lt (Nat.lt_succ_self _)) e),
      fun n => False.elim (n rfl)⟩

theorem progressRank (ok : Exact (Image G o) hits) (cover : Cover (Image G o) slots)
    (trace : Nat → X) (n : Nat) (run : ∀ i < n, Path G (trace i) (trace (i+1))) :
    rank slots hits (o (trace 0)) + rises o hits trace n ≤
    rank slots hits (o (trace n)) := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    have before := ih (fun i h => run i (Nat.lt_succ_of_lt h))
    have p := run n (Nat.lt_succ_self n)
    by_cases back : hits (o (trace (n+1))) (o (trace n)) = true
    · rw [rises, ite_eq_left back, Nat.add_zero]
      exact Nat.le_trans before (rankMono ok (project o p) slots)
    · have s : Signal G o (trace n) (trace (n+1)) := visible.mpr (fun q => back ((ok _ _).mpr q))
      have after := (rankStrict ok cover p).mpr s
      rw [(riseIff ok trace n).mpr s, ← Nat.add_assoc]
      exact Nat.lt_of_le_of_lt before after

theorem progressBound (ok : Exact (Image G o) hits) (cover : Cover (Image G o) slots)
    (trace : Nat → X) (n : Nat) (run : ∀ i < n, Path G (trace i) (trace (i+1))) :
    rises o hits trace n < slots.length := by
  have total := progressRank ok cover trace n run
  have start := (rankBounds ok cover (o (trace 0))).1
  have finish := (rankBounds ok cover (o (trace n))).2
  change rises o hits trace n + 1 ≤ slots.length
  rw [Nat.add_comm]
  exact Nat.le_trans (Nat.add_le_add_right start _) (Nat.le_trans total finish)

end Finite

section Sharp

/-- A unit chain with n steps and n+1 distinct readings attains the bound. -/
def climb (n i : Nat) : Fin (n+1) := ⟨min i n, Nat.lt_succ_of_le (Nat.min_le_right i n)⟩

theorem sharp (n : Nat) :
    ∃ hits, Exact (Image (ladder n) id) hits ∧
      Cover (Image (ladder n) id) (List.finRange (n+1)) ∧
      (∀ i < n, ladder n (climb n i) (climb n (i+1))) ∧
      rises id hits (climb n) n + 1 = (List.finRange (n+1)).length := by
  let hits := closure (fun i j : Fin (n+1) => decide (i.val + 1 = j.val)) (List.finRange (n+1))
  have ok : Exact (Image (ladder n) id) hits := by
    apply closureExact List.mem_finRange
    intro a b
    rw [decide_eq_true_eq]
    constructor
    · exact fun h => ⟨a, b, h, rfl, rfl⟩
    · rintro ⟨s,t,h,hs,ht⟩
      rw [← hs, ← ht]
      exact h
  have run : ∀ i < n, ladder n (climb n i) (climb n (i+1)) := by
    intro i h
    change min i n + 1 = min (i + 1) n
    rw [Nat.min_eq_left (Nat.le_of_lt h), Nat.min_eq_left (show i+1 ≤ n from h)]
  have count : ∀ k ≤ n, rises id hits (climb n) k = k := by
    intro k
    induction k with
    | zero => exact fun _ => rfl
    | succ i ih =>
      intro le
      have edge := run i le
      have s : Signal (ladder n) id (climb n i) (climb n (i+1)) := by
        refine ⟨fun j => (climb n (i+1)).val ≤ j.val, ?_, ?_, Nat.le_refl _⟩
        · intro a b h l
          exact Nat.le_trans l (show a.val ≤ b.val from h ▸ Nat.le_succ a.val)
        · exact Nat.not_le_of_gt (show (climb n i).val < (climb n (i+1)).val from
            Nat.le_of_eq edge)
      rw [(riseIff ok _ _).mpr s, ih (Nat.le_of_lt le)]
  refine ⟨hits, ok, coverAll List.mem_finRange, run, ?_⟩
  rw [count n (Nat.le_refl _), List.length_finRange]

end Sharp

end UHM.ArrowCut
