import ActicaYardstickFormation
set_option autoImplicit false

/-! The old candidate returns through a physically changed port.
The proof indexes observed certifications. The machine gets no such
index. Fresh trials remain an explicit resource assumption. -/
namespace UHM.Yardstick
open OwnGoal IndividuationBus FreeLaw NecessityBirth
open MathFoundations.Autogeny.Autopoiema

variable {C : Type} [DecidableEq C]

def lineAt (x : Nat) (connect : Bool) :=
  iterate (nextLine x connect) [x,x]

def time (m x : Nat) (emit : Nat → Nat) (connect : Bool) : Nat → Nat
  | 0 => span (cell m emit [x,x]) + 1
  | n+1 => time m x emit connect n + elapsed m x emit connect (lineAt x connect n)

theorem appendSteps {X : Type} (f : X → X) (s : X) (n k : Nat) :
    iterate f s (n+k) = iterate f (iterate f s n) k := by
  induction k with
  | zero => rfl
  | succ k ih => exact congrArg f ih

theorem emergence (m x : Nat) (hx : x < m) (emit : Nat → Nat)
    {enc : Bool → C} (sep : separates enc) (connect : Bool) :
    Joint (lift (action m emit enc connect)) ∧
    AutopoiemaBirthCriterion device srcRegion copyRegion (initial x) (2 : Nat) ∧
    ∀ n, execute m emit enc connect (.seed x 2 none) (time m x emit connect n) =
      embed (learned m x emit enc (lineAt x connect n)) := by
  refine ⟨(applied m emit enc connect).1,birth _,fun n => ?_⟩
  rw [(applied m emit enc connect).2]
  apply congrArg embed
  induction n with
  | zero =>
    rw [time,later,boot,ite_eq_left ⟨rfl,rfl⟩]
    exact formation m x emit hx sep connect _
  | succ n ih =>
    rw [time,appendSteps,ih]
    exact revision m x emit hx sep connect _

theorem increasing (m x : Nat) (emit : Nat → Nat) (connect : Bool) (n : Nat) :
    time m x emit connect n < time m x emit connect (n+1) := by
  rw [time]
  exact Nat.lt_add_of_pos_right (by unfold elapsed; split <;> exact Nat.succ_pos _)

/-- Growth of the emitting group, independent of how long calibration
takes and of the two symbols chosen. -/
theorem bodies (m x : Nat) (emit : Nat → Nat) (n : Nat) :
    cell m emit (lineAt x true n) = ⟨m,(n+2)*emit x⟩ ∧
    lineAt x false n = [x,x] := by
  induction n with
  | zero =>
    constructor
    · simp [cell,lineAt,iterate,Nat.two_mul]
    rfl
  | succ n ih =>
    have g := congrArg Cell.gain ih.1
    constructor
    · change cell m emit (x :: lineAt x true n) = _
      change ((lineAt x true n).map emit).sum = (n+2)*emit x at g
      simp only [cell,List.map_cons,List.sum_cons,g]
      rw [show n+1+2 = (n+2)+1 from rfl,Nat.succ_mul (n+2) (emit x),Nat.add_comm (emit x)]
    exact ih.2

end UHM.Yardstick
