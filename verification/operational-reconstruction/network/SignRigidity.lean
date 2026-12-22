import Std

/-! On three binary grades the normalized rectangle signs form a single
orbit of basis sign changes. The proof integrates the difference of two
tables one bit at a time. -/
set_option autoImplicit false
namespace UHM.SignRigidity

abbrev Grade := BitVec 3
abbrev Table := Grade → Grade → Bool

def Rectangle (f : Table) (i j x : Grade) : Prop :=
  (f i (x ^^^ i) ^^ f j (x ^^^ i)) ≠ (f i (x ^^^ j) ^^ f j (x ^^^ j))

def Valid (f : Table) : Prop :=
  (∀ x, f 0 x = false) ∧ (∀ i, f i 0 = false) ∧
  ∀ i j x, i ≠ j → Rectangle f i j x

def gauge (p : Grade → Bool) : Table :=
  fun i x => p i ^^ p x ^^ p (i ^^^ x)

def difference (f g : Table) : Table := fun i x => f i x ^^ g i x

/-- Traversing an edge twice cancels. The two orders around a square
give equal parity. -/
structure Flat (d : Table) : Prop where
  start : ∀ i, d i 0 = false
  twice : ∀ i x, d i (x ^^^ i) = d i x
  square : ∀ i j x, (d i x ^^ d j (x ^^^ i)) = (d j x ^^ d i (x ^^^ j))

private theorem bitZero : ∀ x : Grade, x ^^^ 0 = x := by decide
private theorem zeroBit : ∀ x : Grade, 0 ^^^ x = x := by decide

private theorem cancel : ∀ {a b c d e f g h : Bool},
    (a ^^ b) ≠ (c ^^ d) → (e ^^ f) ≠ (g ^^ h) →
    ((a ^^ e) ^^ (b ^^ f)) = ((c ^^ g) ^^ (d ^^ h)) := by decide

theorem difference_flat {f g : Table} (hf : Valid f) (hg : Valid g) :
    Flat (difference f g) := by
  let d := difference f g
  have face (i j x : Grade) :
      (d i (x ^^^ i) ^^ d j (x ^^^ i)) = (d i (x ^^^ j) ^^ d j (x ^^^ j)) := by
    by_cases hij : i = j
    · rw [hij]
    exact cancel (hf.2.2 i j x hij) (hg.2.2 i j x hij)
  have twice (i x : Grade) : d i (x ^^^ i) = d i x := by
    have z (y : Grade) : d 0 y = false := by
      simp only [d, difference, hf.1, hg.1, Bool.false_xor]
    simpa only [z, Bool.xor_false, bitZero] using face i 0 x
  refine ⟨fun i => ?_, twice, fun i j x => ?_⟩
  · simp only [difference, hf.2.1, hg.2.1, Bool.false_xor]
  · have h := face i j x
    rw [twice, twice j, Bool.xor_comm (d i (x ^^^ j))] at h
    exact h

private theorem path : ∀ a b c d e f : Bool,
    ((a ^^ c ^^ d) ^^ (b ^^ d ^^ f)) = ((b ^^ c ^^ e) ^^ (a ^^ e ^^ f)) := by
  decide

private theorem gauge_flat (p : Grade → Bool) (hp : p 0 = false) : Flat (gauge p) := by
  constructor
  · intro i
    simp only [gauge, hp, bitZero, Bool.xor_false, Bool.xor_self]
  · intro i x
    simp only [gauge, BitVec.xor_comm x i]
    rw [show i ^^^ (i ^^^ x) = x by rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor]]
    exact Bool.xor_right_comm _ _ _
  · intro i j x
    have e : j ^^^ (x ^^^ i) = i ^^^ (x ^^^ j) := by ac_rfl
    simp only [gauge, e]
    rw [BitVec.xor_comm i x, BitVec.xor_comm j x]
    exact path _ _ _ _ _ _

private theorem Flat.add {d e : Table} (hd : Flat d) (he : Flat e) :
    Flat (difference d e) := by
  constructor
  · intro i
    simp only [difference, hd.start, he.start, Bool.false_xor]
  · intro i x
    simp only [difference, hd.twice, he.twice]
  · intro i j x
    have join : ∀ {a b c d e f g h : Bool},
        (a ^^ b) = (c ^^ d) → (e ^^ f) = (g ^^ h) →
        ((a ^^ e) ^^ (b ^^ f)) = ((c ^^ g) ^^ (d ^^ h)) := by decide
    exact join (hd.square i j x) (he.square i j x)

private def Blank (d : Table) (b : Grade) : Prop := ∀ x, d b x = false

private theorem Flat.along {d : Table} (h : Flat d) {b : Grade} (hb : Blank d b)
    (i x : Grade) : d i (x ^^^ b) = d i x := by
  simpa only [hb x, hb (x ^^^ i), Bool.xor_false, Bool.false_xor] using (h.square i b x).symm

/-- Change the signs on the half of the cube where the selected bit is set. -/
private def half (d : Table) (b : Grade) (n : Nat) (x : Grade) : Bool :=
  x.getLsbD n && d b x

