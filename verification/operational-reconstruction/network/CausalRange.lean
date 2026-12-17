import ActionLocality
set_option autoImplicit false

/-!
Dependence and propagation on the original carrier. The input tests use
only writes, commands and equality. No enumeration of states, ports,
values or commands is required. A spatial experiment and command clock
will enter separately, after the dependence calculation.
-/
namespace OperationalNetwork.CausalRange
open ActionLocality

variable {I V X A : Type} {p : Writes X I V} {f : A → X → X}
  {i j k : I} {x y : X} {w : List A}

/-- A write that is silent in the first preparation and visible in the second. -/
def Diff (p : Writes X I V) (i : I) (x y : X) : Prop :=
  ∃ u, p i u x = x ∧ p i u y ≠ y

/-- Keep the command fixed, including its place in the word. -/
def Link (p : Writes X I V) (f : A → X → X) (a : A) (i j : I) :=
  Touches p (fun _ : Unit => f a) i j

inductive Route (p : Writes X I V) (f : A → X → X) : I → List A → I → Prop where
  | nil (i : I) : Route p f i [] i
  | cons {a i j k w} : Link p f a i j → Route p f j w k → Route p f i (a :: w) k

/-- Each command may be preceded by a list of ordinary writes. A single
schedule, fixed before the experiment, is used in both preparations. -/
abbrev Schedule (I V A : Type) := List (List (I × V) × A)

def run (p : Writes X I V) (f : A → X → X) : Schedule I V A → X → X
  | [], x => x
  | (l,a) :: s, x => run p f s (f a (play p l x))

variable [DecidableEq I]

/-- A later write to the same port absorbs an earlier one. Otherwise
the earlier write can be moved to the end. -/
private theorem push (h : Laws p) (l : List (I × V)) (i : I) (v : V) :
    (∀ x, play p l (p i v x) = play p l x) ∨
    (∀ x, play p l (p i v x) = p i v (play p l x)) := by
  induction l with
  | nil => exact .inr fun _ => rfl
  | cons a l ih =>
    obtain ⟨j,u⟩ := a
    by_cases eq : j = i
    · subst j
      exact .inl fun x => by rw [play, h.overwrite, play]
    rcases ih with erase | keep
    · exact .inl fun x => by rw [play, h.commute _ _ eq, erase, play]
    · exact .inr fun x => by rw [play, h.commute _ _ eq, keep, play]

private theorem fixed_away (h : Laws p) (ne : i ≠ k) (u v : V) :
    p i u (p k v x) = p k v x ↔ p i u x = x := by
  constructor
  · intro fixed
    obtain ⟨b,hb⟩ := h.hasLabel u i x
    have eq : u = b := h.distinct (fixed.trans (by rw [h.commute _ _ ne, hb]))
    exact eq.symm ▸ hb
  · intro fixed
    rw [h.commute _ _ ne, fixed]

private theorem before_write (h : Laws p) {v : V}
    (d : Diff p i (p k v x) (p k v y)) : Diff p i x y := by
  obtain ⟨u,fixed,changed⟩ := d
  by_cases eq : i = k
  · subst k
    have e : u = v := h.distinct (fixed.trans (h.overwrite i v v x).symm)
    exact False.elim (changed (e.symm ▸ h.overwrite i v v y))
  exact ⟨u, (fixed_away h eq u v).mp fixed, fun e => changed ((fixed_away h eq u v).mpr e)⟩

private theorem before_writes (h : Laws p) (l : List (I × V))
    (d : Diff p i (play p l x) (play p l y)) : Diff p i x y := by
  induction l generalizing x y with
  | nil => exact d
  | cons a l ih =>
    obtain ⟨k,v⟩ := a
    exact before_write h (ih (x := p k v x) (y := p k v y) d)

variable [DecidableEq X]

