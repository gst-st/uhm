import PrivateSource
set_option autoImplicit false

/-! When can a single comparison acquire its own predictive state?
It starts with a set of possible positions after seeing agreement.
Every exploratory move must succeed at ALL still possible positions.
The terminal task only asks for one-step answers on actual successes.
No bound is placed on the depth, private memory, or branching policy. -/
namespace UHM.SafeLearning
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.OrderOrganization UHM.InvariantLayer UHM.SuccessfulMemory UHM.OrbitCount
open OperationalNetwork.Refusal (Count)

variable {X : Type} {m : X → X → X} {l B : List X} {x y u : X}

inductive Plan (X : Type) where
  | ready (answer : X → Bool)
  | probe (u : X) (next : Bool → Plan X)

def Wins (m : X → X → X) (f : X → Bool) : Plan X → X → Prop
  | .ready ans, x => ∀ u, u ≠ x → ans u = f (m u x)
  | .probe u next, x => u ≠ x ∧ Wins m f (next (f (m u x))) (m u x)

def Full (m : X → X → X) (l B : List X) (x : X) : Prop :=
  ∀ y, Orbit m l x y → y ∈ B

def AtMostOne (m : X → X → X) (l B : List X) : Prop :=
  ∀ x y, Full m l B x → Full m l B y → Orbit m l x y

variable [DecidableEq X] (c : Census X) (law : Laws m) (st : Stage m l)
include c law st

theorem orbit (x y : X) : Orbit m l x y ↔ x = y ∨ m x y ∈ l := by
  obtain ⟨d,h,a⟩ := derive c law
  have e := (classify c d h a st x y).2
  rwa [raw c d h law.self] at e

theorem shift (ux : u ≠ x) (uy : u ≠ y) :
    Orbit m l (m u x) (m u y) ↔ Orbit m l x y := by
  obtain ⟨d,h,a⟩ := derive c law
  by_cases e : x = y
  · simp [e,orbit c law st]
  have par := parallel c d h a ux uy e
  rw [raw c d h law.self] at par
  have ne : m u x ≠ m u y := by
    intro same
    have := congrArg (m u) same
    rw [reflect c law,reflect c law] at this
    contradiction
  simp only [orbit c law st,par,ne,e,false_or]

theorem sameSide (eq : Orbit m l x y) (ox : x ∉ l) : y ∉ l := by
  have h := (codeIff c law st x y).mpr eq
  have matchRead : indicator l x = indicator l y := by
    rw [← reads c law st,← reads c law st,h]
  exact of_decide_eq_true (matchRead.symm.trans (decide_eq_true ox))

/-- Complete uncertainty within an orbit cannot be split or sent to
the old stage by a command guaranteed to succeed. -/
theorem persists (ox : x ∉ l) (hx : Full m l B x) (safe : ∀ z ∈ B, u ≠ z) :
    m u x ∉ l ∧ Full m l (B.map (m u)) (m u x) := by
  have ux := safe x (hx x ((orbit c law st x x).mpr (.inl rfl)))
  have far : m u x ∉ l := by
    intro hit
    exact safe u (hx u ((orbit c law st x u).mpr (.inr (by rwa [commute c law])))) rfl
  refine ⟨far,?_⟩
  intro y eq
  have uy : u ≠ y := by
    intro e
    subst y
    rcases (orbit c law st _ _).mp eq with stop|hit
    · exact ux (by rw [← reflect c law u x,stop,law.self])
    rw [commute c law _ u,reflect c law] at hit
    exact ox hit
  have back : u ≠ m u y := by
    intro e
    exact uy (by rw [← reflect c law u y,← e,law.self])
  refine List.mem_map.mpr ⟨m u y,hx _ ((shift c law st ux back).mp ?_),reflect c law _ _⟩
  rwa [reflect c law]

