import ActionFormula
import SafeLearning
set_option autoImplicit false

/-! What can be learned with only the names of a closed stage?
The state can occur in either slot of any passive action expression.
Only Boolean answers leave the evaluator. Routing an expression's raw
value to the actuator is a separate capability, considered at the end. -/
namespace UHM.LocalInterface
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer UHM.SymmetryAction
open UHM.OrderOrganization UHM.SafeLearning UHM.InvariantLayer
open OperationalNetwork.Refusal (Count)

variable {X : Type} {m : X → X → X} {L : List X} {p q x y z : X}

abbrev Names (L : List X) := {u // u ∈ L}
abbrev Record (L : List X) := ActionFormula.Request (Names L) → Bool

/-- All passive answers at once, even for expressions using the
unknown repeatedly. A reader can postprocess this record arbitrarily. -/
def observe [DecidableEq X] (m : X → X → X) (L : List X) (x : X) : Record L :=
  ActionFormula.passes m Subtype.val x

theorem fixed [DecidableEq X] : InternalSignal.FixedValues m L (observe m L) := by
  intro g rg fg x
  have names : g ∘ (Subtype.val : Names L → X) = Subtype.val :=
    funext fun u => fg _ u.property
  funext test
  have eq := ActionFormula.preserve (j := g) (a := m) (b := m) ⟨rg.injective,rg.law⟩
    Subtype.val (fun _ => x) test
  rw [names] at eq
  exact eq.symm

/-- Once a history of Boolean answers is fixed, a deterministic command
is chosen from the named inputs. Equivariance is required of that choice
as the input names vary. No membership or success condition is imposed. -/
structure Selector (m : X → X → X) (L : List X) where
  pick : (Names L → X) → X
  natural : ∀ g, Renaming m g → ∀ names, pick (g ∘ names) = g (pick names)

def command (s : Selector m L) := s.pick Subtype.val

variable [DecidableEq X] (c : Census X) (law : Laws m) (st : Stage m L)
include c law st

/-- The complete observations isolate each named point and have
exactly one further class if there are any unnamed points. -/
theorem partition (x y : X) :
    observe m L x = observe m L y ↔ x = y ∨ (x ∉ L ∧ y ∉ L) := by
  constructor
  · intro eq
    have compare (a : Names L) : x = a.val ↔ y = a.val := by
      have hit := congrFun eq (.eq (.unknown ()) (.known a))
      change decide (x = a.val) = decide (y = a.val) at hit
      rwa [Bool.eq_iff_iff,decide_eq_true_iff,decide_eq_true_iff] at hit
    by_cases hx : x ∈ L
    · exact .inl (((compare ⟨x,hx⟩).mp rfl).symm)
    exact .inr ⟨hx,fun hy => hx (((compare ⟨y,hy⟩).mpr rfl).symm ▸ hy)⟩
  rintro (rfl|⟨ox,oy⟩)
  · rfl
  exact InternalSignal.outside c law st fixed ox oy

theorem commands (old : ∃ b, b ∈ L) (u : X) :
    (∃ s : Selector m L, command s = u) ↔ u ∈ L := by
  constructor
  · rintro ⟨s,rfl⟩
    apply Decidable.byContradiction
    intro out
    obtain ⟨d,h,a⟩ := derive c law
    obtain ⟨g,rg,fg,moved⟩ := displaced c d h a st old out
    rw [raw c d h law.self] at rg
    have names : g ∘ (Subtype.val : Names L → X) = Subtype.val :=
      funext fun v => fg _ v.property
    exact moved ((s.natural g rg Subtype.val).symm.trans (congrArg s.pick names))
  exact fun hu => ⟨⟨fun names => names ⟨u,hu⟩,fun _ _ _ => rfl⟩,rfl⟩

/-- An attempt has no safety precondition. The reply determines the
entire next experiment, including the next selector. -/
inductive Experiment (m : X → X → X) (L : List X) where
  | ready (answer : X → Bool)
  | attempt (s : Selector m L) (next : Record L → Experiment m L)

def Correct (f : X → Bool) : Experiment m L → X → Prop
  | .ready ans, x => ∀ u, u ≠ x → ans u = f (m u x)
  | .attempt s next, x =>
    let y := m (command s) x
    Correct f (next (observe m L y)) y

/-- Fix a single record for every continuation. -/
def replay (r : Record L) : Experiment m L → Plan X
  | .ready ans => .ready ans
  | .attempt s next => .probe (command s) (fun _ => replay r (next r))

theorem step (old : ∃ b, b ∈ L) (s : Selector m L) (ox : x ∉ L) :
    command s ≠ x ∧ m (command s) x ∉ L ∧
      observe m L (m (command s) x) = observe m L x := by
  have inside := (commands c law st old _).mp ⟨s,rfl⟩
  have out : m (command s) x ∉ L := by
    rw [commute c law]
    exact (SuccessfulMemory.outsideProduct c law st ox inside).1
  exact ⟨fun eq => ox (eq ▸ inside),out,(partition c law st _ _).mpr (.inr ⟨out,ox⟩)⟩

/-- At any outside start, every attempted command actually succeeds.
The complete record and therefore all subsequent choices are unchanged
if the observer is fed the record of a single outside point throughout. -/
theorem simulation (old : ∃ b, b ∈ L) (oz : z ∉ L) (ox : x ∉ L)
    (f : X → Bool) (e : Experiment m L) :
    Correct f e x ↔ Wins m f (replay (observe m L z) e) x := by
  induction e generalizing x with
  | ready => exact Iff.rfl
  | attempt s next ih =>
    obtain ⟨ok,out,eq⟩ := step c law st old s ox
    have same := eq.trans ((partition c law st _ _).mpr (.inr ⟨ox,oz⟩))
    simp only [Correct,replay,Wins,same,ih _ out]
    exact ⟨fun h => ⟨ok,h⟩,And.right⟩

omit st in
/-- With arbitrary external commands but a guarantee of success,
even the full passive record before the first probe cannot improve
the threshold for acquiring a predictor of the pair. -/
theorem passive (diff : p ≠ q) (same : agree m p q z = true) :
    let L := history c m [p,q]
    (∃ plan : Record L → Plan X, ∀ x, x ∉ L →
      Wins m (agree m p q) (plan (observe m L x)) x) ↔ Count X 7 := by
  obtain ⟨d,h,a⟩ := derive c law
  have stage := (generated c d h a [p,q]).1
  have oz := (outsideIff c law diff z).mp same
  rw [← cold c law diff same]
  constructor
  · rintro ⟨plan,ok⟩
    refine ⟨plan (observe m _ z),fun x hx => ?_⟩
    have ox := (outsideIff c law diff _).mp hx
    rw [(partition c law stage z x).mpr (.inr ⟨oz,ox⟩)]
    exact ok x ox
  rintro ⟨plan,ok⟩
  exact ⟨fun _ => plan,fun x ox => ok x ((outsideIff c law diff x).mpr ox)⟩

omit st in
/-- With only the named inputs, even unrestricted attempts and full
passive observations at every step have the same threshold. Prediction
is tested on every future successful command, including external ones. -/
theorem attempts (diff : p ≠ q) (same : agree m p q z = true) :
    let L := history c m [p,q]
    (∃ plan : Record L → Experiment m L, ∀ x, x ∉ L →
      Correct (agree m p q) (plan (observe m L x)) x) ↔ Count X 7 := by
  obtain ⟨d,h,a⟩ := derive c law
  let L := history c m [p,q]
  have gen := generated c d h a [p,q]
  have old : ∃ b, b ∈ L := ⟨p,gen.2.1 (by simp)⟩
  have oz := (outsideIff c law diff z).mp same
  constructor
  · rintro ⟨plan,ok⟩
    apply (passive c law diff same).mp
    exact ⟨fun r => replay (observe m L z) (plan r),fun x ox =>
      (simulation c law gen.1 old oz ox _ _).mp (ok x ox)⟩
  intro count
  have size : Count X (2 * L.length + 1) := by
    rw [show L = _ from line c law diff]
    exact count
  have add := (bit c d h a gen.1 oz).mpr size
  refine ⟨fun _ => .ready (fun u => !(agree m p q u)),?_⟩
  intro x ox u ux
  have eq := add u x ux
  rw [raw c d h law.self,← comparison c law diff,(outsideIff c law diff x).mpr ox] at eq
  rw [eq,Bool.xor_true]

/-- Routing the raw term m p x as a command resets an outside state
to p without risking refusal. The final equality record is consequently
independent of x. Reading the command label itself also recovers x. -/
theorem rawRoute (hp : p ∈ L) (ox : x ∉ L) :
    let u := m p x
    u ∉ L ∧ u ≠ x ∧ m u x = p ∧ observe m L (m u x) = observe m L p ∧ m p u = x := by
  have move := SuccessfulMemory.outsideProduct c law st ox hp
  rw [commute c law x p] at move
  have back : m (m p x) x = p := by
    rw [commute c law (m p x) x,commute c law p x,reflect c law]
  exact ⟨move.1,move.2,back,congrArg (observe m L) back,reflect c law _ _⟩

open Lean Elab Command in
run_cmd
  for decl in [``fixed, ``partition, ``commands, ``step, ``simulation, ``passive, ``attempts, ``rawRoute] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms fixed
#print axioms partition
#print axioms commands
#print axioms step
#print axioms simulation
#print axioms passive
#print axioms attempts
#print axioms rawRoute
end UHM.LocalInterface
