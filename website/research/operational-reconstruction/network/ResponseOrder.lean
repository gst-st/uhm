import Std
set_option autoImplicit false

/-!
Fix one preparation, observation and exposure. Each name in the menu identifies
an alternative, e.g. a complete ordered history of actions. A response reads
the yield when the listed alternatives are enabled together. Permuting that
list never permutes the actions *within* a history.

All differences are signed, including those of nonnegative count tables. The
reconstruction tests use every distinct selection from the finite menu. They
place no condition on the values of the table elsewhere.
-/
namespace OperationalNetwork.ResponseOrder

universe u
abbrev Response (H : Type u) := List H → Int

variable {H : Type u} {menu s t : List H} {a b c : H} {r : Response H}

def Available (menu s : List H) : Prop := s.Nodup ∧ s ⊆ menu

theorem Available.sublist (h : Available menu s) (p : t.Sublist s) : Available menu t :=
  ⟨h.1.sublist p, p.subset.trans h.2⟩

theorem Available.perm (h : Available menu s) (p : s.Perm t) : Available menu t :=
  ⟨p.nodup h.1, p.symm.subset.trans h.2⟩

theorem Available.tail (h : Available menu (a :: s)) : Available menu s :=
  h.sublist (List.sublist_cons_self _ _)

theorem Available.dropSecond (h : Available menu (a :: b :: s)) : Available menu (a :: s) :=
  h.sublist ((List.sublist_cons_self b s).cons_cons a)

theorem Available.dropThird (h : Available menu (a :: b :: c :: s)) :
    Available menu (a :: b :: s) :=
  h.sublist (((List.sublist_cons_self c s).cons_cons b).cons_cons a)

def single (r : Response H) (a : H) : Int := r [a] - r []

def second (r : Response H) (a b : H) (s : List H) : Int :=
  r (a :: b :: s) - r (a :: s) - r (b :: s) + r s

def pair (r : Response H) (a b : H) : Int := second r a b []

def third (r : Response H) (a b c : H) (s : List H) : Int :=
  second r a b (c :: s) - second r a b s

def NoSecond (menu : List H) (r : Response H) : Prop :=
  ∀ a b s, Available menu (a :: b :: s) → second r a b s = 0

def NoThird (menu : List H) (r : Response H) : Prop :=
  ∀ a b c s, Available menu (a :: b :: c :: s) → third r a b c s = 0

/-- Each index pair i < j contributes once. -/
def pairSum (v : H → H → Int) : List H → Int
  | [] => 0
  | a :: s => (s.map (v a)).sum + pairSum v s

def model (base : Int) (f : H → Int) (v : H → H → Int) (s : List H) : Int :=
  base + (s.map f).sum + pairSum v s

/-- Every coefficient comes from the closed, single or double settings. -/
def predict (r : Response H) : Response H := model (r []) (single r) (pair r)

def Additive (menu : List H) (r : Response H) : Prop :=
  ∀ s, Available menu s → r s = r [] + (s.map (single r)).sum

def Quadratic (menu : List H) (r : Response H) : Prop :=
  ∀ s, Available menu s → r s = predict r s

theorem second_model (base : Int) (f : H → Int) (v : H → H → Int) (a b : H) (s : List H) :
    second (model base f v) a b s = v a b := by
  simp only [second, model, pairSum, List.map_cons, List.sum_cons]
  omega

theorem noThird_model (menu : List H) (base : Int) (f : H → Int) (v : H → H → Int) :
    NoThird menu (model base f v) := by
  intro a b c s _
  simp only [third, second_model, Int.sub_self]

theorem NoSecond.marginal (h : NoSecond menu r) (ok : Available menu (a :: s)) :
    r (a :: s) - r s = single r a := by
  induction s with
  | nil => rfl
  | cons b s ih =>
    have step := h a b s ok
    unfold second at step
    have := ih ok.dropSecond
    omega

