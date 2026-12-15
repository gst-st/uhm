import Std
set_option autoImplicit false

/-!
Exact tests for the seven-line dephasing model. All equations use integers
after clearing a common denominator d > 0 for the measured rates. Write
s = d·r and g = 2d·γ. The law r = Dγ/6 becomes Dg = 12s. The factor of two
in the generator unit allows every rational table to be tested without
rounding half-units or imposing an extra divisibility test.
-/
namespace OperationalNetwork.FanoResponse

/-- Zero-based positions naming the seven nonzero three-bit words. -/
abbrev Label := Fin 7
abbrev Vector := Label → Int
abbrev Table := Label → Label → Int

def word (i : Label) := i.val + 1

/-- The binary hyperplane with normal ℓ omits exactly the points k with k·ℓ = 1. -/
def outside (k ℓ : Label) : Bool :=
  let bits := word k &&& word ℓ
  (bits % 2 + bits / 2 % 2 + bits / 4 % 2) % 2 == 1

def total (v : Vector) := v 0 + v 1 + v 2 + v 3 + v 4 + v 5 + v 6

/-- Complement D of the point-line incidence matrix, in dual binary coordinates. -/
def response (v : Vector) (k : Label) :=
  total (fun ℓ => if outside k ℓ then v ℓ else 0)

/-- Scaled line intensities recovered from the seven distinct responses. -/
def inverse (s : Vector) (ℓ : Label) := 6 * response s ℓ - 3 * total s

theorem gram (v : Vector) : ∀ k, response (response v) k = 2 * v k + 2 * total v := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [response, total]
  repeat' apply And.intro
  all_goals omega

theorem mass (v : Vector) : total (response v) = 4 * total v := by
  simp +decide [response, total]
  omega

private theorem affine (v : Vector) (a b : Int) :
    ∀ k, response (fun ℓ => a * v ℓ - b) k = a * response v k - 4 * b := by
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero]
  simp +decide [response, total, Int.mul_add]
  repeat' apply And.intro
  all_goals omega

theorem response_inverse (s : Vector) (k : Label) : response (inverse s) k = 12 * s k := by
  rw [show inverse s = (fun ℓ => 6 * response s ℓ - 3 * total s) from rfl, affine, gram]
  omega

theorem inverse_response (g : Vector) (ℓ : Label) : inverse (response g) ℓ = 12 * g ℓ := by
  unfold inverse
  rw [gram, mass]
  omega

theorem unique (g s : Vector) : (∀ k, response g k = 12 * s k) ↔ g = inverse s := by
  constructor
  · intro h
    funext ℓ
    have e := inverse_response g ℓ
    rw [funext h] at e
    unfold inverse at *
    have u := affine s 12 0 ℓ
    simp only [Int.sub_zero, Int.mul_zero] at u
    rw [u] at e
    simp only [total] at *
    omega
  · intro h k
    rw [h, response_inverse]

/-- Actual two-point rate numerator. A line contributes when it contains
    exactly one of the two words. -/
def pair (g : Vector) (i j : Label) :=
  total (fun ℓ => if (outside i ℓ != outside j ℓ) then g ℓ else 0)

theorem xor_split : ∀ i j k : Label, word i ^^^ word j = word k →
    ∀ ℓ : Label, (outside i ℓ != outside j ℓ) = outside k ℓ := by decide

theorem pair_response (g : Vector) {i j k : Label} (h : word i ^^^ word j = word k) :
    pair g i j = response g k := by
  unfold pair response
  simp only [xor_split i j k h]

theorem xor_exists : ∀ i j : Label, i ≠ j → ∃ k : Label, word i ^^^ word j = word k := by
  decide

/-- Any one pair in each XOR class is a sufficient calibration plan. -/
structure Calibration where
  left : Label → Label
  right : Label → Label
  realizes : ∀ k, word (left k) ^^^ word (right k) = word k

/-- The star at word 1 supplies six classes. Words 2 and 3 supply the seventh. -/
def star : Calibration where
  left k := if k = 0 then 1 else 0
  right k := if k = 0 then 2 else Fin.ofNat 7 ((1 ^^^ word k) - 1)
  realizes := by decide

