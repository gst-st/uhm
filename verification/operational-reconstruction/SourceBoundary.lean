import LocalInterface
import RiskFrontier
set_option autoImplicit false

/-! Distinguish a named part S of the source from the sensed line L.
Use ALL Boolean formulas on S and the current state. Even arbitrary
outside probes are allowed when they are guaranteed to succeed.
An auxiliary change can clock fixed points on a separate list R. -/
namespace UHM.SourceBoundary
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.InvariantLayer UHM.InformationLaws UHM.OrderOrganization UHM.LocalInterface
open UHM.SafeLearning UHM.SuccessfulMemory UHM.SymmetryAction
open OperationalNetwork.Refusal (Count)

variable {X : Type} {m : X → X → X} {S L : List X} {p q z : X}

/-- No constraint on the calculation between two observations. -/
inductive Tree (S : List X) where
  | predict (answer : X → Bool)
  | probe (u : X) (next : Record S → Tree S)

variable [DecidableEq X]

/-- A second degree of freedom toggles only on the specified commands.
The controller receives a response on a change of joint state. It reads
neither the extra coordinate nor the reason for the pulse. -/
def jointStep (m : X → X → X) (R : List X) (u x : X) (b : Bool) :=
  (m u x, if u ∈ R then !b else b)

def Tick (m : X → X → X) (R : List X) (u x : X) :=
  ∀ b, jointStep m R u x b ≠ (x,b)

def Valid (m : X → X → X) (f : X → Bool) (R : List X) : Tree S → X → Prop
  | .predict ans, x => ∀ u, u ≠ x → ans u = f (m u x)
  | .probe u next, x => Tick m R u x ∧
      Valid m f R (next (observe m S (m u x))) (m u x)

def Completes (m : X → X → X) (L S R : List X) :=
  ∃ start : Record S → Tree S, ∀ x, x ∉ L →
    Valid m (indicator L) R (start (observe m S x)) x

abbrev Can (m : X → X → X) (L S : List X) := Completes m L S S

variable {T R : List X}

theorem pulse (law : Laws m) (R : List X) (u x : X) :
    Tick m R u x ↔ u ∈ R ∨ u ≠ x := by
  constructor
  · intro tick
    by_cases yes : u ∈ R
    · exact .inl yes
    refine .inr fun eq => tick false ?_
    subst x
    simp [jointStep,yes,law.self]
  rintro (yes|ne) b
  · cases b <;> simp [jointStep,yes]
  exact fun eq => ne (law.faithful _ _ x ((congrArg Prod.fst eq).trans (law.self x).symm))

omit [DecidableEq X] in
/-- No purely position-dependent readout, including a tuple of all
passive comparisons, can register a change on self-application. -/
theorem noEvent {Y : Type} (law : Laws m) (read : X → Y) (x : X) :
    read (m x x) = read x := congrArg read (law.self x)

/-- A physical question available through this interface must respect
equality of its entire observation record. -/
def Supported (m : X → X → X) (S : List X) (f : X → Bool) :=
  ∀ x y, observe m S x = observe m S y → f x = f y

variable (c : Census X) (law : Laws m) (names : Stage m S)
include c law names

theorem insideConstant {f : X → Bool} (access : Supported m S f)
    (stable : Transport m f) (out : z ∉ S) {i j : X} (hi : i ∈ S) (hj : j ∈ S) :
    f i = f j := by
  by_cases eq : i = j
  · exact congrArg f eq
  let u := m i j
  have old : u ∈ S := names.closed i ⟨i,hi,law.self i⟩ j hj
  have step : Edge m u i j := ⟨(commute c law _ _).trans (reflect c law _ _),eq⟩
  have uz : u ≠ z := fun e => out (e ▸ old)
  have far : m u z ∉ S := by
    rw [commute c law]
    exact (outsideProduct c law names out old).1
  have same := access _ _ ((LocalInterface.partition c law names _ _).mpr (.inr ⟨out,far⟩))
  have pass := stable step (edge (selfSuccess law.faithful law.self uz))
  exact (show ∀ a b t v : Bool, (a = t ↔ b = v) → t = v → a = b by decide) _ _ _ _ pass same

