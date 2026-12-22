import Std

/-! A source has a hidden state, a finite menu of probes, two possible reports
per probe and a nonnegative cost for delivering each report. Probes can
change the hidden state. The experimenter can stop at any earlier node.
A state may include the initial preparation and any relevant history. -/
set_option autoImplicit false
namespace UHM.DecisionMargin

structure Model (X Q A : Type) where
  step : Q → Bool → X → X
  charge : Q → Bool → X → Nat
  accepts : A → X → Bool

inductive Plan (Q A : Type) : Nat → Type where
  | stop {n} (a : A) : Plan Q A n
  | ask {n} (q : Q) (no yes : Plan Q A n) : Plan Q A (n+1)

variable {X Q A : Type} {n : Nat}
abbrev Starts (X : Type) := List (X × Nat)

variable (m : Model X Q A)

def advance (q : Q) (b : Bool) (xs : Starts X) : Starts X :=
  xs.map fun z => (m.step q b z.1, z.2 + m.charge q b z.1)

/-- Operational semantics on *one* possible history. The adversary supplies
a report at each node, paying out of one total budget, including prior cost. -/
def fails (limit : Nat) : {n : Nat} → Plan Q A n → X → Nat → Prop
  | _, .stop a, x, k => k < limit ∧ m.accepts a x = false
  | _, .ask q no yes, x, k =>
    fails limit no (m.step q false x) (k + m.charge q false x) ∨
    fails limit yes (m.step q true x) (k + m.charge q true x)

def leaf (cap : Nat) (a : A) : Starts X → Nat
  | [] => cap
  | (x,k) :: xs => if m.accepts a x then leaf cap a xs else min k (leaf cap a xs)

def score (cap : Nat) : {n : Nat} → Plan Q A n → Starts X → Nat
  | _, .stop a, xs => leaf m cap a xs
  | _, .ask q no yes, xs =>
    min (score cap no (advance m q false xs)) (score cap yes (advance m q true xs))

theorem below_cap (cap : Nat) (p : Plan Q A n) (xs : Starts X) :
    score m cap p xs ≤ cap := by
  induction p generalizing xs with
  | stop a =>
    simp only [score]
    induction xs with
    | nil => exact Nat.le_refl _
    | cons z xs ih =>
      rcases z with ⟨x,k⟩
      cases e : m.accepts a x <;> simp [leaf, e, ih]
      exact Nat.le_trans (Nat.min_le_right _ _) ih
  | ask q no yes hn _ =>
    exact Nat.le_trans (Nat.min_le_left _ _) (hn _)

private theorem minBelow (a b c : Nat) : min a b < c ↔ a < c ∨ b < c := by
  constructor
  · intro h
    by_cases ha : a < c
    · exact .inl ha
    · exact .inr (Nat.lt_of_not_ge (fun hb =>
        Nat.not_le_of_lt h (Nat.le_min.mpr ⟨Nat.le_of_not_lt ha,hb⟩)))
  · rintro (ha | hb)
    · exact Nat.lt_of_le_of_lt (Nat.min_le_left _ _) ha
    · exact Nat.lt_of_le_of_lt (Nat.min_le_right _ _) hb

theorem leaf_failure {limit cap : Nat} (h : limit ≤ cap) (a : A) (xs : Starts X) :
    leaf m cap a xs < limit ↔
      ∃ z ∈ xs, z.2 < limit ∧ m.accepts a z.1 = false := by
  induction xs with
  | nil => simp [leaf, Nat.not_lt.mpr h]
  | cons z xs ih =>
    rcases z with ⟨x,k⟩
    cases e : m.accepts a x <;>
      simp [leaf, e, minBelow, ih]

/-- No model-based guess enters the failure test. A sub-threshold score
is equivalent to a realizable path to an unacceptable terminal decision. -/
theorem witness {limit cap : Nat} (h : limit ≤ cap) (p : Plan Q A n) (xs : Starts X) :
    score m cap p xs < limit ↔ ∃ z ∈ xs, fails m limit p z.1 z.2 := by
  induction p generalizing xs with
  | stop a => exact leaf_failure m h a xs
  | ask q no yes hn hy =>
    simp only [score, minBelow, hn, hy, advance, List.mem_map, fails]
    constructor
    · rintro (⟨_, ⟨z,hz,rfl⟩, f⟩ | ⟨_, ⟨z,hz,rfl⟩, f⟩)
      · exact ⟨z,hz,.inl f⟩
      · exact ⟨z,hz,.inr f⟩
    · rintro ⟨z,hz, f|f⟩
      · exact .inl ⟨_, ⟨z,hz,rfl⟩, f⟩
      · exact .inr ⟨_, ⟨z,hz,rfl⟩, f⟩

