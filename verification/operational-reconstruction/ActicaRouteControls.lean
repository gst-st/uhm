import ActicaRoutesBell
import BellBlindSpot
set_option autoImplicit false

/-! Both sources use the same incidence rule: one slot per available
report on each signed branch. Neither menu takes a Bell setting. -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels UHM.ObservableMetric

namespace Dial
def wheel : Table Int where
  idle := 0
  apply := Int.add
  rest := Int.zero_add

def key (a : Bool) : Nat × Int := (0,if a then 1 else -1)
def contact (z : Nat × Int) : List Unit :=
  let t := z.2 % 8
  let d := min t (8-t)
  if 0 < d ∧ d ≤ 2 then [()] else []
def capacity := offers (source wheel) key contact (0,0)

theorem tick (w : List Bool) (s : Nat × Int) :
    (run (actual (source wheel) key (fun x => (contact x).length) (0,0)).system w s).2 =
    BlindSpot.position w + s.2 := by
  induction w generalizing s with
  | nil => simp [run,BlindSpot.position]
  | cons a w ih =>
    rw [run,ih]
    change BlindSpot.position w + ((if a then 1 else -1) + s.2) = _
    rw [BlindSpot.position,Int.add_left_comm,Int.add_assoc]

theorem reports : volume capacity = BlindSpot.read := by
  funext w
  unfold volume capacity offers contact BlindSpot.read BlindSpot.distance BlindSpot.phase
  have h := tick w (0,0)
  unfold contact at h
  simp only [h,Int.add_zero]
  split <;> rfl

theorem blocked {X Y O P : Type} (s : System X Y O P) :
    SatAll13Act (source wheel) ∧ SatA5_inj (source wheel) ∧
    volume capacity = BlindSpot.read ∧ ¬ Transfer s capacity ∧
    Fair BlindSpot.table 2 ∧ NoSignal BlindSpot.table ∧ score BlindSpot.table = 4*2 := by
  obtain ⟨f,n,t,_⟩ := BlindSpot.control
  refine ⟨allThirteen _,injective _,reports,fun k => ?_,f,n,t⟩
  have h := routed (show capacity [] = 0 by rfl) k
  rw [reports] at h
  exact BlindSpot.noRouting h
end Dial

namespace Marks
open Plane
/-- A new address can be compared to itself and to all previous
addresses in both orders. Retracting the address retracts this layer. -/
def links : Nat → List (Nat × Nat)
  | 0 => []
  | n+1 => (n,n) :: ((List.range n).map (n,·) ++ (List.range n).map (·,n) ++ links n)

theorem length (n : Nat) : (links n).length = n*n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [links,List.length_cons,List.length_append,List.length_map,
      List.length_range,ih,Nat.succ_mul,Nat.mul_succ]
    omega

def menu (s : Nat × V) :=
  ((links s.2.1.natAbs).map (false,·)) ++ ((links s.2.2.natAbs).map (true,·))
def capacity := offers (source board) (fun v : V => (0,v)) menu (0,(0,0))
def count (w : List V) := energy (position w)

theorem reports : volume capacity = count := by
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
  simp only [menu,List.length_append,List.length_map,length,Int.natCast_add,Int.natAbs_mul_self,
    travel]
  change energy (add (position w) (0,0)) = _
  simp [count,add]

theorem routing : Routing count := by
  have h := (routingIff (q:=reading) ⟨rfl,fun w =>
    Int.mul_nonneg (by decide) (positive (position w))⟩).mpr experiment
  have price (w) : reading w = 4*count w := rfl
  refine ⟨⟨rfl,fun w => positive _⟩,fun x => ?_⟩
  obtain ⟨u,d,e⟩ := h.port x
  refine ⟨u,fun l r => ?_,fun l r => ?_⟩
  · have z := d l r
    simp only [price] at z
    omega
  have z := e l r
  simp only [price] at z
  omega

def pin (x : V) : Port count where
  up := [x]
  down := [(-x.1,-x.2)]
  undo := by
    intro l r
    simp only [count,sum,position,add,Int.add_zero,Int.add_right_neg]

theorem pair (x y : V) : Port.events routing.toInventory (pin x) (pin y) = counts x y := by
  simp only [Port.events,pin,count,counts,sum,position,add,sub,Int.add_zero,Int.sub_eq_add_neg]
  congr 1 <;> simp only [energy,Int.add_mul,Int.mul_add,Int.neg_mul,Int.mul_neg] <;> omega

theorem table (a b : Bool → V) :
    Port.records routing (pin ∘ a) (pin ∘ b) = grid a b :=
  funext fun _ => funext fun _ => pair _ _

theorem sharp (n : Nat) :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧
    volume capacity = count ∧ Transfer carousel capacity ∧
    ∃ (a b : Bool → Port count) (D : Int),
      let c := Port.records routing a b
      Fair c D ∧ NoSignal c ∧ (∀ (cell : Cell V) i, Replay cell (Port.row a b i) (c i)) ∧
      (n : Int)*(8*D*D - score c * score c) < D*D := by
  let t := Triangle.series n
  have ok : Fair (Port.records routing (pin ∘ t.a) (pin ∘ t.b)) t.D := by
    rw [table]
    exact t.admissible.1
  refine ⟨allThirteen _,injective _,reports,realizes (reports.symm ▸ routing),
    pin ∘ t.a,pin ∘ t.b,t.D,ok,Port.quiet _ _ _ ok,fun c => ?_,?_⟩
  · apply (Port.replayIff _ _ _ ok c).mpr
    rw [Function.comp_apply,pair,(Plane.totals _ _).1]
    simp only [Triangle.a,energy,Int.zero_mul,Int.add_zero,Triangle.D]
    omega
  rw [table]
  exact Triangle.sharp n
end Marks

#print axioms Dial.blocked
#print axioms Marks.sharp
end UHM.ActicaBell