/-- Exact additivity after subtracting the closed yield. -/
theorem noSecond_iff_additive (menu : List H) (r : Response H) :
    NoSecond menu r ↔ Additive menu r := by
  constructor
  · intro h s ok
    induction s with
    | nil => simp
    | cons a s ih =>
      have step := h.marginal ok
      have tail := ih ok.tail
      rw [List.map_cons, List.sum_cons]
      omega
  · intro h a b s ok
    rw [second, h _ ok, h _ ok.dropSecond, h _ ok.tail, h _ ok.tail.tail]
    simp only [List.map_cons, List.sum_cons]
    omega

/-- Removing one background alternative at a time leaves the measured
pair excess unchanged. -/
theorem NoThird.stable (h : NoThird menu r) (ok : Available menu (a :: b :: s)) :
    second r a b s = pair r a b := by
  induction s with
  | nil => rfl
  | cons c s ih =>
    have step := h a b c s ok
    unfold third at step
    have := ih ok.dropThird
    omega

theorem NoThird.marginal (h : NoThird menu r) (ok : Available menu (a :: s)) :
    r (a :: s) - r s = single r a + (s.map (pair r a)).sum := by
  induction s with
  | nil => simp [single]
  | cons b s ih =>
    have step := h.stable ok
    unfold second at step
    have := ih ok.dropSecond
    rw [List.map_cons, List.sum_cons]
    omega

theorem Quadratic.stable (h : Quadratic menu r) (ok : Available menu (a :: b :: s)) :
    second r a b s = pair r a b := by
  rw [second, h _ ok, h _ ok.dropSecond, h _ ok.tail, h _ ok.tail.tail]
  exact second_model _ _ _ _ _ _

/-- The third-difference criterion is necessary and sufficient on the
whole menu, for arbitrary named alternatives and arbitrary closed yield. -/
theorem noThird_iff_quadratic (menu : List H) (r : Response H) :
    NoThird menu r ↔ Quadratic menu r := by
  constructor
  · intro h s ok
    induction s with
    | nil => simp [predict, model, pairSum]
    | cons a s ih =>
      have step := h.marginal ok
      have tail := ih ok.tail
      simp only [predict, model, pairSum, List.map_cons, List.sum_cons] at tail ⊢
      omega
  · intro h a b c s ok
    rw [third, h.stable ok, h.stable ok.dropThird, Int.sub_self]

/-- With the third-order test in hand, additivity only needs to be
checked on isolated pairs. -/
theorem NoThird.additive_iff (h : NoThird menu r) :
    Additive menu r ↔ ∀ a b, Available menu [a,b] → pair r a b = 0 := by
  rw [← noSecond_iff_additive]
  constructor
  · exact fun hh a b ok => hh a b [] ok
  · intro zero a b s ok
    rw [h.stable ok]
    exact zero a b (ok.sublist (((List.nil_sublist s).cons_cons b).cons_cons a))

def Unordered (menu : List H) (r : Response H) : Prop :=
  ∀ s t, Available menu s → s.Perm t → r s = r t

private theorem sumPerm (f : H → Int) (p : s.Perm t) : (s.map f).sum = (t.map f).sum := by
  induction p with
  | nil => rfl
  | cons _ _ ih => rw [List.map_cons, List.map_cons, List.sum_cons, List.sum_cons, ih]
  | swap => simp only [List.map_cons, List.sum_cons]; omega
  | trans _ _ ih ij => exact ih.trans ij

/-- When a menu describes sets of enabled histories, order independence
is itself testable on pairs once the third differences vanish. -/
theorem NoThird.unordered_iff (h : NoThird menu r) :
    Unordered menu r ↔ ∀ a b, Available menu [a,b] → pair r a b = pair r b a := by
  constructor
  · intro un a b ok
    have := un _ _ ok (.swap b a [])
    unfold pair second
    omega
  · intro sym s t ok p
    induction p with
    | nil => rfl
    | cons a p ih =>
      have left := h.marginal ok
      have right := h.marginal (ok.perm (p.cons a))
      rw [sumPerm _ p, ih ok.tail] at left
      omega
    | swap a b s =>
      have left := h.stable ok
      have right := h.stable (ok.perm (.swap a b s))
      rw [sym b a (ok.sublist (((List.nil_sublist s).cons_cons a).cons_cons b))] at left
      unfold second at left right
      omega
    | trans p _ ih ij => exact (ih ok).trans (ij (ok.perm p))