/-- In a proper stage a transportable passive bit can at most test
membership. A nonconstant one exists precisely at index two. -/
theorem cut (old : ∃ b, b ∈ S) (out : z ∉ S) :
    (∃ f, Supported m S f ∧ Transport m f ∧ ∃ x y, f x ≠ f y) ↔
      Count X (2 * S.length + 1) := by
  constructor
  · rintro ⟨f,see,t,vary⟩
    refine InternalSignal.necessity c law names ⟨?_,?_,vary⟩ old out
    · intro g rg fg x
      exact see _ _ (LocalInterface.fixed g rg fg x)
    intro u x y ux uy eq
    have stepX := edge (selfSuccess law.faithful law.self ux)
    have stepY := edge (selfSuccess law.faithful law.self uy)
    exact (t stepX stepY).mp eq
  intro size
  have use := InternalSignal.sufficient c law names old out size
  obtain ⟨d,h,a⟩ := derive c law
  refine ⟨indicator S,?_,?_,use.2.2⟩
  · intro x y same
    rcases (LocalInterface.partition c law names x y).mp same with rfl|⟨ox,oy⟩
    · rfl
    simp [indicator,ox,oy]
  have lin := (bit c d h a names out).mpr size
  unfold Additive at lin
  rw [raw c d h law.self] at lin
  apply InformationLaws.partition (b := indicator S)
  intro u x y e
  have ux : u ≠ x := fun eq => e.moves (by rw [← e.to,eq,law.self])
  rw [← e.to,lin u x ux,Bool.xor_comm]

/-- Any closed stage T containing the readable names and pulse sites
traps all possible outsiders together. No bound on the observer's
private memory or computation is used. -/
theorem collapse (stage : Stage m T) (vis : S ⊆ T) (ticks : R ⊆ T)
    (out : z ∉ T) (f : X → Bool) (t : Tree S)
    (ok : ∀ x, x ∉ T → Valid m f R t x) :
    ∃ ans : X → Bool, ∀ x, x ∉ T → ∀ u, u ≠ x → ans u = f (m u x) := by
  induction t with
  | predict ans => exact ⟨ans,ok⟩
  | probe u next ih =>
    have hu : u ∈ T := Decidable.byContradiction fun ou =>
      ou (ticks (((pulse law R u u).mp (ok u ou).1).resolve_right (fun e => e rfl)))
    apply ih (observe m S z)
    intro x ox
    have before : m u x ∉ T := by
      rw [commute c law]
      exact (outsideProduct c law stage ox hu).1
    have more := (ok (m u x) before).2
    rw [reflect c law,(LocalInterface.partition c law names x z).mpr
      (.inr ⟨mt (@vis x) ox,mt (@vis z) out⟩)] at more
    exact more

theorem noMiddle (stage : Stage m T) (vis : S ⊆ T) (ticks : R ⊆ T)
    (sub : L ⊆ T) (st : Stage m L) (old : ∃ b, b ∈ L)
    (out : z ∉ T) (can : Completes m L S R) : Count X (2 * L.length + 1) := by
  obtain ⟨start,ok⟩ := can
  obtain ⟨b,hb⟩ := old
  obtain ⟨ans,all⟩ := collapse c law names stage vis ticks out (indicator L) (start (observe m S z))
    (fun x ox => by
      rw [(LocalInterface.partition c law names z x).mpr (.inr ⟨mt (@vis z) out,mt (@vis x) ox⟩)]
      exact ok x (mt (@sub x) ox))
  have oz := mt (@sub z) out
  have one (x : X) (ox : x ∉ T) : z = x ∨ m z x ∈ L := by
    apply Decidable.byContradiction
    intro no
    obtain ⟨uz,ux,hz,hx⟩ := distinguish c law st oz (mt (orbit c law st z x).mp no) hb
    have eq := (all z out _ uz).symm.trans (all x ox _ ux)
    simp [indicator,hz,hb,hx] at eq
  have reverse : T ⊆ L := by
    intro u hu
    obtain ⟨far,ne⟩ := outsideProduct c law stage out hu
    have e := (one (m z u) far).resolve_left (Ne.symm ne)
    rwa [reflect c law] at e
  obtain ⟨d,h,a⟩ := derive c law
  apply (allIffSize c d h a st oz).mp
  intro x
  rw [layer c d h a st oz x,orbit c law st]
  by_cases ox : x ∈ T
  · exact .inl (reverse ox)
  exact .inr (one _ ox)

