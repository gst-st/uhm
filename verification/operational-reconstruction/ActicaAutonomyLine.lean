import ActicaReceiverBirth
set_option autoImplicit false

/-! One offer to each current parent at each event. A successful
response supplies the actual child. Parents persist and newborns
first receive offers at the next event. The event is shared across
the population. Neither mortality nor a scarcity rule is assumed. -/
namespace UHM.AutonomyLine
variable {T E : Type}

structure Report (T : Type) where
  living : List T
  offered : Nat
  placed : Nat

variable (birth : E → T → Option T)

def run (ps : List T) : List E → Report T
  | [] => ⟨ps,0,0⟩
  | e::es =>
    let young := ps.filterMap (birth e)
    let rest := run (ps ++ young) es
    ⟨rest.living,ps.length + rest.offered,young.length + rest.placed⟩

def count (seed : T) (events : List E) := (run birth [seed] events).living.length
def offers (seed : T) (events : List E) := (run birth [seed] events).offered
def issued (seed : T) (events : List E) := (run birth [seed] events).placed

def hits (seed : T) (events : List E) :=
  events.countP fun e => (birth e seed).isSome

def Heritable := ∀ e x y, birth e x = some y → y = x

/-- Actual use of new places counts successful births only.
Each cycle still requires capacity to make all the offers. -/
theorem account (ps : List T) (es : List E) :
    (run birth ps es).living.length = ps.length + (run birth ps es).placed ∧
    (run birth ps es).placed ≤ (run birth ps es).offered ∧
    ps.length * es.length ≤ (run birth ps es).offered := by
  induction es generalizing ps with
  | nil => exact ⟨rfl,Nat.le_refl 0,Nat.le_refl 0⟩
  | cons e es ih =>
    let young := ps.filterMap (birth e)
    obtain ⟨a,b,c⟩ := ih (ps++young)
    rw [List.length_append] at a c
    rw [run,List.length_cons,Nat.mul_succ]
    refine ⟨a.trans (Nat.add_assoc _ _ _),Nat.add_le_add (List.length_filterMap_le _ _) b,?_⟩
    rw [Nat.add_comm]
    exact Nat.add_le_add_left (Nat.le_trans (Nat.mul_le_mul_right _ (Nat.le_add_right _ _)) c) _

theorem ledger (x : T) (es : List E) :
    count birth x es = 1 + issued birth x es ∧
    issued birth x es ≤ offers birth x es ∧ es.length ≤ offers birth x es := by
  obtain ⟨a,b,c⟩ := account birth [x] es
  change 1 * es.length ≤ _ at c
  rw [Nat.one_mul] at c
  exact ⟨a,b,c⟩

private theorem bill (ps : List T) (es : List E) :
    (run birth ps es).offered =
      ((List.range es.length).map fun i => (run birth ps (es.take i)).living.length).sum := by
  induction es generalizing ps with
  | nil => rfl
  | cons e es ih =>
    rw [run,List.length_cons,List.range_succ_eq_map,List.map_cons,List.sum_cons,
      List.take_zero,List.map_map]
    exact congrArg (ps.length + ·) (ih _)

/-- Sum the populations just before each event, excluding the
newborns of the final event. This identity also holds with mutation. -/
theorem price (x : T) (es : List E) :
    offers birth x es =
      ((List.range es.length).map fun i => count birth x (es.take i)).sum :=
  bill birth [x] es

def history (stream : Nat → E) (n : Nat) := (List.range n).map stream

theorem finiteOffers (x : T) (stream : Nat → E) (b : Nat) :
    b < offers birth x (history stream (b+1)) := by
  have h := (ledger birth x (history stream (b+1))).2.2
  rw [history,List.length_map,List.length_range] at h
  exact h

variable {birth}

private theorem children (h : Heritable birth) (e : E) (x : T) (ps : List T)
    (same : ∀ y ∈ ps, y = x) :
    ps.filterMap (birth e) = if (birth e x).isSome then ps else [] := by
  induction ps with
  | nil => simp
  | cons a ps ih =>
    obtain ⟨rfl,k⟩ := List.forall_mem_cons.mp same
    cases hit : birth e a with
    | none => rw [List.filterMap_cons_none hit,ih k,hit]; rfl
    | some y =>
      have eq := h e a y hit
      rw [List.filterMap_cons_some hit,ih k,hit,eq]
      rfl

