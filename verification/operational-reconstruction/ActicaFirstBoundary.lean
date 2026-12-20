import ActicaWorkHorizon
set_option autoImplicit false

/-! F is the complete autonomous update, including controller and
clock. Only the external record of a one-way transfer is omitted.
Every edge has zero supply. No initial time or state is selected. -/
namespace UHM.Work.Origin
variable {X : Type} (F : X → X) (p : X → Nat)

def book (x : X) : List (Offer X) := [⟨F x,p x,0⟩]
def returns (x : X) := ∃ k, Nat.repeat F (k+1) x = x
def first (x : X) := ∀ y, F y ≠ x
def past (x : X) := ∃ h : Nat → X, h 0 = x ∧ ∀ n, F (h (n+1)) = h n

theorem commute (x : X) (n : Nat) : Nat.repeat F n (F x) = F (Nat.repeat F n x) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg F ih

theorem next (x : X) (n : Nat) :
    value (book F p) (n+1) x = p x + value (book F p) n (F x) := by
  simp [value,book,best]

theorem trace (x : X) (n : Nat) :
    Route (book F p) x (Nat.repeat F n x) (value (book F p) n x) 0 n := by
  induction n generalizing x with
  | zero => exact .stop _
  | succ n ih =>
    rw [next,show Nat.repeat F (n+1) x = Nat.repeat F n (F x) from (commute F x n).symm]
    exact .take (e := ⟨F x,p x,0⟩) List.mem_cons_self (ih _)

variable {F p} {x : X}
theorem forward (r : returns F x) : returns F (F x) := by
  obtain ⟨k,h⟩ := r
  exact ⟨k,(commute F x _).trans (congrArg F h)⟩

theorem dry (safe : passive (book F p)) (r : returns F x) (n : Nat) :
    value (book F p) n x = 0 := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [next,ih (forward r)]
    obtain ⟨k,h⟩ := r
    have route := trace F p x (k+1)
    rw [h,next] at route
    have := safe _ _ _ _ route
    omega

/-- Classification even on an infinite set. Passivity tests cycles
only. The inference to bounded stock below needs finiteness. -/
theorem classification :
    passive (book F p) ↔ ∀ z, returns F z → p z = 0 := by
  constructor
  · intro safe z r
    have h := dry safe r 1
    rw [next] at h
    omega
  intro zero z w c n route
  have path {a b i j k} (u : Route (book F p) a b i j k) :
      Nat.repeat F k a = b ∧ (returns F a → i = 0) := by
    induction u with
    | stop => exact ⟨rfl,fun _ => rfl⟩
    | @take a b i j k e he _ ih =>
      have eq : e = ⟨F a,p a,0⟩ := List.mem_singleton.mp he
      subst e
      exact ⟨(commute F a k).symm.trans ih.1,fun r =>
        congr (congrArg Nat.add (zero a r)) (ih.2 (forward r))⟩
  cases n with
  | zero => cases route; exact Nat.le_refl _
  | succ k =>
    obtain ⟨h,hz⟩ := path route
    rw [hz ⟨k,h⟩]
    exact Nat.zero_le _

variable (F p) (xs : List X)
def reserve := value (book F p) (xs.length-1)

theorem unit_bound (small : ∀ z, p z ≤ 1) (x : X) (n : Nat) : value (book F p) n x ≤ n := by
  induction n generalizing x with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    rw [next]
    have := small x
    have := ih (F x)
    omega

variable {F p xs}
theorem balance (full : ∀ z, z ∈ xs) (safe : passive (book F p)) (x : X) :
    reserve F p xs x = p x + reserve F p xs (F x) := by
  have stableE := fixed xs full safe
  apply Nat.le_antisymm
  · unfold reserve
    exact Nat.le_trans (mono (book F p) _ _) (Nat.le_of_eq (next _ _ _ _))
  · rw [reserve,← next]
    exact least stableE _ _

theorem forever (r : returns F x) : past F x := by
  obtain ⟨k,h⟩ := r
  let u := fun z => Nat.repeat F k z
  let path := fun i => Nat.repeat u i x
  refine ⟨path,rfl,?_⟩
  intro i
  induction i with
  | zero => exact h
  | succ i ih => exact (commute F (path (i+1)) k).symm.trans (congrArg u ih)

