import EncounterOrbit
import PulseContact
set_option autoImplicit false

/-! Comparison by one returning pulse. The initial preparation uses
one occupied port. Subsequent propagation consists of permutations
of wires; the detector uses one local port, not a scan of the carrier. -/
namespace UHM.EncounterSocket
open ContactTransport

variable {X : Type}
abbrev Field (X : Type) := X → Bool

def One (f : Field X) (x : X) := ∀ y, f y = true ↔ y = x

def seed [DecidableEq X] (x : X) : Field X := fun y => decide (y = x)

theorem prepared [DecidableEq X] (x : X) : One (seed x) x := by
  intro y
  simp only [seed,decide_eq_true_eq]

variable (p : Mirror X)

def send (f : Field X) : Field X := f ∘ p.back
def double (f : Field X) := send p (send p f)

theorem moves {f : Field X} {x : X} (h : One f x) : One (send p f) (p.step x) := by
  intro y
  change f (p.back y) = true ↔ _
  rw [h]
  exact ⟨fun e => (p.fwd y).symm.trans (congrArg p.step e),
         fun e => (congrArg p.back e).trans (p.rev x)⟩

def signal (f : Field X) (n : Nat) := Nat.repeat (double p) n (send p f)

theorem carries {f : Field X} {x : X} (h : One f x) (n : Nat) :
    One (signal p f n) (p.flight x n) := by
  induction n with
  | zero => exact moves p h
  | succ n ih => exact moves p (moves p ih)

theorem arrival {f : Field X} {x : X} (h : One f x) (n : Nat) :
    signal p f n x = true ↔ p.flight x n = x := by
  rw [carries p h n,eq_comm]

/- A concrete port. The incoming bit selects whether a prepared
unit moves into the empty receipt. The two input levels calibrate
the polarity, with all other controls frozen. -/
namespace Receiver
open PulseContact

variable {I : Type} [DecidableEq I]
variable {F : (I → Bool) → (I → Bool)} {i j : I}

def input (i j k : I) (z : I → Bool) (on bit : Bool) (d : I) :=
  if d = k then (if bit then on else !on) else probe i j z d

theorem transduce (h : Laws F i j) {k : I} (ki : k ≠ i) (kj : k ≠ j)
    {z : I → Bool} {on : Bool} (ctrl : Controlled F i j k z on) (bit : Bool) :
    F (input i j k z on bit) j = bit := by
  have bg : ∀ d, d ≠ i → d ≠ j → d ≠ k → input i j k z on bit d = z d := by
    intro d a b c
    simp only [input,probe,ite_eq_right c,ite_eq_right a,ite_eq_right b]
  rw [ctrl _ bg]
  cases bit <;> cases on <;> simp [input,swap,probe,Ne.symm kj,Ne.symm ki,Ne.symm h.distinct]

theorem receiver (h : Laws F i j) (sites : List I) (cover : ∀ k, k ∈ sites)
    (active : ∃ u v, selector F i j u ≠ selector F i j v) :
    ∃ k z on, k ≠ i ∧ k ≠ j ∧ ∀ bit, F (input i j k z on bit) j = bit := by
  obtain ⟨k,ki,kj,z,on,ctrl⟩ := switch h sites cover active
  exact ⟨k,z,on,ki,kj,transduce h ki kj ctrl⟩

end Receiver

variable {L : X → X → X} {a b : X} (e : Encounter L a b)
variable {x : X} {f : Field X}

theorem localEcho (h : One f x) (n : Nat) :
    signal e.frame f n x = true ↔ L (line L a b n).2 x = L (line L b a n).2 x :=
  (arrival _ h n).trans (e.point _ _)

theorem atSocket (h : One f x) (span : e.frame.Spans x) (n : Nat) :
    signal e.frame f n x = true ↔ L (line L a b n).2 = L (line L b a n).2 :=
  (arrival _ h n).trans (e.oneProbe span n)

/-- The same prepared socket separates all responses representable
by binary recipes in the two seeds, not all functions on X. -/
theorem everyRecipe (span : e.frame.Spans x) (t u : Recipe Bool) :
    let feed := Recipe.pair a b
    L (t.make L feed) x = L (u.make L feed) x ↔ L (t.make L feed) = L (u.make L feed) := by
  dsimp only
  rw [(e.represent t).1,(e.represent u).1]
  exact e.frame.separates _ _ span

end UHM.EncounterSocket
