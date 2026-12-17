import Std
set_option autoImplicit false

/-! Two limits around a chain of finite positions. Arrows point from
larger to smaller positions. The position is an operational level, not
an input time. Thresholds and operands use the very same carrier. -/
namespace OperationalNetwork.Inquiry.Threshold

inductive Point where
  | low
  | cell (z : Int)
  | high
  deriving DecidableEq, Repr
open Point

def arrow : Point → Point → Prop
  | low, y => y = low
  | high, _ => True
  | cell _, low => True
  | cell _, high => False
  | cell i, cell j => j ≤ i

theorem refl (x : Point) : arrow x x := by
  cases x with
  | low => rfl
  | high => trivial
  | cell i => exact Int.le_refl i

theorem trans {x y z : Point} (xy : arrow x y) (yz : arrow y z) : arrow x z := by
  cases x <;> cases y <;> cases z <;> simp_all [arrow] <;> omega

theorem antisymm {x y : Point} (h : arrow x y) (g : arrow y x) : x = y := by
  cases x <;> cases y <;> simp_all [arrow] <;> omega

def shift (k : Int) : Point → Point
  | low => low
  | high => high
  | cell i => cell (i+k)

theorem shift_zero (x : Point) : shift 0 x = x := by cases x <;> simp [shift]

theorem unshift (k : Int) (x : Point) : shift (-k) (shift k x) = x := by
  cases x <;> simp [shift] <;> omega

theorem restore (k : Int) (x : Point) : shift k (shift (-k) x) = x := by
  simpa using unshift (-k) x

theorem shift_arrow (k : Int) (x y : Point) : arrow (shift k x) (shift k y) ↔ arrow x y := by
  cases x <;> cases y <;> simp [arrow,shift]

def applyAt : Point → Point → Point
  | high, x => shift 1 x
  | low, x => x
  | cell a, cell x => cell (if x < a then x+1 else x)
  | cell _, x => x

theorem monotone {x y : Point} (a : Point) (h : arrow x y) :
    arrow (applyAt a x) (applyAt a y) := by
  cases a with
  | high => exact (shift_arrow 1 _ _).mpr h
  | low => exact h
  | cell a =>
    cases x <;> cases y <;> simp_all [applyAt,arrow] <;>
      omega

theorem order_iff (a b : Point) :
    arrow a b ↔ ∀ x, arrow (applyAt a x) (applyAt b x) := by
  constructor
  · intro h x
    cases a <;> cases b <;> cases x <;> simp_all [arrow,applyAt,shift,-Std.le_refl] <;>
      omega
  · intro h
    cases a <;> cases b <;> simp [arrow]
    · rename_i j
      have bad := h (cell (j-1))
      simp [applyAt,arrow] at bad
      omega
    · have bad := h (cell 0)
      simp [applyAt,shift,arrow] at bad
    · rename_i i j
      have bound := h (cell i)
      simp [applyAt,arrow] at bound
      omega
    · rename_i i
      have bad := h (cell i)
      simp [applyAt,shift,arrow] at bad
      omega

theorem separate : Function.Injective applyAt := by
  intro a b h
  exact antisymm ((order_iff a b).mpr fun x => by rw [h]; exact refl _)
    ((order_iff b a).mpr fun x => by rw [h]; exact refl _)

def law (k : Int) (a : Point) := applyAt (shift k a)
def closed (k : Int) (x : Point) := law k x x

theorem same_cross {a x : Point} (apart : a ≠ x) : law 0 a x = law 1 a x := by
  cases a <;> cases x <;> simp_all [law,shift,applyAt] <;> omega

theorem diagonal (k : Int) (x : Point) :
    closed k x = if 0 < k then shift 1 x else x := by
  cases x <;> simp [closed,law,shift,applyAt] <;> split <;> split <;> simp_all <;> omega

theorem frozen (x : Point) : closed 0 x = x := by rw [diagonal]; rfl

theorem active (x : Point) : closed 1 x = shift 1 x := by rw [diagonal]; rfl

/-- A run using only distinct address-operand pairs transfers intact.
The sequence of addresses may be chosen from the common prefix. -/
inductive Cross : Point → List Point → Point → Prop
  | nil (x) : Cross x [] x
  | cons {x a w y} : a ≠ x → Cross (law 0 a x) w y → Cross x (a::w) y

theorem replay {x y : Point} {w : List Point} (h : Cross x w y) :
    w.foldl (fun s a => law 0 a s) x = y ∧ w.foldl (fun s a => law 1 a s) x = y := by
  induction h with
  | nil => exact ⟨rfl,rfl⟩
  | cons apart _ ih => exact ⟨ih.1,by rw [List.foldl_cons,← same_cross apart]; exact ih.2⟩

theorem trajectory (k : Int) (i : Int) (n : Nat) :
    Nat.repeat (closed k) n (cell i) = cell (if 0 < k then i+n else i) := by
  induction n with
  | zero => simp [Nat.repeat]
  | succ n ih =>
    rw [Nat.repeat.eq_2,ih,diagonal]
    split <;> simp_all [shift] <;> omega

/-- The naming offset is the only freedom on the integer chain if
naming intertwines the chosen activation with itself. -/
theorem rigid (p : Int → Int) (sync : ∀ i, p (i+1) = p i + 1) (i : Int) :
    p i = i+p 0 := by
  cases i with
  | ofNat n =>
    induction n with
    | zero => simp
    | succ n ih =>
      change p (Int.ofNat n + 1) = Int.ofNat n + 1 + p 0
      rw [sync,ih]
      omega
  | negSucc n =>
    induction n with
    | zero =>
      have := sync (-1)
      change p (-1) = _
      simp at this
      omega
    | succ n ih =>
      have h := sync (.negSucc (n+1))
      rw [show Int.negSucc (n+1) + 1 = Int.negSucc n by omega,ih] at h
      omega

end OperationalNetwork.Inquiry.Threshold