def sample (plan : Calibration) (r : Table) (k : Label) := r (plan.left k) (plan.right k)

def fits (r : Table) (g : Vector) := ∀ i j, i ≠ j → pair g i j = 12 * r i j

def consistent (plan : Calibration) (r : Table) :=
  ∀ i j k, word i ^^^ word j = word k → r i j = sample plan r k

private theorem off_diagonal :
    ∀ i j k : Label, word i ^^^ word j = word k → i ≠ j := by decide

/-- Necessity and sufficiency on the entire off-diagonal table. -/
theorem fits_iff (plan : Calibration) (r : Table) (g : Vector) :
    fits r g ↔ consistent plan r ∧ g = inverse (sample plan r) := by
  constructor
  · intro h
    have e : ∀ k, response g k = 12 * sample plan r k := by
      intro k
      rw [← pair_response g (plan.realizes k)]
      exact h _ _ (off_diagonal _ _ _ (plan.realizes k))
    refine ⟨?_, (unique g _).mp e⟩
    intro i j k hij
    have t := h i j (off_diagonal i j k hij)
    rw [pair_response g hij, e] at t
    omega
  · rintro ⟨c, eq⟩ i j hij
    obtain ⟨k, hk⟩ := xor_exists i j hij
    rw [eq, pair_response _ hk, response_inverse, c i j k hk]

theorem realizable_iff (plan : Calibration) (r : Table) :
    (∃ g, (∀ ℓ, 0 ≤ g ℓ) ∧ fits r g) ↔
      consistent plan r ∧ ∀ ℓ, 0 ≤ inverse (sample plan r) ℓ := by
  constructor
  · rintro ⟨g, pos, h⟩
    obtain ⟨c, eq⟩ := (fits_iff plan r g).mp h
    exact ⟨c, eq ▸ pos⟩
  · rintro ⟨c, pos⟩
    exact ⟨_, pos, (fits_iff plan r _).mpr ⟨c, rfl⟩⟩

/-- Independent site intensities, in units 1/d. -/
def site (a : Vector) (i j : Label) := a i + a j

private theorem fresh : ∀ i j : Label,
    ∃ m : Label, i ≠ m ∧ j ≠ m ∧ word i ^^^ word m ≠ word j := by decide

/-- Two opposite-edge equalities on an XOR parallelogram force the two
    chosen site intensities to agree. -/
theorem site_uniform {plan : Calibration} {a : Vector} (c : consistent plan (site a))
    (i j : Label) : a i = a j := by
  obtain ⟨m, hi, hj, h⟩ := fresh i j
  obtain ⟨u, hu⟩ := xor_exists i m hi
  obtain ⟨v, hv⟩ := xor_exists j m hj
  rw [hu] at h
  obtain ⟨n, hn⟩ := xor_exists j u (fun e => h (congrArg word e.symm))
  have e₁ : word j ^^^ word n = word u := by
    rw [← hn, ← Nat.xor_assoc, Nat.xor_self, Nat.zero_xor]
  have e₂ : word i ^^^ word n = word v := by
    rw [← hn, ← hu, ← Nat.xor_assoc (word i) (word j), Nat.xor_comm (word i) (word j),
      Nat.xor_assoc, ← Nat.xor_assoc (word i), Nat.xor_self, Nat.zero_xor, hv]
  have f := (c i m u hu).trans (c j n u e₁).symm
  have g := (c j m v hv).trans (c i n v e₂).symm
  unfold site at f g
  omega

private theorem constant_response (u : Int) (k : Label) :
    response (fun _ => u) k = 4 * u := by
  have h := affine (fun _ => 0) 0 (-u) k
  simp only [Int.zero_mul, Int.zero_sub, Int.neg_neg] at h
  omega

/-- Exact intersection, even for signed intensities. A constant site law
    a corresponds to constant physical line intensities γ = 3a. -/