private theorem half_zero {d : Table} (b : Grade) (n : Nat) :
    half d b n 0 = false := by simp [half]

private theorem clear {d : Table} (h : Flat d) (b : Grade) (n : Nat)
    (flip : ∀ x : Grade, (x ^^^ b).getLsbD n = !(x.getLsbD n)) :
    Blank (difference d (gauge (half d b n))) b := by
  intro x
  have diag : d b b = false := by
    simpa only [zeroBit, h.start] using h.twice b 0
  simp only [difference, gauge, half, diag, BitVec.xor_comm b x, h.twice, flip, Bool.and_false]
  cases x.getLsbD n <;> cases d b x <;> rfl

private theorem keep {d : Table} (h : Flat d) {i : Grade} (hi : Blank d i)
    (b : Grade) (n : Nat) (same : ∀ x : Grade, (x ^^^ i).getLsbD n = x.getLsbD n) :
    Blank (difference d (gauge (half d b n))) i := by
  intro x
  have z : d b i = false := by
    simpa only [zeroBit, h.start] using h.along hi b 0
  simp [difference, gauge, half, hi x, z, BitVec.xor_comm i x, h.along hi, same]

private theorem vanish {d : Table} (h : Flat d)
    (a : Blank d 1) (b : Blank d 2) (c : Blank d 4) (i x : Grade) : d i x = false := by
  have all : ∀ y : Grade, y = 0 ∨ y = 1 ∨ y = 2 ∨ y = 3 ∨
      y = 4 ∨ y = 5 ∨ y = 6 ∨ y = 7 := by decide
  have z := h.start i
  have two := (h.along b i 0).trans z
  have four := (h.along c i 0).trans z
  have six := (h.along b i 4).trans four
  rcases all x with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact z
  · exact (h.along a i 0).trans z
  · exact two
  · exact (h.along a i 2).trans two
  · exact four
  · exact (h.along a i 4).trans four
  · exact six
  · exact (h.along a i 6).trans six

private theorem combine : ∀ {d a b c : Bool},
    (d ^^ a ^^ b ^^ c) = false → d = (a ^^ b ^^ c) := by decide

private theorem gauge_sum (p q : Grade → Bool) (i x : Grade) :
    (gauge p i x ^^ gauge q i x) = gauge (fun y => p y ^^ q y) i x := by
  have shuffle : ∀ a b c d e f : Bool,
      ((a ^^ b ^^ c) ^^ (d ^^ e ^^ f)) = ((a ^^ d) ^^ (b ^^ e) ^^ (c ^^ f)) := by decide
  exact shuffle _ _ _ _ _ _

private theorem half_diag {d : Table} (h : Flat d) (b : Grade) (n : Nat) :
    half d b n b = false := by
  have e : d b b = false := by
    simpa only [zeroBit, h.start] using h.twice b 0
  simp only [half, e, Bool.and_false]