theorem necessary (plan : Plan X) (outside : ∀ z ∈ B, z ∉ l)
    (ok : ∀ z ∈ B, Wins m (indicator l) plan z) (old : ∃ b, b ∈ l) :
    AtMostOne m l B := by
  induction plan generalizing B with
  | ready ans =>
    intro x y hx hy
    have bx := hx x ((orbit c law st x x).mpr (.inl rfl))
    have by' := hy y ((orbit c law st y y).mpr (.inl rfl))
    rw [orbit c law st]
    apply Decidable.byContradiction
    intro no
    obtain ⟨b,hb⟩ := old
    obtain ⟨ux,uy,hx',hy'⟩ := distinguish c law st (outside x bx)
      (mt (orbit c law st x y).mp no) hb
    have same := ((show ∀ u, u ≠ x → ans u = indicator l (m u x) from ok x bx) _ ux).symm.trans
      ((show ∀ u, u ≠ y → ans u = indicator l (m u y) from ok y by') _ uy)
    simp [indicator,hx',hb,hy'] at same
  | probe u next ih =>
    intro x y hx hy
    have safe (z) (hz : z ∈ B) : u ≠ z := (ok z hz).1
    have bx := hx x ((orbit c law st x x).mpr (.inl rfl))
    have by' := hy y ((orbit c law st y y).mpr (.inl rfl))
    let C := (B.map (m u)).filter (indicator l)
    have far (z) (hz : z ∈ C) : z ∉ l := of_decide_eq_true (List.mem_filter.mp hz).2
    have more (z) (hz : z ∈ C) : Wins m (indicator l) (next true) z := by
      obtain ⟨e,on⟩ := List.mem_filter.mp hz
      obtain ⟨w,hw,rfl⟩ := List.mem_map.mp e
      rw [← on]
      exact (ok w hw).2
    have keep (z) (hz : Full m l B z) : Full m l C (m u z) := by
      have oz := outside z (hz z ((orbit c law st z z).mpr (.inl rfl)))
      obtain ⟨out,all⟩ := persists c law st oz hz safe
      intro w hw
      exact List.mem_filter.mpr ⟨all w hw,decide_eq_true (sameSide c law st hw out)⟩
    exact (shift c law st (safe _ bx) (safe _ by')).mp
      (ih true far more _ _ (keep x hx) (keep y hy))

/-- A terminal representative supplies the entire monitor. -/
def ready (c : Census X) (m : X → X → X) (l : List X) (r : X) : Plan X :=
  .ready fun u => c.states.any (tick c m l u (code c m l r))

/-- Each excluded label is tried twice, restoring the unknown position.
The first negative answer identifies its orbit. -/
def scan (c : Census X) (m : X → X → X) (l : List X) (r : X) : List X → Plan X
  | [] => ready c m l r
  | u :: w => .probe u fun b => .probe u fun _ =>
    if b then scan c m l r w else ready c m l u

theorem terminal (eq : Orbit m l x y) : Wins m (indicator l) (ready c m l y) x := by
  rw [ready,Wins]
  intro u ux
  rw [← (codeIff c law st x y).mpr eq,update c law st u x ux,reads c law st]

theorem sweep (r : X) (w : List X) (absent : x ∉ w)
    (last : (∀ z ∈ w, ¬ Orbit m l x z) → Orbit m l x r) :
    Wins m (indicator l) (scan c m l r w) x := by
  induction w with
  | nil => exact terminal c law st (last (by simp))
  | cons u w ih =>
    have ux : u ≠ x := fun e => absent (by simp [e])
    have back : u ≠ m u x := fun e => ux (by rw [← reflect c law u x,← e,law.self])
    rw [scan,Wins,Wins,reflect c law]
    refine ⟨ux,back,?_⟩
    by_cases hit : m u x ∈ l
    · simp only [indicator,hit,not_true_eq_false,decide_false,Bool.false_eq_true,↓reduceIte]
      exact terminal c law st ((orbit c law st _ _).mpr (.inr (by rwa [commute c law])))
    simp only [indicator,hit,not_false_eq_true,decide_true,↓reduceIte]
    apply ih (fun e => absent (List.mem_cons_of_mem _ e))
    intro none
    apply last
    intro z hz
    rcases List.mem_cons.mp hz with rfl|later
    · rw [orbit c law st,commute c law]
      exact fun e => hit (e.resolve_left (Ne.symm ux))
    exact none z later

def representative (c : Census X) (m : X → X → X) (l B : List X) (fallback : X) :=
  (c.states.filter fun z => (block c m l z).all (fun y => decide (y ∈ B))).headD fallback

def probes (c : Census X) (m : X → X → X) (l B : List X) :=
  select c m l (c.states.filter (fun u => decide (u ∉ B ∧ u ∉ l)))

def learn (c : Census X) (m : X → X → X) (l B : List X) (fallback : X) :=
  scan c m l (representative c m l B fallback) (probes c m l B)

theorem defaultOrbit (one : AtMostOne m l B) (fallback : X) (hx : Full m l B x) :
    Orbit m l x (representative c m l B fallback) := by
  obtain ⟨d,h,a⟩ := derive c law
  let candidates := c.states.filter fun z => (block c m l z).all (fun y => decide (y ∈ B))
  have spec (z : X) : z ∈ candidates ↔ Full m l B z := by
    simp only [candidates,List.mem_filter,c.all,true_and,List.all_eq_true,decide_eq_true_iff,
      (blockSpec c d h a st z).2,Full]
  have present := (spec x).mpr hx
  apply one _ _ hx
  apply (spec _).mp
  change candidates.headD fallback ∈ candidates
  cases e : candidates with
  | nil => rw [e] at present; contradiction
  | cons => exact List.mem_cons_self

theorem sufficient (one : AtMostOne m l B) (fallback : X) (hx : x ∈ B) (ox : x ∉ l) :
    Wins m (indicator l) (learn c m l B fallback) x := by
  obtain ⟨d,h,a⟩ := derive c law
  let missing := c.states.filter (fun u => decide (u ∉ B ∧ u ∉ l))
  have sub (w : List X) : select c m l w ⊆ w := by
    induction w with
    | nil => exact List.Subset.refl _
    | cons u w ih =>
      rw [select]
      split
      · exact List.Subset.trans ih (List.subset_cons_of_subset _ (List.Subset.refl _))
      exact List.cons_subset.mpr ⟨List.mem_cons_self,fun {_} hz => List.mem_cons_of_mem _ (ih hz)⟩
  have absent : x ∉ probes c m l B := by
    intro bad
    exact (of_decide_eq_true (List.mem_filter.mp (sub missing bad)).2).1 hx
  apply sweep c law st _ _ absent
  intro all
  apply defaultOrbit c law st one
  intro z hz
  apply Decidable.byContradiction
  intro no
  have oz := sameSide c law st hz ox
  obtain ⟨u,hu,e⟩ := (selectSpec c d h a st missing).2 z
    (List.mem_filter.mpr ⟨c.all z,decide_eq_true ⟨no,oz⟩⟩)
  have equiv := equivalence c d h a st
  exact all u hu (equiv.trans hz (equiv.symm e))

theorem criterion (outside : ∀ z ∈ B, z ∉ l) (old : ∃ b, b ∈ l) :
    (∃ plan, ∀ z ∈ B, Wins m (indicator l) plan z) ↔ AtMostOne m l B := by
  constructor
  · rintro ⟨plan,ok⟩
    exact necessary c law st plan outside ok old
  obtain ⟨b,_⟩ := old
  exact fun one => ⟨learn c m l B b,fun z hz => sufficient c law st one b hz (outside z hz)⟩

omit st in
/-- Cold start. The only prior information is the current agreement.
Even if the policy may disturb the position and use an arbitrary
history, it must be correct for every next successful command. -/
theorem cold {p q z : X} (diff : p ≠ q) (same : agree m p q z = true) :
    (∃ plan, ∀ x, agree m p q x = true → Wins m (agree m p q) plan x) ↔ Count X 7 := by
  obtain ⟨d,h,a⟩ := derive c law
  let L := history c m [p,q]
  let B := c.states.filter (indicator L)
  have st : Stage m L := (generated c d h a [p,q]).1
  have old : p ∈ L := (generated c d h a [p,q]).2.1 (by simp)
  have inside (x) : x ∈ B ↔ x ∉ L := by simp [B,indicator,c.all]
  have full (x) (ox : x ∉ L) : Full m L B x := by
    intro y eq
    exact (inside y).mpr (sameSide c law st eq ox)
  constructor
  · rintro ⟨plan,ok⟩
    rw [comparison c law diff] at ok
    have one := necessary c law st plan (B := B) (fun x hx => (inside x).mp hx)
      (fun x hx => ok x (decide_eq_true ((inside x).mp hx))) ⟨p,old⟩
    have oz := (outsideIff c law diff z).mp same
    have bound : Count X (2 * L.length + 1) := by
      apply (allIffSize c d h a st oz).mp
      intro x
      rw [layer c d h a st oz x]
      by_cases o : x ∈ L
      · exact .inl o
      exact .inr (one z x (full z oz) (full x o))
    rw [show L = _ from line c law diff] at bound
    exact bound
  intro ct
  have pred := (sectorSize c law diff same).2.mpr ct
  refine ⟨.ready (fun u => agree m p q (m u (if u ∈ L then z else m u p))),?_⟩
  -- The command itself may be the held-out position. Internal commands
  -- preserve the outside, external ones take successes to the line.
  intro x hx u ux
  by_cases oldU : u ∈ L
  · have uz : u ≠ z := fun eq => (outsideIff c law diff z).mp same (eq ▸ oldU)
    simpa only [oldU,↓reduceIte] using pred u z x uz ux (same.trans hx.symm)
  have ou := outsideProduct c law st oldU old
  simpa only [oldU,↓reduceIte] using pred u _ x (Ne.symm ou.2) ux (((outsideIff c law diff _).mpr ou.1).trans hx.symm)

open Lean Elab Command in
run_cmd
  for decl in [``orbit, ``shift, ``sameSide, ``persists, ``necessary, ``terminal, ``sweep, ``defaultOrbit, ``sufficient, ``criterion, ``cold] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms orbit
#print axioms shift
#print axioms sameSide
#print axioms persists
#print axioms necessary
#print axioms terminal
#print axioms sweep
#print axioms defaultOrbit
#print axioms sufficient
#print axioms criterion
#print axioms cold
end UHM.SafeLearning
