import ActicaInductionStrategy
import ActicaContactTrace
import ActicaExperimentReturn
set_option autoImplicit false

/-! The same physical implementation for the reference and the reply.
Arbitrary independent renewals are allowed after the two writes. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport ContactTrace SelfExperiment
open ActicaContactFormation MathFoundations.Autogeny.Autopoiema
variable {X Y : Type} {L : X → X → X} {M : Y → Y → Y} {F : X → Y}

def store (L : X → X → X) (spare : X × X) (a b : X) (delay : Nat) :=
  wait L (imprint L spare a b) delay

/-- Send one anchor past both carriers. The same pair exits on the
first two ports, in order. Returning these ports to the next round
is a wiring condition. -/
def read (L : X → X → X) (p : X × X) (x : X) :=
  right L (left L (x,p))

theorem ports (p : X × X) (x : X) :
    read L p x = (p.1,p.2,effect L p x) := rfl

theorem physical (cert : SelfReproCert (plant L)) (s : X × X) (a b : X) (i : Nat) :
    (Nat.repeat (SelfTrace.update cert) i ⟨imprint L s a b,trivial⟩).val =
      store L s a b i := ContactTrace.actual cert _ i

theorem kept (law : Law L) (s : X × X) (a b : X) (i : Nat) :
    effect L (store L s a b i) = effect L (a,b) :=
  (formed law.consistency s a b i).2

/-- The replay may start on a different matched anchor. The induction
needs neither the old spare values nor aligned renewal ages. -/
theorem transfer (law : Law L) (target : Law M) (u : Preserves L M F)
    (p : X × X) (q : Y × Y) (a b x : X) (i j n : Nat) :
    F (run L (store L p a b i) x n) =
      run M (store M q (F a) (F b) j) (F x) n := by
  apply Sends.path
  rw [kept law,kept target]
  exact u.pair a b

def trial (L : X → X → X) (p q : X × X) (x y : X) (n : Nat) :=
  (run L q x n,run L p y n)

/-- A single fixed crossing. Only the exposed data change the policy.
The law F is called by the examiner, never by trial. -/
theorem feedback [DecidableEq X] {a b : X} {H : X → X}
    (e : Encounter L a b) (faith : Function.Injective L) (span : e.frame.Spans a)
    (w : Word L H) (p q : X × X) (x : X) (i j : Nat) :
    let test := trial L (store L p a b i) (store L q (H a) (H b) j) x (H x)
    (∀ n, H (test n).1 = (test n).2) ∧ ∀ y, ∃ n, (test n).1 = y := by
  obtain ⟨u,v⟩ := word e faith span w
  have route : Sends H (effect L (store L q (H a) (H b) j)) (effect L (store L p a b i)) := by
    rw [kept e.toLaw,kept e.toLaw]
    exact v
  refine ⟨route.path x,?_⟩
  have onto := (full (visits e faith span x) (u.pair a b)).mp
    (crossed e faith span u v x).1
  obtain ⟨t,ht⟩ := onto x
  have all := (crossed e faith span u v t).1
  rw [ht] at all
  change Visits L (store L q (H a) (H b) j) x
  unfold Visits run
  rw [kept e.toLaw]
  exact all

end UHM.ContactLearning
