import TripleIntervalArithmetic
import TripleContraction

/-! From per-row enclosures to a unique zero. The two products R J and
J R have distinct jobs: one contracts the iteration and the other
excludes false fixed points. No determinant or inverse is postulated. -/
set_option autoImplicit false
namespace UHM.Triples.Contraction
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open UHM.Triples.Enclosure
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast
variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F]

/-- Sign-free row bounds allow each output coordinate its own secant. -/
def Rows (a : Vector Int 15) (x y : V F) (h : F) : Prop :=
  ∀ i : Fin 15, (unit : F)*(x i-y i) ≤ (a[i] : F)*h ∧
                (unit : F)*(y i-x i) ≤ (a[i] : F)*h

def correction (r f : V F → V F) (x : V F) : V F := fun i => x i - r (f x) i

structure Encloses (s : Summary) (c : Cube F) (f r j : V F → V F) : Prop where
  scale : (unit : F)*c.r = (radius : F)
  jZero : j (fun _ => 0) = (fun _ => 0)
  rZero : r (fun _ => 0) = (fun _ => 0)
  initial : Rows s.centreError (correction r f c.centre) c.centre 1
  secant : ∀ x y, Inside c x → Inside c y →
    Rows s.defect (correction r f x) (correction r f y) (c.d x y)
  reverse : ∀ z, Rows s.reverse z (j (r z)) (c.d z (fun _ => 0))

private theorem twice {a : Vector Int 15} {x y : V F} {h : F} {k : Int}
    (c : Cube F) (hh : 0 ≤ h) (rows : Rows a x y h)
    (small : a.all (fun n => 0 ≤ n && 2*n < k) = true) :
    (unit : F)*(c.d x y + c.d x y) ≤ (k : F)*h := by
  obtain ⟨i,hi⟩ := c.peak x y
  have le : (unit : F)*c.d x y ≤ (a[i] : F)*h := by
    rcases hi with eq|eq
    · rw [eq]; exact (rows i).1
    · rw [eq]; exact (rows i).2
  have small' := Vector.all_eq_true.mp small i i.isLt
  simp only [Bool.and_eq_true,decide_eq_true_eq] at small'
  have a' : 2 * a[i] < k := small'.2
  have pos : (0 : F) < ↑(k-(a[i]+a[i]) : Int) :=
    positive_int _ (by omega)
  rw [Ring.intCast_sub,Ring.intCast_add] at pos
  have cmp := nonneg_prod (Preorder.le_of_lt pos) hh
  rw [sub_mul,right_distrib,OrderedAdd.sub_nonneg_iff] at cmp
  rw [left_distrib]
  exact Std.IsPreorder.le_trans _ _ _ (OrderedAdd.add_le_add le le) cmp

theorem unique_zero {s : Summary} {c : Cube F} {f r j : V F → V F}
    (pass : s.pass = true) (hc : Compact c) (b : Encloses s c f r j) :
    ∃ x, Inside c x ∧ f x = (fun _ => 0) ∧
      ∀ y, Inside c y → f y = (fun _ => 0) → y = x := by
  simp only [Summary.pass,Bool.and_eq_true] at pass
  obtain ⟨⟨⟨⟨⟨_,init⟩,defect⟩,reverse⟩,_⟩,_⟩ := pass
  have up : (0 : F) < ↑unit := positive_int _ (by decide)
  have rp : (0 : F) < ↑radius := positive_int _ (by decide)
  have hr : 0 ≤ c.r := by
    apply cancel_order up
    rw [b.scale,mul_zero]; exact Preorder.le_of_lt rp
  have e := twice c (Preorder.le_of_lt OrderedRing.zero_lt_one) b.initial init
  rw [mul_one,← b.scale] at e
  have small : Small c (correction r f) := fun x y hx hy =>
    cancel_order up (twice c (c.nn x y) (b.secant x y hx hy) defect)
  obtain ⟨x,hx,fix,uniq⟩ := fixed hc hr (cancel_order up e) small
  have zero : r (f x) = (fun _ => 0) := by
    funext i
    have k := congrFun fix i
    change x i - r (f x) i = x i at k
    have a := sub_eq_iff.mp k
    apply (add_left_inj (x i)).mp
    rw [zero_add,add_comm _ (x i)]
    exact a.symm
  have q := cancel_order up (twice c (c.nn _ _) (b.reverse (f x)) reverse)
  rw [zero,b.jZero] at q
  have eq := c.sep _ _ (shrink q)
  refine ⟨x,hx,eq,?_⟩
  intro y hy fy
  apply uniq y hy
  funext i
  rw [correction,fy,b.rZero]
  simp only [sub_eq_add_neg,neg_zero,add_zero]

end UHM.Triples.Contraction