theorem rewind (h : past F x) (n : Nat) : ∃ y, Nat.repeat F n y = x := by
  obtain ⟨path,rfl,prev⟩ := h
  have walk (k : Nat) : Nat.repeat F k (path k) = path 0 := by
    induction k with
    | zero => rfl
    | succ k ih =>
      change F (Nat.repeat F k (path (k+1))) = _
      rw [← commute F (path (k+1)) k,prev,ih]
  exact ⟨_,walk n⟩

section Finite
variable [DecidableEq X]

private theorem repeat_or_short (F : X → X) (n : Nat) (y : X) (l : List X)
    (room : ∀ i, i ≤ n → Nat.repeat F i y ∈ l) :
    returns F (Nat.repeat F n y) ∨ n < l.length := by
  induction n generalizing y l with
  | zero => exact .inr (List.length_pos_of_mem (room 0 (Nat.le_refl _)))
  | succ n ih =>
    have walk (i : Nat) : Nat.repeat F (i+1) y = Nat.repeat F i (F y) :=
      (commute F y i).symm
    let found := (List.range (n+1)).any (fun i => Nat.repeat F i (F y) == y)
    rcases Decidable.em (found = true) with hit|miss
    · unfold found at hit
      obtain ⟨i,_,eq⟩ := List.any_eq_true.mp hit
      have r : returns F y := ⟨i,(walk i).trans (eq_of_beq eq)⟩
      have later (k : Nat) : returns F (Nat.repeat F k y) := by
        induction k with
        | zero => exact r
        | succ k prev => exact forward prev
      exact .inl (later _)
    have mem : y ∈ l := room 0 (Nat.zero_le _)
    obtain ⟨a,b,rfl⟩ := List.append_of_mem mem
    have room' (i : Nat) (le : i ≤ n) : Nat.repeat F i (F y) ∈ a ++ b := by
      have h := room (i+1) (Nat.succ_le_succ le)
      rw [walk] at h
      apply List.mem_append.mpr
      rcases List.mem_append.mp h with u|v
      · exact .inl u
      rcases List.mem_cons.mp v with eq|w
      · exact (miss (List.any_eq_true.mpr
          ⟨i,List.mem_range.mpr (Nat.lt_succ_of_le le),beq_iff_eq.mpr eq⟩)).elim
      exact .inr w
    rw [walk]
    rcases ih _ _ room' with h|h
    · exact .inl h
    simp only [List.length_append,List.length_cons] at h ⊢
    exact .inr (by omega)

theorem boundary (full : ∀ z, z ∈ xs) :
    (∃ y, Nat.repeat F xs.length y = x) ↔ returns F x := by
  refine ⟨?_,fun r => rewind (forever r) _⟩
  rintro ⟨y,rfl⟩
  exact (repeat_or_short F xs.length y xs (fun _ _ => full _)).resolve_right
    (Nat.lt_irrefl _)

theorem ancient (full : ∀ z, z ∈ xs) : past F x ↔ returns F x :=
  ⟨fun h => (boundary full).mp (rewind h _),forever⟩

/-- This single test uses the same table and horizon for every state. -/
def mark (F : X → X) (xs : List X) (x : X) : Nat :=
  if ∃ y ∈ xs, Nat.repeat F xs.length y = x then 0 else 1

theorem binary (F : X → X) (xs : List X) (x : X) : mark F xs x ≤ 1 := by
  unfold mark
  split <;> decide

theorem mark_iff (full : ∀ z, z ∈ xs) : mark F xs x = 1 ↔ ¬ returns F x := by
  rw [← boundary full]
  unfold mark
  split
  · rename_i h
    obtain ⟨y,_,eq⟩ := h
    exact ⟨by intro e; contradiction,fun no => (no ⟨y,eq⟩).elim⟩
  rename_i no
  exact ⟨fun _ ⟨y,eq⟩ => no ⟨y,full _,eq⟩,fun _ => rfl⟩

theorem maximal (full : ∀ z, z ∈ xs) :
    passive (book F (mark F xs)) ∧
    ∀ g, passive (book F g) → (∀ z, g z ≤ 1) → ∀ z, g z ≤ mark F xs z := by
  constructor
  · apply classification.mpr
    intro z r
    have h : mark F xs z ≠ 1 := fun eq => (mark_iff full).mp eq r
    have := binary F xs z
    omega
  intro g safe cap z
  rcases Nat.eq_zero_or_pos (g z) with hz|hz
  · rw [hz]; exact Nat.zero_le _
  have h : ¬ returns F z := fun r => Nat.ne_of_gt hz (classification.mp safe z r)
  rw [(mark_iff full).mpr h]
  exact cap z

end Finite
end UHM.Work.Origin
