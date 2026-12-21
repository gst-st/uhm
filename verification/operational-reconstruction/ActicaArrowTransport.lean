import Std
set_option autoImplicit false

/-! A comparison says whether two local arrows agree (false) or oppose
(true). It can be read in either direction, independently of the order of
physical events. Oddness counts oppositions, irrespective of walk length. -/
namespace UHM.ArrowTransport

universe u
variable {V : Type u} {E : V → V → Bool → Prop} {p q : V → Bool}
  {i j : V} {s t : Bool}

def Fits (E : V → V → Bool → Prop) (p : V → Bool) : Prop :=
  ∀ i j s, E i j s → (p i ^^ p j) = s

/-- The least relation containing the comparisons and closed under
empty walks, reversal and concatenation. Parallel labels are allowed. -/
inductive Walk (E : V → V → Bool → Prop) : V → V → Bool → Prop
  | nil {i : V} : Walk E i i false
  | edge {i j : V} {s : Bool} : E i j s → Walk E i j s
  | reverse {i j : V} {s : Bool} : Walk E i j s → Walk E j i s
  | append {i j k : V} {s t : Bool} : Walk E i j s → Walk E j k t → Walk E i k (s ^^ t)

def NoOdd (E : V → V → Bool → Prop) : Prop := ∀ i, ¬ Walk E i i true

private theorem chain : ∀ a b c : Bool, ((a ^^ b) ^^ (b ^^ c)) = (a ^^ c) := by decide

theorem Fits.walk (hp : Fits E p) (w : Walk E i j s) : (p i ^^ p j) = s := by
  induction w with
  | nil => exact Bool.xor_self _
  | edge e => exact hp _ _ _ e
  | reverse _ ih => rw [Bool.xor_comm, ih]
  | append _ _ left right => rw [← left, ← right, chain]

theorem Fits.noOdd (hp : Fits E p) : NoOdd E := by
  intro i w
  exact Bool.false_ne_true ((Bool.xor_self (p i)).symm.trans (hp.walk w))

theorem NoOdd.unique (ok : NoOdd E) (a : Walk E i j s) (b : Walk E i j t) : s = t := by
  cases s <;> cases t
  · rfl
  · exact (ok i (a.append b.reverse)).elim
  · exact (ok i (a.append b.reverse)).elim
  · rfl

/-- The sign of each route from a component root is a valid assignment.
The roots and routes need no global ordering. -/
theorem NoOdd.fits {root : V → V} (ok : NoOdd E)
    (same : ∀ i j s, E i j s → root i = root j)
    (route : ∀ i, Walk E (root i) i (p i)) : Fits E p := by
  intro i j s e
  have left := (route i).reverse
  rw [same i j s e] at left
  exact ok.unique (left.append (route j)) (.edge e)

/-- With merely existential routes it suffices to decide whether the
root reaches a site with opposite sign. -/
theorem rooted_iff {root : V → V} [∀ i, Decidable (Walk E (root i) i true)]
    (same : ∀ i j s, E i j s → root i = root j)
    (reach : ∀ i, ∃ s, Walk E (root i) i s) : (∃ p, Fits E p) ↔ NoOdd E := by
  refine ⟨fun ⟨_, hp⟩ => hp.noOdd, fun ok => ?_⟩
  refine ⟨fun i => decide (Walk E (root i) i true), ok.fits same ?_⟩
  intro i
  by_cases h : Walk E (root i) i true
  · simpa only [decide_eq_true h] using h
  · rw [decide_eq_false h]
    obtain ⟨s, w⟩ := reach i
    cases s
    · exact w
    · exact (h w).elim

private theorem shift : ∀ a b c d : Bool,
    (a ^^ b) = (c ^^ d) ↔ (a ^^ c) = (b ^^ d) := by decide