theorem integrate_basis {d : Table} (h : Flat d) :
    ∃ p : Grade → Bool, p 0 = false ∧ p 1 = false ∧ p 2 = false ∧ p 4 = false ∧
      ∀ i x, d i x = gauge p i x := by
  let p := half d 1 0
  have zp : p 0 = false := half_zero 1 0
  have h1 := h.add (gauge_flat p zp)
  have a := clear h 1 0 (by decide)
  let q := half (difference d (gauge p)) 2 1
  have zq : q 0 = false := half_zero 2 1
  have h2 := h1.add (gauge_flat q zq)
  have a' := keep h1 a 2 1 (by decide)
  have b := clear h1 2 1 (by decide)
  let r := half (difference (difference d (gauge p)) (gauge q)) 4 2
  have zr : r 0 = false := half_zero 4 2
  have h3 := h2.add (gauge_flat r zr)
  have a'' := keep h2 a' 4 2 (by decide)
  have b' := keep h2 b 4 2 (by decide)
  have c := clear h2 4 2 (by decide)
  refine ⟨fun x => p x ^^ q x ^^ r x, by simp only [zp, zq, zr, Bool.false_xor], ?_, ?_, ?_, ?_⟩
  · have e : p 1 = false := half_diag h 1 0
    dsimp only
    rw [e]
    rfl
  · have e : q 2 = false := half_diag h1 2 1
    dsimp only
    rw [e]
    rfl
  · have e : r 4 = false := half_diag h2 4 2
    dsimp only
    rw [e]
    rfl
  intro i x
  calc
    d i x = (gauge p i x ^^ gauge q i x ^^ gauge r i x) :=
      combine (vanish h3 a'' b' c i x)
    _ = _ := by rw [gauge_sum, gauge_sum]

theorem integrate {d : Table} (h : Flat d) :
    ∃ p : Grade → Bool, p 0 = false ∧ ∀ i x, d i x = gauge p i x := by
  obtain ⟨p, hp, _, _, _, he⟩ := integrate_basis h
  exact ⟨p, hp, he⟩

/-- All normalized tables passing the tests differ by a basis rephasing. -/
theorem rigidity {f g : Table} (hf : Valid f) (hg : Valid g) :
    ∃ p : Grade → Bool, p 0 = false ∧ ∀ i x,
      (f i x ^^ g i x) = (p i ^^ p x ^^ p (i ^^^ x)) :=
  integrate (difference_flat hf hg)

/-- Rephasing preserves every rectangle. Both products acquire the
same additional parity. -/
theorem rephase {f : Table} (hf : Valid f) (p : Grade → Bool) (hp : p 0 = false) :
    Valid (difference f (gauge p)) := by
  have h := gauge_flat p hp
  refine ⟨fun x => ?_, fun i => ?_, fun i j x hij => ?_⟩
  · simp only [difference, gauge, hf.1, hp, zeroBit, Bool.false_xor, Bool.xor_self]
  · simp only [difference, hf.2.1, h.start, Bool.false_xor]
  · have face :
        (gauge p i (x ^^^ i) ^^ gauge p j (x ^^^ i)) =
        (gauge p i (x ^^^ j) ^^ gauge p j (x ^^^ j)) := by
      rw [h.twice i, h.twice j, Bool.xor_comm (gauge p i (x ^^^ j))]
      exact h.square i j x
    have add : ∀ {a b c d r s t u : Bool},
        (a ^^ b) ≠ (c ^^ d) → (r ^^ s) = (t ^^ u) →
        ((a ^^ r) ^^ (b ^^ s)) ≠ ((c ^^ t) ^^ (d ^^ u)) := by decide
    exact add (hf.2.2 i j x hij) face

/-- Oriented triples 123, 145, 176, 246, 257, 347, 365 in binary labels.
Bit x of row i records a minus sign at (i,x). -/
def exampleTable (i x : Grade) : Bool :=
  let row : BitVec 8 := match i.toNat with
    | 0 => 0
    | 1 => 106
    | 2 => 198
    | 3 => 172
    | 4 => 30
    | 5 => 116
    | 6 => 216
    | _ => 178
  row.getLsbD x.toNat

theorem example_valid : Valid exampleTable := by
  unfold Valid Rectangle
  decide

theorem classification (f : Table) :
    Valid f ↔ ∃ p : Grade → Bool, p 0 = false ∧
      ∀ i x, f i x = (exampleTable i x ^^ gauge p i x) := by
  constructor
  · intro hf
    obtain ⟨p, hp, h⟩ := rigidity hf example_valid
    refine ⟨p, hp, fun i x => ?_⟩
    have solve : ∀ {a b c : Bool}, (a ^^ b) = c → a = (b ^^ c) := by decide
    exact solve (h i x)
  · rintro ⟨p, hp, h⟩
    have e : f = difference exampleTable (gauge p) := by
      funext i x
      exact h i x
    rw [e]
    exact rephase example_valid p hp

/-- Fixing the three basis signs leaves exactly four independent bits. -/
abbrev Parameters := Bool × Bool × Bool × Bool

def calibration (t : Parameters) (i : Grade) : Bool :=
  match i.toNat with
  | 3 => t.1
  | 5 => t.2.1
  | 6 => t.2.2.1
  | 7 => t.2.2.2
  | _ => false

def encode (t : Parameters) : Table := difference exampleTable (gauge (calibration t))

def decode (f : Table) : Parameters :=
  let d := difference f exampleTable
  (d 1 2, d 1 4, d 2 4, d 1 6 ^^ d 2 4)

theorem encode_valid (t : Parameters) : Valid (encode t) :=
  rephase example_valid _ rfl

theorem decode_encode (t : Parameters) : decode (encode t) = t := by
  rcases t with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

theorem encode_decode {f : Table} (hf : Valid f) : encode (decode f) = f := by
  obtain ⟨p, z, a, b, c, e⟩ := integrate_basis (difference_flat hf example_valid)
  have t : decode f = (p 3, p 5, p 6, p 7) := by
    unfold decode
    dsimp only
    rw [e, e, e, e]
    change (p 1 ^^ p 2 ^^ p 3, p 1 ^^ p 4 ^^ p 5, p 2 ^^ p 4 ^^ p 6,
      (p 1 ^^ p 6 ^^ p 7) ^^ (p 2 ^^ p 4 ^^ p 6)) = _
    rw [a, b, c]
    simp only [Bool.false_xor]
    cases p 6 <;> cases p 7 <;> rfl
  have cp : calibration (decode f) = p := by
    rw [t]
    funext x
    have all : ∀ y : Grade, y = 0 ∨ y = 1 ∨ y = 2 ∨ y = 3 ∨
        y = 4 ∨ y = 5 ∨ y = 6 ∨ y = 7 := by decide
    rcases all x with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact z.symm
    · exact a.symm
    · exact b.symm
    · rfl
    · exact c.symm
    · rfl
    · rfl
    · rfl
  unfold encode
  rw [cp]
  funext i x
  have solve : ∀ {u v w : Bool}, (u ^^ v) = w → (v ^^ w) = u := by decide
  exact solve (e i x)

end UHM.SignRigidity