theorem site_fit_iff (a g : Vector) :
    fits (site a) g ↔ (∀ i, a i = a 0) ∧ g = (fun _ => 6 * a 0) := by
  have uniform_fit (h : ∀ i, a i = a 0) : fits (site a) (fun _ => 6 * a 0) := by
    intro i j hij
    obtain ⟨k, hk⟩ := xor_exists i j hij
    rw [pair_response _ hk, constant_response, site, h i, h j]
    omega
  constructor
  · intro t
    obtain ⟨c, e⟩ := (fits_iff star _ _).mp t
    have h := fun i => site_uniform c i 0
    exact ⟨h, e.trans ((fits_iff star _ _).mp (uniform_fit h)).2.symm⟩
  · rintro ⟨h, rfl⟩
    exact uniform_fit h

/-- A rate table in units 1/6. Pairs of distinct words with XOR 1, 2, or 3
    have rate 4. The remaining off-diagonal rates are 17/6. -/
def control (i j : Label) : Int :=
  if i = j then 0 else if word i ^^^ word j ≤ 3 then 24 else 17

/-- Scaled by 12. In physical units the fourth line has intensity −1. -/
def signedControl (ℓ : Label) : Int := if word ℓ = 4 then -12 else 72

theorem control_positive : ∀ i j : Label, i ≠ j → 0 < control i j := by decide

theorem control_fits : fits control signedControl := by
  apply (fits_iff star control signedControl).mpr
  constructor
  · intro i j k h
    unfold sample control
    rw [ite_eq_right (off_diagonal _ _ _ h), ite_eq_right (off_diagonal _ _ _ (star.realizes k)),
      h, star.realizes]
  · funext ℓ
    have eq : sample star control = (fun k => if word k ≤ 3 then 24 else 17) := by
      funext k
      unfold sample control
      rw [ite_eq_right (off_diagonal _ _ _ (star.realizes k)), star.realizes]
    rw [eq]
    revert ℓ
    decide

/-- Passing every pair equality, even with positive observed rates, is
    insufficient for a nonnegative seven-line generator. -/
theorem control_excluded : ¬ ∃ g, (∀ ℓ, 0 ≤ g ℓ) ∧ fits control g := by
  rintro ⟨g, h, e⟩
  have eq := ((fits_iff star _ _).mp e).2.trans
    ((fits_iff star _ _).mp control_fits).2.symm
  rw [eq] at h
  exact (show ¬ 0 ≤ signedControl 3 by decide) (h 3)

/-- Two centred orthogonal simplices. Using these integer vectors divided by
    six as diagonal jump entries gives 1/2 of the squared distance = r. -/
def position (i t : Label) : Int :=
  (if i = t then 12 else 0) -
  (if word i ≤ 3 then (if word t ≤ 3 then 4 else 0)
   else (if word t ≤ 3 then 0 else 3))

theorem control_squared :
    ∀ i j, total (fun t => (position i t - position j t)^2) = 12 * control i j := by
  decide

/-- The eighth vertex is word 0. XOR invariance forces its distances to be
    the same function of the difference word as on the seven visible sites. -/
def fullRate (i j : Fin 8) : Int :=
  if i = j then 0 else if i.val ^^^ j.val ≤ 3 then 24 else 17

theorem full_restrict : ∀ i j : Label, fullRate i.succ j.succ = control i j := by decide

def sign (i : Fin 8) : Int := if i.val < 4 then 1 else -1

def total8 (v : Fin 8 → Int) := v 0 + v 1 + v 2 + v 3 + v 4 + v 5 + v 6 + v 7

/-- The forced XOR extension fails the zero-sum conditional negativity test. -/
theorem full_obstruction :
    total8 sign = 0 ∧
    total8 (fun i => total8 (fun j => sign i * fullRate i j * sign j)) = 32 := by
  decide

abbrev FullTable := Fin 8 → Fin 8 → Int

def xorCompatible (r : FullTable) :=
  ∀ i j k l : Fin 8, i.val ^^^ j.val = k.val ^^^ l.val → r i j = r k l

