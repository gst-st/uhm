import InferredLocality
set_option autoImplicit false

/-!
Start with labelled interventions on an arbitrary carrier X. Port names
group the writes. There are no given coordinates on X, neighbours or
restrictions on the subsequent dynamics. We test when these interventions
realize a full product, then infer the support of a command from its
interaction with the writes.
-/
namespace OperationalNetwork.ActionLocality
open InferredLocality ActionTime

abbrev Writes (X I V : Type) := I → V → X → X

variable {X I V A B : Type} {p : Writes X I V} {i j : I} {u v : V} {x y : X}

def play (p : Writes X I V) : List (I × V) → X → X
  | [], x => x
  | (i,v) :: w, x => play p w (p i v x)

structure Laws (p : Writes X I V) : Prop where
  overwrite : ∀ i u v x, p i u (p i v x) = p i u x
  commute : ∀ i j, i ≠ j → ∀ u v x, p i u (p j v x) = p j v (p i u x)
  faithful : ∀ i u v, (∀ x, p i u x = p i v x) → u = v
  connected : ∀ x y, ∃ w, play p w x = y

def program (ports : List I) (z : I → V) := ports.map fun i => (i,z i)

variable [DecidableEq I]

structure Chart (p : Writes X I V) (r : X → I → V) (d : (I → V) → X) : Prop where
  restore : ∀ x, d (r x) = x
  realize : ∀ z, r (d z) = z
  action : ∀ i v x, r (p i v x) = write (r x) i v

variable {r : X → I → V} {d : (I → V) → X}

/-- One coincidence of two labels propagates through an arbitrary
word. Thus separation somewhere suffices at every preparation. -/
theorem Laws.distinct (h : Laws p) (eq : p i u x = p i v x) : u = v := by
  apply h.faithful i u v
  intro y
  obtain ⟨w,rfl⟩ := h.connected x y
  induction w generalizing x with
  | nil => exact eq
  | cons a w ih =>
    obtain ⟨j,b⟩ := a
    rw [play]
    apply ih
    by_cases same : i = j
    · subst j
      rwa [h.overwrite, h.overwrite]
    rw [h.commute i j same, h.commute i j same, eq]

/-- Among distinct writes, failure to commute identifies the same port.
The test gives the same result at every starting state. -/
theorem Laws.interact_iff (h : Laws p) (x : X) (i j : I) (u v : V) :
    p i u (p j v x) ≠ p j v (p i u x) ↔ i = j ∧ u ≠ v := by
  constructor
  · intro diff
    by_cases same : i = j
    · subst j
      exact ⟨rfl,fun eq => diff (eq ▸ rfl)⟩
    exact False.elim (diff (h.commute i j same u v x))
  · rintro ⟨rfl,ne⟩ eq
    rw [h.overwrite,h.overwrite] at eq
    exact ne (h.distinct eq)

theorem Laws.hasLabel (h : Laws p) (base : V) (i : I) (x : X) : ∃ v, p i v x = x := by
  have step (w : List (I × V)) (z : X) (fixed : ∃ v, p i v z = z) :
      ∃ v, p i v (play p w z) = play p w z := by
    induction w generalizing z with
    | nil => exact fixed
    | cons a w ih =>
      obtain ⟨j,b⟩ := a
      rw [play]
      apply ih
      by_cases same : i = j
      · subst j
        exact ⟨b, h.overwrite _ _ _ _⟩
      obtain ⟨v,e⟩ := fixed
      exact ⟨v, by rw [h.commute i j same, e]⟩
  obtain ⟨w,e⟩ := h.connected (p i base x) x
  have hit := step w (p i base x) ⟨base,h.overwrite _ _ _ _⟩
  rwa [e] at hit

private theorem lastWrite (h : Laws p) (w : List (I × V)) (mem : (i,u) ∈ w) :
    play p w (p i v x) = play p w x := by
  induction w generalizing x with
  | nil => contradiction
  | cons a w ih =>
    obtain ⟨j,b⟩ := a
    rw [play, play]
    by_cases same : j = i
    · subst j
      rw [h.overwrite]
    rw [h.commute j i same]
    exact ih ((List.mem_cons.mp mem).resolve_left (fun e => same (congrArg Prod.fst e.symm)))

/-- A complete program erases the initial state by absorbing each
letter of a path between any two preparations. -/
theorem Laws.reset (h : Laws p) (ports : List I) (full : ∀ i, i ∈ ports)
    (z : I → V) (x y : X) :
    play p (program ports z) x = play p (program ports z) y := by
  obtain ⟨w,rfl⟩ := h.connected x y
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    obtain ⟨i,v⟩ := a
    have mem : (i,z i) ∈ program ports z := List.mem_map.mpr ⟨i,full i,rfl⟩
    rw [play, ← ih, lastWrite h _ mem]

