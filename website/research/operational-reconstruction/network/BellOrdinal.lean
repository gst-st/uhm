import BellLocal
import BellPorts
set_option autoImplicit false

/-! Two admissible counters on the same actions may report different
numbers. Preserving just weak order on words fixes their polarizations
up to one scale, hence every normalized signed pair correlation. -/
namespace OperationalNetwork.Bell.Ordinal
open WordResponse
variable {A : Type} {q r : List A → Int}
def Monotone (q r : List A → Int) := ∀ u v, q u ≤ q v → r u ≤ r v

variable (hq : Routing q) (hr : Routing r) (k : Monotone q r)

include k in
theorem undo {x u : List A} (e : Undo q x u) : Undo r x u := by
  intro l t
  exact Int.le_antisymm (k _ _ (Int.le_of_eq (e l t))) (k _ _ (Int.le_of_eq (e l t).symm))

private theorem times {f : List A → Int} (h : Routing f) (x z : List A) (n : Nat) :
    effect f (Drift.train x n) z = (n:Int) * effect f x z := by
  induction n with
  | zero => simp [Drift.train,effect,h.blank]
  | succ n ih => rw [Drift.train,h.experiment.left,ih,Int.natCast_succ,Int.add_mul,Int.one_mul]

include hq hr k
private theorem nonnegative (x y : List A) (eq : effect q x y = 0) :
    0 ≤ effect r x y := by
  let n := (r y).toNat + 1
  have h := times hq x y n
  rw [eq,Int.mul_zero] at h
  have base := hq.count y
  have higher := k (Drift.train x n) (Drift.train x n ++ y) (by unfold effect at h; omega)
  have t := times hr x y n
  apply Int.le_of_not_gt
  intro neg
  have le := Int.mul_le_mul_of_nonneg_left (show effect r x y ≤ -1 by omega)
    (Int.natCast_nonneg n)
  rw [← t,Int.mul_neg_one] at le
  unfold effect at le
  unfold n at *
  omega

theorem orthogonal (x y : List A) (eq : effect q x y = 0) : effect r x y = 0 := by
  obtain ⟨u,e,_⟩ := hq.port x
  have lo := nonnegative hq hr k _ _ eq
  have hi := nonnegative hq hr k u y (by rw [e.first hq.experiment.toPairLaw,eq,Int.neg_zero])
  rw [(undo k e).first hr.experiment.toPairLaw] at hi
  omega

private theorem joint (x : List A) (n : Int) : ∃ w,
    (∀ z, effect q w z = n * effect q x z) ∧ (∀ z, effect r w z = n * effect r x z) := by
  cases n with
  | ofNat n => exact ⟨Drift.train x n,fun z => times hq x z n,fun z => times hr x z n⟩
  | negSucc n =>
    obtain ⟨u,e,_⟩ := hq.port x
    refine ⟨Drift.train u (n+1),fun z => ?_,fun z => ?_⟩
    · rw [times hq,e.first hq.experiment.toPairLaw,Int.mul_neg,
        show Int.negSucc n = -((↑(n+1 : Nat)) : Int) from rfl,Int.neg_mul]
    rw [times hr,(undo k e).first hr.experiment.toPairLaw,Int.mul_neg,
      show Int.negSucc n = -((↑(n+1 : Nat)) : Int) from rfl,Int.neg_mul]

theorem row (x y : List A) :
    effect q x x * effect r x y = effect q x y * effect r x x := by
  obtain ⟨u,p,t⟩ := joint hq hr k y (effect q x x)
  obtain ⟨v,e,f⟩ := joint hq hr k x (-effect q x y)
  have z := orthogonal hq hr k (u ++ v) x (by
    rw [hq.experiment.left,p,e,hq.experiment.symm y x,Int.neg_mul,Int.mul_comm,
      Int.add_right_neg])
  rw [hr.experiment.left,t,f,hr.experiment.symm y x,Int.neg_mul,← Int.sub_eq_add_neg] at z
  exact Int.sub_eq_zero.mp z

theorem diagonal (x y : List A) :
    effect q x x * effect r y y = effect q y y * effect r x x := by
  by_cases zero : effect q x y = 0
  · have z := row hq hr k (x ++ y) x
    have v := orthogonal hq hr k x y zero
    rw [hq.experiment.left,hr.experiment.left,hq.experiment.left,hq.experiment.right,
      hq.experiment.right,hr.experiment.left,hr.experiment.right,hr.experiment.right,
      hq.experiment.symm y x,hr.experiment.symm y x,zero,v] at z
    simp only [Int.add_zero,Int.zero_add,Int.add_mul,Int.mul_add] at z
    exact (Int.add_left_cancel z).symm
  have u := row hq hr k x y
  have v := row hq hr k y x
  rw [hq.experiment.symm y x,hr.experiment.symm y x] at v
  apply Int.eq_of_mul_eq_mul_left zero
  rw [Int.mul_left_comm,← v,Int.mul_left_comm _ (effect q y y),u,Int.mul_left_comm (effect q y y)]

theorem proportional (z x y : List A) :
    effect q z z * effect r x y = effect r z z * effect q x y := by
  have u := diagonal hq hr k z (x ++ y)
  have v := diagonal hq hr k z x
  have w := diagonal hq hr k z y
  rw [hr.experiment.left,hr.experiment.right,hr.experiment.right,hr.experiment.symm y x,
      hq.experiment.left,hq.experiment.right,hq.experiment.right,hq.experiment.symm y x] at u
  simp only [Int.mul_add,Int.add_mul,Int.mul_comm] at u v w ⊢
  omega

def port (k : Monotone q r) (x : Port q) : Port r := ⟨x.up,x.down,undo k x.undo⟩

theorem correlation (x y : Port q) :
    let c := Port.events hq.toInventory x y
    let d := Port.events hr.toInventory (port k x) (port k y)
    c.cross * d.size = d.cross * c.size := by
  dsimp only
  rw [(Port.totals hq ..).1,(Port.totals hr ..).1,(Port.totals hq ..).2.2.1,
      (Port.totals hr ..).2.2.1]
  have u := row hq hr k x.up y.up
  have v := row hq hr k y.up x.up
  rw [hq.experiment.symm y.up x.up,hr.experiment.symm y.up x.up] at v
  simp only [Port.power,Port.mix,port,sq,Int.mul_add]
  simp only [Int.mul_assoc,Int.mul_left_comm,Int.mul_comm] at u v ⊢
  omega

#print axioms proportional
#print axioms correlation
end OperationalNetwork.Bell.Ordinal