def conditionallyNegative (r : FullTable) :=
  ∀ x : Fin 8 → Int, total8 x = 0 →
    total8 (fun i => total8 (fun j => x i * r i j * x j)) ≤ 0

private theorem visible_difference : ∀ i j : Fin 8,
    ∃ k l : Label, i.val ^^^ j.val = k.succ.val ^^^ l.succ.val := by decide

theorem full_compatible : xorCompatible fullRate := by
  intro i j k l h
  have eq : i = j ↔ k = l := by
    have diag : ∀ u v : Fin 8, u = v ↔ u.val ^^^ v.val = 0 := by decide
    rw [diag i j, diag k l, h]
  unfold fullRate
  simp only [eq, h]

theorem extension_unique (r : FullTable) (h : xorCompatible r)
    (e : ∀ i j : Label, r i.succ j.succ = control i j) : r = fullRate := by
  funext i j
  obtain ⟨k, l, eq⟩ := visible_difference i j
  rw [h _ _ _ _ eq, full_compatible _ _ _ _ eq, e, full_restrict]

theorem no_extension :
    ¬ ∃ r : FullTable, xorCompatible r ∧
      (∀ i j : Label, r i.succ j.succ = control i j) ∧ conditionallyNegative r := by
  rintro ⟨r, h, e, c⟩
  rw [extension_unique r h e] at c
  have f := c sign full_obstruction.1
  rw [full_obstruction.2] at f
  exact (show ¬ (32 : Int) ≤ 0 by decide) f

end OperationalNetwork.FanoResponse

namespace OperationalNetwork.FanoResponse

/-- Multiplication by X modulo X³+X+1. In cyclic incidence labels this
    one permutation takes every position to its successor. -/
def rotate (i : Label) : Label :=
  let x := word i
  Fin.ofNat 7 (((2*x) ^^^ (if x < 4 then 0 else 11)) - 1)

def orbit : Nat → Label
  | 0 => 0
  | n+1 => rotate (orbit n)

theorem rotation_chart :
    (List.range 7).map (fun n => word (orbit n)) = [1,2,4,3,6,7,5] ∧
    (∀ k : Label, ∃ n : Fin 7, orbit n.val = k) ∧
    (∀ i j, i ≠ j → rotate i ≠ rotate j) ∧
    (∀ i j k, word i ^^^ word j = word k →
      word (rotate i) ^^^ word (rotate j) = word (rotate k)) := by decide

/-- One physical symmetry already erases all one-port anisotropy.
    Relabelling a table and its parameters together would not suffice. -/
theorem rotation_iff {r : Table} {g : Vector} (fit : fits r g) :
    (∀ i j, i ≠ j → r (rotate i) (rotate j) = r i j) ↔
    (∀ k, g k = g 0) := by
  obtain ⟨_, covers, inj, step⟩ := rotation_chart
  constructor
  · intro symm
    have invariant (k : Label) : response g (rotate k) = response g k := by
      have ne := off_diagonal _ _ _ (star.realizes k)
      rw [← pair_response _ (step _ _ _ (star.realizes k)),
          ← pair_response _ (star.realizes k), fit _ _ (inj _ _ ne), fit _ _ ne, symm _ _ ne]
    have flat (n : Nat) : response g (orbit n) = response g 0 := by
      induction n with
      | zero => rfl
      | succ n ih => exact (invariant _).trans ih
    intro k
    have eq : response g = fun _ => response g 0 := by
      funext j
      obtain ⟨n, rfl⟩ := covers j
      exact flat _
    have a := inverse_response g k
    have b := inverse_response g 0
    rw [eq, inverse, constant_response] at a b
    omega
  · intro h i j ne
    obtain ⟨k, hk⟩ := xor_exists i j ne
    have a := fit i j ne
    have b := fit _ _ (inj _ _ ne)
    rw [pair_response _ hk, show g = (fun _ => g 0) from funext h, constant_response] at a
    rw [pair_response _ (step _ _ _ hk), show g = (fun _ => g 0) from funext h,
        constant_response] at b
    omega

end OperationalNetwork.FanoResponse
