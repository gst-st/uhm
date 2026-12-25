import ActicaAutonomyBirth
import ActicaAutonomyStock
set_option autoImplicit false

/-! The chosen sensor can report a return at every time while another
port of each group detects the same inseparable flip. The two funded
offers still produce the maximal line, even with a full search window. -/
namespace UHM.AutonomyBlind
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.Autopoiema
open Autonomy ReceiverFactors AutonomyBirth

def blind : System Bool Unit (Bool × Bool) Bool :=
  ⟨fun _ x => !x,fun i x => i.2 && x⟩

def sensor (_ : Bool) := false

theorem spurious :
    Active blind false ∧ Loop blind false 2 ∧ ¬ Local blind false ∧
    (∀ d h, stamp blind false sensor d (h+1) = some 0) ∧
    ¬ Detects blind false sensor := by
  have act : Active blind false := by
    intro i h
    have e := (future blind false i _ _).mp h true []
    exact Bool.false_ne_true e.symm
  have ret (i : Bool) : Returns blind false i 2 :=
    (future blind false i _ _).mpr fun _ _ => rfl
  refine ⟨act,⟨by decide,ret _,ret _⟩,?_,fun _ _ => rfl,fun det => act false ((det false 1).mp rfl)⟩
  intro h
  obtain ⟨w,hw⟩ := h false ()
  have l : run blind w false = true := (future blind false false _ _).mp (hw []).1 true []
  have r : run blind w false = false := (future blind false true _ _).mp (hw []).2 true []
  exact Bool.false_ne_true (r.symm.trans l)

def fast (h : Nat) : Lot AutonomyStock.G 2 :=
  ⟨by decide,AutonomyStock.fast 0,AutonomyStock.fastPaid 0,h+1⟩

def slow (h : Nat) : Lot AutonomyStock.G 2 :=
  ⟨by decide,AutonomyStock.slow 0,AutonomyStock.slowPaid 0,h+1⟩

theorem paid (a : Lot AutonomyStock.G 2) (pos : 0 < a.window) (x : Nat) :
    AutopoiemaBirthCriterion (slot (fun _ => blind) false sensor AutonomyStock.G a.window)
      srcRegion copyRegion (NecessityBirth.initial x,2) (2,a.plan) := by
  apply (born (fun _ => blind) false sensor a x).mpr
  refine ⟨a.positive,?_⟩
  cases eq : a.window with
  | zero => rw [eq] at pos; exact False.elim (Nat.lt_irrefl _ pos)
  | succ h => rfl

theorem misleading (h x : Nat) :
    lag (slow h) = lag (fast h) + 1 ∧
    AutonomyLine.count (spawn (fun _ => blind) false sensor) x [fast h,slow h] = 4 ∧
    ¬ Local blind false := by
  refine ⟨rfl,?_,spurious.2.2.1⟩
  rw [AutonomyLine.growth (inherited _ _ _)]
  simp only [AutonomyLine.hits,List.countP_cons,List.countP_nil,success]
  rfl

end UHM.AutonomyBlind
