import Std
set_option autoImplicit false

/-! Shortest nonzero displacements of the integer response form.
The two signs attain the same minimum. The proof uses no finite
search box and no choice of a representative for a shortest vector. -/
namespace UHM.GeometryFloor

def energy (h x a b : Int) := 12*(x*x+a*a+b*b) - 16*x*(a+b) + 2*h*a*b

private def sq (t : Int) := t*t

private theorem positive (t : Int) : 0 ≤ sq t := by
  simpa only [sq,Int.pow_succ,Int.pow_zero,Int.one_mul] using Int.sq_nonneg t

private theorem gap (t n : Int) (pos : 0 ≤ n) (far : n ≤ t ∨ t ≤ -n) :
    n*n ≤ sq t := by
  rcases far with p|p
  · exact Int.mul_le_mul p p pos (Int.le_trans pos p)
  have q : n ≤ -t := by omega
  simpa only [sq,Int.neg_mul_neg] using Int.mul_le_mul q q pos (Int.le_trans pos q)

private theorem splitForm (h x a b : Int) :
    6 * energy h x a b =
      8 * sq (3*x-2*(a+b)) + (4+3*h)*sq (a+b) + (36-3*h)*sq (a-b) := by
  simp only [energy,sq,Int.mul_sub,Int.sub_mul,Int.mul_add,Int.add_mul,
    Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

/-- If the two right coordinates differ and their sum is nonzero,
the two last terms already contribute at least 40. A vanishing sum
forces a nonzero difference to have magnitude at least two. -/
private theorem diagonal (h x a b : Int) (lo : -1 ≤ h) (hi : h ≤ 1)
    (small : energy h x a b ≤ 4 + 2*h) : a = b := by
  have eq := splitForm h x a b
  have u := positive (3*x-2*(a+b))
  have p : 0 ≤ 4+3*h := by omega
  have q : 0 ≤ 36-3*h := by omega
  by_cases same : a = b
  · exact same
  by_cases z : a+b = 0
  · have low := Int.mul_le_mul_of_nonneg_left (gap (a-b) 2 (by decide) (by omega)) q
    have nn := Int.mul_nonneg p (positive (a+b))
    rw [show (2:Int)*2=4 by decide,Int.mul_comm (36-3*h) 4] at low
    omega
  have l := Int.mul_le_mul_of_nonneg_left (gap (a+b) 1 (by decide) (by omega)) p
  have r := Int.mul_le_mul_of_nonneg_left (gap (a-b) 1 (by decide) (by omega)) q
  simp only [Int.mul_one] at l r
  omega

private theorem along (h x a : Int) :
    3 * energy h x a a = 4 * sq (3*x-4*a) + (8+6*h)*sq a := by
  simp only [energy,sq,Int.mul_sub,Int.mul_add,Int.add_mul,
    Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

private theorem shortest (h x a b : Int) (lo : -1 ≤ h) (hi : h ≤ 1)
    (nonzero : x ≠ 0 ∨ a ≠ 0 ∨ b ≠ 0) (small : energy h x a b ≤ 4 + 2*h) :
    (x = 1 ∧ a = 1 ∧ b = 1) ∨ (x = -1 ∧ a = -1 ∧ b = -1) := by
  obtain rfl := diagonal h x a b lo hi small
  have eq := along h x a
  have p : 0 ≤ 8+6*h := by omega
  have u := positive (3*x-4*a)
  by_cases far : 2 ≤ a ∨ a ≤ -2
  · have low := Int.mul_le_mul_of_nonneg_left (gap a 2 (by decide) far) p
    rw [show (2:Int)*2=4 by decide,Int.mul_comm (8+6*h) 4] at low
    omega
  by_cases zero : a = 0
  · subst a
    have bound := gap x 1 (by decide) (by omega)
    simp only [sq,energy,Int.mul_zero,Int.add_zero,Int.sub_zero] at small bound
    omega
  have one := Int.mul_le_mul_of_nonneg_left (gap a 1 (by decide) (by omega)) p
  simp only [Int.mul_one] at one
  by_cases near : 2 ≤ 3*x-4*a ∨ 3*x-4*a ≤ -2
  · have bound := gap (3*x-4*a) 2 (by decide) near
    omega
  rcases (show a = 1 ∨ a = -1 by omega) with e|e
  · exact .inl ⟨by omega,e,e⟩
  exact .inr ⟨by omega,e,e⟩

theorem attains (h : Int) : energy h 1 1 1 = 4 + 2*h := by
  simp only [energy,Int.mul_one]
  omega

private theorem origin {x a b : Int} (e : ¬ (x ≠ 0 ∨ a ≠ 0 ∨ b ≠ 0)) :
    x = 0 ∧ a = 0 ∧ b = 0 :=
  ⟨Decidable.byContradiction (fun h => e (.inl h)),
   Decidable.byContradiction (fun h => e (.inr (.inl h))),
   Decidable.byContradiction (fun h => e (.inr (.inr h)))⟩

theorem equality (h x a b : Int) (lo : -1 ≤ h) (hi : h ≤ 1) :
    energy h x a b = 4 + 2*h ↔
      (x = 1 ∧ a = 1 ∧ b = 1) ∨ (x = -1 ∧ a = -1 ∧ b = -1) := by
  constructor
  · intro e
    apply shortest h x a b lo hi _ (Int.le_of_eq e)
    by_cases nz : x ≠ 0 ∨ a ≠ 0 ∨ b ≠ 0
    · exact nz
    obtain ⟨rfl,rfl,rfl⟩ := origin nz
    simp only [energy,Int.mul_zero,Int.add_zero,Int.sub_zero] at e
    omega
  rintro (⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩)
  · exact attains h
  simp only [energy,Int.mul_neg,Int.neg_mul,Int.neg_neg,Int.mul_one]
  omega

theorem minimum (h x a b : Int) (lo : -1 ≤ h) (hi : h ≤ 1)
    (nonzero : x ≠ 0 ∨ a ≠ 0 ∨ b ≠ 0) : 4 + 2*h ≤ energy h x a b := by
  by_cases small : energy h x a b ≤ 4 + 2*h
  · exact Int.le_of_eq ((equality h x a b lo hi).mpr (shortest h x a b lo hi nonzero small)).symm
  omega

theorem zero (h x a b : Int) (lo : -1 ≤ h) (hi : h ≤ 1) :
    energy h x a b = 0 ↔ x = 0 ∧ a = 0 ∧ b = 0 := by
  constructor
  · intro e
    by_cases nz : x ≠ 0 ∨ a ≠ 0 ∨ b ≠ 0
    · have low := minimum h x a b lo hi nz
      omega
    exact origin nz
  rintro ⟨rfl,rfl,rfl⟩
  simp [energy]

end UHM.GeometryFloor