/-- Interpolate between preparations by a finite word supplied by
connectedness. At each port, use the *target's* current label so an
intermediate excursion cannot be mistaken for an input discrepancy. -/
private theorem isolate (h : Laws p) {a : A} (d : Diff p j (f a x) (f a y)) :
    ∃ i, Diff p i x y ∧ Link p f a i j := by
  obtain ⟨l,path⟩ := h.connected x y
  induction l generalizing x with
  | nil =>
    change x = y at path
    obtain ⟨_,fixed,changed⟩ := d
    exact False.elim (changed (path ▸ fixed))
  | cons b l ih =>
    obtain ⟨i,v⟩ := b
    obtain ⟨t,stay⟩ := h.hasLabel v i y
    obtain ⟨u,fixed,changed⟩ := d
    by_cases same : p j u (f a (p i t x)) = f a (p i t x)
    · have path' : play p l (p i t x) = y := by
        change play p l (p i v x) = y at path
        rw [← h.overwrite i t v x]
        rcases push h l i t with erase | keep
        · rw [erase, path]
        · rw [keep, path, stay]
      obtain ⟨k,hit,link⟩ := ih ⟨u,same,changed⟩ path'
      exact ⟨k,before_write h (k := i) (v := t) (by rw [stay]; exact hit),link⟩
    obtain ⟨b,hb⟩ := h.hasLabel v i x
    refine ⟨i,⟨b,hb,?_⟩,(),x,t,u,fixed,same⟩
    intro eq
    have e : t = b := h.distinct (stay.trans eq.symm)
    exact same (by rw [e,hb]; exact fixed)

/-- Trace the same command word all the way back to an actual source
discrepancy. Intermediate one-step tests can require different settings. -/
theorem trace (h : Laws p) (s : Schedule I V A)
    (d : Diff p j (run p f s x) (run p f s y)) :
    ∃ i, Diff p i x y ∧ Route p f i (s.map Prod.snd) j := by
  induction s generalizing x y with
  | nil => exact ⟨j,d,.nil j⟩
  | cons b s ih =>
    obtain ⟨l,a⟩ := b
    obtain ⟨k,hit,path⟩ := ih (x := f a (play p l x)) (y := f a (play p l y)) d
    obtain ⟨i,start,link⟩ := isolate h hit
    exact ⟨i,before_writes h l start,.cons link path⟩

omit [DecidableEq X] in
private theorem origin (h : Laws p) {v : V} (d : Diff p i x (p k v x)) : i = k := by
  by_cases eq : i = k
  · exact eq
  obtain ⟨u,fixed,changed⟩ := d
  exact False.elim (changed ((fixed_away h eq u v).mpr fixed))

/-! Independent rulers and clocks. For the spatial separation use the
attained first cost in a separately supplied protocol. A reciprocal
protocol yields a symmetric distance. Directionality is allowed here.
The clock charges each command its given duration. The bound holds
even with intervening writes charged zero. -/

def ticks (τ : A → Nat) (w : List A) := (w.map τ).sum

def Before (e : Experiment I) (speed : Nat) (u v : I × Nat) :=
  u.2 ≤ v.2 ∧ speed * u.2 + cost e u.1 v.1 ≤ speed * v.2

variable {e : Experiment I} {speed : Nat} {τ : A → Nat}

omit [DecidableEq I] [DecidableEq X] in
theorem causal_order (e : Experiment I) (speed : Nat) :
    (∀ u, Before e speed u u) ∧
    (∀ u v z, Before e speed u v → Before e speed v z → Before e speed u z) ∧
    (∀ u v, Before e speed u v → Before e speed v u → u = v) := by
  refine ⟨fun u => ⟨Nat.le_refl _,?_⟩,?_,?_⟩
  · rw [(zeroIffSame e _ _).mpr rfl, Nat.add_zero]
    exact Nat.le_refl _
  · intro u v z a b
    have tri := triangleFromRelay e u.1 v.1 z.1
    exact ⟨Nat.le_trans a.1 b.1,by have := a.2; have := b.2; omega⟩
  · intro u v a b
    have time := Nat.le_antisymm a.1 b.1
    have bound := a.2
    rw [time] at bound
    exact Prod.ext ((zeroIffSame e _ _).mp (by omega)) time

def InRange (p : Writes X I V) (f : A → X → X) (e : Experiment I)
    (τ : A → Nat) (speed : Nat) :=
  ∀ a i j, Link p f a i j → cost e i j ≤ speed * τ a

omit [DecidableEq I] [DecidableEq X] in
theorem Route.bound (route : Route p f i w j) (ok : InRange p f e τ speed) :
    cost e i j ≤ speed * ticks τ w := by
  induction route with
  | nil => rw [(zeroIffSame e _ _).mpr rfl]; exact Nat.zero_le _
  | @cons a i j k w hit _ ih =>
    rw [ticks,List.map_cons,List.sum_cons,Nat.mul_add]
    exact Nat.le_trans (triangleFromRelay e i j k) (Nat.add_le_add (ok _ _ _ hit) ih)

