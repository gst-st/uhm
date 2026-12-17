import ActicaCountermodels
import InquiryTransport
set_option autoImplicit false

/-! A probe transfers one unit, if available. Using it without resetting
the coupling disconnects the input. The controller sees the coupling,
not the remaining input. The recorded quantity is transferred units. -/
namespace UHM.InquirySource
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels
open OperationalNetwork.Inquiry
open Refinement

inductive Phase where
  | resting | armed | detached
  deriving DecidableEq, Repr
open Phase

def next : Phase → Bool → Phase
  | detached, _ => detached
  | _, false => armed
  | resting, true => detached
  | armed, true => resting

def stroke (x : Phase) (a : Bool) := a && !(x == detached)

structure Cell where
  phase : Phase
  stored : Nat
  left : Nat

def move (s : Cell) (a : Bool) : Cell :=
  if stroke s.phase a && s.left != 0 then
    ⟨next s.phase a, s.stored + 1, s.left - 1⟩
  else ⟨next s.phase a, s.stored, s.left⟩

abbrev D := Option Bool × Cell
def seed (x : Phase) (w : Nat) : Nat × D := (0,none,⟨x,0,w⟩)
def key (a : Bool) : Nat × D := (0,some a,⟨resting,0,0⟩)
def board : Table D where
  idle := (seed resting 0).2
  apply label s := match label.1 with
    | none => s
    | some a => (s.1,move s.2 a)
  rest _ := rfl

def fire (a : Bool) (s : Nat × D) : Nat × D :=
  ((source board).eval ((source board).ρ (key a))).obj s

theorem admissible :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧
    ∀ a, (source board).IsA (key a) ∧ ∀ s, (source board).act (key a) s = fire a s :=
  ⟨allThirteen _, injective _, fun a =>
    ⟨fun eq => (show some a ≠ none by simp) (congrArg (fun z : Nat × D => z.2.1) eq), fun _ => rfl⟩⟩

/-- Determine a transition label by comparing two single-step experiments
at input 0 and 1. Its validity at every depth is proved below. -/
def probe (x : Phase) (a : Bool) (w : Nat) :=
  (fire a (seed x w)).2.2.stored

def arena : Arena Phase Bool where
  modes := [resting,armed,detached]
  full := by intro x; cases x <;> decide
  menu _ := [true,false]
  replies x a := [next x a]
  keeps _ _ _ := true
  splits x a _ := probe x a 0 != probe x a 1

def expose (d : Nat) (x : Phase) (a : Bool) :=
  if stroke x a then d+1 else d
def count (d w : Nat) := min d w

theorem transfer (x : Phase) (a : Bool) (d w : Nat) :
    move ⟨x,count d w,w-d⟩ a = ⟨next x a, count (expose d x a) w,w-expose d x a⟩ := by
  simp only [move,count,expose]
  cases stroke x a <;> simp
  split <;> simp <;> constructor <;> omega

def model : Arena.Instrument arena Nat Nat Nat where
  start _ := 0
  step d x a _ := expose d x a
  read := count
  valid _ _ := True
  begins _ := trivial
  finite _ d _ := ⟨List.range (d+1),fun w => List.mem_range.mpr (Nat.lt_succ_of_le (Nat.min_le_left d w))⟩
  reflect x d _ a _ y _ := by
    refine ⟨trivial,⟨fun _ u v eq => ?_,fun _ => rfl⟩,?_⟩
    · unfold count expose at *
      split at eq <;> omega
    have label : arena.splits x a y = stroke x a := by cases x <;> cases a <;> rfl
    rw [label]
    cases hit : stroke x a
    · simp only [expose,hit,Bool.false_eq_true,↓reduceIte]
      exact ⟨False.elim,fun ⟨_,_,e,n⟩ => n e⟩
    simp only [expose,hit,↓reduceIte]
    exact ⟨fun _ => ⟨d,d+1,by unfold count; omega,by unfold count; omega⟩,fun _ => trivial⟩

variable {p : Controller Phase Bool} {x : Phase} (t : Arena.Play arena p x)

