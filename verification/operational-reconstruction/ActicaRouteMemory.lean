import ActicaRouteControls
import BellAmplifier
import BellNormalize
set_option autoImplicit false

/-! A direct diagnostic of a silent action. A finite panel checks
preparations and future tests separately. The conditions apply to
the sensor's reachable quotient, not to private state names. -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels UHM.ObservableMetric

namespace Panel
variable {X A : Type}
def total {Y : Type} (f : Y → Nat) : List Y → Nat
  | [] => 0
  | v :: r => f v + total f r

theorem empty {Y : Type} (f : Y → Nat) (p : List Y) :
    total f p = 0 ↔ ∀ v ∈ p, f v = 0 := by
  induction p with
  | nil => simp [total]
  | cons x p ih => simp [total,ih]

variable (l : Lab X A) (P R : List (List A))
def state (w : List A) := run l.system w l.startAt
def Covers := ∀ x, ∃ p ∈ P, Equivalent l.system (state l x) (state l p)
def Separates := ∀ x y, (∀ r ∈ R, l.read (x ++ r) = l.read (y ++ r)) →
  Equivalent l.system (state l x) (state l y)

def census (w : List A) := total (fun p => total (fun r =>
  if l.read (p ++ w ++ r) = l.read (p ++ r) then 0 else 1) R) P

theorem vacant (w : List A) :
    volume (census l P R) w = 0 ↔
      ∀ p ∈ P, ∀ r ∈ R, l.read (p ++ w ++ r) = l.read (p ++ r) := by
  constructor
  · intro h p e r f
    have zero : census l P R w = 0 := Int.ofNat.inj h
    have t := (empty _ _).mp ((empty _ _).mp zero p e) r f
    by_cases same : l.read (p ++ w ++ r) = l.read (p ++ r)
    · exact same
    rw [ite_eq_right same] at t
    contradiction
  intro h
  exact (congrArg Int.ofNat) ((empty _ _).mpr fun p e =>
    (empty _ _).mpr fun r f => ite_eq_left (h p e r f))

theorem ready : Inventory (volume (census l P R)) :=
  ⟨(vacant l P R []).mpr (by simp),fun _ => Int.natCast_nonneg _⟩

theorem test (cover : Covers l P) (sep : Separates l R) (w : List A) :
    volume (census l P R) w = 0 ↔
    ∀ x, Equivalent l.system (state l (x ++ w)) (state l x) := by
  rw [vacant]
  constructor
  · intro same x
    obtain ⟨p,mem,eq⟩ := cover x
    have ok := (l.future _ _).mp (sep _ _ (same p mem))
    have move := (l.future _ _).mp eq
    apply (l.future _ _).mpr
    intro z
    rw [List.append_assoc,move,← List.append_assoc,ok,move]
  exact fun h p _ r _ => (l.future _ _).mp (h p) r

theorem complete (cover : Covers l P) (sep : Separates l R) :
    Complete (volume (census l P R)) := by
  intro w zero x y
  have same (p r) := (l.future _ _).mp ((test l P R cover sep w).mp zero p) r
  have e (p r) : l.read (p ++ (x ++ w ++ y) ++ r) = l.read (p ++ (x ++ y) ++ r) := by
    simpa only [List.append_assoc] using same (p ++ x) (y ++ r)
  simp only [volume,census,e]

theorem prediction (cover : Covers l P) (sep : Separates l R)
    (x y z t : Port (volume (census l P R)))
    (high : (Port.events (ready l P R) x y).cross = (Port.events (ready l P R) x y).size)
    (also : (Port.events (ready l P R) x z).cross = (Port.events (ready l P R) x z).size) :
    Port.events (ready l P R) t y = Port.events (ready l P R) t z :=
  rigidity _ (complete l P R cover sep) x y z high also t
end Panel

namespace Debit
open Ledger
def table : Table State where
  idle := (0,0,0)
  apply := move
  rest v := by simp [move]

/-- Cancel a pair of available marks for each cost pair, down to
the empty list. A debit survives in the machine even if the remaining
list is empty. -/
def menu (s : Nat × State) :=
  let credits := Marks.menu (s.1,s.2.1,s.2.2.1)
  credits.drop (Marks.links s.2.2.2.natAbs).length

def lab := actual (source table) (fun v : State => (0,v))
  (fun s => (menu s).length) (0,(0,0,0))

theorem step (w : List State) (s : Nat × State) :
    (run lab.system w s).2 = move (Ledger.travel w) s.2 := by
  induction w generalizing s with
  | nil => simp [run,Ledger.travel,move]
  | cons x w ih =>
    rw [run,ih]
    change move (Ledger.travel w) (move x s.2) = _
    simp only [Ledger.travel,move,Int.add_left_comm,Int.add_comm,Int.add_assoc]

def capacity := offers (source table) (fun v : State => (0,v)) menu (0,(0,0,0))
theorem reports : volume capacity = Ledger.read := by
  funext w
  change ((menu (run lab.system w lab.startAt)).length : Int) = _
  simp only [menu,Marks.menu,List.length_drop,List.length_append,List.length_map,Marks.length]
  rw [step]
  unfold Ledger.read
  generalize Ledger.travel w = x
  change ((↑((move x (0,0,0)).1.natAbs * (move x (0,0,0)).1.natAbs +
    (move x (0,0,0)).2.1.natAbs * (move x (0,0,0)).2.1.natAbs -
    (move x (0,0,0)).2.2.natAbs * (move x (0,0,0)).2.2.natAbs) : Int)) = _
  simp only [move,Int.add_zero]
  have u := Int.natAbs_mul_self (a := x.1)
  have v := Int.natAbs_mul_self (a := x.2.1)
  have t := Int.natAbs_mul_self (a := x.2.2)
  unfold stock
  omega

theorem exampleSource {B : Type} (cell : Cell B) :
    SatAll13Act (source table) ∧ SatA5_inj (source table) ∧
    volume capacity = Ledger.read ∧ (∀ w, 0 ≤ sq Ledger.read w) ∧
    Fair record 8 ∧ NoSignal record ∧ score record = 4*8 ∧
    (∀ i, Replay cell (row i) (record i)) ∧ ¬ Complete Ledger.read := by
  obtain ⟨p,_,f,s,c,r,_⟩ := control cell
  exact ⟨allThirteen _,injective _,reports,p,f,s,c,r,incomplete⟩
end Debit
#print axioms Panel.empty
#print axioms Panel.vacant
#print axioms Panel.ready
#print axioms Panel.test
#print axioms Panel.complete
#print axioms Panel.prediction
#print axioms Debit.exampleSource
end UHM.ActicaBell