private theorem readProgram (act : ∀ i v x, r (p i v x) = write (r x) i v)
    (ports : List I) (z : I → V) (x : X) (j : I) :
    r (play p (program ports z) x) j = if j ∈ ports then z j else r x j := by
  induction ports generalizing x with
  | nil => simp [program, play]
  | cons i t ih =>
    change r (play p (program t z) (p i (z i) x)) j = _
    rw [ih, act]
    by_cases eq : j = i
    · subst i
      simp [write]
    simp [write,eq]

/-- Search for the unique write that leaves the preparation unchanged.
The existence proof below excludes the empty result under the laws. -/
def read [DecidableEq X] (s : Sweep I A V) (p : Writes X I V) (x : X) (i : I) : V :=
  (s.values.find? (fun v => decide (p i v x = x))).getD s.base

def prepare (s : Sweep I A V) (p : Writes X I V) (seed : X) (z : I → V) : X :=
  play p (program s.probes z) seed

theorem Laws.fixed [DecidableEq X] (h : Laws p) (s : Sweep I A V) (x : X) (i : I) :
    p i (read s p x i) x = x := by
  unfold read
  cases eq : s.values.find? (fun v => decide (p i v x = x)) with
  | some v =>
    have hit := List.find?_some eq
    exact of_decide_eq_true hit
  | none =>
    obtain ⟨v,hv⟩ := h.hasLabel s.base i x
    exact False.elim ((List.find?_eq_none.mp eq) v (s.allValues v) (decide_eq_true hv))

theorem Laws.action [DecidableEq X] (h : Laws p) (s : Sweep I A V) (i : I) (v : V) (x : X) :
    read s p (p i v x) = write (read s p x) i v := by
  funext j
  apply h.distinct (x := p i v x) (i := j)
  rw [h.fixed s]
  by_cases eq : j = i
  · subst j
    simp [write, h.overwrite]
  simp only [write, ite_eq_right eq, h.commute j i eq, h.fixed s]

theorem Laws.chart [DecidableEq X] (h : Laws p) (s : Sweep I A V) (seed : X) :
    Chart p (read s p) (prepare s p seed) := by
  refine ⟨?_, ?_, h.action s⟩
  · intro x
    rw [prepare, h.reset _ s.allProbes _ seed x]
    generalize s.probes = ports
    induction ports with
    | nil => rfl
    | cons i t ih =>
      change play p (program t (read s p x)) (p i (read s p x i) x) = x
      rwa [h.fixed s]
  · intro z
    funext i
    rw [prepare, readProgram (h.action s), ite_eq_left (s.allProbes i)]

theorem Chart.injective (c : Chart p r d) (e : r x = r y) : x = y :=
  (c.restore x).symm.trans ((congrArg d e).trans (c.restore y))

theorem Chart.laws (c : Chart p r d) (ports : List I) (full : ∀ i, i ∈ ports) (seed : X) :
    Laws p := by
  constructor
  · intro i u v x
    apply c.injective
    funext j
    by_cases eq : j = i <;> simp [c.action,write,eq]
  · intro i j ne u v x
    apply c.injective
    funext k
    by_cases eq : k = i
    · subst k
      simp [c.action,write,ne]
    simp [c.action,write,eq]
  · intro i u v agree
    have e := congrArg (fun x => r x i) (agree seed)
    simpa [c.action,write] using e
  · intro x y
    refine ⟨program ports (r y), c.injective ?_⟩
    funext i
    rw [readProgram c.action, ite_eq_left (full i)]

theorem product_iff [DecidableEq X] (s : Sweep I A V) (seed : X) (p : Writes X I V) :
    Laws p ↔ ∃ r d, Chart p r d :=
  ⟨fun h => ⟨_,_,h.chart s seed⟩, fun ⟨_,_,c⟩ => c.laws _ s.allProbes seed⟩

/-! Measure a command by composing it with the primitive interventions. -/

/-- A write at the output fixed the old result but disturbs the result
after one input write. This test uses only equality on X. -/
def Touches (p : Writes X I V) (f : A → X → X) (i j : I) : Prop :=
  ∃ a x v u, p j u (f a x) = f a x ∧ p j u (f a (p i v x)) ≠ f a (p i v x)

def transport (r : X → I → V) (d : (I → V) → X) (f : A → X → X) : Update I A V :=
  fun a z => r (f a (d z))

