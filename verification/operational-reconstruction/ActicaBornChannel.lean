import SevenReadout
set_option autoImplicit false

/-! An identical two-output device may use a finite buffer. No
amplitude norm, detector exponent or probability occurs in its tests.
The grid, signed summer, port additivity and quarter turn are inputs. -/
namespace UHM.BornChannel
open OperationalNetwork.SevenReadout

def Buffered (input output : Int) : Prop :=
  ∃ (cap : Nat) (v : Nat → Nat), ∀ i, v i ≤ cap ∧
    (v (i+1) : Int) + output = v i + input

theorem noLeak (input output : Int) : Buffered input output ↔ input = output := by
  constructor
  · rintro ⟨cap,v,h⟩
    have run (n : Nat) : (v n : Int) = v 0 + (n : Int)*(input-output) := by
      induction n with
      | zero => simp
      | succ n ih =>
        rw [Int.natCast_succ,Int.add_mul,Int.one_mul]
        have := (h n).2
        omega
    have a := run (cap+1)
    have b := (h 0).1
    have c := (h (cap+1)).1
    have pos : 0 ≤ ((cap+1:Nat) : Int) := by omega
    rcases Int.lt_trichotomy input output with l|e|g
    · have := Int.mul_le_mul_of_nonneg_left (show input-output ≤ -1 by omega) pos
      rw [Int.mul_neg,Int.mul_one] at this
      omega
    · exact e
    · have := Int.mul_le_mul_of_nonneg_left (show 1 ≤ input-output by omega) pos
      rw [Int.mul_one] at this
      omega
  · intro h
    exact ⟨0, fun _ => 0, fun _ => ⟨Nat.le_refl _, by rw [h]⟩⟩

def turn (z : G) : G := ⟨-z.im,z.re⟩
def unit : G := ⟨1,0⟩
def plus (u v : G) : G := ⟨u.re+v.re,u.im+v.im⟩
def minus (u v : G) : G := ⟨u.re-v.re,u.im-v.im⟩

variable (w : G → Int)

/-- One gain, measured in unknown integer units m/n, across all
runs. The first run is a reference pulse without a second input.
Only a single fixed reference is needed for all further runs. -/
def Sweep : Prop := ∃ m n : Int, 0 < n ∧
  Buffered (m*(w unit + w ⟨0,0⟩)) (n*(w unit + w unit)) ∧
  ∀ z, Buffered (m*(w z + w unit)) (n*(w (plus z unit) + w (minus z unit)))

def Tests : Prop := w ⟨0,0⟩ = 0 ∧ 0 < w unit ∧ (∀ z, w (turn z) = w z) ∧ Sweep w

theorem gain {m n : Int} (zero : w ⟨0,0⟩ = 0) (pos : 0 < w unit)
    (ref : Buffered (m*(w unit + w ⟨0,0⟩)) (n*(w unit + w unit))) : m = n+n := by
  have cal := (noLeak _ _).mp ref
  rw [zero,Int.add_zero,Int.mul_add,← Int.add_mul] at cal
  exact Int.eq_of_mul_eq_mul_right (Int.ne_of_gt pos) cal

theorem row (zero : w ⟨0,0⟩ = 0) (pos : 0 < w unit) (sweep : Sweep w) (x y : Int) :
    w ⟨x+1,y⟩ + w ⟨x-1,y⟩ = w ⟨x,y⟩ + w ⟨x,y⟩ + (w unit + w unit) := by
  obtain ⟨m,n,hn,ref,s⟩ := sweep
  have eq := (noLeak _ _).mp (s ⟨x,y⟩)
  simp only [unit,plus,minus,Int.add_zero,Int.sub_zero] at eq
  rw [gain w zero pos ref, Int.add_mul, ← Int.mul_add] at eq
  have f := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hn) eq
  unfold unit
  omega

theorem scan (h : Tests w) (x y : Int) :
    w ⟨x+1,y⟩ + w ⟨x-1,y⟩ = w ⟨x,y⟩ + w ⟨x,y⟩ + (w unit + w unit) :=
  row w h.1 h.2.1 h.2.2.2 x y

theorem propagate (P : Int → Prop) (base : P 0 ∧ P 1)
    (step : ∀ k, P k → (P (k-1) ↔ P (k+1))) (x : Int) : P x := by
  have up (n : Nat) : P n ∧ P (n+1) := by
    induction n with
    | zero => exact base
    | succ n ih =>
      rw [Int.natCast_succ]
      exact ⟨ih.2, (step (n+1) ih.2).mp (by rw [Int.add_sub_cancel]; exact ih.1)⟩
  have down (n : Nat) : P (-n) ∧ P (-n+1) := by
    induction n with
    | zero => simpa using base
    | succ n ih =>
      rw [Int.natCast_succ,Int.neg_add,← Int.sub_eq_add_neg,Int.sub_add_cancel]
      exact ⟨(step (-n) ih.1).mpr ih.2, ih.1⟩
  cases x with
  | ofNat n => exact (up n).1
  | negSucc n => exact (down (n+1)).1

