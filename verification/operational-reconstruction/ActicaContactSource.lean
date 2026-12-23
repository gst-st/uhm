import ActicaContactSelection
set_option autoImplicit false

/-! Execute internal resolutions and probes using a single binary
application. A pulse can also inspect an interrupted preparation.
The first pulse freezes the allocation. Malformed traces are rejected. -/
namespace UHM.ContactSource
open MathFoundations.Autogeny ActionObservation ActionReflection ActionDynamics
open FreeLaw ContactMeter ContactBalance ResponseChoice

inductive Node
  | fire (side : Bool)
  | pulse (z : Command)
  | preparing (s : Plan)
  | probing (x : Cell × Cell)
  | rejected

variable (m k : Int)

def action : Node → Node → Node
  | .fire i, .preparing s =>
      if s.pending.isEmpty then .rejected else .preparing (grant i s)
  | .pulse z, .preparing s => .probing ((device m k).step z (initial s))
  | .pulse z, .probing x => .probing ((device m k).step z x)
  | _, _ => .rejected

def reflect : Node → Node
  | .fire i => .fire (!i)
  | .pulse z => .pulse (turn z)
  | .preparing s => .preparing (ContactBalance.flip s)
  | .probing x => .probing x.swap
  | .rejected => .rejected

def seen : Node → Option Int
  | .preparing _ => some 0
  | .probing x => some (meter () x.1 x.2)
  | _ => none

theorem involutive (i) : reflect (reflect i) = i := by
  cases i <;> simp [reflect,ContactBalance.flip,involution]

theorem mirror (i x) : action m k (reflect i) (reflect x) = reflect (action m k i x) := by
  have p (z : Command) (u : Cell × Cell) :
      (device m k).step (turn z) u.swap = ((device m k).step z u).swap :=
    ActionDynamics.exchange turn involution (advance m k) meter u [z]
  cases i <;> cases x <;> try rfl
  · rename_i i s
    simp only [reflect,action,show (ContactBalance.flip s).pending = s.pending from rfl]
    split <;> simp only [ContactBalance.exchange]
  · rename_i z u
    exact congrArg Node.probing (p z (initial u))
  · exact congrArg Node.probing (p _ _)

theorem preserve (i) : seen (reflect i) = seen i := by
  cases i <;> try rfl
  exact congrArg some (Int.add_comm _ _)

/-- Deterministic updates respecting the exchange cannot choose the
first asymmetric successor from a fixed input. -/
theorem deterministic {X : Type} (J D : X → X) (equivariant : ∀ x, D (J x) = J (D x))
    (s : X) (start : J s = s) (n : Nat) :
    J (Nat.repeat D n s) = Nat.repeat D n s := by
  induction n with
  | zero => exact start
  | succ n ih => rw [Nat.repeat,← equivariant,ih]

abbrev engine := lift (action m k)
theorem laws : Joint (engine m k) := liftJoint _

def instrument := actual (engine m k) embed
  (fun (_ : Unit) x => x.2.bind seen)

theorem passes (i x : Node) :
    (instrument m k).step i (embed x) = embed (action m k i x) := rfl

theorem traces (w : List Node) (x : Node) :
    run (instrument m k) w (embed x) =
      embed (run (⟨action m k,fun (_ : Unit) => seen⟩ : System Node Node Unit (Option Int)) w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons i w ih => rw [run,passes,ih];rfl

theorem initialSymmetry (b : Int) (xs : List Int) :
    Invariant (instrument m k) (embed (.preparing (start b xs))) reflect := by
  let S : System Node Node Unit (Option Int) := ⟨action m k,fun _ => seen⟩
  have inv : Invariant S (.preparing (start b xs)) reflect :=
    implement _ _ _ reflect (fun a x => (mirror m k a x).symm)
      (fun _ => preserve) (equivalent_refl _ _)
  intro o w
  rw [traces,traces]
  exact inv o w

theorem firePath {s t} (e : Path step s t) :
    ∃ w : List Bool, run (instrument m k) (w.map Node.fire) (embed (.preparing s)) =
      embed (.preparing t) := by
  induction e with
  | here => exact ⟨[],rfl⟩
  | next a _ ih =>
    obtain ⟨w,p⟩ := ih
    obtain ⟨h,i,rfl⟩ := a
    refine ⟨i :: w,?_⟩
    rw [List.map_cons,run,passes]
    simpa only [action,List.isEmpty_iff,h,↓reduceIte] using p

theorem actualProbe (w : List Command) (s : Plan) :
    (instrument m k).read () (run (instrument m k) (w.map Node.pulse)
      (embed (.preparing s))) = some (raw m k s w) := by
  have read (x : Cell × Cell) (v : List Command) :
      run (instrument m k) (v.map Node.pulse) (embed (.probing x)) =
      embed (.probing (run (device m k) v x)) := by
    induction v generalizing x with
    | nil => rfl
    | cons z v ih =>
      rw [List.map_cons,run,passes,action,ih,run]
  cases w with
  | nil =>
    change some (0:Int) = some (raw m k s [])
    simp [raw,device,pair,run,meter,load,initial,square]
  | cons z w => rw [List.map_cons,run,passes,action,read];rfl

theorem terminalProbe {s t} (e : Finish step s t) :
    ∃ p : List Bool, ∀ w : List Command,
      (instrument m k).read () (run (instrument m k)
        (p.map Node.fire ++ w.map Node.pulse) (embed (.preparing s))) =
        some (raw m k t w) := by
  obtain ⟨p,h⟩ := firePath m k e.1
  exact ⟨p,fun w => by rw [ActionReflection.append,h,actualProbe]⟩

end UHM.ContactSource
