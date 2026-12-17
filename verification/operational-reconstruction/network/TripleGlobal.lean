import TripleLocalCertificate
import TripleSorted

/-! Compose exactly the same local polynomials with all 35 inclusions.
The linear certificates verify every input coordinate and the total
mass after removing and reinserting the fifth gap. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Poly

def Poly.P.replace (s : Vec P) : P → P
  | .scalar n => .scalar n
  | .var i => s i
  | .sum p q => p.replace s + q.replace s
  | .prod p q => p.replace s * q.replace s

namespace Reconstruction

def site : Fin 7 → P
  | 0 => .var .a | 1 => .var .b | 2 => .var .c | 3 => .var .d
  | 4 => .var .e | 5 => .var .f | 6 => .var .g

def sumP {n : Nat} (zero : P) (f : Fin n → P) :=
  Fin.foldr n (fun i v => f i + v) zero

def nil1 := 0 * P.var .a
def nil3 := nil1 * P.var .a * P.var .a

def row (i : Fin 7) : P := populations P.var i

def totalMass := sumP nil1 row

def gap (l r : Nat) : P := sumP nil1 fun j : Fin 7 =>
  if l ≤ j.val ∧ j.val < r ∧ j.val ≠ 4 then site j else nil1

def outside (q : Blind.Quad) := sumP nil1 fun j : Fin 7 =>
  if j = q.1 ∨ j = q.2.1 ∨ j = q.2.2.1 ∨ j = q.2.2.2 then nil1 else gap j.val 7

def embedding (l : Fin 35) : Vec P :=
  let q := quartet l
  vec (gap q.1.val q.2.1.val) (gap q.2.1.val q.2.2.1.val)
    (gap q.2.2.1.val q.2.2.2.val) (gap q.2.2.2.val 7)
    (site 4) (outside q) nil1

def kind (l : Fin 35) :=
  let q := quartet l
  if q.2.2.2.val < 5 then 3 else if q.2.2.1.val < 5 then 2 else 1

open LocalCertificate

def upper (l : Fin 35) := (major (kind l)).1.replace (embedding l)
def lower (l : Fin 35) := (major (kind l)).2.replace (embedding l)

def cubicL := 168*totalMass*totalMass*totalMass + 7 * sumP nil3 lower
def cubicR := 716*site 6*totalMass*totalMass + 7 * sumP nil3 upper

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 4000 in
theorem floor_certificate : check globalKey 3 (4^6) cubicL cubicR = true := by
  decide +kernel

def linearKey := vec 0 1 2 4 8 16 32
def same (p q : P) : Bool :=
  check linearKey 1 33 p q && check linearKey 1 33 q p

def layout (l : Fin 35) : Bool :=
  let q := quartet l
  let j := kind l
  let s := embedding l
  same ((a j).replace s) (row q.1) &&
  same ((b j).replace s) (row q.2.1) &&
  same ((c j).replace s) (row q.2.2.1) &&
  same ((d j).replace s) (row q.2.2.2) &&
  same (t.replace s) totalMass

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 4000 in
theorem layout_checked : ∀ l : Fin 35, layout l = true := by decide +kernel

variable {F : Type} [Field F]
open Semiring
attribute [local instance] Semiring.natCast

theorem eval_replace (v : Vec F) (s : Vec P) (p : P) :
    (p.replace s).eval v = p.eval (fun i => (s i).eval v) := by
  induction p with
  | scalar | var => rfl
  | sum p q ih jh => rw [P.replace,eval_add,ih,jh]; rfl
  | prod p q ih jh => rw [P.replace,eval_mul,ih,jh]; rfl

theorem eval_sumP (v : Vec F) {z : P} (h : z.eval v = 0) {n : Nat} (f : Fin n → P) :
    (sumP z f).eval v = total (fun i => (f i).eval v) := by
  induction n with
  | zero => exact h
  | succ n ih =>
    rw [step]
    unfold sumP
    rw [Fin.foldr_succ,eval_add]
    exact congrArg ((f 0).eval v + ·) (ih (fun i => f i.succ))

theorem nil1_zero (v : Vec F) : nil1.eval v = 0 := by
  rw [nil1,eval_mul,eval_num v 0,zero_mul]

theorem nil3_zero (v : Vec F) : nil3.eval v = 0 := by
  rw [nil3,eval_mul,eval_mul,nil1_zero,zero_mul,zero_mul]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

theorem eval_nn (v : Vec F) (hv : ∀ i, 0 ≤ v i) (p : P) : 0 ≤ p.eval v := by
  induction p with
  | scalar n =>
    rw [P.eval]
    cases n with
    | zero => rw [Semiring.natCast_zero]; exact Std.IsPreorder.le_refl _
    | succ _ => exact Preorder.le_of_lt (OrderedRing.pos_natCast_of_pos _ (Nat.succ_pos _))
  | var i => exact hv i
  | sum p q ih jh =>
    rw [P.eval]
    simpa only [add_zero] using OrderedAdd.add_le_add ih jh
  | prod p q ih jh => rw [P.eval]; exact nonneg_prod ih jh

theorem eval_same (v : Vec F) (hv : ∀ i, 0 ≤ v i) {p q : P} (h : same p q = true) :
    p.eval v = q.eval v := by
  have inj : Faithful linearKey 1 := faithful 2 (by decide)
  obtain ⟨le,ge⟩ := Bool.and_eq_true _ _ |>.mp h
  exact Std.IsPartialOrder.le_antisymm _ _ (sound inj ge v hv) (sound inj le v hv)

end Reconstruction
end UHM.Triples