/-- A detector that only fires with at least four alternatives enabled. -/
def fourWay (s : List H) : Int := if s.length ≥ 4 then 1 else 0

/-- Even nonnegative, order-independent data can pass every test based
at the empty selection and violate the reconstruction elsewhere. -/
theorem empty_background_insufficient {d : H} (ok : Available menu [a,b,c,d]) :
    Unordered menu fourWay ∧
    (∀ s : List H, 0 ≤ fourWay s) ∧
    (∀ i j k : H, third fourWay i j k [] = 0) ∧
    third fourWay a b c [d] = 1 ∧
    ¬ Quadratic menu fourWay := by
  refine ⟨?_, ?_, fun _ _ _ => rfl, rfl, ?_⟩
  · intro s t _ p
    rw [fourWay, fourWay, p.length_eq]
  · intro s
    unfold fourWay
    split <;> decide
  · intro h
    have wrong := (noThird_iff_quadratic _ _).mpr h a b c [d] ok
    exact (show (1 : Int) ≠ 0 by decide) wrong

/-- The measured form has diagonal `single` and twice the off-diagonal
entry `pair`. It tests a Gram representation of the baseline-subtracted
response by sums of vectors, using only integer weights. -/
def form (r : Response H) (w : H → Int) (s : List H) : Int :=
  (s.map (fun a => single r a * w a * w a)).sum +
  pairSum (fun a b => pair r a b * w a * w b) s

def GramPositive (menu : List H) (r : Response H) : Prop :=
  ∀ s, Available menu s → ∀ w, 0 ≤ form r w s

theorem form_ones (r : Response H) (s : List H) :
    form r (fun _ => 1) s = predict r s - r [] := by
  simp only [form, Int.mul_one, predict, model]
  change (s.map (single r)).sum + pairSum (pair r) s = _
  omega

/-- Every measured selection is a unit-weight test. The converse fails
even when all two-alternative restrictions are positive definite. -/
theorem GramPositive.above_baseline (positive : GramPositive menu r)
    (h : Quadratic menu r) (ok : Available menu s) : r [] ≤ r s := by
  have := positive s ok (fun _ => 1)
  rw [form_ones, ← h s ok] at this
  omega

/-! A separate representation test. The coordinates can have either
sign. Rational coordinates are covered by clearing a common denominator
and scaling the yields by its square. -/
universe v
variable {C : Type v} {coords : List C} {x : H → C → Int} {k : Int}

def dot : List C → (C → Int) → (C → Int) → Int
  | [], _, _ => 0
  | i :: t, y, z => y i * z i + dot t y z

def weighted (x : H → C → Int) (w : H → Int) : List H → C → Int
  | [], _ => 0
  | a :: s, i => w a * x a i + weighted x w s i

def energy (coords : List C) (x : H → C → Int) (w : H → Int) (s : List H) : Int :=
  dot coords (weighted x w s) (weighted x w s)

/-- The hypothesis only fits actual enabled selections with unit weights.
It makes no demand about experiments with negative weights. -/
structure GramModel (menu : List H) (r : Response H) (coords : List C)
    (x : H → C → Int) (k : Int) : Prop where
  pos : 0 < k
  readout : ∀ s, Available menu s → k * (r s - r []) = energy coords x (fun _ => 1) s

private theorem dot_comm (coords : List C) (y z : C → Int) :
    dot coords y z = dot coords z y := by
  induction coords with
  | nil => rfl
  | cons i t ih => rw [dot, dot, ih, Int.mul_comm]

private theorem dot_nonnegative (coords : List C) (y : C → Int) : 0 ≤ dot coords y y := by
  induction coords with
  | nil => exact Int.le_refl _
  | cons i t ih =>
    apply Int.add_nonneg _ ih
    rcases Int.le_total 0 (y i) with h | h
    · exact Int.mul_nonneg h h
    · exact Int.mul_nonneg_of_nonpos_of_nonpos h h

