import ScaleLimit
import EffectRetention
set_option autoImplicit false

/-! A round uses the same two actions exactly once. Reverse order
is chosen from the pre-round reading, with no private time index. -/
namespace UHM.OrderFeedback
open OperationalNetwork.Bell
variable {X O Y : Type}

def order (A B : X → X) (reverse : Bool) (x : X) :=
  if reverse then A (B x) else B (A x)

def loop (act : Bool → X → X) (read : X → O) (choose : O → Bool) (x : X) :=
  act (choose (read x)) x

def Exact (F : X → X) (q : X → Y) (n : Nat) :=
  ∀ x y, orbit F n x = orbit F n y ↔ q x = q y

structure Projects (act : Bool → X → X) (q : X → Y) (T : Y → Y) : Prop where
  square : ∀ b x, q (act b x) = T (q x)
  cancel : Function.Injective T

variable {act : Bool → X → X} {q : X → Y} {T : Y → Y} {F : X → X}

theorem two {A B : X → X} {a b : Y → Y}
    (left : ∀ x, q (A x) = a (q x)) (right : ∀ x, q (B x) = b (q x))
    (comm : ∀ y, a (b y) = b (a y)) (inj : Function.Injective (b ∘ a)) :
    Projects (order A B) q (b ∘ a) := by
  refine ⟨?_,inj⟩
  intro bit x
  cases bit <;> simp [order,left,right,comm]

theorem shift (F : X → X) (n : Nat) (x : X) :
    orbit F n (F x) = orbit F (n+1) x := by
  have e := EffectRetention.plus F 1 n x
  rw [Nat.add_comm] at e
  exact e

theorem share (F : X → X) (n : Nat) (x : X) :
    orbit F n x = ScaleTail.run (fun (_ : Unit) => F) (List.replicate n ()) x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [← shift,List.replicate_succ]
    exact ih _

theorem pairRank [DecidableEq X] (F : X → X) (q : X → Y) (rank : X → X → Nat)
    (closed : ∀ x y, q x = q y → q (F x) = q (F y))
    (zero : ∀ x y, q x = q y → rank x y = 0 → x = y)
    (drop : ∀ x y, q x = q y → x ≠ y → rank (F x) (F y) < rank x y)
    (n : Nat) (x y : X) (e : q x = q y) (le : rank x y ≤ n) :
    orbit F n x = orbit F n y := by
  induction n generalizing x y with
  | zero => exact zero x y e (Nat.eq_zero_of_le_zero le)
  | succ n ih =>
    by_cases same : x = y
    · rw [same]
    rw [← shift,← shift F n y]
    exact ih _ _ (closed x y e) (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le (drop x y e same) le))

namespace Projects
variable (P : Projects act q T) (read : X → O) (choose : O → Bool)
include P

theorem project (n : Nat) (x : X) :
    q (orbit (loop act read choose) n x) = orbit T n (q x) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [orbit,loop,P.square,ih,orbit]

theorem sameClass (n : Nat) (x y : X) : q (orbit (loop act read choose) n x) =
    q (orbit (loop act read choose) n y) ↔ q x = q y := by
  rw [P.project,P.project]
  induction n with
  | zero => exact Iff.rfl
  | succ n ih =>
    simp only [orbit]
    exact ⟨fun e => ih.mp (P.cancel e),fun e => congrArg T (ih.mpr e)⟩

theorem later {n : Nat} (ok : Exact (loop act read choose) q n) (m : Nat) :
    Exact (loop act read choose) q (n+m) := by
  intro x y
  refine ⟨fun e => (P.sameClass read choose _ _ _).mp (congrArg q e),fun e => ?_⟩
  rw [← EffectRetention.plus,← EffectRetention.plus _ n m y,(ok x y).mpr e]

end Projects
end UHM.OrderFeedback