variable (first : A) (other : List A) (probes : List Q)

def available : {n : Nat} → Plan Q A n → Prop
  | _, .stop a => a ∈ first :: other
  | _, .ask q no yes => q ∈ probes ∧ available no ∧ available yes

def pick {T : Type} (v : T → Nat) (x : T) : List T → T
  | [] => x
  | y :: ys => pick v (if v x < v y then y else x) ys

theorem pick_mem {T : Type} (v : T → Nat) (x : T) (xs : List T) :
    pick v x xs ∈ x :: xs := by
  induction xs generalizing x with
  | nil => simp [pick]
  | cons y ys ih =>
    rw [pick]
    specialize ih (if v x < v y then y else x)
    simp only [List.mem_cons] at *
    rcases ih with h | h
    · rw [h]; split
      · exact .inr (.inl rfl)
      · exact .inl rfl
    · exact .inr (.inr h)

theorem pick_best {T : Type} (v : T → Nat) (x : T) (xs : List T)
    (z : T) (hz : z ∈ x :: xs) : v z ≤ v (pick v x xs) := by
  induction xs generalizing x z with
  | nil => simp at hz; subst z; exact Nat.le_refl _
  | cons y ys ih =>
    rw [pick]
    let w := if v x < v y then y else x
    have hw := ih w w (.head _)
    simp only [List.mem_cons] at hz
    rcases hz with h | h | h
    · subst z; apply Nat.le_trans _ hw; unfold w; split <;> omega
    · subst z; apply Nat.le_trans _ hw; unfold w; split <;> omega
    · exact ih w z (.tail _ h)


def optimize (cap : Nat) : (d : Nat) → Starts X → Plan Q A d
  | 0, xs => pick (fun p => score m cap p xs) (.stop first) (other.map Plan.stop)
  | d+1, xs =>
    pick (fun p => score m cap p xs) (.stop first)
      (other.map Plan.stop ++ probes.map fun q =>
        .ask q (optimize cap d (advance m q false xs)) (optimize cap d (advance m q true xs)))

/-- The selected policy uses only the supplied probes and actions. -/
theorem legal (cap d : Nat) (xs : Starts X) :
    available first other probes (optimize m first other probes cap d xs) := by
  induction d generalizing xs with
  | zero =>
    rw [optimize]
    apply (show ∀ p : Plan Q A 0, p ∈ .stop first :: other.map Plan.stop →
      available first other probes p from ?_) _ (pick_mem _ _ _)
    intro p hp
    simp only [List.mem_cons, List.mem_map] at hp
    rcases hp with rfl | ⟨a,ha,rfl⟩
    · exact List.Mem.head _
    · exact List.Mem.tail _ ha
  | succ d ih =>
    rw [optimize]
    generalize h : pick _ _ _ = p
    have hp := pick_mem (fun q : Plan Q A (d+1) => score m cap q xs) (.stop first)
      (other.map Plan.stop ++ probes.map fun q =>
        .ask q (optimize m first other probes cap d (advance m q false xs))
               (optimize m first other probes cap d (advance m q true xs)))
    rw [h] at hp
    simp only [List.mem_cons, List.mem_append, List.mem_map] at hp
    rcases hp with rfl | ⟨a,ha,rfl⟩ | ⟨q,hq,rfl⟩
    · exact List.Mem.head _
    · exact List.Mem.tail _ ha
    · exact ⟨hq,ih _,ih _⟩

