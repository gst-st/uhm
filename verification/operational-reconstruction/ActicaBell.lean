import ActicaCountermodels
import ObservableMetric
import BellControl
set_option autoImplicit false

/-! Physical realization and local information. The two-setting
right-only experiment uses a controller recording a program for a
double pass. It does not read the source's private preparation. -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels UHM.ObservableMetric
variable {X A : Type}

def bench (T : Table X) (label : A → X) (read : X → Int) (o : X) : Lab (Nat × X) A where
  system := ⟨fun a z => ((source T).eval ((source T).ρ (0,label a))).obj z,
    fun _ s => read s.2⟩
  startAt := (0,o)

def Laws (l : Lab X A) :=
  SourceExchange.Exchange l.system.step (l.system.read ()) l.startAt ∧
  SourceExchange.Home l.system.step (l.system.read ()) l.startAt ∧
  SourceDescent.Minimum l.read

theorem derive (l : Lab X A) (law : Laws l) : Experiment l.read := by
  rw [l.read_eq]
  exact SourceDescent.fromMinimum law.1 law.2.1 (l.read_eq ▸ law.2.2)

/-- The readout after a word is the measured second difference.
A choice of test is a local action. Different rows may have
different command dictionaries and private hidden states. -/
def right (l : Row A) (r : Row X) : System (Bool × List Bool) Bool Unit Int where
  step a s := (s.1,s.2 ++ [a])
  read _ s := if s.1 then rightTest r s.2 else rightTest l s.2

theorem rightRun (l : Row A) (r : Row X) (i : Bool) (v w : List Bool) :
    run (right l r) w (i,v) = (i,v ++ w) := by
  induction w generalizing v with
  | nil => simp [run]
  | cons a w ih =>
    change run (right l r) w (i,v ++ [a]) = _
    rw [ih,List.append_assoc]; rfl

theorem diagnostic {l : Row A} {r : Row X} {c d : Bool → Counts} {D : Int}
    (a : l.Calibrated c D) (b : r.Calibrated d D) :
    Equivalent (right l r) (false,[]) (true,[]) ↔ l.overlap = r.overlap := by
  rw [equivalent_iff_all_words,sharedFuture a b]
  simp only [rightRun,List.nil_append]
  constructor
  · exact fun h w => h () w
  exact fun h _ w => h w

/-- No special table is required. A-4 transfers the operational
premises on declared actions to the actual evaluator. Other signature
axioms alone cannot supply these hypotheses. -/
def declared (S : Actica13Sig) (name : A → S.C.Obj) (sensor : S.C.Obj → Int)
    (o : S.C.Obj) : Lab S.C.Obj A :=
  ⟨⟨fun a => S.act (name a),fun _ => sensor⟩,o⟩

def actual (S : Actica13Sig) (name : A → S.C.Obj) (sensor : S.C.Obj → Int)
    (o : S.C.Obj) : Lab S.C.Obj A :=
  ⟨⟨fun a => (S.eval (S.ρ (name a))).obj,fun _ => sensor⟩,o⟩

theorem transfer (S : Actica13Sig) (h : SatA4 S) (name : A → S.C.Obj)
  (sensor : S.C.Obj → Int) (o : S.C.Obj) : declared S name sensor o = actual S name sensor o := by
  have k : (fun a => S.act (name a)) = fun a => (S.eval (S.ρ (name a))).obj :=
    funext fun a => funext (h (name a))
  unfold declared actual
  rw [k]

theorem sourceBound (S : Actica13Sig) (h : SatA4 S) (name : A → S.C.Obj)
    (sensor : S.C.Obj → Int) (o : S.C.Obj)
    {C : Box} {D : Int} (fair : Fair C D) (p a b : Bool → List A)
    (dynamics : Laws (declared S name sensor o))
    (data : Check (actual S name sensor o).read p a b C) :
    score C * score C ≤ 8*D*D := by
  rw [transfer S h] at dynamics
  exact common fair (derive _ dynamics) data

theorem fromFloor (l : Lab X A) (h : Experiment l.read)
    (bottom : SourceDescent.Minimum l.read) : Laws l := by
  rw [l.read_eq] at h
  obtain ⟨x,y,_⟩ := SourceExchange.experimentIff.mp h
  exact ⟨x,y,bottom⟩

open Plane
def board : Table V where
  idle := (0,0)
  apply := add
  rest x := by simp [add]

def counter := bench board id cost (0,0)

theorem travel (w : List V) (s : Nat × V) :
    (run counter.system w s).2 = add (position w) s.2 := by
  induction w generalizing s with
  | nil => simp [run,position,add]
  | cons a w ih =>
    rw [run,ih]
    change add (position w) (add a s.2) = add (position (a::w)) s.2
    simp only [position,add,Int.add_assoc,Int.add_left_comm,Int.add_comm]

theorem readingEq : counter.read = reading := by
  funext w
  change cost (run counter.system w counter.startAt).2 - cost (0,0) = cost (position w)
  rw [travel]
  change cost (add (position w) (0,0)) - 0 = _
  simp [add]

theorem sharpSource (n : Nat) :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧ Laws counter ∧
    ∃ (C : Box) (D : Int) (a b : Bool → List V),
      Fair C D ∧ NoSignal C ∧ (∀ p, Check counter.read p a b C) ∧
      score C * score C < 8*D*D ∧
      (n : Int)*(8*D*D - score C * score C) < D*D := by
  obtain ⟨C,D,a,b,f,g,e,c,t,s⟩ := supremum n
  have laws : Laws counter := by
    apply fromFloor
    · rw [readingEq]; exact e
    rw [readingEq]
    exact ⟨[],fun w => Int.mul_nonneg (by decide : (0:Int) ≤ 4) (Plane.positive (position w))⟩
  rw [readingEq]
  exact ⟨allThirteen _,injective _,laws,C,D,a,b,f,g,c,t,s⟩

#print axioms diagnostic
#print axioms sourceBound
#print axioms sharpSource
end UHM.ActicaBell