theorem signal (sub : L ⊆ S) (st : Stage m L) (out : z ∉ L) (hp : p ∈ L)
    (hq : q ∈ L) (diff : p ≠ q) :
    (∃ f, Supported m S f ∧ Transport m f ∧ SignalAccess.SufficientOnce m L f) ↔
      Count X (2 * L.length + 1) ∨ ∀ u, u ∈ S := by
  have criterion (f : X → Bool) (t : Transport m f) :=
    SignalAccess.transportIff c law st out hp hq diff t
  constructor
  · rintro ⟨f,access,t,ok⟩
    rcases (criterion f t).mp ok with size|⟨i,hi,j,hj,ne⟩
    · exact .inl size
    exact .inr fun u => Decidable.byContradiction fun miss =>
      ne (insideConstant c law names access t miss (sub hi) (sub hj))
  rintro (size|all)
  · have transport : Transport m (fun _ => false) := by intro _ _ _ _ _ _ _; exact Iff.rfl
    exact ⟨_,fun _ _ _ => rfl,transport,(criterion _ transport).mpr (.inl size)⟩
  obtain ⟨f,t,ne⟩ := law.bits p q diff
  refine ⟨f,?_,t,(criterion _ t).mpr (.inr ⟨p,hp,q,hq,ne⟩)⟩
  intro i j eq
  exact congrArg f (((LocalInterface.partition c law names i j).mp eq).resolve_right
    (fun bad => bad.1 (all i)))

/-- A finite formula for a finite disjunction of singleton tests. -/
def marks (S : List X) : List X → ActionFormula.Request (Names S)
  | [] => .neg (.eq (.unknown ()) (.unknown ()))
  | u :: tail =>
    if h : u ∈ S then
      .neg (.both (.neg (.eq (.unknown ()) (.known ⟨u,h⟩))) (.neg (marks S tail)))
    else marks S tail

omit c law names in
theorem marked (x : X) (w : List X) :
    observe m S x (marks S w) = true ↔ x ∈ S ∧ x ∈ w := by
  induction w with
  | nil => simp [observe,ActionFormula.passes,marks,ActionFormula.check,ActionFormula.run]
  | cons u w ih =>
    by_cases hu : u ∈ S
    · have e : observe m S x (marks S (u :: w)) =
          (decide (x = u) || observe m S x (marks S w)) := by
        simp [observe,ActionFormula.passes,marks,hu,ActionFormula.check,ActionFormula.run]
        rfl
      rw [e,Bool.or_eq_true,decide_eq_true_iff,ih,List.mem_cons]
      by_cases eq : x = u
      · simp [eq,hu]
      simp [eq]
    have e : marks S (u :: w) = marks S w := by simp [marks,hu]
    rw [e,ih,List.mem_cons]
    by_cases eq : x = u
    · simp [eq,hu]
    simp [eq]

