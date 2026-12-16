import BellBalance
set_option autoImplicit false

/-! Separate normalization of the four settings cannot produce a
perfect CHSH pattern. A perfect pair already forces equal powers. -/
namespace OperationalNetwork.Bell.Port
variable {A : Type} {q : List A → Int} (h : Routing q)
include h

theorem edgeBound (x y : Port q) :
    let c := events h.toInventory x y
    let d := x.power - y.power
    c.cross*c.cross + 4*(d*d) ≤ c.size*c.size := by
  have k : x.mix y * x.mix y ≤ x.power * y.power := h.experiment.cauchy _ _
  dsimp only
  rw [(totals h x y).2.2.1,(totals h x y).1]
  simp only [Int.mul_add,Int.mul_sub,Int.mul_assoc,
    Int.mul_left_comm,Int.mul_comm] at k ⊢
  simp only [← Int.mul_assoc 4 4,← Int.mul_assoc 2 2]
  omega

theorem perfectPower (x y : Port q)
    (peak : let c := events h.toInventory x y
            c.cross = c.size ∨ c.cross = -c.size) : x.power = y.power := by
  have k := edgeBound h x y
  dsimp only at k peak
  have z := Int.sq_nonneg (x.power - y.power)
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at z
  have eq : (x.power - y.power)*(x.power - y.power) = 0 := by
    rcases peak with e|e <;> rw [e] at k
    · omega
    rw [Int.neg_mul_neg] at k
    omega
  have := Int.mul_eq_zero.mp eq
  omega

variable (a b : Bool → Port q)

theorem perfectFair (pos : 0 < (records h a b false false).size)
    (peak : ∀ i j, let c := records h a b i j
                   c.cross = c.size ∨ c.cross = -c.size) :
    Fair (records h a b) (records h a b false false).size := by
  have eq (i j) := perfectPower h (a i) (b j) (peak i j)
  refine ⟨pos,fun i j => ?_⟩
  unfold records
  rw [(totals h ..).1,(totals h ..).1,eq i false,eq false false,← eq false j,eq false false]

/-- Either overall sign and any location for the exceptional pair.
Each cross is compared with the size of its own record. -/
theorem excludesPerfect (pos : ∀ i j, 0 < (records h a b i j).size)
    (k l : Bool) (s : Int) (sign : s = 1 ∨ s = -1) :
    ¬ ∀ i j, let c := records h a b i j
             c.cross = (if i = k ∧ j = l then -s else s) * c.size := by
  intro peak
  have fair := perfectFair h a b (pos false false) (by
    intro i j
    dsimp only
    rw [peak]
    rcases sign with rfl|rfl <;> split <;> simp)
  let pick (t i : Bool) := if i then t else !t
  have pair (i j) : records h (a ∘ pick k) (b ∘ pick l) i j =
      records h a b (pick k i) (pick l j) := rfl
  have bound := excludesFour h (a ∘ pick k) (b ∘ pick l)
    ⟨fair.1,fun i j => fair.2 (pick k i) (pick l j)⟩
  have e : score (records h (a ∘ pick k) (b ∘ pick l)) =
      4*(s*(records h a b false false).size) := by
    simp [score,pair,peak,fair.2,pick,Int.neg_mul]
    omega
  rw [e] at bound
  rcases sign with rfl|rfl <;> simp [Int.mul_neg,Int.neg_mul] at bound

#print axioms edgeBound
#print axioms perfectPower
#print axioms perfectFair
#print axioms excludesPerfect
end OperationalNetwork.Bell.Port
