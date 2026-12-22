import Std

/-! The sign rule for two-term products on four binary grades is
inconsistent. We use two closed triangles of shifts. No determinant,
rank oracle, particular doubling rule or diagonal signs are inputs. -/
set_option autoImplicit false
namespace UHM.SignObstruction

abbrev Grade := BitVec 4
abbrev Table := Grade → Grade → Bool

/-- Opposite sign products on the diagonals. For each pair of rows
these are all rectangles whose two diagonals land in single grades. -/
def Rectangle (f : Table) (i j x : Grade) : Prop :=
  (f i (x ^^^ i) ^^ f j (x ^^^ i)) ≠ (f i (x ^^^ j) ^^ f j (x ^^^ j))

def Valid (f : Table) : Prop := ∀ i j x, i ≠ j → Rectangle f i j x

/-- A column sign changes both entries together. -/
def normalize (f : Table) : Table := fun i x => f i x ^^ f 0 x

private theorem column : ∀ a b c : Bool, ((a ^^ c) ^^ (b ^^ c)) = (a ^^ b) := by
  decide

theorem invariant (f : Table) (i j x : Grade) :
    Rectangle (normalize f) i j x ↔ Rectangle f i j x := by
  simp only [Rectangle, normalize, column]

theorem square {f : Table} (ok : Valid f) (i x : Grade) (hi : i ≠ 0) :
    normalize f i (x ^^^ i) ≠ normalize f i x := by
  have h := ok i 0 x hi
  have neutral : ∀ y : Grade, y ^^^ 0 = y := by decide
  simpa only [Rectangle, neutral, normalize] using h

private theorem exchange : ∀ a b c d u v : Bool,
    u ≠ a → v ≠ b → (u ^^ c) ≠ (d ^^ v) → (a ^^ c) ≠ (b ^^ d) := by
  decide

/-- Interchanging two distinct nonzero steps preserves the endpoint
and reverses the sign. -/
theorem swap {f : Table} (ok : Valid f) (i j x : Grade)
    (hi : i ≠ 0) (hj : j ≠ 0) (hij : i ≠ j) :
    (normalize f i x ^^ normalize f j (x ^^^ i)) ≠
    (normalize f j x ^^ normalize f i (x ^^^ j)) :=
  exchange _ _ _ _ _ _ (square ok i x hi) (square ok j x hj)
    ((invariant f i j x).mpr (ok i j x hij))

/-- Multiply the three signs in order, starting at x. -/
def triangle (m : Table) (x : Grade) : Bool :=
  m 1 x ^^ m 2 (x ^^^ 1) ^^ m 3 (x ^^^ 3)

private theorem odd : ∀ a b c u v w p q r : Bool,
    (a ^^ q) ≠ (p ^^ u) → (b ^^ r) ≠ (q ^^ v) → (c ^^ p) ≠ (r ^^ w) →
    (a ^^ b ^^ c) ≠ (u ^^ v ^^ w) := by
  decide

theorem flip {f : Table} (ok : Valid f) (x d : Grade)
    (hd : d ≠ 0) (h1 : 1 ≠ d) (h2 : 2 ≠ d) (h3 : 3 ≠ d) :
    triangle (normalize f) x ≠ triangle (normalize f) (x ^^^ d) := by
  have e1 := swap ok 1 d x (by decide) hd h1
  have e2 := swap ok 2 d (x ^^^ 1) (by decide) hd h2
  have e3 := swap ok 3 d (x ^^^ 3) (by decide) hd h3
  have t : ∀ a : Grade, (x ^^^ a) ^^^ d = (x ^^^ d) ^^^ a := by
    intro a
    rw [BitVec.xor_assoc, BitVec.xor_comm a d, ← BitVec.xor_assoc]
  rw [BitVec.xor_assoc, show (1 : Grade) ^^^ 2 = 3 from rfl, t] at e2
  rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero, t] at e3
  exact odd _ _ _ _ _ _ _ _ _ e1 e2 e3

private theorem oddCycle : ∀ a b c : Bool, a ≠ b → b ≠ c → c ≠ a → False := by
  decide

/-- Translating the first triangle round the second one reverses its
sign three times and returns to its starting point. -/
theorem impossible (f : Table) : ¬ Valid f := by
  intro ok
  exact oddCycle (triangle (normalize f) 0) (triangle (normalize f) 4)
    (triangle (normalize f) 12)
    (flip ok 0 4 (by decide) (by decide) (by decide) (by decide))
    (flip ok 4 8 (by decide) (by decide) (by decide) (by decide))
    (flip ok 12 12 (by decide) (by decide) (by decide) (by decide))

