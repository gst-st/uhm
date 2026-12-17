import ActicaFlow
import BellBirthRoute
import BellSupport
set_option autoImplicit false

/-! Read the menu of a working register in the 13-condition
signature. The action extends or retracts the current layer. Neither
an inventory size nor a fitted score serves as its transition. -/
namespace UHM.ActicaBell.Growing
open OperationalNetwork Bell WordResponse
open UHM.ActicaCountermodels
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation

abbrev D := Option Bool × Birth.State

def root : Nat × D := (0,none,0,[])
def key (s : Bool) : Nat × D := (0,some s,0,[])

variable (a b : Nat)
def board : Table D where
  idle := root.2
  apply label u := match label.1 with
    | none => u
    | some s => (u.1,Birth.step a b u.2 s)
  rest _ := rfl

def menu (x : Nat × D) := x.2.2.2
def device := actual (source (board a b)) key (fun x => (menu x).length) root
def register (w : List Bool) := menu (run (device a b).system w root)
def count := offers (source (board a b)) key menu root

theorem execution (w : List Bool) :
    register a b w = Birth.messages a b w := by
  have e (u : Nat × D) (t : List Bool) :
      (run (device a b).system t u).2.2 = t.foldl (Birth.step a b) u.2.2 := by
    induction t generalizing u with
    | nil => rfl
    | cons s t ih => rw [run,ih,List.foldl_cons]; rfl
  exact congrArg Prod.snd ((e root w).trans (Birth.run a b w))

theorem reports : volume (count a b) = Birth.read a b := by
  funext w
  exact congrArg (fun l => (List.length l : Int)) (execution a b w)

theorem realized :
    SatAll13Act (source (board a b)) ∧ SatA5_inj (source (board a b)) ∧
    Local.Source (volume (count a b)) ∧ Transfer carousel (count a b) ∧
    (∀ w k, (register a b w).Nodup ∧
      (Birth.Fits (register a b w) k ↔ count a b w ≤ k)) := by
  have h : Routing (volume (count a b)) := by rw [reports]; exact Birth.routing a b
  refine ⟨allThirteen _,injective _,(Local.criterion _).mpr h,realizes h,fun w k => ?_⟩
  have price := Birth.capacity a b w k
  have hz := congrFun (reports a b) w
  unfold volume at hz
  rw [← hz,Int.ofNat_le] at price
  rw [execution]
  exact price

theorem mixedSigns (pos : 0 < a) :
    ¬(∀ l : Support.Plan Nat Bool, ∃ c, Support.Positive c ∧ Support.Exact (volume (count a b)) l c) := by
  rw [reports]
  intro all
  have u : Undo (Birth.read a b) [true] (Birth.reverse [true]) := by
    intro l r
    rw [Birth.read,Birth.restore]
    rfl
  have h := Support.undoObstruction (Birth.routing a b) (fun _ => True) trivial trivial u
    (by rw [(Birth.calibration a b).1]; omega)
  exact h (fun l _ => all l)

#print axioms execution
#print axioms realized
#print axioms mixedSigns
end UHM.ActicaBell.Growing
