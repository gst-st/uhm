import BellBalance
set_option autoImplicit false

/-! An eight-position dial, advanced or retreated by one tick.
One contact lights at nonzero distance up to a quarter turn from
home. Both stations operate the same dial. All four branches are
read by Port.events with no setting-dependent readout. -/
namespace OperationalNetwork.Bell.BlindSpot
open WordResponse

def position : List Bool → Int
  | [] => 0
  | b :: w => (if b then 1 else -1) + position w

def turn (n : Nat) := List.replicate n true
def reverse (w : List Bool) := w.map Bool.not
def phase (w : List Bool) := position w % 8
def distance (w : List Bool) := min (phase w) (8 - phase w)
def read (w : List Bool) : Int := if 0 < distance w ∧ distance w ≤ 2 then 1 else 0

theorem inventory : Inventory read := by
  refine ⟨rfl,fun w => ?_⟩
  unfold read
  split <;> omega

theorem sum (x y : List Bool) : position (x ++ y) = position x + position y := by
  induction x with
  | nil => simp [position]
  | cons b x ih => rw [List.cons_append,position,position,ih,Int.add_assoc]

theorem opposite (x : List Bool) : position (reverse x) = -position x := by
  induction x with
  | nil => rfl
  | cons b x ih =>
    change position ((!b) :: reverse x) = _
    rw [position,position,ih]
    cases b <;> simp <;> omega

theorem returnPhase (x y : List Bool) (eq : position x % 8 = position y % 8) (l r : List Bool) :
    read (l ++ x ++ r) = read (l ++ y ++ r) := by
  have p : phase (l ++ x ++ r) = phase (l ++ y ++ r) := by
    simp only [phase,sum]
    omega
  simp only [read,distance,p]
  rfl

theorem cycle (l r : List Bool) : read (l ++ turn 8 ++ r) = read (l ++ r) := by
  simpa only [List.append_nil] using returnPhase (turn 8) [] rfl l r

theorem undo (w : List Bool) : Undo read w (reverse w) := by
  intro l r
  have e : position (w ++ reverse w) = position [] := by
    rw [sum,opposite,Int.add_right_neg]; rfl
  simpa only [List.append_nil] using
    returnPhase (w ++ reverse w) [] (congrArg (· % 8) e) l r

def port (n : Nat) : Port read := ⟨turn n,reverse (turn n),undo (turn n)⟩
def a (i : Bool) := port (if i then 2 else 1)
def b (j : Bool) := port (if j then 1 else 5)
def table : Box := fun i j => Port.events inventory (a i) (b j)

/-- No choice of restoring word can hide the routing of a single
tick. The discrepancy is already visible after one tick of preparation. -/
theorem visible {u : List Bool} (back : Undo read [true] u) : ¬ Hidden read [true] u := by
  intro hidden
  have h := hidden [true] []
  have z := back [] []
  simp only [List.append_nil,List.nil_append] at h z
  have p := inventory.count u
  rw [z] at h
  have one : read [true] = 1 := rfl
  have two : read ([true] ++ [true]) = 1 := rfl
  have zero := inventory.blank
  omega

theorem noRouting : ¬ Routing read := by
  intro h
  obtain ⟨u,back,hide⟩ := h.port [true]
  exact visible back hide

theorem control : Fair table 2 ∧ NoSignal table ∧ score table = 4*2 ∧
    (Port.events inventory (a false) (a false)).size = 2 ∧
    (∀ w, Undo read w (reverse w)) ∧ sq read [true] < 0 ∧ ¬ Routing read :=
  ⟨by unfold Fair; decide,by unfold NoSignal; decide,by decide,by decide,undo,
    by decide,noRouting⟩

#print axioms cycle
#print axioms visible
#print axioms control
end OperationalNetwork.Bell.BlindSpot