def FactorsOn (r : X → I → V) (f : A → X → X) (g : Source I) : Prop :=
  ∃ rule : A → (j : I) → ({i : I // j ∈ g i} → V) → V,
    ∀ a x j, r (f a x) j = rule a j (fun i => r x i.val)

theorem Chart.fixed_iff (c : Chart p r d) (x : X) (j : I) (u : V) :
    p j u x = x ↔ r x j = u := by
  constructor
  · intro eq
    have e := congrArg (fun y => r y j) eq.symm
    simpa [c.action,write] using e
  · intro eq
    apply c.injective
    funext k
    by_cases same : k = j
    · subst k
      simp [c.action,write,eq]
    simp [c.action,write,same]

theorem Chart.touches_iff (c : Chart p r d) (f : A → X → X) (i j : I) :
    Touches p f i j ↔ Influence (transport r d f) i j := by
  constructor
  · rintro ⟨a,x,v,u,before,after⟩
    refine ⟨a,r x,r (p i v x),?_,?_⟩
    · rw [c.action]
      exact only_write _ _ _
    · simp only [transport,c.restore]
      intro eq
      exact after ((c.fixed_iff _ _ _).mpr (eq.symm.trans ((c.fixed_iff _ _ _).mp before)))
  · rintro ⟨a,z,t,only,diff⟩
    have step : p i (t i) (d z) = d t := by
      apply c.injective
      rw [c.action,c.realize,c.realize,only.write_eq]
    refine ⟨a,d z,t i,r (f a (d z)) j,(c.fixed_iff _ _ _).mpr rfl,?_⟩
    rw [step]
    exact fun eq => diff ((c.fixed_iff _ _ _).mp eq).symm

/-- A command commutes with every write at i exactly when it preserves
i and a write at i has no effect on any other output. -/
theorem Chart.commutes_iff [DecidableEq V] (c : Chart p r d) (f : A → X → X) (i : I) :
    (∀ a x v, f a (p i v x) = p i v (f a x)) ↔
    (∀ a x, r (f a x) i = r x i) ∧ ∀ j, i ≠ j → ¬ Touches p f i j := by
  constructor
  · intro commute
    constructor
    · intro a x
      have fixed : p i (r x i) x = x := (c.fixed_iff _ _ _).mpr rfl
      apply (c.fixed_iff _ _ _).mp
      rw [← commute,fixed]
    · rintro j ne ⟨a,x,v,u,before,after⟩
      apply after
      apply (c.fixed_iff _ _ _).mpr
      rw [commute,c.action,write,ite_eq_right (Ne.symm ne)]
      exact (c.fixed_iff _ _ _).mp before
  · rintro ⟨keep,quiet⟩ a x v
    apply c.injective
    funext j
    rw [c.action,write]
    by_cases eq : j = i
    · subst j
      simp [keep,c.action,write]
    rw [ite_eq_right eq]
    by_cases same : r (f a (p i v x)) j = r (f a x) j
    · exact same
    exact False.elim (quiet j (Ne.symm eq) ⟨a,x,v,r (f a x) j,
      (c.fixed_iff _ _ _).mpr rfl, fun fixed => same ((c.fixed_iff _ _ _).mp fixed)⟩)

theorem Chart.commutes_all_iff [DecidableEq V] (c : Chart p r d) (f : A → X → X) :
    (∀ i a x v, f a (p i v x) = p i v (f a x)) ↔ ∀ a x, f a x = x := by
  constructor
  · intro commute a x
    exact c.injective (funext fun i => ((c.commutes_iff f i).mp (commute i)).1 a x)
  · intro fixed i a x v
    rw [fixed,fixed]

theorem Chart.factors_iff (c : Chart p r d) [DecidableEq V]
    (ports : List I) (full : ∀ i, i ∈ ports) (base : V) (f : A → X → X) (g : Source I) :
    FactorsOn r f g ↔ ∀ i j, Touches p f i j → j ∈ g i := by
  have link : FactorsOn r f g ↔ Factors (transport r d f) g := by
    constructor
    · rintro ⟨rule,works⟩
      exact ⟨rule, fun a z j => by rw [transport,works,c.realize]⟩
    · rintro ⟨rule,works⟩
      exact ⟨rule, fun a x j => by simpa only [transport,c.restore] using works a (r x) j⟩
  rw [link, InferredLocality.factors_iff ports full base]
  simp only [InferredLocality.Covers, c.touches_iff]

def graph [DecidableEq V] [DecidableEq X] (s : Sweep I A V) (p : Writes X I V)
    (seed : X) (f : A → X → X) : Source I :=
  inferred s (transport (read s p) (prepare s p seed) f)

/-- Membership is independent of the seed, enumeration order and choice
of experiment used to detect a change. -/
theorem Laws.edge_iff [DecidableEq V] [DecidableEq X] (h : Laws p) (s : Sweep I A V)
    (seed : X) (f : A → X → X) (i j : I) :
    j ∈ graph s p seed f i ↔ Touches p f i j :=
  (mem_inferred_iff _ _ _ _).trans ((h.chart s seed).touches_iff f i j).symm

theorem Laws.least [DecidableEq V] [DecidableEq X] (h : Laws p) (s : Sweep I A V)
    (seed : X) (f : A → X → X) :
    FactorsOn (read s p) f (graph s p seed f) ∧
    ∀ g, FactorsOn (read s p) f g → ∀ i, graph s p seed f i ⊆ g i := by
  have criterion := (h.chart s seed).factors_iff _ s.allProbes s.base f
  constructor
  · exact (criterion _).mpr fun i j => (h.edge_iff s seed f i j).mpr
  · intro g supported i j edge
    exact (criterion g).mp supported i j ((h.edge_iff s seed f i j).mp edge)

def sequential (f : A → X → X) (g : B → X → X) (ab : A × B) (x : X) := g ab.2 (f ab.1 x)

/-- Every actual dependence of the composite factors through a port.
Both links can be witnessed with the corresponding command of the pair.
The intermediate preparations in the two tests can differ. -/
theorem Chart.compose [DecidableEq V] (c : Chart p r d) (ports : List I)
    (full : ∀ i, i ∈ ports) {f : A → X → X} {g : B → X → X}
    (hit : Touches p (sequential f g) i j) :
    ∃ k, Touches p f i k ∧ Touches p g k j := by
  obtain ⟨⟨a,b⟩,z,t,only,diff⟩ := (c.touches_iff _ _ _).mp hit
  have out : transport r d g b (transport r d f a z) j ≠
      transport r d g b (transport r d f a t) j := by
    simpa only [transport,c.restore,sequential] using diff
  obtain ⟨k,mid,tail⟩ := isolate ports (fun q absent => False.elim (absent (full q))) out
  exact ⟨k, (c.touches_iff _ _ _).mpr ⟨a,z,t,only,mid⟩, (c.touches_iff _ _ _).mpr ⟨b,tail⟩⟩

namespace Toggle

abbrev Port := Fin 3
abbrev State := Port → Bool

def put : Writes State Port Bool := fun i v x => write x i v

theorem chart : Chart put id id := ⟨fun _ => rfl,fun _ => rfl,fun _ _ _ => rfl⟩

def inventory : Sweep Port Unit Bool where
  probes := [0,1,2]
  commands := [()]
  values := [false,true]
  base := false
  allProbes := by
    simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
    exact ⟨.head _, .tail _ (.head _), .tail _ (.tail _ (.head _)), True.intro⟩
  allCommands := by intro a; cases a; exact List.mem_cons_self
  allValues := by intro v; cases v <;> simp

/-- Exchange 000 and 111 while fixing the other six states. -/
def gate (_ : Unit) (x : State) (j : Port) : Bool :=
  if x 0 = x 1 ∧ x 1 = x 2 then !(x j) else x j

theorem inverse (a b : Unit) (x : State) : gate b (gate a x) = x := by
  funext j
  by_cases eq : x 0 = x 1 ∧ x 1 = x 2
  · simp [gate, eq.1, eq.2]
  simp [gate, eq]

theorem full (i j : Port) : Touches put gate i j := by
  have edges : ∀ i : Port, inferred inventory gate i = [0,1,2] := by
    simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
    decide
  apply (chart.touches_iff _ _ _).mpr
  change Influence gate i j
  rw [← mem_inferred_iff inventory,edges]
  exact inventory.allProbes j

/-- Independent writes and reversible dynamics allow a complete graph.
Every pair has a two-link route, yet only self-dependence survives in
the actual two-command response. -/
theorem obstruction :
    Laws put ∧
    (∀ g, FactorsOn id gate g → ∀ i j, j ∈ g i) ∧
    (∀ i j, ∃ k, Touches put gate i k ∧ Touches put gate k j) ∧
    (∀ i j, Touches put (sequential gate gate) i j ↔ i = j) := by
  refine ⟨chart.laws _ inventory.allProbes (fun _ => false), ?_,
    fun i j => ⟨0,full i 0,full 0 j⟩, ?_⟩
  · intro g factors i j
    exact (chart.factors_iff _ inventory.allProbes false gate g).mp factors i j (full i j)
  intro i j
  rw [chart.touches_iff]
  constructor
  · rintro ⟨⟨a,b⟩,x,y,only,diff⟩
    by_cases e : i = j
    · exact e
    apply False.elim
    apply diff
    change gate b (gate a x) j = gate b (gate a y) j
    rw [inverse,inverse]
    exact only j (Ne.symm e)
  · rintro rfl
    let x : State := fun _ => false
    refine ⟨((),()),x,write x i true,only_write x i true,?_⟩
    simp [transport,sequential,inverse,x,write]

end Toggle

#print axioms Laws.interact_iff
#print axioms product_iff
#print axioms Chart.touches_iff
#print axioms Chart.commutes_all_iff
#print axioms Laws.least
#print axioms Chart.compose
#print axioms Toggle.obstruction
end OperationalNetwork.ActionLocality
