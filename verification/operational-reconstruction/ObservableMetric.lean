import ActionMeter
import ResponseOrigin
import SourceDescent
import CommonTurn
import EchoOrigin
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

theorem Lab.read_eq (l : Lab X A) :
    l.read = channel l.system.step (l.system.read ()) l.startAt := by
  have same (w : List A) (x : X) :
      run l.system w x = OperationalNetwork.IntrinsicPorts.run l.system.step w x := by
    induction w generalizing x with
    | nil => rfl
    | cons a w ih => exact ih _
  exact funext fun w => by rw [Lab.read,channel,same]

theorem Lab.sourceCriterion (l : Lab X A) :
    Experiment l.read ↔
      Returns l.system.step (l.system.read ()) l.startAt ∧
      Ordered l.system.step (l.system.read ()) l.startAt ∧
      Closed l.system.step (l.system.read ()) l.startAt ∧
      Storage l.system.step (l.system.read ()) l.startAt := by
  rw [l.read_eq]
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

open OperationalNetwork.SourceExchange OperationalNetwork.SourceDescent
open OperationalNetwork.TurnSelection

def Lab.ready (l : Lab X A) :=
  Exchange l.system.step (l.system.read ()) l.startAt ∧ Minimum l.read

theorem Lab.prepare (l : Lab X A) (ready : l.ready)
    (tests : ∀ a, ∃ u, Restored l.read (a :: u)) :
    Experiment l.read ∧ ∀ w, Restored l.read w → Erases l.read w := by
  have pair : PairLaw l.read := by
    rw [l.read_eq]
    exact exchangeIff.mp ready.1
  have bound := lowerOfMinimum pair tests ready.2
  have erase := fun w (e : Restored l.read w) => e.erases pair bound tests
  refine ⟨⟨pair,bound,?_⟩,erase⟩
  intro a
  obtain ⟨u,ok⟩ := tests a
  exact ⟨u,erase _ ok⟩

/-- Different systems share only the control words. The same reset
is checked at their respective starts, never at all preparations.
The five scalar tests then decide exact proportionality and imply
agreement of the actual Autogeny equivalences on every history. -/
theorem sameWorld {l : Lab X A} {r : Lab Y A} {T : Turn A}
    (left : l.ready) (right : r.ready)
    (reset : ∀ a, ∃ u, Restored l.read (a::u) ∧ Restored r.read (a::u))
    (joint : Law (pool l.read r.read) T) (ls : Live l.read) (rs : Live r.read)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet)
    {x y : List A} (px : 0 < sq (pool l.read r.read) x)
    (py : 0 < sq (pool l.read r.read) y) (xy : effect (pool l.read r.read) x y = 0) :
    Five l.read T x y ↔ SameGeometry l.read r.read ∧
      Growth l.read steps 3 ∧ Growth l.read (ball l.read) 3 ∧
      Growth r.read steps 3 ∧ Growth r.read (ball r.read) 3 ∧
      ∀ u v, Equivalent l.system (run l.system u l.startAt) (run l.system v l.startAt) ↔
        Equivalent r.system (run r.system u r.startAt) (run r.system v r.startAt) := by
  obtain ⟨h,a⟩ := l.prepare left (fun i => by
    obtain ⟨u,b,_⟩ := reset i
    exact ⟨u,b⟩)
  obtain ⟨k,b⟩ := r.prepare right (fun i => by
    obtain ⟨u,_,e⟩ := reset i
    exact ⟨u,e⟩)
  have undo : ∀ i, ∃ u, Erases l.read (i::u) ∧ Erases r.read (i::u) := by
    intro i
    obtain ⟨u,e,f⟩ := reset i
    exact ⟨u,a _ e,b _ f⟩
  rw [← jointFive h k undo joint ls rs alphabet full px py xy]
  constructor
  · rintro ⟨g,i,j,m,n⟩
    exact ⟨g,i,j,m,n,fun u v => (l.future u v).trans
      ((g.futures h k u v).trans (r.future u v).symm)⟩
  rintro ⟨g,i,j,m,n,_⟩
  exact ⟨g,i,j,m,n⟩

namespace Devices
open OperationalNetwork.EchoSource

/-- The actual state accumulates an operator. The observer has access
only to a single port of its second pass on a specified input. -/
abbrev State (I : Type) := (I → Int) → I → Int

def instrument (M : Menu A I) (v : I → Int) (i : I) : Lab (State I) A where
  system := {
    step := fun a u s j => u s j + (M.run a s j - M.run (M.back a) s j)
    read := fun _ u => -u (u v) i
  }
  startAt := fun _ _ => 0

variable (M : Menu A I)

theorem execute (v : I → Int) (i : I) (x : List A) (u : State I) :
    run (instrument M v i).system x u = fun s j => u s j + M.drive x s j := by
  induction x generalizing u with
  | nil => funext s j; simp only [run,Menu.drive,Int.add_zero]
  | cons a x ih =>
    rw [run,ih]
    funext s j
    simp only [instrument,Menu.drive,Int.add_assoc]

theorem reading (v : I → Int) (i : I) :
    (instrument M v i).read = observe M.drive v i := by
  funext x
  have e : run (instrument M v i).system x (instrument M v i).startAt = M.drive x := by
    rw [execute]
    funext s j
    simp only [instrument,Int.zero_add]
  rw [Lab.read,e]
  exact Int.sub_zero _

variable [DecidableEq I] {M}

theorem properties (s : M.Source) {v : I → Int} {i : I} (positive : 0 < v i) :
    let l := instrument M v i
    Returns l.system.step (l.system.read ()) l.startAt ∧
    Ordered l.system.step (l.system.read ()) l.startAt ∧
    Closed l.system.step (l.system.read ()) l.startAt ∧
    Storage l.system.step (l.system.read ()) l.startAt := by
  intro l
  apply l.sourceCriterion.mp
  dsimp only [l]
  rw [reading]
  exact M.wiring.observed s.bench positive

/-- Only singleton and ordered-pair readings select the nontrivial
branch. No pair of observers and no turn law enters the test. -/
theorem shared (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels)
    (positiveArea : ∃ a b, 0 < area s.bench.q [a] [b])
    {v w : I → Int} {i j : I} (p : 0 < v i) (r : 0 < w j) :
    let l := instrument M v i
    let t := instrument M w j
    AtScale l.read t.read (w j) (v i) ∧
    Growth l.read steps 3 ∧ Growth l.read (ball l.read) 3 ∧
    Growth t.read steps 3 ∧ Growth t.read (ball t.read) 3 ∧
    ∀ x y, Equivalent l.system (run l.system x l.startAt) (run l.system y l.startAt) ↔
      Equivalent t.system (run t.system x t.startAt) (run t.system y t.startAt) := by
  intro l t
  have plural := (M.wiring.detector s.bench).mpr positiveArea
  obtain ⟨_,_,scale,_,futures,g,h,k,n⟩ := s.geometry plural labels full p r
  have e : l.read = observe M.drive v i := reading M v i
  have d : t.read = observe M.drive w j := reading M w j
  rw [e,d]
  refine ⟨scale,g,h,k,n,?_⟩
  intro x y
  rw [l.future,t.future,e,d]
  exact futures x y

#print axioms properties
#print axioms shared
end Devices

#print axioms sameWorld
#print axioms Lab.sourceCriterion
#print axioms Lab.scale
#print axioms Lab.faithful
#print axioms Lab.memoryIff
#print axioms transfer
end UHM.ObservableMetric
