import ActicaBornSource
set_option autoImplicit false

/-! Compare actual counts and normalized intensities at changing
resolutions. Even if the return time grows faster than the window,
they have the same separated rational cuts. This uses no sampling
distribution, completion of a cycle or convergence of the controls. -/
namespace UHM.BornLimit
open BornSource BornChannel BornTransfer OperationalNetwork.SevenReadout

/-- For q positive this is the strict lower cut at p/q, with a
uniformly positive eventual margin. No pointwise equality test. -/
def Above (x d : Nat → Int) (p q : Int) :=
  ∃ k : Int, 0 < k ∧ ∃ m : Nat, ∀ n ≥ m,
    d n ≤ k * (q * x n - p * d n)

private theorem compare (x d y t p q k e : Int) (hd : 0 < d) (ht : 0 < t)
    (hq : 0 ≤ q) (hk : 0 < k) (sm : (k+k)*q*e ≤ d*t)
    (err : x*t ≤ y*d + e) (above : d ≤ k*(q*x-p*d)) :
    t ≤ (k+k)*(q*y-p*t) := by
  have h := Int.mul_le_mul_of_nonneg_right above (Int.le_of_lt ht)
  have j := Int.mul_le_mul_of_nonneg_left err
    (Int.mul_nonneg (show 0 ≤ k+k by omega) hq)
  apply Int.le_of_mul_le_mul_left _ hd
  simp only [Int.mul_sub,Int.mul_add,Int.mul_comm,Int.mul_left_comm] at h j sm ⊢
  omega

theorem sameCut (H B Q : Nat → Int) (p q : Int) (hq : 0 ≤ q)
    (pos : ∀ n, 0 < Q n)
    (err : ∀ n : Nat, -(Q n) < H n * Q n - (n : Int)*B n ∧
      H n * Q n - (n : Int)*B n < Q n) :
    Above H (fun n => n) p q ↔ Above B Q p q := by
  constructor
  · rintro ⟨k,hk,m,cert⟩
    refine ⟨k+k,by omega,m+1+((k+k)*q).toNat,fun n hn => ?_⟩
    have f := err n
    rw [Int.mul_comm (n : Int)] at f
    exact compare (H n) (n : Int) (B n) (Q n) p q k (Q n) (by omega) (pos n) hq hk
      (Int.mul_le_mul_of_nonneg_right (by omega) (Int.le_of_lt (pos n)))
      (by omega) (cert n (by omega))
  · rintro ⟨k,hk,m,cert⟩
    refine ⟨k+k,by omega,m+1+((k+k)*q).toNat,fun n hn => ?_⟩
    have f := err n
    rw [Int.mul_comm (n : Int)] at f
    refine compare (B n) (Q n) (H n) (n : Int) p q k (Q n) (pos n)
      (by omega) hq hk ?_ (by omega) (cert n (by omega))
    rw [Int.mul_comm (Q n)]
    exact Int.mul_le_mul_of_nonneg_right (by omega) (Int.le_of_lt (pos n))

variable (a b phase : Nat → Nat) (w : Nat → G → Int) (z : Nat → Bool → G)

def reports (n : Nat) := count (drum (a n) (b n)) (phase n) n true
def norm (n : Nat) := sq (z n false) + sq (z n true)

/-- Arbitrary changes of gain, grid, starting phase and period.
Only the independent meter calibration and delivery to the ports enter.
The result compares the lower cuts. Applying sameCut to the negatives
compares upper cuts as well. -/
theorem resolution (test : ∀ n, Tests (w n)) (pos : ∀ n, 0 < a n + b n)
    (left : ∀ n, (a n : Int) = w n (z n false))
    (right : ∀ n, (b n : Int) = w n (z n true))
    (p q : Int) (hq : 0 < q) :
    Above (reports a b phase) (fun n => n) p q ↔
    Above (fun n => sq (z n true)) (norm z) p q := by
  have sum (n : Nat) : ((a n + b n : Nat) : Int) = w n unit * norm z n := by
    rw [Int.natCast_add,left,right,square _ (test n) (z n false),
      square _ (test n) (z n true),← Int.mul_add]
    rfl
  apply sameCut _ _ _ _ _ (Int.le_of_lt hq)
  · intro n
    apply Int.lt_of_mul_lt_mul_left _ (Int.le_of_lt (test n).2.1)
    rw [← sum,Int.mul_zero]
    have := pos n
    omega
  · intro n
    have h := errorBound (a n) (b n) (pos n) (phase n) n
    dsimp only at h
    rw [sum,right,square _ (test n) (z n true),Int.mul_left_comm (n : Int),
      Int.mul_left_comm (count _ _ _ _),← Int.mul_sub,← Int.mul_neg] at h
    exact ⟨Int.lt_of_mul_lt_mul_left h.1 (Int.le_of_lt (test n).2.1),
      Int.lt_of_mul_lt_mul_left h.2 (Int.le_of_lt (test n).2.1)⟩

end UHM.BornLimit
