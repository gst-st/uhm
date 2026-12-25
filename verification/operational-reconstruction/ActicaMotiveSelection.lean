import ActicaMotiveDemand
set_option autoImplicit false

/-! Realized histories with independent supplies. The first region
conserves the payment and the second attempts production. Both carry
the same description. A missing response cannot start the next test.
Neither return channel receives a count, sign or list of alternatives. -/
namespace UHM.Motive
open FreeLaw NecessityBirth OwnGoal IndividuationBus
open MathFoundations.Autogeny.Autopoiema

def transmit (e : Event) (a : Bool) (src word : Option Nat) :=
  src.bind fun x => word.bind fun w => relay e a x w

def contact (e : Event) (u v : Slots) : Slots :=
  (transmit e false v.1 u.1,transmit e true v.2 u.2)

def screen : List Event → Slots → Slots
  | [], s => s
  | e::es, s => screen es (contact e s s)

def arm (s : Slots) (b : Bool) := if b then s.2 else s.1

theorem step (e : Event) (s : Slots) (b : Bool) :
    arm (contact e s s) b = if pass e b then arm s b else none := by
  cases b
  · change transmit e false s.1 s.1 = if pass e false then s.1 else none
    cases s.1 <;> simp only [transmit,Option.bind_none,Option.bind_some,transmitted,ite_self]
  change transmit e true s.2 s.2 = if pass e true then s.2 else none
  cases s.2 <;> simp only [transmit,Option.bind_none,Option.bind_some,transmitted,ite_self]

theorem kept (es : List Event) (s : Slots) (b : Bool) (x : Nat) :
    arm (screen es s) b = some x ↔ arm s b = some x ∧ covers es b := by
  induction es generalizing s with
  | nil => exact ⟨fun h => ⟨h,fun _ m => by contradiction⟩,And.left⟩
  | cons e es ih =>
    rw [screen,ih,step]
    cases h : pass e b <;> simp [covers,h]

theorem lost (es : List Event) (s : Slots) (b : Bool) :
    arm (screen es s) b = none ↔
      arm s b = none ∨ ∃ e ∈ es, pass e b = false := by
  induction es generalizing s with
  | nil => simp [screen]
  | cons e es ih =>
    rw [screen,ih,step]
    cases h : pass e b <;> simp [h]

/-- A sequence of challenges belongs to the environment. No step
uses the tail to decide what the carriers do. Every new round has
its own blanks and supplies. Stop exposing the pair at the end. -/
inductive Body where
  | start (x : Nat) (r : Nat) (es : List Event)
  | live (s : Slots) (es : List Event)
  | refused

def action : Body → Body → Body
  | .start word _ _, .start x r es =>
    match issue x r none word with
    | some s => .live s es
    | none => .refused
  | .live u _, .live v (e::es) => .live (contact e u v) es
  | .live _ _, .live s [] => .live s []
  | _, _ => .refused

def run (s : Body) (n : Nat) :=
  iterate (fun w => (lift action).act w w) (embed s) n

theorem opening (x r : Nat) (es : List Event) (s : Slots) :
    run (.start x r es) 1 = embed (.live s es) ↔ r = 2 ∧ s = filled x := by
  change embed (action (.start x r es) (.start x r es)) = embed (.live s es) ↔ _
  rw [action]
  split
  · rename_i v h
    obtain ⟨_,fee,_,out⟩ := (accepted x r none x v).mp h
    subst v
    constructor
    · intro eq
      exact ⟨fee,(Body.live.inj (Option.some.inj (congrArg Prod.snd eq))).1.symm⟩
    exact fun pair => by rw [pair.2]
  rename_i h
  exact iff_of_false (fun eq => by
    have e := Option.some.inj (congrArg Prod.snd eq)
    contradiction) (fun pair => by
      have good := (accepted x r none x (filled x)).mpr ⟨rfl,pair.1,rfl,rfl⟩
      rw [h] at good
      contradiction)

theorem execution (x : Nat) (es : List Event) :
    Joint (lift action) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    run (.start x 2 es) (es.length+1) = embed (.live (screen es (filled x)) []) := by
  have loop (l : List Event) (s : Slots) :
      run (.live s l) l.length = embed (.live (screen l s) []) := by
    induction l generalizing s with
    | nil => rfl
    | cons e l ih =>
      rw [List.length_cons,run,OwnGoal.later]
      exact ih (contact e s s)
  refine ⟨liftJoint _,birth _,?_⟩
  have first := (opening x 2 es (filled x)).mpr ⟨rfl,rfl⟩
  rw [run,iterate,iterate] at first
  rw [run,OwnGoal.later,first]
  exact loop es (filled x)

/-- The rule selects production exactly for the previously derived
response pressure on the history that actually occurred. -/
theorem selected (es : List Event) (x : Nat) :
    screen es (filled x) = (none,some x) ↔ pressure es := by
  have pair (s : Slots) : s = (none,some x) ↔ arm s false = none ∧ arm s true = some x :=
    ⟨fun h => by rw [h]; exact ⟨rfl,rfl⟩,fun h => Prod.ext h.1 h.2⟩
  rw [pair,lost,kept]
  constructor
  · rintro ⟨h,_,ok⟩
    obtain ⟨e,m,fail⟩ := h.resolve_left (fun e => by contradiction)
    exact ⟨ok,e,m,(positive e).mp ⟨ok e m,fail⟩⟩
  rintro ⟨ok,e,m,h⟩
  exact ⟨.inr ⟨e,m,((positive e).mpr h).2⟩,rfl,ok⟩

end UHM.Motive