/-- The same measured speed works at any starting time. Charging
additional time for controls only enlarges the allowed region. -/
theorem cone (h : Laws p) (ok : InRange p f e τ speed) (s : Schedule I V A)
    (d : Diff p j (run p f s x) (run p f s y))
    (t u : Nat) (clock : t + ticks τ (s.map Prod.snd) ≤ u) :
    ∃ i, Diff p i x y ∧ Before e speed (i,t) (j,u) := by
  obtain ⟨i,source,path⟩ := trace h s d
  refine ⟨i,source,by omega,?_⟩
  have time := Nat.mul_le_mul_left speed clock
  rw [Nat.mul_add] at time
  exact Nat.le_trans (Nat.add_le_add_left (path.bound ok) _) time

/-- Requiring the cone only for ordinary words with no intervening
writes already forces every primitive bound, hence the controlled cone. -/
theorem cone_iff (h : Laws p) :
    InRange p f e τ speed ↔
      ∀ (w : List A) x y j,
        let s : Schedule I V A := w.map fun a => ([],a)
        Diff p j (run p f s x) (run p f s y) →
          ∃ i, Diff p i x y ∧ cost e i j ≤ speed * ticks τ w := by
  constructor
  · intro ok w x y j s d
    obtain ⟨i,source,path⟩ := trace h s d
    have eq : s.map Prod.snd = w := by simp [s, Function.comp_def]
    rw [eq] at path
    exact ⟨i,source,path.bound ok⟩
  · rintro all a i j ⟨_,x,v,u,fixed,changed⟩
    obtain ⟨k,source,le⟩ := all [a] x (p i v x) j ⟨u,fixed,changed⟩
    rw [origin h source] at le
    exact le

omit [DecidableEq I] [DecidableEq X] in
private theorem Route.violation (route : Route p f i w j)
    (fast : speed * ticks τ w < cost e i j) :
    ∃ a ∈ w, ∃ b c, Link p f a b c ∧ speed * τ a < cost e b c := by
  induction route with
  | nil =>
    rw [(zeroIffSame e _ _).mpr rfl] at fast
    exact False.elim (Nat.not_lt_zero _ fast)
  | @cons a i j k w hit _ ih =>
    by_cases le : cost e i j ≤ speed * τ a
    · have tri := triangleFromRelay e i j k
      rw [ticks,List.map_cons,List.sum_cons,Nat.mul_add] at fast
      obtain ⟨b,mem,fail⟩ := ih (by unfold ticks; omega)
      exact ⟨b,.tail _ mem,fail⟩
    exact ⟨a,.head _,i,j,hit,Nat.lt_of_not_le le⟩

/-- A failed comparison gives an actual one-command test beyond the
proposed range, using a command in that very schedule. -/
theorem violation (h : Laws p) (s : Schedule I V A)
    (d : Diff p j (run p f s x) (run p f s y))
    (far : ∀ i, Diff p i x y → speed * ticks τ (s.map Prod.snd) < cost e i j) :
    ∃ a ∈ s.map Prod.snd, ∃ b c, Link p f a b c ∧ speed * τ a < cost e b c := by
  obtain ⟨i,source,path⟩ := trace h s d
  exact path.violation (far i source)

/-! Exact relay. Remove the writes at the transmitting port from a
word that sends two given inputs to the same chosen preparation. All
other ports then have the required common settings. The surviving
contrast is either orientation of the required one for binary ports. -/

section Relay

omit [DecidableEq X]

private theorem replay (h : Laws p) (l : List (I × V)) (x : X) :
    play p l (play p l x) = play p l x := by
  induction l generalizing x with
  | nil => rfl
  | cons b l ih =>
    obtain ⟨i,v⟩ := b
    rw [play,play]
    rcases push h l i v with erase | keep
    · rw [erase,ih]
    have eq : p i v (play p l (p i v x)) = play p l (p i v x) := by
      rw [← keep,h.overwrite]
    rw [eq,ih]

omit [DecidableEq I] in
private theorem append (p : Writes X I V) (l m : List (I × V)) (x : X) :
    play p (l ++ m) x = play p m (play p l x) := by
  induction l generalizing x with
  | nil => rfl
  | cons b l ih =>
    obtain ⟨_,_⟩ := b
    exact ih _