/-- Exactly one freely chosen flip per component, including isolated sites. -/
theorem fits_iff_shift (hp : Fits E p) :
    Fits E q ↔ ∀ i j s, Walk E i j s → (p i ^^ q i) = (p j ^^ q j) := by
  constructor
  · intro hq i j s w
    exact (shift _ _ _ _).mp ((hp.walk w).trans (hq.walk w).symm)
  · intro h i j s e
    exact ((shift _ _ _ _).mpr (h i j s (.edge e))).symm.trans (hp i j s e)

/-- A change of the local convention at each site. -/
def gauge (E : V → V → Bool → Prop) (g : V → Bool) (i j : V) (s : Bool) : Prop :=
  E i j (s ^^ (g i ^^ g j))

private theorem translate {F : V → V → Bool → Prop} (g : V → Bool)
    (lift : ∀ i j s, E i j s → F i j (s ^^ (g i ^^ g j)))
    (w : Walk E i j s) : Walk F i j (s ^^ (g i ^^ g j)) := by
  induction w with
  | nil => simp only [Bool.xor_self]; exact .nil
  | edge e => exact .edge (lift _ _ _ e)
  | reverse _ ih => rw [Bool.xor_comm (g _)]; exact ih.reverse
  | append _ _ left right =>
    have swap : ∀ a b c d : Bool, ((a ^^ b) ^^ (c ^^ d)) = ((a ^^ c) ^^ (b ^^ d)) := by
      decide
    have joined := left.append right
    rw [swap, chain] at joined
    exact joined

/-- Only the two endpoint conventions can affect transport. -/
theorem gauge_walk (g : V → Bool) :
    Walk (gauge E g) i j s ↔ Walk E i j (s ^^ (g i ^^ g j)) := by
  refine ⟨translate g (fun _ _ _ e => e), fun w => ?_⟩
  have lift : ∀ i j s, E i j s → gauge E g i j (s ^^ (g i ^^ g j)) := by
    intro i j s e
    simpa only [gauge, Bool.xor_assoc s, Bool.xor_self, Bool.xor_false] using e
  simpa only [Bool.xor_assoc s, Bool.xor_self, Bool.xor_false] using translate g lift w

theorem gauge_noOdd (g : V → Bool) : NoOdd (gauge E g) ↔ NoOdd E := by
  have closed (i : V) : Walk (gauge E g) i i true ↔ Walk E i i true := by
    simpa only [Bool.xor_self, Bool.xor_false] using
      (gauge_walk (E := E) (i := i) (j := i) (s := true) g)
  exact ⟨fun h i w => h i ((closed i).mpr w), fun h i w => h i ((closed i).mp w)⟩

