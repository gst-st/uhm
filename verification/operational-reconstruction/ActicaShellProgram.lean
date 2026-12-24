import ActicaShellControl
import ActicaShellCost
set_option autoImplicit false

/-! Input and output labels include the work store, bath and every
ancillary record. The common carrier is one sector of total energy.
Swaps are required only on edges, not for arbitrary pairs. -/
namespace UHM.ShellProgram
open ShellControl CellBath
variable {A C : Type} {step : C → A → A} {n m : Nat}

def Service (step : C → A → A) (initial : Fin n → A) (final : Fin m → A) :=
  ∃ w, Function.Injective (run step w) ∧
    ∃ index : Fin n → Fin m, ∀ i, run step w (initial i) = final (index i)

theorem cost {initial : Fin n → A} {final : Fin m → A}
    (hi : Function.Injective initial) (service : Service step initial final) : n ≤ m := by
  obtain ⟨w,rev,index,h⟩ := service
  exact ResetCapacity.pigeonhole index (fun i j e =>
    hi (rev ((h i).trans ((congrArg final e).trans (h j).symm))))

theorem exactPrice [DecidableEq A] (conn : Connected step)
    {initial : Fin n → A} {final : Fin m → A}
    (hi : Function.Injective initial) (hf : Function.Injective final) :
    Service step initial final ↔ n ≤ m := by
  refine ⟨cost hi,fun le => ?_⟩
  obtain ⟨ix,hx⟩ := ResetCapacity.injectionIff.mpr le
  obtain ⟨w,rev,h⟩ := encode conn initial (final ∘ ix) hi (hf.comp hx) (List.nodup_finRange n)
  exact ⟨w,rev,ix,fun i => h i (List.mem_finRange i)⟩

theorem oneStep [DecidableEq A] (conn : Connected step)
    {N r : Nat} (hr : r ≤ N)
    {initial : Fin (2*g N r) → A} {final : Fin (g N (r+1)) → A}
    (hi : Function.Injective initial) (hf : Function.Injective final) :
    Service step initial final ↔ 3*r+2 ≤ N :=
  (exactPrice conn hi hf).trans (oneBit hr)

/-- Individual reachability is weaker. The four rotations visit
every corner, but no rotation sends an edge into a diagonal. -/
abbrev Square := Bool × Bool
def turn (_ : Unit) (x : Square) := (x.2,!x.1)
def edge (i : Fin 2) : Square := (false,decide (i.val = 1))
def diagonal (i : Fin 2) : Square := (decide (i.val = 1),decide (i.val = 1))

theorem transitive (x y : Square) : ∃ w, run turn w x = y := by
  have four : ∀ a b c d : Bool,
      (a,b) = (c,d) ∨ turn () (a,b) = (c,d) ∨ turn () (turn () (a,b)) = (c,d) ∨
      turn () (turn () (turn () (a,b))) = (c,d) := by decide
  rcases four x.1 x.2 y.1 y.2 with h|h|h|h
  · exact ⟨[],h⟩
  · exact ⟨[()],h⟩
  · exact ⟨[(),()],h⟩
  · exact ⟨[(),(),()],h⟩

def parity (x : Square) := xor x.1 x.2

theorem obstructed : (∀ c, Function.Injective (turn c)) ∧ Function.Injective edge ∧
    Function.Injective diagonal ∧ ¬Service turn edge diagonal := by
  have sep (w : List Unit) (x y : Square) (h : parity x ≠ parity y) :
      parity (run turn w x) ≠ parity (run turn w y) := by
    induction w generalizing x y with
    | nil => exact h
    | cons c w ih =>
      apply ih
      have flip (s : Square) : parity (turn c s) = !parity s := by
        obtain ⟨i,j⟩ := s
        cases i <;> cases j <;> rfl
      rw [flip,flip]
      intro e
      apply h
      simpa only [Bool.not_not] using congrArg Bool.not e
  have perm : ∀ a b c d : Bool, turn () (a,b) = turn () (c,d) → (a,b) = (c,d) := by decide
  have inEdge : ∀ i j, edge i = edge j → i = j := by decide
  have inDiag : ∀ i j, diagonal i = diagonal j → i = j := by decide
  refine ⟨fun _ a b => perm a.1 a.2 b.1 b.2,fun i j => inEdge i j,fun i j => inDiag i j,?_⟩
  rintro ⟨w,_,ix,h⟩
  have e := sep w (edge 0) (edge 1) (by decide)
  rw [h,h] at e
  have same : ∀ i j, parity (diagonal i) = parity (diagonal j) := by decide
  exact e (same _ _)

end UHM.ShellProgram
