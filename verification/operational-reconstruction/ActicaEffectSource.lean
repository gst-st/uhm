import ActicaCountermodels
import ActicaEffect

/-! A strict source with a selectable physical update. A flag on the
command, never on a valid data state, selects the update. All issued
commands use the same evaluation. Depth grows even under reset. -/
set_option autoImplicit false
namespace UHM.ActicaEffectSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Bell
open ActicaCountermodels (Table source allThirteen injective homogeneous)
open SelfTrace ActicaEffect

variable {P O B : Type}

structure Cell (P O : Type) where
  table : Table P
  move : P → P
  org : P → O
  keeps : ∀ p, org (move p) = org p

namespace Cell
variable (L : Cell P O)

def actions : Table (Bool × P) where
  idle := (false,L.table.idle)
  apply a x := (x.1,if a.1 then L.move x.2 else L.table.apply a.2 x.2)
  rest x := by simp [L.table.rest]

abbrev plant : AutRealObj where
  S := Nat × Bool × P
  P := Nat × Bool × P
  R := Nat
  O := O
  ev a s := some ((source L.actions).act a s)
  prod s a r := if 0 < r then some ((source L.actions).act a s) else none
  desc _ := (1,true,L.table.idle)
  sem s := L.org s.2.2
  Valid s := s.2.1 = false
  Goal _ := True
  Admissible _ _ r := 0 < r
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := P
  obs s := s.2.2
  baseTier := .linAct
  grade n := 0 < n
  grade_mono le lt := Nat.lt_of_lt_of_le lt le

def cert : SelfReproCert L.plant where
  witnessRes _ := 1
  admissible _ _ := Nat.zero_lt_succ _
  defined_next s ok := ⟨(s.1+1,s.2.1,L.move s.2.2),rfl,ok,L.keeps _⟩

theorem joint [DecidableEq P] :
    SatAll13Act (source L.actions) ∧ SatA5_inj (source L.actions) ∧
    SatTEpsHom (source L.actions) ∧ Nonempty (SelfReproCert L.plant) :=
  ⟨allThirteen _,injective _,homogeneous _,⟨L.cert⟩⟩

abbrev Point := State L.plant

def seed (p : P) : L.Point := ⟨(0,false,p),rfl⟩

def view (s : L.Point) : P := s.val.2.2

def fire (a : Nat × Bool × P) (s : L.Point) : L.Point :=
  ⟨(source L.actions).act a s.val,s.property⟩

theorem paid (a : Nat × Bool × P) (s : L.Point) :
    L.plant.prod s.val a 1 = some (L.fire a s).val ∧
    (L.fire a s).val = ((source L.actions).eval ((source L.actions).ρ a)).obj s.val :=
  ⟨rfl,rfl⟩

theorem advance (s : L.Point) :
    (update L.cert s).val = (s.val.1+1,s.val.2.1,L.move (L.view s)) :=
  (Option.some.inj (executes L.cert s).2.1).symm

theorem next (s : L.Point) : L.view (update L.cert s) = L.move (L.view s) :=
  congrArg (fun z : Nat × Bool × P => z.2.2) (L.advance s)

theorem aged (p : P) (n : Nat) :
    (orbit (update L.cert) n (L.seed p)).val.1 = n ∧
    L.view (orbit (update L.cert) n (L.seed p)) = orbit L.move n p := by
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    rw [orbit,orbit,L.next,ih.2,L.advance]
    exact ⟨congrArg Nat.succ ih.1,rfl⟩

theorem future (x y : L.Point) :
    profile L.cert L.fire x = profile L.cert L.fire y ↔ L.view x = L.view y := by
  refine ⟨fun h => congrFun h [],fun e => ?_⟩
  funext w
  induction w generalizing x y with
  | nil => exact e
  | cons a w ih =>
    cases a with
    | none =>
      apply ih (update L.cert x) (update L.cert y)
      rw [L.next,L.next,e]
    | some a =>
      apply ih (L.fire a x) (L.fire a y)
      change (if a.2.1 then L.move (L.view x) else L.table.apply a.2.2 (L.view x)) =
        (if a.2.1 then L.move (L.view y) else L.table.apply a.2.2 (L.view y))
      rw [e]

theorem criterion (q : P → B) :
    Complete L.cert L.fire (fun s => q (L.view s)) ↔
    ∀ x y, q x = q y → L.move x = L.move y := by
  constructor
  · intro h x y e
    have r := (L.future _ _).mp (h (L.seed x) (L.seed y) e)
    rw [L.next,L.next] at r
    exact r
  · intro h x y e
    apply (L.future _ _).mpr
    rw [L.next,L.next]
    exact h _ _ e

end Cell
end UHM.ActicaEffectSource
