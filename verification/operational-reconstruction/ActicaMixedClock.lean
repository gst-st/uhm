import Std
set_option autoImplicit false

/-! One timer at the origin, a selectable relay at the far end.
After separately calibrated endpoint delays, the first index of
the table is the outgoing probe and the second the returning probe.
All bounds refer to integer ticks and a fixed ordered route. -/
namespace UHM.ActicaMixedClock

variable {I : Type} {T : I → I → Nat}

def PositiveLegs (T : I → I → Nat) : Prop :=
  ∃ f g : I → Nat, (∀ i, 0 < f i ∧ 0 < g i) ∧ ∀ i j, T i j = f i + g j

def Within (lo hi T : I → I → Nat) : Prop :=
  ∀ i j, lo i j ≤ T i j ∧ T i j ≤ hi i j

private theorem shortest (cost : I → Nat) (r : I) (xs : List I) :
    ∃ k, ∀ i ∈ xs, cost k ≤ cost i := by
  induction xs with
  | nil => exact ⟨r, by simp⟩
  | cons a tail ih =>
    obtain ⟨k, least⟩ := ih
    by_cases e : cost k ≤ cost a
    · exact ⟨k, by simpa using And.intro e least⟩
    · exact ⟨a, by
        intro i mem
        rcases List.mem_cons.mp mem with rfl | h
        · exact Nat.le_refl _
        · exact Nat.le_trans (Nat.le_of_not_ge e) (least i h)⟩

/-- One reference row and column predict every other entry. A shortest
outgoing reading supplies the origin of a positive split. -/
theorem rectangle (xs : List I) (full : ∀ i, i ∈ xs) (r : I) :
    PositiveLegs T ↔
      (∀ i j, 2 ≤ T i j) ∧ (∀ i j, T i j + T r r = T i r + T r j) := by
  constructor
  · rintro ⟨f, g, pos, fit⟩
    constructor
    · intro i j
      rw [fit]
      exact Nat.add_le_add (pos i).1 (pos j).2
    · intro i j
      simp only [fit]
      omega
  · rintro ⟨long, h⟩
    obtain ⟨k, least⟩ := shortest (fun i => T i r) r xs
    refine ⟨fun i => T i r - T k r + 1, fun j => T k j - 1, ?_, ?_⟩
    · intro i
      have := long k i
      dsimp
      constructor <;> omega
    · intro i j
      have h₁ := h i j
      have h₂ := h k j
      have h₃ : T k r ≤ T i r := least i (full i)
      have h₄ := long k j
      dsimp
      omega

/-- A common opposite shift on the two legs is the complete ambiguity.
Two natural numbers encode the signed shift without truncation. -/
theorem offset (f g u v : I → Nat) (r : I) :
    (∀ i j, f i + g j = u i + v j) ↔
      (∀ i, f i + u r = u i + f r) ∧ (∀ j, g j + f r = v j + u r) := by
  constructor
  · intro h
    constructor
    · intro i
      have := h i r
      have := h r r
      omega
    · intro j
      have := h r j
      omega
  · rintro ⟨left, right⟩ i j
    have := left i
    have := right j
    omega

/-- Under independent leg composition a pure and a mixed return per
probe suffice to compare both directions against the reference. -/
theorem exchange {f g : I → Nat} (fit : ∀ i j, T i j = f i + g j) (i r : I) :
    T i i = T r r ∧ T i r = T r r ↔ f i = f r ∧ g i = g r := by
  simp only [fit]
  constructor <;> rintro ⟨h,k⟩ <;> constructor <;> omega

private theorem split {a b c d n : Nat} (u : a ≤ b) (v : c ≤ d)
    (l : a + c ≤ n) (h : n ≤ b + d) :
    ∃ x y, a ≤ x ∧ x ≤ b ∧ c ≤ y ∧ y ≤ d ∧ x+y=n :=
  ⟨max a (n-d), n-max a (n-d), by repeat' first | apply And.intro | omega⟩

variable {lo hi : Bool → Bool → Nat}

/-- With two probes and a rectangular product of nonempty tick intervals,
the two intervals of sums must intersect. This exact compatibility test
does not presume that errors on different readings have a common sign. -/
theorem intervals (positive : ∀ i j, 2 ≤ lo i j) (valid : ∀ i j, lo i j ≤ hi i j) :
    (∃ t, Within lo hi t ∧ PositiveLegs t) ↔
      lo false false + lo true true ≤ hi false true + hi true false ∧
      lo false true + lo true false ≤ hi false false + hi true true := by
  have cover : ∀ i : Bool, i ∈ [false,true] := by decide
  constructor
  · rintro ⟨t, window, fit⟩
    have eq := ((rectangle _ cover false).mp fit).2 true true
    have aa := window false false
    have ab := window false true
    have ba := window true false
    have bb := window true true
    constructor <;> omega
  · rintro ⟨e, h⟩
    let n := max (lo false false + lo true true) (lo false true + lo true false)
    have aa := valid false false
    have ab := valid false true
    have ba := valid true false
    have bb := valid true true
    obtain ⟨a, d, la, ha, ld, hd, ad⟩ := split (n := n) aa bb (by omega) (by omega)
    obtain ⟨b, c, lb, hb, lc, hc, bc⟩ := split (n := n) ab ba (by omega) (by omega)
    let t : Bool → Bool → Nat
      | false, false => a
      | false, true => b
      | true, false => c
      | true, true => d
    have window : Within lo hi t := by
      intro i j
      cases i <;> cases j <;> simp only [t] <;> constructor <;> omega
    refine ⟨t, window, (rectangle _ cover false).mpr ⟨?_, ?_⟩⟩
    · exact fun i j => Nat.le_trans (positive i j) (window i j).1
    · intro i j
      cases i <;> cases j <;> simp only [t] <;> omega

/-- With probe-independent legs any common admissible total of at least
two ticks splits into two positive legs. Reciprocity is a separate test. -/
theorem common (positive : ∀ i j, 2 ≤ lo i j) :
    (∃ a b : Nat, 0 < a ∧ 0 < b ∧ Within lo hi (fun _ _ => a+b)) ↔
      ∃ n, ∀ i j, lo i j ≤ n ∧ n ≤ hi i j := by
  constructor
  · rintro ⟨a,b,_,_,h⟩
    exact ⟨a+b,h⟩
  · rintro ⟨n,h⟩
    have low := Nat.le_trans (positive false false) (h false false).1
    refine ⟨n-1,1,by omega,by decide,?_⟩
    intro i j
    rw [Nat.sub_add_cancel (show 1 ≤ n by omega)]
    exact h i j

/-- Pure round trips can agree for all positive unit conversions while
mixed ones discriminate. Times correspond to (2,2) and (3,1). -/
theorem bias (u : Nat) (pos : 0 < u) :
    2*u + 2*u = 3*u + u ∧ 2*u + u < 3*u + 2*u := by constructor <;> omega

end UHM.ActicaMixedClock