private theorem skip (h : Laws p) (l : List (I × V)) (i : I) (v : V) (x : X) :
    play p (l.filter fun b => b.1 != i) (p i v x) = p i v (play p l x) := by
  induction l generalizing x with
  | nil => rfl
  | cons b l ih =>
    obtain ⟨j,u⟩ := b
    by_cases eq : j = i
    · subst j
      simp only [List.filter_cons,bne_self_eq_false,Bool.false_eq_true,↓reduceIte,play]
      rw [← ih,h.overwrite]
    simp only [List.filter_cons,bne_iff_ne,ite_eq_left (show j ≠ i from eq),play]
    rw [h.commute _ _ eq,ih]

private theorem preparePair (h : Laws p) (i : I) (x y z : X) :
    ∃ l, (∀ v, p i v x = x → play p l x = p i v z) ∧
         (∀ v, p i v y = y → play p l y = p i v z) := by
  obtain ⟨l,e⟩ := h.connected x z
  obtain ⟨m,t⟩ := h.connected (play p l y) z
  have fixed : play p m z = z := by rw [← t,replay h]
  refine ⟨(l ++ m).filter fun b => b.1 != i,?_,?_⟩
  · intro v stay
    exact (congrArg (play p _) stay.symm).trans (by rw [skip h,append,e,fixed])
  · intro v stay
    exact (congrArg (play p _) stay.symm).trans (by rw [skip h,append,t])

private theorem flip (h : Laws p) (d : Diff p i x y) : Diff p i y x := by
  obtain ⟨u,hx,hy⟩ := d
  obtain ⟨v,ey⟩ := h.hasLabel u i y
  exact ⟨v,ey,fun e => hy (by rw [h.distinct (hx.trans e.symm),ey])⟩

variable {b : Writes X I Bool}

private theorem align (h : Laws b) (d : Diff b i x y) (z : X) (v : Bool)
    (change : b i v z ≠ z) :
    ∃ l, (play b l x = z ∧ play b l y = b i v z) ∨
         (play b l x = b i v z ∧ play b l y = z) := by
  obtain ⟨u,hx,hy⟩ := d
  obtain ⟨t,ty⟩ := h.hasLabel u i y
  obtain ⟨c,cz⟩ := h.hasLabel u i z
  obtain ⟨l,left,right⟩ := preparePair h i x y z
  have orientations : ∀ a b c d : Bool, a ≠ b → c ≠ d →
      (a = c ∧ b = d) ∨ (a = d ∧ b = c) := by decide
  refine ⟨l,?_⟩
  rw [left u hx,right t ty]
  rcases orientations u t c v (fun e => hy (e.symm ▸ ty)) (fun e => change (e ▸ cz))
    with ⟨e,g⟩ | ⟨e,g⟩
  · exact Or.inl ⟨by rw [e,cz],by rw [g]⟩
  · exact Or.inr ⟨by rw [e],by rw [g,cz]⟩

/-- Synthesize common write lists without reading either execution
during transmission. No extra command, wire or conditional branch. -/
theorem relay (h : Laws b) (route : Route b f i w j) (d : Diff b i x y) :
    ∃ s : Schedule I Bool A, s.map Prod.snd = w ∧ Diff b j (run b f s x) (run b f s y) := by
  induction route generalizing x y with
  | nil => exact ⟨[],rfl,d⟩
  | @cons a i k j w hit _ ih =>
    obtain ⟨_,z,v,u,fixed,changed⟩ := hit
    have change : b i v z ≠ z := fun e => changed (by rw [e]; exact fixed)
    obtain ⟨l,eq⟩ := align h d z v change
    have step : Diff b k (f a (play b l x)) (f a (play b l y)) := by
      rcases eq with ⟨left,right⟩ | ⟨left,right⟩
      · rw [left,right]
        exact ⟨u,fixed,changed⟩
      · rw [left,right]
        exact flip h ⟨u,fixed,changed⟩
    obtain ⟨s,eq,detected⟩ := ih step
    exact ⟨(l,a)::s,congrArg (a :: ·) eq,detected⟩

end Relay

def Signal (p : Writes X I V) (f : A → X → X) (i : I) (w : List A) (j : I) :=
  ∃ s : Schedule I V A, s.map Prod.snd = w ∧ Touches p (fun _ : Unit => run p f s) i j

