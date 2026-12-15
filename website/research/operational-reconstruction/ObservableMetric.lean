import ActionMeter
import ResponseOrigin
import CausalGrowth
import MathFoundations.Autogeny.ActionObservation
set_option autoImplicit false

/-! Apply the instrument to the actual history closure of Autogeny.
Both the alphabet and the hidden state of the two observers may differ.
Their scalar channels are declared; coincidence on additional channels
would require the same checks for those channels. -/
namespace UHM.ObservableMetric
open MathFoundations.Autogeny.ActionObservation OperationalNetwork.WordResponse

variable {X A Y B I : Type}

structure Lab (X A : Type) where
  system : System X A Unit Int
  startAt : X

def Lab.read (l : Lab X A) (w : List A) :=
  l.system.read () (run l.system w l.startAt) - l.system.read () l.startAt

def Lab.machine (l : Lab X A) : System (Meter A) A Unit Int :=
  ⟨step l.read,fun _ => Meter.tally⟩

theorem Lab.follow (l : Lab X A) (x y : List A) (s : X) :
    run l.system (x ++ y) s = run l.system y (run l.system x s) := by
  induction x generalizing s with
  | nil => rfl
  | cons a x ih => exact ih _

theorem Lab.compute (l : Lab X A) (s : Meter A) (w : List A) :
    run l.machine w s = drive l.read s w := by
  induction w generalizing s with
  | nil => rfl
  | cons a w ih => exact ih _

theorem Lab.future (l : Lab X A) (u v : List A) :
    Equivalent l.system (run l.system u l.startAt) (run l.system v l.startAt) ↔
    ∀ z, l.read (u ++ z) = l.read (v ++ z) := by
  rw [equivalent_iff_all_words]
  constructor
  · intro all z
    unfold Lab.read
    rw [l.follow,l.follow,all () z]
  intro all o z
  cases o
  have e := all z
  unfold Lab.read at e
  rw [l.follow,l.follow] at e
  have eq := congrArg (fun n => n + l.system.read () l.startAt) e
  simpa only [Int.sub_add_cancel] using eq

theorem Lab.faithful (l : Lab X A) (pair : PairLaw l.read) (u v : List A) :
    Equivalent l.system (run l.system u l.startAt) (run l.system v l.startAt) ↔
      Equivalent l.machine (trace l.read u) (trace l.read v) := by
  rw [l.future,equivalent_iff_all_words]
  have e (t w : List A) :
      (run l.machine w (trace l.read t)).tally = l.read (t ++ w) := by
    rw [l.compute,← append]
    exact (pair.exact _).1
  constructor
  · intro all _ w
    exact (e u w).trans ((all w).trans (e v w).symm)
  intro all w
  exact (e u w).symm.trans ((all () w).trans (e v w))

theorem Lab.separationIff (l : Lab X A) (h : Experiment l.read) (u v : List A) :
    separation l.read u v = 0 ↔
    Equivalent l.system (run l.system u l.startAt) (run l.system v l.startAt) :=
  (h.zeroIff u v).trans (l.future u v).symm

theorem Lab.memoryIff (l : Lab X A) (h : Experiment l.read) (u v : List A) :
    (∀ a, (trace l.read u).next a = (trace l.read v).next a) ↔
    Equivalent l.system (run l.system u l.startAt) (run l.system v l.startAt) :=
  (h.memory u v).trans (l.future u v).symm

theorem transfer {l : Lab X A} {r : Lab Y B} (h : Experiment l.read) (k : Experiment r.read)
    {p t : Int} (a : 0 < p) (b : 0 < t) {f : I → List A} {g : I → List B}
    (fit : Small l.read r.read p t f g) (x y : List I) :
    Equivalent l.system (run l.system (x.flatMap f) l.startAt) (run l.system (y.flatMap f) l.startAt) ↔
    Equivalent r.system (run r.system (x.flatMap g) r.startAt) (run r.system (y.flatMap g) r.startAt) :=
  (l.future _ _).trans ((fit.futures h k a b x y).trans (r.future _ _).symm)

open OperationalNetwork.ResponseOrigin

theorem Lab.sourceCriterion (l : Lab X A) :
    Experiment l.read ↔
      Returns l.system.step (l.system.read ()) l.startAt ∧
      Ordered l.system.step (l.system.read ()) l.startAt ∧
      Closed l.system.step (l.system.read ()) l.startAt ∧
      Storage l.system.step (l.system.read ()) l.startAt := by
  have same (w : List A) (x : X) :
      run l.system w x = OperationalNetwork.IntrinsicPorts.run l.system.step w x := by
    induction w generalizing x with
    | nil => rfl
    | cons a w ih => exact ih _
  have eq : l.read = channel l.system.step (l.system.read ()) l.startAt :=
    funext fun w => by rw [Lab.read,channel,same]
  rw [eq]
  exact experimentIff

/-- Physically execute the short word at the prepared state. The target
is equality of every test in Autogeny's closure, not hidden-state identity. -/
def Lab.attains (l : Lab X A) (n : Nat) (x y : List A) :=
  ∃ w, w.length ≤ n ∧ Equivalent l.system (run l.system w (run l.system x l.startAt))
    (run l.system y l.startAt)

theorem Lab.attainsIff (l : Lab X A) (n : Nat) (x y : List A) :
    l.attains n x y ↔ Reached l.read n x y := by
  unfold Lab.attains Reached
  simp only [← l.follow,l.future,steps]

theorem Lab.scale (l : Lab X A) (h : Experiment l.read)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    ∃ v k : Nat, ∀ n x y, (l.attains n x y → Near l.read (v*n) x y) ∧
      (Near l.read n x y → l.attains (k*n) x y) := by
  obtain ⟨v,k,cmp⟩ := h.comparison alphabet full
  exact ⟨v,k,fun n x y => by rw [l.attainsIff,l.attainsIff]; exact cmp n x y⟩

#print axioms Lab.sourceCriterion
#print axioms Lab.scale
#print axioms Lab.faithful
#print axioms Lab.memoryIff
#print axioms transfer
end UHM.ObservableMetric