private theorem extend (h : Tests w) (y : Int)
    (zero : w ⟨0,y⟩ = w unit * (y*y))
    (one : w ⟨1,y⟩ = w unit * (1+y*y)) (x : Int) :
    w ⟨x,y⟩ = w unit * (x*x+y*y) := by
  let P (k : Int) := w ⟨k,y⟩ = w unit * (k*k+y*y)
  refine propagate P (by simpa [P] using And.intro zero one) ?_ x
  intro k mid
  have f := scan w h k y
  simp only [P,Int.sub_mul,Int.mul_sub,Int.add_mul,Int.mul_add,Int.one_mul,Int.mul_one] at mid ⊢
  constructor <;> intro g <;> omega

theorem square (h : Tests w) (z : G) : w z = w unit * sq z := by
  have rot (x y : Int) : w ⟨-y,x⟩ = w ⟨x,y⟩ := h.2.2.1 ⟨x,y⟩
  have axis (x : Int) : w ⟨x,0⟩ = w unit * (x*x) := by
    simpa using extend w h 0 (by simp [h.1]) (by simp [unit]) x
  have vert (y : Int) : w ⟨0,y⟩ = w unit * (y*y) := by
    simpa using (rot y 0).trans (axis y)
  have diag : w ⟨1,1⟩ = w unit * (1+1*1) := by
    have f := scan w h 0 1
    have g := rot 1 1
    have e := vert 1
    simp only [Int.zero_add,Int.zero_sub,Int.mul_one,Int.mul_add] at f e ⊢
    omega
  have row (y : Int) : w ⟨1,y⟩ = w unit * (1+y*y) := by
    have f := (rot y (-1)).trans (extend w h (-1)
      (vert _) (by
        have a := rot 1 (-1)
        simp only [Int.neg_neg] at a
        rw [← a,diag,Int.neg_mul_neg]) y)
    simpa only [Int.neg_neg,Int.neg_mul_neg,Int.mul_one,Int.add_comm (y*y)] using f
  exact extend w h z.im (vert _) (row _) z.re

/-- A whole family passes the same buffer tests, even for arbitrary
second inputs. Isotropy is therefore an independent restriction. -/
def diagonal (a b : Int) (z : G) := a*(z.re*z.re) + b*(z.im*z.im)

theorem twoPort (a b : Int) (z v : G) :
    Buffered (2*(diagonal a b z + diagonal a b v))
      (diagonal a b (plus z v) + diagonal a b (minus z v)) := by
  apply (noLeak _ _).mpr
  simp only [diagonal,plus,minus,Int.sub_mul,Int.mul_sub,Int.add_mul,Int.mul_add]
  omega

theorem diagonalSweep (a b : Int) : Sweep (diagonal a b) :=
  ⟨2,1,by decide,(noLeak _ _).mpr (by simp [diagonal,unit,Int.two_mul]),
    fun z => by rw [Int.one_mul]; exact twoPort a b z unit⟩

theorem characterization :
    Tests w ↔ ∃ c : Int, 0 < c ∧ ∀ z, w z = c * sq z := by
  constructor
  · exact fun h => ⟨_,h.2.1,square w h⟩
  · rintro ⟨c,pos,h⟩
    have eq : w = diagonal c c := funext fun z => by rw [h]; simp [diagonal,sq,Int.mul_add]
    rw [eq]
    exact ⟨by simp [diagonal],by simpa [diagonal,unit] using pos,
      fun z => by simp [diagonal,turn,Int.neg_mul_neg,Int.add_comm], diagonalSweep c c⟩

def fourth (z : G) := sq z * sq z

theorem independent :
    (Sweep (diagonal 1 2) ∧ diagonal 1 2 (turn unit) ≠ diagonal 1 2 unit) ∧
    (fourth ⟨0,0⟩ = 0 ∧ fourth unit = 1 ∧ (∀ z, fourth (turn z) = fourth z) ∧
      ¬ Sweep fourth) := by
  have sym (z : G) : fourth (turn z) = fourth z := by simp [fourth,sq,turn,Int.neg_mul_neg,Int.add_comm]
  refine ⟨⟨diagonalSweep _ _,by decide⟩,rfl,rfl,sym,fun h => ?_⟩
  exact (by decide : fourth ⟨1+1,0⟩ + fourth ⟨1-1,0⟩ ≠
    fourth ⟨1,0⟩ + fourth ⟨1,0⟩ + (fourth unit + fourth unit))
    (scan fourth ⟨rfl,by decide,sym,h⟩ 1 0)

end UHM.BornChannel