theorem signal_route (h : Laws p) (sent : Signal p f i w j) : Route p f i w j := by
  obtain ⟨s,rfl,_,x,v,u,fixed,changed⟩ := sent
  obtain ⟨k,d,path⟩ := trace (f := f) (x := x) (y := p i v x) (j := j) h s ⟨u,fixed,changed⟩
  exact origin h d ▸ path

variable {b : Writes X I Bool}

/-- Necessity and sufficiency for this exact command word. The converse
is about controlled transmission, with no claim for the unmodified word. -/
theorem signal_iff (h : Laws b) (seed : X) :
    Signal b f i w j ↔ Route b f i w j := by
  refine ⟨signal_route h,fun route => ?_⟩
  let z := b i false seed
  have d : Diff b i z (b i true z) := by
    refine ⟨false,h.overwrite _ _ _ _,fun eq => ?_⟩
    exact Bool.false_ne_true (h.distinct (eq.trans (h.overwrite i true true z).symm))
  obtain ⟨s,word,u,fixed,changed⟩ := relay h route d
  exact ⟨s,word,(),z,true,u,fixed,changed⟩

/-! The operational order is defined by successful controlled trials
within a time budget. It needs no external ruler. Waiting is slack in
the deadline, with no assertion that a signal is retained until then.
Here the clock counts commands only, excluding the common resets. -/

def Reaches (b : Writes X I Bool) (f : A → X → X) (τ : A → Nat) (u v : I × Nat) :=
  ∃ w, Signal b f u.1 w v.1 ∧ u.2 + ticks τ w ≤ v.2

omit [DecidableEq I] [DecidableEq X] in
private theorem Route.join {t : List A} (a : Route p f i w j) (b : Route p f j t k) :
    Route p f i (w ++ t) k := by
  induction a with
  | nil => exact b
  | cons hit _ ih => exact .cons hit (ih b)

omit [DecidableEq I] [DecidableEq X] in
private theorem Route.still (positive : ∀ a, 0 < τ a) (path : Route p f i w j)
    (noTime : ticks τ w = 0) : i = j := by
  cases path with
  | nil => rfl
  | @cons a _ _ _ _ _ _ =>
    have := positive a
    rw [ticks,List.map_cons,List.sum_cons] at noTime
    exact False.elim (by omega)