private theorem dot_nil (coords : List C) (x : H → C → Int) (w : H → Int) (y : C → Int) :
    dot coords (weighted x w []) y = 0 := by
  induction coords with
  | nil => rfl
  | cons i t ih => rw [dot, ih, weighted, Int.zero_mul, Int.zero_add]

private theorem dot_cons (coords : List C) (x : H → C → Int) (w : H → Int)
    (a : H) (s : List H) (y : C → Int) :
    dot coords (weighted x w (a :: s)) y =
      w a * dot coords (x a) y + dot coords (weighted x w s) y := by
  induction coords with
  | nil => simp [dot]
  | cons i t ih =>
    rw [dot, ih, dot, dot, weighted, Int.add_mul, Int.mul_assoc, Int.mul_add]
    omega

private theorem energy_cons (coords : List C) (x : H → C → Int) (w : H → Int)
    (a : H) (s : List H) :
    energy coords x w (a :: s) =
      dot coords (x a) (x a) * w a * w a +
      2 * w a * dot coords (weighted x w s) (x a) + energy coords x w s := by
  rw [energy, dot_cons, dot_comm coords (x a), dot_cons,
      dot_comm coords (weighted x w s) (weighted x w (a :: s)), dot_cons,
      dot_comm coords (x a) (weighted x w s)]
  rw [Int.mul_add, Int.mul_assoc 2, show dot coords (x a) (x a) * w a * w a =
      w a * (w a * dot coords (x a) (x a)) by ac_rfl]
  unfold energy
  omega

theorem GramModel.diagonal (h : GramModel menu r coords x k) (ok : Available menu [a]) :
    k * single r a = dot coords (x a) (x a) := by
  rw [single, h.readout _ ok, energy_cons]
  simp [energy, dot_nil]

/-- Polarization uses just the four settings ∅, a, b and ab. -/
theorem GramModel.offDiagonal (h : GramModel menu r coords x k) (ok : Available menu [a,b]) :
    k * pair r a b = 2 * dot coords (x a) (x b) := by
  have left := h.diagonal ok.dropSecond
  have right := h.diagonal ok.tail
  have both := h.readout _ ok
  rw [energy_cons, energy_cons, dot_cons, dot_comm coords (x b) (x a)] at both
  simp only [single, energy, dot_nil, Int.one_mul, Int.mul_one, Int.mul_zero,
    Int.add_zero, Int.mul_sub] at both left right
  rw [pair, second, Int.mul_add, Int.mul_sub, Int.mul_sub]
  omega

private theorem GramModel.cross (h : GramModel menu r coords x k)
    (ok : Available menu (a :: s)) (w : H → Int) :
    k * (s.map (fun b => pair r a b * w a * w b)).sum =
      2 * w a * dot coords (weighted x w s) (x a) := by
  induction s with
  | nil => simp [dot_nil]
  | cons b s ih =>
    have ab : Available menu [a,b] :=
      ok.sublist (((List.nil_sublist s).cons_cons b).cons_cons a)
    rw [List.map_cons, List.sum_cons, Int.mul_add, ih ok.dropSecond, dot_cons, Int.mul_add,
        ← Int.mul_assoc k, ← Int.mul_assoc k, h.offDiagonal ab, dot_comm coords (x b) (x a)]
    ac_rfl

/-- Signed evaluation follows from the settings with weights 0 and 1. -/
theorem GramModel.evaluate (h : GramModel menu r coords x k)
    (ok : Available menu s) (w : H → Int) :
    k * form r w s = energy coords x w s := by
  induction s with
  | nil => simp [energy, dot_nil, form, pairSum]
  | cons a s ih =>
    have one : Available menu [a] := ok.sublist ((List.nil_sublist s).cons_cons a)
    have step : form r w (a :: s) = single r a * w a * w a +
        (s.map (fun b => pair r a b * w a * w b)).sum + form r w s := by
      simp only [form, pairSum, List.map_cons, List.sum_cons]
      omega
    rw [step, Int.mul_add, Int.mul_add, ih ok.tail, h.cross ok, ← Int.mul_assoc k,
        ← Int.mul_assoc k, h.diagonal one, energy_cons]

