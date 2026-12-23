import ActicaBranchDriver
set_option autoImplicit false

/-! One preparation, two self-applications and the original contact meter.
No side is passed as an instruction. An undecided port gives no reading. -/
namespace UHM.BranchExecution
open MathFoundations.Autogeny ActionObservation ActionDynamics
open OperationalNetwork WordResponse FreeLaw ContactSource ContactBalance ContactMeter
open BranchDriver

abbrev Chamber := Option (Stock × Plan)

/-- In self-application the two slots are the same. The activating
stock supplies the comparison. The target supplies its clock and plan. -/
def resolve (lag : Nat) : Chamber → Chamber → Chamber
  | some (s,_), some (u,t) => do
    let i ← pick s
    if t.pending.isEmpty then none else some (BranchDriver.advance lag u, grant i t)
  | _, _ => none

abbrev source (lag : Nat) := lift (resolve lag)
theorem valid (lag : Nat) : Joint (source lag) := liftJoint _

def self (lag : Nat) (x : Chamber) : Chamber :=
  ((source lag).act (embed x) (embed x)).2.join

theorem stepSelf (lag : Nat) (s : Stock) (t : Plan) (i : Bool)
    (a : pick s = some i) (p : t.pending ≠ []) :
    self lag (some (s,t)) = some (BranchDriver.advance lag s,grant i t) ∧
    step t (grant i t) := by
  change resolve lag (some (s,t)) (some (s,t)) = _ ∧ _
  exact ⟨by simp [resolve,a,p],p,i,rfl⟩

def terminal (b g : Int) (lag : Nat) (s : Stock) : Chamber :=
  self lag (self lag (some (s,start b [g,g])))

theorem issued {i j : Bool} (b g : Int) (lag : Nat) (s : Stock)
    (a : pick s = some i) (z : pick (BranchDriver.advance lag s) = some j) :
    let t := grant j (grant i (start b [g,g]))
    terminal b g lag s = some (BranchDriver.advance lag (BranchDriver.advance lag s),t) ∧
    Finish step (start b [g,g]) t := by
  let root := start b [g,g]
  obtain ⟨p,h⟩ := stepSelf lag s root i a (by simp [root,start])
  obtain ⟨u,v⟩ := stepSelf lag _ (grant i root) j z (by cases i <;> simp [grant,root,start])
  exact ⟨(congrArg (self lag) p).trans u,⟨.next h (.next v (.here _)),
    (halt _).mpr (by cases i <;> cases j <;> rfl)⟩⟩

/-- A single prepared state is probed on its one-word and repeated
continuations. The formula uses effect(w,w), not a label lookup. -/
def read (m k : Int) (t : Plan) (w : List ResponseChoice.Command) : Option Int :=
  (instrument m k).read () (run (instrument m k) (w.map Node.pulse) (embed (.preparing t)))

def observe (m k b g : Int) (lag : Nat) (s : Stock) : Option Int := do
  let (_,t) ← terminal b g lag s
  let u ← read m k t cross
  let v ← read m k t (cross ++ cross)
  return v-u-u

theorem silent (m k b g : Int) (lag : Nat) (s : Stock) (eq : s.left = s.right) :
    terminal b g lag s = none ∧ observe m k b g lag s = none := by
  have first : self lag (some (s,start b [g,g])) = none := by
    change resolve lag (some (s,start b [g,g])) (some (s,start b [g,g])) = none
    simp [resolve,(idle s eq).1]
  have t : terminal b g lag s = none := by rw [terminal,first]; rfl
  exact ⟨t,by rw [observe,t];rfl⟩

/-- The label below is a prediction proved after defining observe.
The experimental parameters are independent of the controller. -/
def outcome (i j : Bool) : Int := if i = j then (if i then 22 else 26) else 24

structure Scale where
  m : Int
  k : Int
  b : Int
  g : Int
  c : Int
  pos : 0 < c
  split : c = 4*g
  cal : Universal m k c b [g,g]

def mixed (d : Scale) := observe d.m d.k d.b d.g

theorem reading (d : Scale) (lag : Nat) (s : Stock) {i j : Bool}
    (a : pick s = some i) (z : pick (BranchDriver.advance lag s) = some j) :
    mixed d lag s = some (d.c * outcome i j) := by
  obtain ⟨h,e⟩ := issued d.b d.g lag s a z
  let t := grant j (grant i (start d.b [d.g,d.g]))
  have rawRead (w) : read d.m d.k t w = some (raw d.m d.k t w) := actualProbe _ _ w _
  unfold mixed observe
  rw [h]
  change (do
    let u ← read d.m d.k t cross
    let v ← read d.m d.k t (cross ++ cross)
    pure (v-u-u)) = _
  simp only [rawRead,Option.bind_eq_bind,Option.bind_some,Option.pure_def]
  apply congrArg some
  change sq (raw d.m d.k t) cross = _
  rw [heldOut (d.cal _ e).1]
  have := d.split
  cases i <;> cases j <;> simp [outcome,grant,start] <;> omega

end UHM.BranchExecution
