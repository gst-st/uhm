import ActicaReturnBudget
import ActicaConcentration
set_option autoImplicit false

/-! Determine all rational comparisons of an extensive log-volume
difference without logarithm evaluation, floating-point bounds or a
choice of units. The one-bit reference is a two-state system.
Only the represented positive sizes are constrained. -/
namespace UHM.EntropyScale
open FibreCost Fluctuation ReturnBudget Concentration

structure Scale (D : Type) where
  read : Nat → D
  join : D → D → D
  le : D → D → Prop
  order : ∀ a b, 0 < a → 0 < b → (le (read a) (read b) ↔ a ≤ b)
  product : ∀ a b, 0 < a → 0 < b → join (read a) (read b) = read (a*b)

/-- A purely multiplicative representation witnesses consistency. -/
def size : Scale Nat := ⟨id,Nat.mul,Nat.le,fun _ _ _ _ => Iff.rfl,fun _ _ _ _ => rfl⟩

variable {D : Type} (s : Scale D) {a b : Nat}

def copies (a : Nat) : Nat → D
  | 0 => s.read 1
  | n+1 => s.join (copies a n) (s.read a)

theorem extensive (pos : 0 < a) (k : Nat) : copies s a k = s.read (a^k) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [copies,ih,s.product _ _ (Nat.pow_pos pos) pos,Nat.pow_succ]

/-- k copies of B are compared against k copies of A and l bits.
Taking k>0 tests whether the gain is at least l/k bits. -/
def Gain (a b k l : Nat) :=
  s.le (s.join (copies s 2 l) (copies s a k)) (copies s b k)

theorem compare (ha : 0 < a) (hb : 0 < b) (k l : Nat) :
    Gain s a b k l ↔ 2^l * a^k ≤ b^k := by
  have two : 0 < 2 := by decide
  rw [Gain,extensive s two,extensive s ha,extensive s hb,
      s.product _ _ (Nat.pow_pos two) (Nat.pow_pos ha),
      s.order _ _ (Nat.mul_pos (Nat.pow_pos two) (Nat.pow_pos ha)) (Nat.pow_pos hb)]

theorem unique {E : Type} (t : Scale E) (ha : 0 < a) (hb : 0 < b) (k l : Nat) :
    Gain s a b k l ↔ Gain t a b k l := by
  rw [compare s ha hb,compare t ha hb]

def bits (a b k : Nat) := (b^k / a^k).log2

/-- The gain lies between two adjacent multiples of 1/k. -/
theorem bracket (ha : 0 < a) (le : a ≤ b) (k : Nat) :
    Gain s a b k (bits a b k) ∧ ¬ Gain s a b k (bits a b k + 1) := by
  have hb := Nat.lt_of_lt_of_le ha le
  have p : 0 < a^k := Nat.pow_pos ha
  have h : 1 ≤ b^k / a^k := (Nat.le_div_iff_mul_le p).mpr
    (by rw [Nat.one_mul]; exact Nat.pow_le_pow_left le _)
  rw [compare s ha hb,compare s ha hb,← Nat.le_div_iff_mul_le p,← Nat.le_div_iff_mul_le p]
  exact ⟨Nat.log2_self_le (Nat.ne_of_gt h),Nat.not_le_of_gt Nat.lt_log2_self⟩

/-- Selection of a horizon gives a lower bound in this scale
provided the entire initial cell is tested and nonempty. -/
theorem windowGain {X : Type} {xs : List X} {p : Shuffle X} {q : X → Bool} {n : Nat}
    (once : xs.Nodup) (full : ∀ x, x ∈ xs) (ok : Window q p.run n)
    (start : 0 < volume xs q false) (pos : 0 < n) (k l : Nat) (threshold : 2^l ≤ n^k) :
    Gain s (volume xs q false) (volume xs q true) k l := by
  have ratio := bound once full ok
  have endPos := Nat.lt_of_lt_of_le (Nat.mul_pos start pos) ratio
  rw [compare s start endPos]
  apply Nat.le_trans _ (Nat.pow_le_pow_left ratio k)
  rw [Nat.mul_pow,Nat.mul_comm]
  exact Nat.mul_le_mul_left _ threshold

/-- For two equal-size cells with equal total mass across trials, the
entropy decreases as this integer product increases. The common
normalization and cell-size terms cancel exactly. -/
def weight (a b : Nat) := a^a * b^b

theorem signs :
    let a := faces 4 0 1 0 2 1
    let b := faces 4 1 0 2 0 1
    let c := exchange 4 0 1 0 2 1
    let d := exchange 4 1 0 2 0 1
    a.map List.sum = [5,3] ∧ b.map List.sum = [5,3] ∧
    c.map List.sum = [4,4] ∧ d.map List.sum = [7,1] ∧
    weight 4 4 < weight 5 3 ∧ weight 5 3 < weight 7 1 := by decide

end UHM.EntropyScale