theorem GramModel.positive (h : GramModel menu r coords x k) : GramPositive menu r := by
  intro s ok w
  apply Int.le_of_mul_le_mul_left _ h.pos
  rw [Int.mul_zero, h.evaluate ok]
  exact dot_nonnegative _ _

theorem GramModel.quadratic (h : GramModel menu r coords x k) : Quadratic menu r := by
  intro s ok
  have eval := h.evaluate ok (fun _ => 1)
  rw [form_ones] at eval
  have := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt h.pos) ((h.readout s ok).trans eval.symm)
  omega

theorem GramModel.noThird (h : GramModel menu r coords x k) : NoThird menu r :=
  (noThird_iff_quadratic _ _).mpr h.quadratic

theorem GramModel.unordered (h : GramModel menu r coords x k) : Unordered menu r := by
  apply h.noThird.unordered_iff.mpr
  intro a b ok
  apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt h.pos)
  rw [h.offDiagonal ok, h.offDiagonal (ok.perm (.swap b a [])), dot_comm]

namespace Obstruction

def names : List (Fin 3) := [0,1,2]

/-- Singles 4, double settings 14, 14, 2 and triple setting 18. -/
def table : Response (Fin 3) :=
  model 0 (fun _ => 4) (fun i j => if i = 0 ∨ j = 0 then 6 else -6)

private theorem nonnegative (s : List (Fin 3)) (ok : Available names s) : 0 ≤ table s := by
  match s with
  | [] => decide
  | [i] => exact (show ∀ i, 0 ≤ table [i] by decide) i
  | [i,j] => exact (show ∀ i j, 0 ≤ table [i,j] by decide) i j
  | [i,j,k] => exact (show ∀ i j k, [i,j,k].Nodup → 0 ≤ table [i,j,k] by decide) i j k ok.1
  | i :: j :: k :: l :: t =>
    have noFour : ∀ i j k l : Fin 3, ¬ [i,j,k,l].Nodup := by decide
    exact False.elim (noFour i j k l (ok.1.sublist (List.sublist_append_left [i,j,k,l] t)))

def weights (i : Fin 3) : Int := if i = 0 then -1 else 1

/-- The pairwise Cauchy–Schwarz bounds even hold strictly. The signed
combination with weights (-1,1,1) detects failure of joint positivity. -/
theorem pair_bounds_insufficient :
    table [] = 0 ∧ Unordered names table ∧ NoThird names table ∧
    (∀ s, Available names s → 0 ≤ table s) ∧
    (∀ i j, Available names [i,j] →
      (pair table i j)^2 < 4 * single table i * single table j) ∧
    form table weights names = -6 ∧ ¬ GramPositive names table := by
  have pass : NoThird names table := noThird_model _ _ _ _
  have neg : form table weights names = -6 := by decide
  refine ⟨rfl, pass.unordered_iff.mpr ?_, pass, nonnegative, ?_, neg, ?_⟩
  · unfold Available
    decide
  · unfold Available
    decide
  · intro positive
    have := positive names ⟨by decide, .refl _⟩ weights
    omega

theorem no_vectors (coords : List C) (x : Fin 3 → C → Int) (k : Int) :
    ¬ GramModel names table coords x k := by
  obtain ⟨_, _, _, _, _, _, fail⟩ := pair_bounds_insufficient
  exact fun h => fail h.positive

end Obstruction

#print axioms noSecond_iff_additive
#print axioms noThird_iff_quadratic
#print axioms NoThird.additive_iff
#print axioms NoThird.unordered_iff
#print axioms empty_background_insufficient
#print axioms GramPositive.above_baseline
#print axioms GramModel.offDiagonal
#print axioms GramModel.evaluate
#print axioms GramModel.positive
#print axioms GramModel.quadratic
#print axioms GramModel.unordered
#print axioms Obstruction.pair_bounds_insufficient
#print axioms Obstruction.no_vectors

end OperationalNetwork.ResponseOrder