theorem signal_order (h : Laws b) (seed : X) (positive : ∀ a, 0 < τ a) :
    (∀ u, Reaches b f τ u u) ∧
    (∀ u v z, Reaches b f τ u v → Reaches b f τ v z → Reaches b f τ u z) ∧
    (∀ u v, Reaches b f τ u v → Reaches b f τ v u → u = v) := by
  refine ⟨fun u => ⟨[],(signal_iff h seed).mpr (.nil _),Nat.le_refl _⟩,?_,?_⟩
  · rintro u v z ⟨w,hit,tw⟩ ⟨t,hit',tt⟩
    have path := ((signal_iff h seed).mp hit).join ((signal_iff h seed).mp hit')
    refine ⟨_,(signal_iff h seed).mpr path,?_⟩
    rw [ticks,List.map_append,List.sum_append]
    unfold ticks at tw tt
    omega
  · rintro u v ⟨w,hit,tw⟩ ⟨t,_,tt⟩
    exact Prod.ext (((signal_iff h seed).mp hit).still positive (by omega)) (by omega)

/-- Comparing the entire operational order to the independently
calibrated cone reduces exactly to the primitive tests. -/
theorem order_iff (h : Laws b) (seed : X) :
    (∀ u v, Reaches b f τ u v → Before e speed u v) ↔ InRange b f e τ speed := by
  constructor
  · intro all a i j link
    have path : Route b f i [a] j := .cons link (.nil _)
    have le := (all (i,0) (j,τ a)
      ⟨[a],(signal_iff h seed).mpr path,by simp [ticks]⟩).2
    simpa using le
  · rintro ok u v ⟨w,hit,le⟩
    have bound := (signal_route h hit).bound ok
    have time := Nat.mul_le_mul_left speed le
    rw [Nat.mul_add] at time
    exact ⟨by omega,Nat.le_trans (Nat.add_le_add_left bound _) time⟩

/-- In common units of length and time each nontrivial interval either
admits one sharp command, or contains a proper intermediate port on
a shortest route of the independent ruler. No route search in the
command dynamics enters this test. -/
def Sharp (p : Writes X I V) (f : A → X → X) (e : Experiment I) (τ : A → Nat) :=
  ∀ i j, i ≠ j →
    (∃ a, Link p f a i j ∧ τ a = cost e i j) ∨
    (∃ k, i ≠ k ∧ k ≠ j ∧ cost e i j = cost e i k + cost e k j)

omit [DecidableEq X] in
private theorem split_route (ok : InRange p f e τ 1)
    (path : Route p f i w j) (time : ticks τ w ≤ cost e i j) (ne : i ≠ j) :
    (∃ a, Link p f a i j ∧ τ a = cost e i j) ∨
    (∃ k, i ≠ k ∧ k ≠ j ∧ cost e i j = cost e i k + cost e k j) := by
  induction path with
  | nil => exact False.elim (ne rfl)
  | @cons a i k j w hit tail ih =>
    change τ a + ticks τ w ≤ cost e i j at time
    by_cases same : i = k
    · subst k
      exact ih (by omega) ne
    have left := ok _ _ _ hit
    have right := tail.bound ok
    rw [Nat.one_mul] at left right
    by_cases last : k = j
    · subst k
      exact .inl ⟨a,hit,by omega⟩
    have tri := triangleFromRelay e i k j
    exact .inr ⟨k,same,last,by omega⟩

omit [DecidableEq X] in
private theorem sharp_route (sharp : Sharp p f e τ) (i j : I) :
    ∃ w, Route p f i w j ∧ ticks τ w = cost e i j := by
  suffices ∀ n i j, cost e i j ≤ n → ∃ w, Route p f i w j ∧ ticks τ w = cost e i j from
    this _ i j (Nat.le_refl _)
  intro n
  induction n with
  | zero =>
    intro i j le
    have eq := Nat.eq_zero_of_le_zero le
    obtain rfl := (zeroIffSame e i j).mp eq
    exact ⟨[],.nil _,eq.symm⟩
  | succ n ih =>
    intro i j le
    by_cases eq : i = j
    · subst j
      exact ⟨[],.nil _,((zeroIffSame e i i).mpr rfl).symm⟩
    rcases sharp i j eq with ⟨a,hit,exactTime⟩ | ⟨k,left,right,split⟩
    · exact ⟨[a],.cons hit (.nil _),exactTime⟩
    have pos₁ : cost e i k ≠ 0 := fun z => left ((zeroIffSame e _ _).mp z)
    have pos₂ : cost e k j ≠ 0 := fun z => right ((zeroIffSame e _ _).mp z)
    obtain ⟨w,first,tw⟩ := ih i k (by omega)
    obtain ⟨t,second,tt⟩ := ih k j (by omega)
    refine ⟨w ++ t,first.join second,?_⟩
    rw [ticks,List.map_append,List.sum_append,split,← tw,← tt]
    rfl

/-- Exact cone coincidence, including first arrival, requires no
geometric assumption on the inferred graph. On pairs without a proper
intermediate point the direct test is necessary. On all other pairs
the proof builds the transmission recursively from shorter intervals. -/
theorem exact_cone_iff (h : Laws b) (seed : X) :
    (∀ u v, Reaches b f τ u v ↔ Before e 1 u v) ↔
      InRange b f e τ 1 ∧ Sharp b f e τ := by
  constructor
  · intro eq
    have ok := (order_iff h seed).mp (fun u v => (eq u v).mp)
    refine ⟨ok,fun i j ne => ?_⟩
    obtain ⟨w,sent,le⟩ := (eq (i,0) (j,cost e i j)).mpr (by simp [Before])
    exact split_route ok (signal_route h sent) (by simpa using le) ne
  · rintro ⟨ok,sharp⟩ u v
    refine ⟨(order_iff h seed).mpr ok u v,fun within => ?_⟩
    obtain ⟨w,path,eq⟩ := sharp_route sharp u.1 v.1
    exact ⟨w,(signal_iff h seed).mpr path,by rw [eq]; simpa using within.2⟩

open ActionTime InferredLocality

/-- With unit clock and a finite sweep, the existing reachability
algorithm decides precisely the controlled deadline experiment. -/
theorem within_iff (h : Laws b) (seed : X) (s : Sweep I A Bool) (n : Nat) :
    within (graph s b seed f) i j n = true ↔
      Reaches b f (fun _ => 1) (i,0) (j,n) := by
  have unit (w : List A) : ticks (fun _ => 1) w = w.length := by
    induction w with
    | nil => rfl
    | cons a w ih =>
      rw [ticks,List.map_cons,List.sum_cons,List.length_cons,Nat.add_comm]
      exact congrArg Nat.succ ih
  rw [withinIff]
  constructor
  · rintro ⟨k,le,path⟩
    suffices ∃ w, Route b f i w j ∧ w.length = k by
      obtain ⟨w,p,eq⟩ := this
      exact ⟨w,(signal_iff h seed).mpr p,by simpa only [unit,Nat.zero_add,eq] using le⟩
    clear le
    induction path with
    | idle => exact ⟨[],.nil _,rfl⟩
    | more move _ ih =>
      obtain ⟨a,test⟩ := (h.edge_iff s seed f _ _).mp move.1
      obtain ⟨w,path,eq⟩ := ih
      exact ⟨a::w,.cons ⟨(),test⟩ path,congrArg Nat.succ eq⟩
  · rintro ⟨w,sent,le⟩
    have path := signal_route h sent
    suffices ∃ m ≤ w.length, Walk (graph s b seed f) i j m by
      obtain ⟨m,lt,walk⟩ := this
      exact ⟨m,Nat.le_trans lt (by simpa only [unit,Nat.zero_add] using le),walk⟩
    clear le sent
    change Route b f i w j at path
    induction path with
    | nil => exact ⟨0,Nat.le_refl _,.idle _⟩
    | @cons a i j k w link _ ih =>
      obtain ⟨m,le,walk⟩ := ih
      by_cases eq : i = j
      · subst i
        exact ⟨m,Nat.le.step le,walk⟩
      obtain ⟨_,test⟩ := link
      exact ⟨m+1,Nat.succ_le_succ le,
        .more ⟨(h.edge_iff s seed f i j).mpr ⟨a,test⟩,eq⟩ walk⟩

namespace Controls

/-- Two unmodified gates cancel. Common writes between them recover
a signal for the very same two-command word. -/
theorem cancellation :
    Signal Toggle.put Toggle.gate 0 [(),()] 1 ∧
    ¬ Touches Toggle.put (sequential Toggle.gate Toggle.gate) 0 1 := by
  obtain ⟨laws,_,_,cancel⟩ := Toggle.obstruction
  refine ⟨?_,fun hit => (by decide : (0 : Toggle.Port) ≠ 1) ((cancel 0 1).mp hit)⟩
  let z : Toggle.State := fun _ => false
  have path : Route Toggle.put Toggle.gate 0 [(),()] 1 :=
    .cons (Toggle.full 0 2) (.cons (Toggle.full 2 1) (.nil _))
  have d : Diff Toggle.put 0 z (Toggle.put 0 true z) := by
    refine ⟨false,?_,?_⟩
    · funext i
      simp [Toggle.put,write,z]
    · intro eq
      have test := congrFun eq 0
      simp [Toggle.put,write] at test
  obtain ⟨s,word,u,fixed,changed⟩ := relay laws path d
  exact ⟨s,word,(),z,true,u,fixed,changed⟩

def set : Writes (Fin 3) Unit (Fin 3) := fun _ v _ => v

def test : Bool → Fin 3 → Fin 3
  | false, x => if x = 0 then 0 else 1
  | true, x => if x = 2 then 1 else 0

/-- On three labels the first command can transmit only 0 versus 1.
The second detects only 2. Any common overwrite erases the contrast. -/
theorem ternary :
    Laws set ∧ Route set test () [false,true] () ∧ ¬ Signal set test () [false,true] () := by
  refine ⟨⟨fun _ _ _ _ => rfl,fun _ _ ne => False.elim (ne rfl),
    fun _ _ _ same => same 0,fun _ y => ⟨[((),y)],rfl⟩⟩,
    .cons (j := ()) ⟨(),0,1,0,rfl,by decide⟩ (.cons ⟨(),0,2,0,rfl,by decide⟩ (.nil _)),?_⟩
  have blind (l : List (Unit × Fin 3)) (x y : Fin 3) :
      test true (play set l (test false x)) = test true (play set l (test false y)) := by
    cases l with
    | nil => exact (show ∀ u v, test true (test false u) = test true (test false v) by decide) x y
    | cons a l => obtain ⟨_,_⟩ := a; rfl
  rintro ⟨s,word,_,x,v,u,fixed,changed⟩
  match s with
  | [] | [_] | _ :: _ :: _ :: _ => simp at word
  | [(l,a),(m,c)] =>
    simp only [List.map_cons,List.map_nil,List.cons.injEq] at word
    obtain ⟨rfl,rfl,_⟩ := word
    have eq : run set test [(l,false),(m,true)] x =
        run set test [(l,false),(m,true)] (set () v x) := blind m _ _
    exact changed (fixed.trans eq)

end Controls

namespace Mirror

/-- An independent ruler with unit spacing along a finite line. -/
def gap {n : Nat} (i j : Fin (n+1)) := (i.val - j.val) + (j.val - i.val)

def ruler (n : Nat) : Experiment (Fin (n+1)) where
  hit i j t := decide (gap i j ≤ t)
  bound := gap
  witnessed _ _ := decide_eq_true (Nat.le_refl _)
  idle i := decide_eq_true (by simp [gap])
  separates i j e := by
    have le : gap i j ≤ 0 := of_decide_eq_true e
    unfold gap at le
    omega
  compose i j k a c left right := by
    have s : gap i j ≤ a := of_decide_eq_true left
    have t : gap j k ≤ c := of_decide_eq_true right
    refine ⟨a+c,Nat.le_refl _,decide_eq_true ?_⟩
    unfold gap at *
    omega

theorem reading {n : Nat} (i j : Fin (n+1)) : cost (ruler n) i j = gap i j :=
  Nat.le_antisymm (leastCost _ _ _ _ (decide_eq_true (Nat.le_refl _)))
    (of_decide_eq_true (attains (ruler n) i j))

abbrev State (n : Nat) := Fin (n+1) → Bool

def put (n : Nat) : Writes (State n) (Fin (n+1)) Bool := fun i v x => write x i v

def gate (n : Nat) (_ : Unit) (x : State n) (i : Fin (n+1)) := x i.rev

/-- Even a reversible permutation of ports, using only one input per
output, requires speed at least the diameter at unit command time. -/
theorem threshold (n speed : Nat) :
    Laws (put n) ∧ Reciprocal (ruler n) ∧
    (∀ x, gate n () (gate n () x) = x) ∧
    (InRange (put n) (gate n) (ruler n) (fun _ => 1) speed ↔ n ≤ speed) := by
  have chart : Chart (put n) id id := ⟨fun _ => rfl,fun _ => rfl,fun _ _ _ => rfl⟩
  refine ⟨chart.laws _ List.mem_finRange (fun _ => false),?_,?_,?_⟩
  · apply (symmetricIffReciprocal _).mp
    intro i j
    rw [reading,reading,gap,gap,Nat.add_comm]
  · intro x
    funext i
    simp [gate]
  · constructor
    · intro ok
      have edge : Link (put n) (gate n) () 0 (Fin.last n) := by
        apply (chart.touches_iff _ _ _).mpr
        let z : State n := fun _ => false
        refine ⟨(),z,write z 0 true,only_write _ _ _,?_⟩
        simp [transport,gate,z,write]
      have le := ok _ _ _ edge
      simpa [reading,gap] using le
    · intro le a i j _
      rw [reading,gap,Nat.mul_one]
      omega

theorem no_uniform_speed :
    ¬ ∃ c, ∀ n, InRange (put n) (gate n) (ruler n) (fun _ => 1) c := by
  rintro ⟨c,ok⟩
  exact Nat.not_succ_le_self c ((threshold (c+1) c).2.2.2.mp (ok _))

end Mirror

#print axioms trace
#print axioms causal_order
#print axioms Route.bound
#print axioms cone
#print axioms cone_iff
#print axioms violation
#print axioms relay
#print axioms signal_route
#print axioms signal_iff
#print axioms signal_order
#print axioms order_iff
#print axioms exact_cone_iff
#print axioms within_iff
#print axioms Controls.cancellation
#print axioms Controls.ternary
#print axioms Mirror.reading
#print axioms Mirror.threshold
#print axioms Mirror.no_uniform_speed

end OperationalNetwork.CausalRange