def run (w : Nat) : Nat → Nat × D
  | 0 => seed x w
  | n+1 => fire (t.action n) (run w n)

def record (n w : Nat) := (run t w n).2.2.stored

theorem coupling (i : Nat) : t.mode (i+1) = next (t.mode i) (t.action i) := by
  have e := t.follow i
  simpa only [arena, Arena.Play.action, List.mem_singleton,List.cons_ne_nil,
    false_and,or_false] using e

theorem execution (w i : Nat) :
    (run t w i).2.2 = ⟨t.mode i, model.view t i w, w-model.state t i⟩ := by
  induction i with
  | zero => rw [t.entry]; simp [run,seed,model,Arena.Instrument.view,Arena.Instrument.state,count]
  | succ i ih =>
    change move (run t w i).2.2 (t.action i) = _
    rw [ih,coupling t i]
    exact transfer _ _ _ _

theorem actual : record t = model.view t :=
  funext fun i => funext fun w => congrArg Cell.stored (execution t w i)

theorem law (x : Phase) : arena.selected x = true ↔
    ∃ p : Controller Phase Bool, ∀ t : Arena.Play arena p x,
      Preserves (record t) ∧ Unbounded (record t) := by
  rw [model.physical]
  constructor
  · rintro ⟨p,ok⟩
    exact ⟨p,fun t => by rw [actual]; exact (ok t).2⟩
  rintro ⟨p,ok⟩
  refine ⟨p,fun t => ⟨fun i => ?_,by rw [← actual]; exact ok t⟩⟩
  unfold Arena.Play.legal
  cases t.action i <;> simp [arena]

theorem choices :
    arena.selected resting = true ∧ arena.selected armed = true ∧ arena.selected detached = false ∧
    arena.ask resting = some false ∧ arena.ask armed = some true := by decide

theorem premature (u : Arena.Play arena p resting) (early : u.action 0 = true) :
    Splits (record u 0) (record u 1) ∧ ¬ Unbounded (record u) := by
  rw [actual]
  have off (i : Nat) : u.mode (i+1) = detached := by
    induction i with
    | zero => rw [coupling,u.entry,early]; rfl
    | succ i ih => rw [coupling,ih]; rfl
  have stop (i : Nat) : model.state u (i+1) = 1 := by
    induction i with
    | zero => rw [Arena.Instrument.state,u.entry,early]; rfl
    | succ i ih =>
      rw [Arena.Instrument.state,off i,ih]
      change expose 1 detached (u.action (i+1)) = 1
      cases u.action (i+1) <;> rfl
  constructor
  · refine ⟨0,1,by rfl,?_⟩
    unfold Arena.Instrument.view
    rw [stop]
    decide
  intro many
  obtain ⟨n,sep⟩ := many 3
  apply bound (f := model.view u n) (a := [0,1]) _ sep
  intro w
  unfold Arena.Instrument.view
  cases n with
  | zero => simp [model,Arena.Instrument.state,count]
  | succ n => rw [stop]; change min 1 w ∈ [0,1]; cases w <;> simp

#print axioms transfer
#print axioms model
#print axioms coupling
#print axioms admissible
#print axioms execution
#print axioms law
#print axioms choices
#print axioms premature
/-! Close the loop. Both wirings are preparations in one source. After
preparation there is no external command, clock or read of the supply. -/
namespace Self
def wire (linked : Bool) (x : Phase) := !linked || x == armed

/-- The input carries both the coupling bit and the sensor phase.
An empty label acts as the identity. -/
def device : Table D where
  idle := (seed resting 0).2
  apply label s := match label.1 with
    | none => s
    | some b => (s.1,move s.2 (wire b label.2.phase))
  rest _ := rfl

def evolve (linked : Bool) (w : Nat) : Nat → Nat × D
  | 0 => (0,some linked,⟨resting,0,w⟩)
  | n+1 =>
    let s := evolve linked w n
    ((source device).eval ((source device).ρ s)).obj s

def read (linked : Bool) (n w : Nat) := (evolve linked w n).2.2.stored

