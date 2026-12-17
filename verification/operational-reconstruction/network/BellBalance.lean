import BellPorts
set_option autoImplicit false

/-! The experiment with equal raw totals can have mismatched ports.
A mismatch reduces the allowed score even if no cell can replay the
contrast. The diagonal experiment detects this without a mixed trial. -/
namespace OperationalNetwork.Bell.Port
open WordResponse
variable {A : Type} {q : List A → Int}

private theorem combine (x y a b k : Int) (p : x*x ≤ a*(b+b+2*k))
    (r : y*y ≤ a*(b+b-2*k)) :
    (4*x+4*y)*(4*x+4*y) + 8*(2*(a-b))*(2*(a-b)) ≤ 8*(2*(a+b))*(2*(a+b)) := by
  have z := Int.sq_nonneg (x-y)
  simp only [Int.pow_succ,Int.pow_zero,Int.sub_mul,Int.mul_add,Int.add_mul,
    Int.mul_sub,Int.mul_assoc,Int.mul_left_comm,Int.mul_comm] at p r z ⊢
  simp only [← Int.mul_assoc] at p r z ⊢
  omega

variable (h : Routing q) (a b : Bool → Port q) {D : Int}

include h
theorem unbalanced (fair : Fair (records h a b) D) :
    let T := score (records h a b)
    let offset := (events h.toInventory (a false) (a false)).size - D
    T*T + 8*offset*offset ≤ 8*D*D := by
  obtain ⟨p,e⟩ := split h a b fair
  let d := h.experiment
  have l := d.cauchy (a false).up ((b false).up ++ (b true).up)
  have r := d.cauchy (a true).up ((b false).up ++ (b true).down)
  have ea := p.left true
  have eb := p.right true
  rw [d.right,d.plus] at l
  rw [d.right, (b true).undo.last d.toPairLaw,← d.distance _ (b true).undo,
      separation,← Int.sub_eq_add_neg] at r
  unfold power at ea eb
  rw [eb] at l
  rw [ea,eb] at r
  have total : score (records h a b) =
      4*((a false).mix (b false) + (a false).mix (b true)) +
      4*((a true).mix (b false) - (a true).mix (b true)) := by
    simp only [score,records,(totals h _ _).2.2.1,Int.mul_add,Int.mul_sub]
  have gap : (events h.toInventory (a false) (a false)).size - D =
      2*((a false).power - (b false).power) := by
    rw [selfSize h,e]
    omega
  dsimp only
  rw [total,gap,e]
  exact combine _ _ _ _ _ l r

theorem limit (fair : Fair (records h a b) D) :
    score (records h a b)*score (records h a b) ≤ 8*D*D := by
  have k := unbalanced h a b fair
  dsimp only at k
  generalize (events h.toInventory (a false) (a false)).size - D = x at k
  have z := Int.sq_nonneg x
  rw [Int.mul_assoc 8 x x] at k
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at z
  omega

theorem excludesFour (fair : Fair (records h a b) D) :
    score (records h a b)*score (records h a b) < (4*D)*(4*D) := by
  have k := limit h a b fair
  have := Int.mul_pos fair.1 fair.1
  rw [Int.mul_assoc 4 D,Int.mul_left_comm D 4,← Int.mul_assoc 4 4]
  rw [Int.mul_assoc 8 D] at k
  omega

#print axioms unbalanced
#print axioms excludesFour
end OperationalNetwork.Bell.Port
