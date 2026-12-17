import ActicaHistory
set_option autoImplicit false

/-! A census permits parallel comparison but supplies no tie-break.
The code is computed from equality alone. A tied sort must not be
exposed to any downstream action. -/
namespace OperationalNetwork.Actica.Temporal
variable {I J X B : Type}

def Unique (h : I → Nat) (i : I) := ∀ j, h j = h i → j = i
def Distinct (h : I → Nat) := ∀ i, Unique h i

def Natural (pick : (I → Nat) → Option I) := ∀ (s : I → I), (∀ i, s (s i) = i) →
  ∀ h, pick (fun i => h (s i)) = (pick h).map s

variable [DecidableEq I]

def exchange (a b i : I) := if i = a then b else if i = b then a else i

theorem twice (a b i : I) : exchange a b (exchange a b i) = i := by
  by_cases x : i = a
  · subst i; simp [exchange]
  by_cases y : i = b
  · subst i; simp [exchange,x]
  simp [exchange,x,y]

theorem selected {pick : (I → Nat) → Option I} (law : Natural pick) (h : I → Nat)
    (i : I) (hit : pick h = some i) : Unique h i := by
  intro j eq
  have same : (fun k => h (exchange i j k)) = h := by
    funext k
    unfold exchange
    split
    next e => rw [e,eq]
    split
    next e => rw [e,eq]
    rfl
  have e := law (exchange i j) (twice i j) h
  rw [same,hit] at e
  exact (show i = j from by simpa [exchange] using e).symm

def ready (pool : List I) (h : I → Nat) :=
  pool.all fun i => pool.all fun j => decide (h j = h i → j = i)

theorem readyIff (pool : List I) (all : ∀ i, i ∈ pool) (h : I → Nat) :
    ready pool h = true ↔ Distinct h := by
  simp only [ready,List.all_eq_true,decide_eq_true_iff]
  exact ⟨fun t i j => t i (all i) j (all j),fun t i _ j _ => t i j⟩

def sorted (pool : List I) (h : I → Nat) := pool.mergeSort fun i j => decide (h i ≤ h j)

omit [DecidableEq I] in
theorem reorder (pool : List I) (h : I → Nat) : (sorted pool h).Perm pool :=
  List.mergeSort_perm _ _

omit [DecidableEq I] in
theorem ordered (pool : List I) (h : I → Nat) :
    (sorted pool h).Pairwise (fun i j => h i ≤ h j) := by
  let le := fun i j => decide (h i ≤ h j)
  have trans : ∀ a b c, le a b = true → le b c = true → le a c = true := by
    simp only [le,decide_eq_true_iff]
    exact fun _ _ _ => Nat.le_trans
  have total : ∀ a b, (le a b || le b a) = true := by
    simp only [le,Bool.or_eq_true,decide_eq_true_iff]
    exact fun _ _ => Nat.le_total _ _
  exact (List.pairwise_mergeSort trans total pool).imp fun e => of_decide_eq_true e

def publish (pool : List I) (h : I → Nat) :=
  if ready pool h then some (sorted pool h) else none

theorem publishes (pool : List I) (all : ∀ i, i ∈ pool) (h : I → Nat) :
    (publish pool h).isSome = true ↔ Distinct h := by
  rw [← readyIff pool all]
  unfold publish
  cases ready pool h <;> simp

/-- Relabeling and changing the enumeration commute with the observable
publication, even in the case of a tie (no publication). -/
theorem equivariant [DecidableEq J] (u : I → J) (onto : ∀ j, ∃ i, u i = j)
    (inj : ∀ a b, u a = u b → a = b) (l : List I) (r : List J)
    (enumerate : (l.map u).Perm r) (full : ∀ i, i ∈ l)
    (h : I → Nat) (k : J → Nat) (eq : ∀ i, k (u i) = h i) :
    publish r k = (publish l h).map (List.map u) := by
  have covers (j : J) : j ∈ r := by
    obtain ⟨i,e⟩ := onto j
    exact enumerate.mem_iff.mp (List.mem_map.mpr ⟨i,full i,e⟩)
  have iso : Distinct k ↔ Distinct h := by
    constructor
    · intro d a b e
      exact inj _ _ (d (u a) (u b) (by rw [eq,eq,e]))
    intro d a b e
    obtain ⟨i,rfl⟩ := onto a
    obtain ⟨j,rfl⟩ := onto b
    exact congrArg u (d i j (by rwa [eq,eq] at e))
  unfold publish
  have iff := (readyIff r covers k).trans (iso.trans (readyIff l full h).symm)
  by_cases good : ready l h = true
  · rw [ite_eq_left good,ite_eq_left (iff.mpr good)]
    have d := iso.mpr ((readyIff l full h).mp good)
    apply congrArg some
    apply List.Perm.eq_of_pairwise (le := fun i j => k i ≤ k j)
      (fun a b _ _ x y => d b a (Nat.le_antisymm x y)) (ordered r k)
    · rw [List.pairwise_map]
      simp only [eq]
      exact ordered l h
    exact (reorder r k).trans (enumerate.symm.trans ((reorder l h).map u).symm)
  rw [ite_eq_right good,ite_eq_right (fun h => good (iff.mp h))]
  rfl

variable [DecidableEq B] (trace : I → Nat → B)

def atTime (trace : I → Nat → B) (n : Nat) (i : I) := code (trace i) n

omit [DecidableEq I] in
theorem stable (l : List I) (n m : Nat) (le : n ≤ m) (ok : Distinct (atTime trace n)) :
    Distinct (atTime trace m) ∧ sorted l (atTime trace m) = sorted l (atTime trace n) := by
  have move (a b : I) := prior (trace a) (trace b) n m le
  let h := atTime trace n
  let k := atTime trace m
  have d : Distinct k := by
    intro a b e
    rcases Nat.lt_trichotomy (h b) (h a) with lt|eq|lt
    · exact False.elim ((Nat.ne_of_lt (move _ _ lt)) e)
    · exact ok a b eq
    exact False.elim ((Nat.ne_of_lt (move _ _ lt)) e.symm)
  refine ⟨d,?_⟩
  apply List.Perm.eq_of_pairwise (le := fun i j => k i ≤ k j)
    (fun a b _ _ x y => d b a (Nat.le_antisymm x y)) (ordered l k) _
    ((reorder l k).trans (reorder l h).symm)
  apply (ordered l h).imp
  intro a b less
  rcases Nat.lt_or_eq_of_le less with lt|e
  · exact Nat.le_of_lt (move a b lt)
  rw [ok b a e]; exact Nat.le_refl _

#print axioms selected
#print axioms equivariant
#print axioms stable
end OperationalNetwork.Actica.Temporal