/-- Nine crossing rectangles and six boundary rectangles. The columns
used are the nine sums of a vertex of (0,1,3) and one of (0,4,12).
Alternating the chosen diagonal cancels the two intermediate signs in
each strip and leaves just the boundary with row zero. -/
def Fifteen (f : Table) : Prop :=
  Rectangle f 1 4 1 ∧ Rectangle f 1 8 4 ∧ Rectangle f 1 12 13 ∧
  Rectangle f 2 4 1 ∧ Rectangle f 2 8 7 ∧ Rectangle f 2 12 13 ∧
  Rectangle f 3 4 0 ∧ Rectangle f 3 8 7 ∧ Rectangle f 3 12 12 ∧
  Rectangle f 1 0 1 ∧ Rectangle f 2 0 1 ∧ Rectangle f 3 0 0 ∧
  Rectangle f 4 0 4 ∧ Rectangle f 8 0 4 ∧ Rectangle f 12 0 0

private theorem strip : ∀ {a b c d p q r s t u : Bool},
    (a ^^ p) ≠ (b ^^ s) → (b ^^ q) ≠ (c ^^ t) → (c ^^ r) ≠ (d ^^ u) →
    a ≠ d → ((p ^^ r) ^^ q) = ((s ^^ u) ^^ t) := by
  decide

private theorem boundary : ∀ {a b c d p q r s t u : Bool},
    ((a ^^ c) ^^ r) = (t ^^ q) → (u ^^ r) = (t ^^ s) →
    (u ^^ p) = ((b ^^ d) ^^ s) → a ≠ b → q ≠ p → c ≠ d → False := by
  decide

/-- The contradiction already occurs on this explicit list. -/
theorem impossibleFifteen (f : Table) : ¬ Fifteen f := by
  rintro ⟨h14, h18, h1c, h24, h28, h2c, h34, h38, h3c, h1, h2, h3, h4, h8, hc⟩
  have cross {i j x : Grade} (h : Rectangle f i j x) :=
    (invariant f i j x).mpr h
  have s1 := strip (cross h14) (cross h18) (cross h1c) h1
  have s2 := strip (cross h24) (cross h28) (cross h2c) h2
  have s3 := strip (cross h34) (cross h38) (cross h3c) h3
  exact boundary s1 s2 s3 h4 h8 hc

/-- A table on k bits. Values outside the register are immaterial. -/
def Register (k : Nat) (f : Nat → Nat → Bool) : Prop :=
  ∀ i j x, i < 2^k → j < 2^k → x < 2^k → i ≠ j →
    (f i (x ^^^ i) ^^ f j (x ^^^ i)) ≠ (f i (x ^^^ j) ^^ f j (x ^^^ j))

theorem registerBound {k : Nat} {f : Nat → Nat → Bool} (h : Register k f) :
    k ≤ 3 := by
  by_cases small : k ≤ 3
  · exact small
  have bound : 2^4 ≤ 2^k := Nat.pow_le_pow_right (by decide) (by omega)
  exfalso
  apply impossible (fun i x => f i.toNat x.toNat)
  intro i j x hij
  have ne : i.toNat ≠ j.toNat := fun e => hij (BitVec.eq_of_toNat_eq e)
  simp only [Rectangle, BitVec.toNat_xor]
  exact h _ _ _ (Nat.lt_of_lt_of_le i.isLt bound) (Nat.lt_of_lt_of_le j.isLt bound)
    (Nat.lt_of_lt_of_le x.isLt bound) ne

/-- A perfect radius-one code must cover all binary words exactly once.
A shared register must distinguish every error position and no error.
These are independent hypotheses. No linearity of the code is used. -/
theorem sharedRegister {k n m : Nat} {f : Nat → Nat → Bool} (h : Register k f)
    (capacity : n+1 ≤ 2^k) (cover : m*(n+1) = 2^n) (size : 2 < m) :
    k = 3 ∧ n = 7 ∧ m = 16 := by
  have hk := registerBound h
  have small : 2^k ≤ 2^3 := Nat.pow_le_pow_right (by decide) hk
  have hn : n ≤ 7 := by omega
  have both : n = 7 ∧ m = 16 := by
    match n with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 => simp_all <;> omega
    | _ + 8 => omega
  have hk' : k = 3 := by
    by_cases low : k ≤ 2
    · have lowBound : 2^k ≤ 2^2 := Nat.pow_le_pow_right (by decide) low
      omega
    · omega
  exact ⟨hk',both⟩

end UHM.SignObstruction