private theorem cohort (h : Heritable birth) (x : T) (ps : List T)
    (same : ∀ y ∈ ps, y = x) (es : List E) :
    (run birth ps es).living.length = ps.length * 2 ^ hits birth x es := by
  induction es generalizing ps with
  | nil => simp [run,hits]
  | cons e es ih =>
    rw [run,children h e x ps same]
    unfold hits
    rw [List.countP_cons]
    cases hit : birth e x with
    | none =>
      simp only [Option.isSome_none,Bool.false_eq_true,↓reduceIte,List.append_nil,Nat.add_zero]
      exact ih ps same
    | some y =>
      have next := ih (ps++ps) (List.forall_mem_append.mpr ⟨same,same⟩)
      simp only [Option.isSome_some,↓reduceIte]
      rw [next,List.length_append,Nat.add_mul,Nat.pow_succ,← Nat.mul_assoc,Nat.mul_two]
      rfl

theorem growth (h : Heritable birth) (x : T) (es : List E) :
    count birth x es = 2 ^ hits birth x es := by
  have p := cohort h x [x] (fun _ m => List.mem_singleton.mp m) es
  exact p.trans (Nat.one_mul _)

/-- An exact cap on the fresh places required. Unsuccessful offers
are not charged a place in this bound. -/
theorem budget (h : Heritable birth) (x : T) (es : List E) (b : Nat) :
    issued birth x es ≤ b ↔ 2 ^ hits birth x es ≤ b+1 := by
  rw [← growth h,(ledger birth x es).1,Nat.add_comm 1]
  exact Nat.add_le_add_iff_right.symm

/-- Even if failed offers cost nothing, no fixed finite allotment
of fresh places can sustain arbitrarily many successful events. -/
theorem finitePlaces (h : Heritable birth) (x : T) (es : List E) (b : Nat)
    (many : b < hits birth x es) : b < issued birth x es := by
  apply Nat.lt_of_not_ge
  intro enough
  exact Nat.not_le_of_gt Nat.lt_two_pow_self
    (Nat.le_trans ((budget h x es b).mp enough) many)

private theorem powers (a b : Nat) : 2^a < 2^b ↔ a < b := by
  constructor
  · intro h
    exact Nat.lt_of_not_ge (fun e => Nat.not_le_of_gt h (Nat.pow_le_pow_right (by decide) e))
  intro h
  have step : 2^a < 2^(a+1) := by
    rw [Nat.pow_succ,Nat.mul_two]
    exact Nat.lt_add_of_pos_right (Nat.pow_pos (by decide))
  exact Nat.lt_of_lt_of_le step (Nat.pow_le_pow_right (by decide) h)

theorem compare (h : Heritable birth) (x y : T) (es : List E) :
    count birth x es < count birth y es ↔ hits birth x es < hits birth y es := by
  rw [growth h,growth h]
  exact powers _ _

theorem ties (h : Heritable birth) (x y : T) (es : List E) :
    count birth x es = count birth y es ↔ hits birth x es = hits birth y es := by
  constructor
  · intro e
    apply Nat.le_antisymm
    · exact Nat.le_of_not_gt (fun lt => Nat.ne_of_lt ((compare h y x es).mpr lt) e.symm)
    exact Nat.le_of_not_gt (fun lt => Nat.ne_of_lt ((compare h x y es).mpr lt) e)
  intro e
  rw [growth h,growth h,e]

theorem ratio (h : Heritable birth) (x y : T) (es : List E) (k : Nat) :
    2^k * count birth y es < count birth x es ↔ hits birth y es + k < hits birth x es := by
  rw [growth h,growth h,Nat.mul_comm,← Nat.pow_add]
  exact powers _ _

variable (birth)

/-- Every prescribed integer factor is eventually exceeded at every
later horizon. Occasional arbitrarily large leads would be weaker. -/
def Prevails (x y : T) (stream : Nat → E) := ∀ k : Nat, ∃ N : Nat, ∀ n ≥ N,
  k * count birth y (history stream n) < count birth x (history stream n)

variable {birth}

theorem selection (h : Heritable birth) (x y : T) (stream : Nat → E) :
    Prevails birth x y stream ↔ ∀ k : Nat, ∃ N : Nat, ∀ n ≥ N,
      hits birth y (history stream n) + k < hits birth x (history stream n) := by
  constructor
  · intro lead k
    obtain ⟨N,f⟩ := lead (2^k)
    exact ⟨N,fun n hn => (ratio h x y _ k).mp (f n hn)⟩
  intro diff k
  obtain ⟨N,f⟩ := diff k
  exact ⟨N,fun n hn => Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ (Nat.le_of_lt
    Nat.lt_two_pow_self)) ((ratio h x y _ k).mpr (f n hn))⟩

theorem outgrows (h : Heritable birth) (x y : T) (stream : Nat → E)
    (lead : Prevails birth x y stream) (b : Nat) :
    ∃ N, ∀ n ≥ N, b < issued birth x (history stream n) := by
  obtain ⟨N,large⟩ := (selection h x y stream).mp lead b
  exact ⟨N,fun n hn => finitePlaces h x _ b
    (Nat.lt_of_le_of_lt (Nat.le_add_left _ _) (large n hn))⟩

end UHM.AutonomyLine