theorem optimal (cap : Nat) (xs : Starts X) (p : Plan Q A n)
    (hp : available first other probes p) :
    score m cap p xs ≤ score m cap (optimize m first other probes cap n xs) xs := by
  induction p generalizing xs with
  | @stop d a =>
    change a ∈ first :: other at hp
    simp only [List.mem_cons] at hp
    cases d <;> rw [optimize] <;> refine pick_best (fun p => score m cap p xs) _ _ (.stop a) ?_ <;>
      simp only [List.mem_cons, List.mem_map, List.mem_append] <;> rcases hp with rfl | ha
    · exact .inl rfl
    · exact .inr ⟨a,ha,rfl⟩
    · exact .inl rfl
    · exact .inr (.inl ⟨a,ha,rfl⟩)
  | @ask d q no yes hn hy =>
    obtain ⟨hq,hno,hyes⟩ := hp
    rw [optimize]
    let p' : Plan Q A (d+1) :=
      .ask q (optimize m first other probes cap d (advance m q false xs))
             (optimize m first other probes cap d (advance m q true xs))
    refine Nat.le_trans (m := score m cap p' xs) ?_ ?_
    · simp only [p', score]
      have hn' := hn (advance m q false xs) hno
      have hy' := hy (advance m q true xs) hyes
      omega
    · refine pick_best (fun p => score m cap p xs) _ _ p' ?_
      exact .tail _ (List.mem_append_right _ (List.mem_map.mpr ⟨q,hq,rfl⟩))

/-- Below the reported threshold the chosen plan works. At or above it
every plan fails on some path (when the requested threshold is within cap). -/
theorem decision {cap limit : Nat} (h : limit ≤ cap) (d : Nat) (xs : Starts X) :
    score m cap (optimize m first other probes cap d xs) xs < limit ↔
      ∀ p : Plan Q A d, available first other probes p →
        ∃ z ∈ xs, fails m limit p z.1 z.2 := by
  constructor
  · intro lo p hp
    exact (witness m h p xs).mp (Nat.lt_of_le_of_lt (optimal m first other probes cap xs p hp) lo)
  · intro allFail
    exact (witness m h _ xs).mpr (allFail _ (legal m first other probes cap d xs))

/-- A representative of the same hidden state at no greater cost dominates
a more expensive history. This condition is preserved at every branch. -/
def covers (xs ys : Starts X) :=
  ∀ z ∈ ys, ∃ w ∈ xs, w.1 = z.1 ∧ w.2 ≤ z.2

theorem covers_step {xs ys : Starts X} (h : covers xs ys) (q : Q) (b : Bool) :
    covers (advance m q b xs) (advance m q b ys) := by
  intro z hz
  obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hz
  obtain ⟨w, hw, e, le⟩ := h v hv
  refine ⟨_, List.mem_map.mpr ⟨w, hw, rfl⟩, ?_, ?_⟩
  · exact congrArg (m.step q b) e
  · simp only [e]
    exact Nat.add_le_add_right le _

theorem harder {xs ys : Starts X} (h : covers xs ys) (cap : Nat) (p : Plan Q A n) :
    score m cap p xs ≤ score m cap p ys := by
  induction p generalizing xs ys with
  | @stop d a =>
    apply Nat.le_of_not_lt
    intro smaller
    have bound := below_cap m cap (Plan.stop (n := d) a) xs
    have iffBad := fun zs => witness m bound (.stop (n := d) a) zs
    obtain ⟨z,hz,low,bad⟩ := (iffBad ys).mp smaller
    obtain ⟨w,hw,e,le⟩ := h _ hz
    exact Nat.lt_irrefl _ ((iffBad xs).mpr
      ⟨w,hw,Nat.lt_of_le_of_lt le low, by rw [e]; exact bad⟩)
  | ask q no yes hn hy =>
    have lo := hn (covers_step m h q false)
    have hi := hy (covers_step m h q true)
    simp only [score]; omega

theorem compress {xs ys : Starts X} (xy : covers xs ys) (yx : covers ys xs) (cap : Nat)
    (p : Plan Q A n) : score m cap p xs = score m cap p ys :=
  Nat.le_antisymm (harder m xy cap p) (harder m yx cap p)

/-- Costs can differ even if the current set of states is the same. -/
def bit : Model Bool Unit Bool where
  step _ _ x := x
  charge _ b x := if x == b then 0 else 1
  accepts a x := a == x

def starts : Starts Bool := [(false,0),(true,0)]
def radius (depth : Nat) (xs : Starts Bool) :=
  score bit 2 (optimize bit false [true] [()] 2 depth xs) xs

theorem sharedBudget :
    radius 2 starts = 1 ∧ radius 3 starts = 2 ∧
    radius 2 (advance bit () true starts) = 2 ∧
    radius 2 (advance bit () false starts) = 2 := by
  exact ⟨rfl,rfl,rfl,rfl⟩

end UHM.DecisionMargin
