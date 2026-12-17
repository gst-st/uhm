import ActicaBond
import ActicaArena
set_option autoImplicit false

/-! The only rules here are transitions under one primitive action.
Their closure from a given state is exactly the set of word effects. -/
namespace OperationalNetwork.Actica.Bond
variable {X P : Type} {states : List X} {ports : List P} {start x : X} {fire : P → X → X}

def effect (start : X) (fire : P → X → X) (w : List P) :=
  w.foldl (fun y p => fire p y) start

theorem effectSnoc (start : X) (fire : P → X → X) (w : List P) (p : P) :
    effect start fire (w ++ [p]) = fire p (effect start fire w) := by
  simp [effect,List.foldl_append]

def moves (states : List X) (ports : List P) (fire : P → X → X) : List (Rule X) :=
  states.flatMap fun y => ports.map fun p => ⟨[y],fire p y⟩

variable [DecidableEq X]

def cloud (states : List X) (ports : List P) (start : X) (fire : P → X → X) :=
  saturate (moves states ports fire) [start]

theorem advance (full : ∀ y, y ∈ states) (all : ∀ p, p ∈ ports)
    (hx : x ∈ cloud states ports start fire) (p : P) :
    fire p x ∈ cloud states ports start fire := by
  apply closed (rules := moves states ports fire) (seed := [start]) ⟨[x],fire p x⟩
  · exact List.mem_flatMap.mpr ⟨x,full x,List.mem_map.mpr ⟨p,all p,rfl⟩⟩
  intro y hy
  obtain rfl := List.mem_singleton.mp hy
  exact hx

theorem cloudIff (full : ∀ y, y ∈ states) (all : ∀ p, p ∈ ports) :
    x ∈ cloud states ports start fire ↔ ∃ w, effect start fire w = x := by
  constructor
  · intro h
    apply least (P := fun y => ∃ w, effect start fire w = y) _ _ h
    · exact fun _ m => ⟨[],(List.mem_singleton.mp m).symm⟩
    intro r hr ready
    obtain ⟨y,_,m⟩ := List.mem_flatMap.mp hr
    obtain ⟨p,_,rfl⟩ := List.mem_map.mp m
    obtain ⟨w,hit⟩ := ready y List.mem_cons_self
    exact ⟨w ++ [p],by rw [effectSnoc,hit]⟩
  rintro ⟨w,rfl⟩
  suffices follow : ∀ y ∈ cloud states ports start fire,
      effect y fire w ∈ cloud states ports start fire from
    follow start (seedMem List.mem_cons_self)
  induction w with
  | nil => exact fun _ => id
  | cons p w ih => exact fun y hy => ih _ (advance full all hy p)

/-- The pool contains unseen states. A revisit reuses the previous
word. A first visit extends a word by one and consumes a pool entry. -/
private theorem traceBound (states : List X) (start : X) (fire : P → X → X) (w : List P)
    (pool : List X) (here : x ∉ pool)
    (paths : ∀ y, y ∉ pool → ∃ v, v.length + pool.length < states.length ∧
      effect start fire v = y) :
    ∃ v, v.length < states.length ∧ effect start fire v = effect x fire w := by
  induction w generalizing x pool with
  | nil =>
    obtain ⟨v,size,path⟩ := paths x here
    exact ⟨v,Nat.lt_of_le_of_lt (Nat.le_add_right _ _) size,path⟩
  | cons p w ih =>
    let rest := pool.filter fun z => decide (z ≠ fire p x)
    apply ih (x := fire p x) rest (by simp [rest])
    intro y outside
    by_cases m : y ∈ pool
    · have eq : y = fire p x := Decidable.byContradiction fun ne =>
        outside (List.mem_filter.mpr ⟨m,decide_eq_true ne⟩)
      have smaller : rest.length < pool.length :=
        List.length_filter_lt_length_iff_exists.mpr ⟨y,m,fun h => of_decide_eq_true h eq⟩
      obtain ⟨v,size,path⟩ := paths x here
      exact ⟨v ++ [p],by rw [List.length_append,List.length_singleton]; omega,
        by rw [effectSnoc,path,eq]⟩
    obtain ⟨v,size,path⟩ := paths y m
    exact ⟨v,Nat.lt_of_le_of_lt (Nat.add_le_add_left (List.length_filter_le _ _) _) size,path⟩

theorem shortenStrict (full : ∀ y, y ∈ states) (start : X) (fire : P → X → X) (w : List P) :
    ∃ v, v.length < states.length ∧ effect start fire v = effect start fire w := by
  let pool := states.filter fun y => decide (y ≠ start)
  apply traceBound states start fire w pool (by simp [pool])
  intro y outside
  have eq : y = start := Decidable.byContradiction fun ne =>
    outside (List.mem_filter.mpr ⟨full y,decide_eq_true ne⟩)
  have smaller : pool.length < states.length :=
    List.length_filter_lt_length_iff_exists.mpr ⟨start,full start,by simp⟩
  exact ⟨[],by simpa using smaller,eq.symm⟩

theorem shorten (full : ∀ y, y ∈ states) (start : X) (fire : P → X → X) (w : List P) :
    ∃ v, v.length ≤ states.length ∧ effect start fire v = effect start fire w := by
  obtain ⟨v,size,hit⟩ := shortenStrict full start fire w
  exact ⟨v,Nat.le_of_lt size,hit⟩

theorem cloudBounded (full : ∀ y, y ∈ states) (all : ∀ p, p ∈ ports) :
    x ∈ cloud states ports start fire ↔
      ∃ w, w.length ≤ states.length ∧ effect start fire w = x := by
  rw [cloudIff full all]
  constructor
  · rintro ⟨w,rfl⟩
    exact shorten full start fire w
  rintro ⟨w,_,hit⟩
  exact ⟨w,hit⟩

#print axioms cloudIff
#print axioms shortenStrict
#print axioms cloudBounded
end OperationalNetwork.Actica.Bond
