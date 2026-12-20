import ActicaLawInterval
import LawEmergence
set_option autoImplicit false

/-! One and the same origin throughout a computation. No independent
rounding hypothesis at a branch. The error depends on depth, not size. -/
namespace UHM.LawDepth
open UHM.LawScale UHM.LawInterval

def diag (f : Table) : Dynamics Int := ⟨f,fun x => f x x⟩
def raw (p : Int → Int) (r : Bool) (b : Nat) : Table := fun i j => block p r i j b
def ideal (b : Nat) (k : Int) : Table := fun i j => clip (i+k*b) j b

variable {I : Type} {b : Nat} {k c : Int} {F H : Table}

def depth : Term I → Nat
  | .input _ => 0
  | .apply a x => max (depth a) (depth x) + 1
  | .renew x => depth x + 1

theorem commute (q : Int → Int) (h : ∀ i j, q (F i j) = H (q i) (q j))
    (v : I → Int) (t : Term I) :
    q (eval (diag F) v t) = eval (diag H) (q ∘ v) t := by
  induction t with
  | input => rfl
  | apply a x ha hx =>
    simp only [diag] at ha hx
    simp only [eval,diag,h,ha,hx]
  | renew x hx =>
    simp only [diag] at hx
    simp only [eval,diag,h,hx]

theorem projects (hb : 0 < b) (s i j : Int) :
    bin b s (ideal b k i j) = gate (offset k) (bin b s i) (bin b s j) := by
  unfold ideal clip
  rw [bin_clip hb,bin_add hb]
  rfl

private theorem combine {a x i j u : Int}
    (step : dist (F a x) (ideal b k a x) ≤ c)
    (l : dist a i ≤ u) (r : dist x j ≤ u) :
    dist (F a x) (ideal b k i j) ≤ u+c := by
  unfold dist at *
  unfold ideal clip at *
  omega

theorem accumulate (hc : 0 ≤ c) (one : ∀ i j, dist (F i j) (ideal b k i j) ≤ c)
    (v : I → Int) (t : Term I) :
    dist (eval (diag F) v t) (eval (diag (ideal b k)) v t) ≤ (depth t : Int)*c := by
  induction t with
  | input => rw [eval,eval,depth,Int.natCast_zero,Int.zero_mul]; unfold dist; omega
  | apply a x ha hx =>
    rw [depth,Int.natCast_succ,Int.add_mul,Int.one_mul]
    exact combine (one _ _)
      (Int.le_trans ha (Int.mul_le_mul_of_nonneg_right (by omega) hc))
      (Int.le_trans hx (Int.mul_le_mul_of_nonneg_right (by omega) hc))
  | renew x hx =>
    rw [depth,Int.natCast_succ,Int.add_mul,Int.one_mul]
    exact combine (one _ _) hx hx

def error (F H : Table) (b : Nat) (v : I → Int) (t : Term I) (a : Int) :=
  sumPhase (fun s => dist (bin b s (eval (diag F) v t))
    (eval (diag H) (bin b s ∘ v) t)) a b

theorem identity (hb : 0 < b) (v : I → Int) (t : Term I) (a : Int) :
    error F (gate (offset k)) b v t a =
    dist (eval (diag F) v t) (eval (diag (ideal b k)) v t) := by
  rw [← divided hb a]
  unfold error
  congr 1
  funext s
  rw [commute (bin b s) (projects hb s (k := k))]

/-- A single block bound controls even trees with repeated inputs and
nested self-application. -/
theorem depth_bound {p : Int → Int} {r : Bool} (hb : 0 < b) (hc : 0 ≤ c)
    (one : ∀ i j, loss p r (gate (offset k)) b i j 0 ≤ c)
    (v : I → Int) (t : Term I) (a : Int) :
    error (raw p r b) (gate (offset k)) b v t a ≤ (depth t : Int)*c := by
  rw [identity hb]
  apply accumulate hc
  intro i j
  have e := one i j
  rw [loss_offset hb] at e
  exact e

/-- A fixed microscopic rule supplies an exact worst case. Each level
reads two adjacent translates of the preceding computation. -/
def staircase (i : Int) : Nat → Term Int
  | 0 => .input i
  | n+1 => .apply (staircase i n) (staircase (i+1) n)

theorem height (n : Nat) (i : Int) : depth (staircase i n) = n := by
  induction n generalizing i with
  | zero => rfl
  | succ n ih => simp [staircase,depth,ih]

private theorem climb (u : Int) (step : ∀ i, F i (i+1) = i+u) (n : Nat) (i : Int) :
    eval (diag F) id (staircase i n) = i + (n:Int)*u := by
  induction n generalizing i with
  | zero => simp [eval,staircase]
  | succ n ih =>
    rw [staircase,eval,ih,ih]
    rw [show i+1+↑n*u=i+↑n*u+1 by omega,Int.natCast_succ,Int.add_mul,Int.one_mul]
    exact (step _).trans (by omega)

theorem sharp (hb : 0 < b) :
    (∀ i j a, loss (offset 2) true (gate (offset 1)) b i j a ≤ 1) ∧
    ∀ n i a, error (raw (offset 2) true b) (gate (offset 1)) b id (staircase i n) a = n := by
  have form (i j : Int) : raw (offset 2) true b i j = clip (i+b+1) j b := by
    unfold raw clip
    cases b with
    | zero => omega
    | succ n =>
      rw [clipped]
      simp only [true_and, show (0:Int) < 2 by decide,↓reduceIte]
      omega
  constructor
  · intro i j a
    rw [loss_offset hb,Int.one_mul]
    change dist (raw (offset 2) true b i j) _ ≤ _
    rw [form]
    unfold dist clip
    omega
  intro n i a
  rw [identity hb,climb (F := raw (offset 2) true b) (b+1) (by
    intro x
    rw [form]; unfold clip; omega),climb (F := ideal b 1) b (by
    intro x
    unfold ideal clip; rw [Int.one_mul]; omega)]
  unfold dist
  rw [Int.mul_add,Int.mul_one]
  omega

end UHM.LawDepth