theorem gauge_fits (g : V → Bool) :
    Fits (gauge E g) (fun i => p i ^^ g i) ↔ Fits E p := by
  have swap : ∀ a b c d s : Bool,
      ((a ^^ b) ^^ (c ^^ d)) = s ↔ (a ^^ c) = (s ^^ (b ^^ d)) := by decide
  constructor
  · intro h i j s e
    have e' : gauge E g i j (s ^^ (g i ^^ g j)) := by
      simpa only [gauge, Bool.xor_assoc s, Bool.xor_self, Bool.xor_false] using e
    simpa only [Bool.xor_assoc s, Bool.xor_self, Bool.xor_false] using
      (swap _ _ _ _ _).mp (h _ _ _ e')
  · exact fun h i j s e => (swap _ _ _ _ _).mpr (h i j _ e)

section Finite

variable [DecidableEq V]

/-- Eliminate x by retaining all comparisons through x between remaining
sites. Each added comparison is certified by a walk in the original graph. -/
private theorem eliminate (vs : List V) (F : V → V → Bool → Prop)
    [∀ i j s, Decidable (F i j s)]
    (sym : ∀ i j s, F i j s → F j i s)
    (sub : ∀ i j s, F i j s → Walk E i j s) :
    (∃ p : V → Bool, ∀ i ∈ vs, ∀ j ∈ vs, ∀ s, F i j s → (p i ^^ p j) = s) ∨
      ∃ i, Walk E i i true := by
  induction vs generalizing F with
  | nil => exact .inl ⟨fun _ => false, fun _ h => (List.not_mem_nil h).elim⟩
  | cons x xs ih =>
    by_cases loop : F x x true
    · exact .inr ⟨x, sub _ _ _ loop⟩
    let G (i j : V) (s : Bool) :=
      F i j s ∨ ∃ a b : Bool, F x i a ∧ F x j b ∧ (a ^^ b) = s
    letI : ∀ i j s, Decidable (G i j s) := by
      intro i j s
      unfold G
      infer_instance
    have symG : ∀ i j s, G i j s → G j i s := by
      rintro i j s (e | ⟨a,b,l,r,rfl⟩)
      · exact .inl (sym _ _ _ e)
      · exact .inr ⟨b,a,r,l,Bool.xor_comm _ _⟩
    have subG : ∀ i j s, G i j s → Walk E i j s := by
      rintro i j s (e | ⟨a,b,l,r,rfl⟩)
      · exact sub _ _ _ e
      · exact (sub _ _ _ l).reverse.append (sub _ _ _ r)
    rcases ih G symG subG with ⟨p,hp⟩ | odd
    · have extend : ∃ b : Bool, ∀ j ∈ xs, ∀ s, F x j s → (b ^^ p j) = s := by
        by_cases found : ∃ i ∈ xs, ∃ a, F x i a
        · obtain ⟨i,hi,a,e⟩ := found
          refine ⟨a ^^ p i, fun j hj s f => ?_⟩
          have h := hp i hi j hj (a ^^ s) (.inr ⟨a,s,e,f,rfl⟩)
          rw [Bool.xor_assoc, h, ← Bool.xor_assoc, Bool.xor_self, Bool.false_xor]
        · exact ⟨false, fun j hj s e => (found ⟨j,hj,s,e⟩).elim⟩
      obtain ⟨b,hb⟩ := extend
      have tail {i : V} (mem : i ∈ x :: xs) (ne : i ≠ x) : i ∈ xs := by
        cases mem with
        | head => exact (ne rfl).elim
        | tail _ h => exact h
      refine .inl ⟨fun i => if i = x then b else p i, ?_⟩
      intro i hi j hj s e
      dsimp only
      by_cases u : i = x <;> by_cases v : j = x
      · subst i j
        cases s
        · exact Bool.xor_self _
        · exact (loop e).elim
      · subst i
        rw [ite_eq_left rfl, ite_eq_right v]
        exact hb j (tail hj v) s e
      · subst j
        rw [ite_eq_right u, ite_eq_left rfl, Bool.xor_comm]
        exact hb i (tail hi u) s (sym _ _ _ e)
      · rw [ite_eq_right u, ite_eq_right v]
        exact hp i (tail hi u) j (tail hj v) s (.inl e)
    · exact .inr odd

variable [∀ i j s, Decidable (E i j s)] {vs : List V}

/-- A finite vertex catalogue and decidable edges suffice. The catalogue
may repeat sites and no reachability oracle or component roots are needed. -/
theorem finite_alternative (all : ∀ i, i ∈ vs) :
    (∃ p, Fits E p) ∨ ∃ i, Walk E i i true := by
  let F (i j : V) (s : Bool) := E i j s ∨ E j i s
  letI : ∀ i j s, Decidable (F i j s) := fun i j s => instDecidableOr
  have sub : ∀ i j s, F i j s → Walk E i j s := by
    rintro i j s (e | e)
    · exact .edge e
    · exact .reverse (.edge e)
  rcases eliminate vs F (fun _ _ _ e => Or.symm e) sub with ⟨p,hp⟩ | odd
  · exact .inl ⟨p, fun i j s e => hp i (all i) j (all j) s (.inl e)⟩
  · exact .inr odd

theorem finite_iff (all : ∀ i, i ∈ vs) : (∃ p, Fits E p) ↔ NoOdd E := by
  refine ⟨fun ⟨_, hp⟩ => hp.noOdd, fun ok => ?_⟩
  rcases finite_alternative (E := E) all with fit | ⟨i,w⟩
  · exact fit
  · exact (ok i w).elim

end Finite

end UHM.ArrowTransport
