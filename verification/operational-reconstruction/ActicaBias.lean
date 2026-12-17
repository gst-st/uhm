import ActicaFlow
import BellOrdinal
set_option autoImplicit false

/-! One action board, two menus and two clocks. The extra multiplicity
is either in the report menu or in the time for which each raw report
stays visible. Neither change uses a setting label. -/
namespace UHM.ActicaBell.Bias
open OperationalNetwork Bell WordResponse Plane Exposure
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels UHM.ObservableMetric

private def pairs {R : Type} (l r : List R) := l.flatMap fun a => r.map (a,·)

private theorem length {R : Type} (l r : List R) :
    (pairs l r).length = l.length*r.length := by
  induction l with
  | nil => simp [pairs]
  | cons a l ih =>
    unfold pairs at *
    rw [List.flatMap_cons,List.length_append,List.length_map,ih,List.length_cons,
      Nat.succ_mul,Nat.add_comm]

def menu (s : Nat × V) := pairs (Marks.menu s) (Marks.menu s)
def capacity := offers (source board) (fun v : V => (0,v)) menu (0,(0,0))

theorem reports : volume capacity = Amplifier.read 1 := by
  have same (w : List V) (s : Nat × V) :
      run (actual (source board) (fun v : V => (0,v))
        (fun x => (menu x).length) (0,(0,0))).system w s = run counter.system w s := by
    induction w generalizing s with
    | nil => rfl
    | cons a w ih => rw [run,run,ih]; rfl
  funext w
  unfold volume capacity offers
  rw [same]
  change (((menu (run counter.system w counter.startAt)).length : Nat) : Int) = _
  simp only [menu,length,Marks.menu,List.length_append,List.length_map,Marks.length,
    Int.natCast_mul,Int.natCast_add,travel]
  rw [show counter.startAt = (0,(0,0)) by rfl]
  simp [Amplifier.read,energy,add,Int.pow_succ]

theorem order (x y : List V) :
    volume Marks.capacity x ≤ volume Marks.capacity y ↔ volume capacity x ≤ volume capacity y := by
  rw [Marks.reports,reports]
  have p := Marks.routing.count x
  have t := Marks.routing.count y
  change Marks.count x ≤ Marks.count y ↔ Marks.count x ^ 2 ≤ Marks.count y ^ 2
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul]
  constructor
  · intro h
    exact Int.le_trans (Int.mul_le_mul_of_nonneg_left h p) (Int.mul_le_mul_of_nonneg_right h t)
  intro h
  apply Int.le_of_not_gt
  intro u
  exact Int.not_lt_of_ge h (Int.lt_of_le_of_lt
    (Int.mul_le_mul_of_nonneg_right (Int.le_of_lt u) t)
    (Int.mul_lt_mul_of_pos_left u (Int.lt_of_le_of_lt t u)))

theorem separation {X Y O P : Type} (s : System X Y O P) :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧
    Transfer carousel Marks.capacity ∧ ¬Transfer s capacity := by
  refine ⟨allThirteen _,injective _,realizes (Marks.reports.symm ▸ Marks.routing),fun h => ?_⟩
  have k := routed (show capacity [] = 0 by rfl) h
  rw [reports] at k
  exact (by decide : ¬(50:Int) ≤ 14) (((Local.criterion _).mpr k).passive (1,0) (1,0) [])

def a (i : Bool) := Marks.pin (if i then (0,1) else (1,0))
def b (j : Bool) := Marks.pin (1,if j then -1 else 1)
def raw := Port.records Marks.routing a b
def observed (k : Nat) (phase : Bool → Bool → Nat) : Box :=
  fun i j => cycle (raw i j) k (phase i j)

theorem tick (k : Nat) (phase : Bool → Bool → Nat) :
    observed k phase = Amplifier.record k := by
  funext i j
  unfold observed
  rw [measured]
  rfl

theorem scores (phase : Bool → Bool → Nat) :
    Fair (observed 0 phase) 12 ∧ NoSignal (observed 0 phase) ∧ score (observed 0 phase) = 32 ∧
    Fair (observed 1 phase) 52 ∧ NoSignal (observed 1 phase) ∧ score (observed 1 phase) = 192 := by
  rw [tick,tick]
  unfold Fair NoSignal
  decide

theorem near (n : Nat) (phase : Bool → Bool → Nat) :
    let c := observed (2*n+1) phase
    ∃ D, Fair c D ∧ NoSignal c ∧ 0 < 4*D-score c ∧ (n:Int)*(4*D-score c) < D := by
  rw [tick]
  exact (Amplifier.near n).2

#print axioms order
#print axioms separation
#print axioms scores
#print axioms near
end UHM.ActicaBell.Bias