/-- Support has an exact syntactic meaning. The apparent access to
an infinite record adds no new Boolean predicates on this finite sector. -/
theorem definable (f : X → Bool) :
    Supported m S f ↔ ∃ t, ∀ x, observe m S x t = f x := by
  constructor
  · intro see
    let yes := marks S (c.states.filter f)
    have inside (x : X) : observe m S x yes = true ↔ x ∈ S ∧ f x = true := by
      simp [yes,marked,c.all]
    by_cases out : c.states.any (fun x => decide (x ∉ S) && f x) = true
    · obtain ⟨u,_,e⟩ := List.any_eq_true.mp out
      obtain ⟨fresh,on⟩ := Bool.and_eq_true _ _ |>.mp e
      refine ⟨.neg (marks S (c.states.filter fun x => !(f x))),fun x => ?_⟩
      change (!(observe m S x (marks S (c.states.filter fun i => !(f i))))) = f x
      rw [Bool.eq_iff_iff,Bool.not_eq_true',Bool.eq_false_iff,Ne,marked]
      by_cases hx : x ∈ S
      · simp [c.all,hx]
      have hit := (see x u ((LocalInterface.partition c law names _ _).mpr
        (.inr ⟨hx,of_decide_eq_true fresh⟩))).trans on
      simp [hit,hx]
    refine ⟨yes,fun x => ?_⟩
    rw [Bool.eq_iff_iff,inside]
    exact ⟨And.right,fun on => ⟨Decidable.byContradiction fun miss =>
      out (List.any_eq_true.mpr ⟨x,c.all x,by simp [on,miss]⟩),on⟩⟩
  rintro ⟨t,all⟩ x y eq
  exact (all x).symm.trans ((congrFun eq t).trans (all y))

/-- Predict directly on a named input, delegate the entire unnamed
class to the continuation. Only finitely many equality tests occur. -/
def identify (c : Census X) (m : X → X → X) (L S : List X)
    (more : Tree S) (r : Record S) : Tree S :=
  if r (marks S S) then .predict (fun u => r (marks S
    (c.states.filter fun x => indicator L (m u x))))
  else more

omit names law in
theorem identified (R : List X) (more : Tree S) (x : X)
    (ok : x ∉ S → Valid m (indicator L) R more x) :
    Valid m (indicator L) R (identify c m L S more (observe m S x)) x := by
  unfold identify
  split
  next yes =>
    have inside := ((marked x S).mp yes).1
    intro u _
    rw [Bool.eq_iff_iff,marked,List.mem_filter]
    simp [inside,c.all]
  next no => exact ok (fun h => no ((marked x S).mpr ⟨h,h⟩))

/-- On any input satisfying P the detector either answers or invokes
the supplied continuation at the original point outside T. The
predicate P is for the proof only, never supplied to the controller. -/
def Detects (m : X → X → X) (L S R T : List X) :=
  ∀ (P : X → Prop) (tail : Record S → Tree S),
    (∀ x, P x → x ∉ T → Valid m (indicator L) R (tail (observe m S x)) x) →
    ∃ run : Record S → Tree S,
      ∀ x, P x → Valid m (indicator L) R (run (observe m S x)) x

omit names in
theorem extend (sub : L ⊆ S) (st : Stage m L) (old : ∃ b, b ∈ L)
    (vis : S ⊆ T) (u : X) (extra : u ∈ R) (ih : Detects m L S R T) :
    Detects m L S R (advance c m T u) := by
  by_cases known : u ∈ T
  · simpa only [advance,ite_eq_left known] using ih
  obtain ⟨b,hb⟩ := old
  have ou := mt (@vis u) known
  let v := m u b
  intro P tail ends
  obtain ⟨inner,run⟩ := ih (fun y => P (m u y) ∧ m u y ∉ T ∧ u ≠ y)
    (fun _ => .probe u tail) (by
      rintro y ⟨py,oy,ne⟩ far
      refine ⟨(pulse law _ _ _).mpr (.inl extra),ends _ py ?_⟩
      intro ins
      obtain ⟨d,h,_⟩ := derive c law
      have e := (adjacent c (m := m) u _ known).mp ins
      rw [grow,raw c d h law.self] at e
      rcases e with seen | back | ⟨a,ha,eq⟩
      · exact oy seen
      · exact ne (by rw [← reflect c law u y,back,law.self])
      · exact far (by rwa [← reflect c law u y,eq,reflect c law]))
  apply ih P
    (fun _ => .probe u (identify c m L S
      (.probe v (identify c m L S (.probe v inner)))))
  intro x px ox
  have out := mt (@sub x) (mt (@vis x) ox)
  obtain ⟨move,diag⟩ := RestoredProbe.diagnostic c law st hb (mt (@sub u) ou) out
  refine ⟨(pulse law _ _ _).mpr (.inl extra),identified c _ _ _ ?_⟩
  intro _
  refine ⟨(pulse law _ _ _).mpr (.inr move),identified c _ _ _ ?_⟩
  intro miss
  have diff : u ≠ x := fun eq => miss (sub (diag.mpr eq))
  have back : v ≠ m v (m u x) := by
    intro eq
    have e := congrArg (m v) eq
    rw [law.self,reflect c law] at e
    exact move e
  refine ⟨(pulse law _ _ _).mpr (.inr back),?_⟩
  rw [reflect c law]
  apply run
  rw [reflect c law]
  refine ⟨px,ox,?_⟩
  intro eq
  have e := congrArg (m u) eq
  rw [law.self,reflect c law] at e
  exact diff e

theorem coverage (sub : L ⊆ S) (st : Stage m L) (old : ∃ b, b ∈ L)
    (w : List X) (ticks : w ⊆ R) : Detects m L S R (history c m (S ++ w)) := by
  obtain ⟨d,h,a⟩ := derive c law
  induction w using fromEnd with
  | nil =>
    intro P tail ends
    refine ⟨fun r => identify c m L S (tail r) r,fun x px => identified c _ _ _ ?_⟩
    intro ox
    apply ends x px
    rw [List.append_nil]
    exact mt ((generated c d h a S).2.2 (· ∈ S) names.closed (fun _ e => e) x) ox
  | append_singleton w u ih =>
    rw [← List.append_assoc,GeneratedClosure.append]
    exact extend c law sub st old
      (fun {_} e => (generated c d h a (S ++ w)).2.1 (List.mem_append_left _ e))
      u (ticks (by simp)) (ih (fun {_} e => ticks (List.mem_append_left _ e)))

/-- Exact joint criterion. Passive names and command-dependent pulses
can substitute for one another at the level of generated closure. -/
theorem clock (sub : L ⊆ S) (st : Stage m L) (old : ∃ b, b ∈ L) (out : z ∉ L)
    (R : List X) :
    Completes m L S R ↔ Count X (2 * L.length + 1) ∨ ∀ u, u ∈ history c m (S ++ R) := by
  obtain ⟨d,h,a⟩ := derive c law
  let T := history c m (S ++ R)
  have g := generated c d h a (S ++ R)
  have vis : S ⊆ T := fun {_} e => g.2.1 (List.mem_append_left _ e)
  have ticks : R ⊆ T := fun {_} e => g.2.1 (List.mem_append_right _ e)
  constructor
  · intro can
    by_cases full : c.states.all (fun u => decide (u ∈ T)) = true
    · exact .inr fun u => of_decide_eq_true (List.all_eq_true.mp full u (c.all u))
    have missing : c.states.any (fun x => decide (x ∉ T)) = true := by
      apply Decidable.byContradiction
      intro no
      refine full (List.all_eq_true.mpr fun x hx => decide_eq_true ?_)
      exact Decidable.byContradiction fun ox =>
        no (List.any_eq_true.mpr ⟨x,hx,decide_eq_true ox⟩)
    obtain ⟨u,_,ou⟩ := List.any_eq_true.mp missing
    exact .inl (noMiddle c law names g.1 vis ticks (fun {_} e => vis (sub e)) st old
      (show u ∉ T from of_decide_eq_true ou) can)
  rintro (size|all)
  · have add := (bit c d h a st out).mpr size
    refine ⟨fun _ => .predict (fun u => !(indicator L u)),?_⟩
    intro x ox u ux
    have eq := add u x ux
    rw [raw c d h law.self,show indicator L x = true from decide_eq_true ox,Bool.xor_true] at eq
    exact eq.symm
  exact coverage c law names sub st old R (fun {_} e => e)
    (· ∉ L) (fun _ => .predict (indicator L)) (fun x _ ox => (ox (all x)).elim)

theorem frontier (sub : L ⊆ S) (st : Stage m L) (old : ∃ b, b ∈ L) (out : z ∉ L) :
    Can m L S ↔ Count X (2 * L.length + 1) ∨ ∀ u, u ∈ S := by
  obtain ⟨d,h,a⟩ := derive c law
  have g := generated c d h a (S ++ S)
  refine (clock c law names sub st old out S).trans (or_congr Iff.rfl ?_)
  constructor
  · intro all x
    exact g.2.2 (· ∈ S) names.closed (fun _ e => (List.mem_append.mp e).elim id id) x (all x)
  exact fun all x => g.2.1 (List.mem_append_left _ (all x))

open Lean Elab Command in
run_cmd
  for decl in [``pulse, ``noEvent, ``identified, ``extend, ``coverage, ``clock,
      ``insideConstant, ``cut, ``collapse, ``noMiddle, ``frontier, ``signal, ``marked, ``definable] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms insideConstant
#print axioms cut
#print axioms collapse
#print axioms noMiddle
#print axioms clock
#print axioms frontier
#print axioms signal
#print axioms marked
#print axioms definable
end UHM.SourceBoundary