theorem live (linked : Bool) (w n : Nat) :
    (source device).IsA (evolve linked w n) ∧
    (source device).act (evolve linked w n) (evolve linked w n) = evolve linked w (n+1) := by
  have tag : (evolve linked w n).2.1 = some linked := by
    induction n with
    | zero => rfl
    | succ i ih =>
      change (device.apply (evolve linked w i).2 (evolve linked w i).2).1 = _
      simp [device,ih]
  exact ⟨fun h => (show some linked ≠ none by simp)
    (tag.symm.trans (congrArg (fun s : Nat × D => s.2.1) h)),rfl⟩

theorem realizes (linked : Bool) (u : Arena.Play arena p resting)
    (same : ∀ i, u.action i = wire linked (u.mode i)) :
    read linked = record u := by
  have sim (w n : Nat) :
      (evolve linked w n).2 = (some linked,(run u w n).2.2) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change device.apply (evolve linked w n).2 (evolve linked w n).2 =
        (some linked,move (run u w n).2.2 (u.action n))
      rw [ih,same,execution]
      rfl
  funext n w
  unfold read record
  rw [sim]

theorem contrast :
    SatAll13Act (source device) ∧ SatA5_inj (source device) ∧
    (Preserves (read true) ∧ Unbounded (read true)) ∧
    (Preserves (read false) ∧ Splits (read false 0) (read false 1) ∧ ¬Unbounded (read false)) := by
  let u := arena.challenge (arena.direct false) resting
  let free : Controller Phase Bool := ⟨Unit,(),fun _ _ => true,fun _ _ _ _ => ()⟩
  let v := arena.challenge free resting
  have follows (i) : u.action i = wire true (u.mode i) := by
    change (arena.ask (u.mode i)).getD false = _
    cases u.mode i <;> decide
  rw [realizes true u follows,realizes false v (fun _ => rfl)]
  obtain ⟨ok,fast⟩ := Arena.guaranteed choices.1 u
  obtain ⟨_,keep,grow⟩ := model.transport u (fun i => (ok i).1)
  have stable : Preserves (record v) := by
    rw [actual]
    have good : v.Intact := by
      intro i
      exact ⟨⟨List.mem_cons_self,List.cons_ne_nil _ _⟩,rfl⟩
    exact (model.transport v (fun i => (good i).1)).2.1.mp good
  refine ⟨allThirteen _,injective _,?_,stable,premature v rfl⟩
  rw [actual]
  exact ⟨keep.mp ok,unbounded (keep.mp ok) (grow.mp (u.now fast))⟩

def depth (b : Bool) (i : Nat) := if b then i/2 else min 1 i

def phase (b : Bool) (i : Nat) : Phase :=
  if b then (if i%2 = 0 then resting else armed)
  else if i = 0 then resting else detached

theorem cycle (b : Bool) (i : Nat) :
    let a := wire b (phase b i)
    next (phase b i) a = phase b (i+1) ∧ expose (depth b i) (phase b i) a = depth b (i+1) := by
  cases b with
  | false =>
    cases i with
    | zero => exact ⟨rfl,rfl⟩
    | succ i =>
      simp [wire,phase,next,depth,expose,stroke]
  | true =>
    by_cases h : i%2 = 0
    · have j : (i+1)%2 ≠ 0 := by omega
      simp [wire,phase,next,depth,expose,stroke,h,j]
      exact ⟨rfl,by omega⟩
    have j : (i+1)%2 = 0 := by omega
    simp [wire,phase,next,depth,expose,stroke,h,j]
    omega

theorem formula (b : Bool) (i w : Nat) : read b i w = min (depth b i) w := by
  have e : (evolve b w i).2 =
      (some b,⟨phase b i,count (depth b i) w,w-depth b i⟩) := by
    induction i with
    | zero => cases b <;> simp [evolve,phase,depth,count]
    | succ i ih =>
      change device.apply (evolve b w i).2 (evolve b w i).2 = _
      rw [ih]
      change (some b,move _ (wire b (phase b i))) = _
      rw [transfer,(cycle b i).1,(cycle b i).2]
  unfold read
  rw [e]
  rfl

#print axioms formula
#print axioms live
#print axioms realizes
#print axioms contrast
end Self
end UHM.InquirySource
