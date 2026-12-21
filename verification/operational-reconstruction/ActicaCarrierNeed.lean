import ActicaLearningLoop
set_option autoImplicit false

/-! Two physical destinations. A transfer occupies a vacancy. A joint
contact spends two carriers and retains just the displaced load.
Only one of these transactions counts as an event. -/
namespace UHM.CarrierNeed
open OperationalNetwork.Inquiry Threshold Point
open ReciprocalChoice

abbrev Slot := Option Nat
abbrev Table := Nat → Nat → Prop

inductive Contact (F W : Table) : Slot → Slot → Slot → Slot → Prop
  | write {x z} : W x z → Contact F W (some x) none (some x) (some z)
  | join {x y} : F x y → F y x → Contact F W (some x) (some y) (some (y+1)) none

def UnitLaw (F : Table) := ∀ i j, F i j ↔ j ≤ i

/-- No assumption on thresholds away from accessible cells. -/
theorem displaced (p : Int → Int) {x y : Nat} (ok : Fires p x y) :
    (Selective.system p).act (cell x) (cell y) = cell (↑(y+1 : Nat)) := by
  change cell (if (y:Int) < p x then (y:Int)+1 else (y:Int)) = _
  rw [ite_eq_left ((lookup _ _ _).mp ok)]
  rfl

theorem minimal_weight (w : Slot → Nat) (empty : w none = 0)
    (write : ∀ i, w (some i) + w none < w (some i) + w (some i))
    (join : ∀ i, w (some i) + w (some i) < w (some (i+1)) + w none)
    (i : Nat) : 2^(i+1) ≤ w (some i) + 1 := by
  induction i with
  | zero =>
    have := write 0
    exact show 2 ≤ _ by omega
  | succ i ih =>
    have := join i
    rw [Nat.pow_succ]
    omega

variable {F W : Table} {V : Type} {E : V → V → Prop} {p q r : V → Slot}

def Step (E : V → V → Prop) (F W : Table) (p q : V → Slot) :=
  ∃ i j, i ≠ j ∧ E i j ∧ Contact F W (p i) (p j) (q i) (q j) ∧
    ∀ k, k ≠ i → k ≠ j → q k = p k

inductive Walk (E : V → V → Prop) (F W : Table) (p : V → Slot) :
    Nat → (V → Slot) → Prop
  | nil : Walk E F W p 0 p
  | next {n q r} : Walk E F W p n q → Step E F W q r → Walk E F W p (n+1) r

/-- No fairness of other ports is needed to re-enable this one. -/
theorem next_pair (diag : ∀ i, F i i) {a b c d : Slot}
    (h : Contact F Eq a b c d) : ∃ u v, Contact F Eq c d u v := by
  cases h with
  | write eq =>
    cases eq
    exact ⟨_,_,.join (diag _) (diag _)⟩
  | join _ _ => exact ⟨_,_,.write rfl⟩

theorem renew [DecidableEq V] (diag : ∀ i, F i i) (h : Step E F Eq p q) :
    ∃ r, Step E F Eq q r := by
  obtain ⟨i,j,ne,e,on,_⟩ := h
  obtain ⟨u,v,pair⟩ := next_pair diag on
  refine ⟨fun k => if k = i then u else if k = j then v else q k,
    i,j,ne,e,?_,fun k ki kj => ?_⟩
  · simp only [ite_eq_right (Ne.symm ne)]
    exact pair
  simp only [ite_eq_right ki,ite_eq_right kj]

theorem extend [DecidableEq V] (diag : ∀ i, F i i) (h : Step E F Eq p q) (n : Nat) :
    ∃ r, Walk E F Eq p (n+1) r := by
  induction n with
  | zero => exact ⟨q,.next .nil h⟩
  | succ n ih =>
    obtain ⟨r,k⟩ := ih
    cases k with
    | next prev last =>
      obtain ⟨s,more⟩ := renew diag last
      exact ⟨s,.next (.next prev last) more⟩

theorem append {n m : Nat} (h : Walk E F W p n q) (k : Walk E F W q m r) :
    Walk E F W p (n+m) r := by
  induction k with
  | nil => exact h
  | next _ e ih => exact .next ih e

theorem repeat_cycle {n : Nat} (h : Walk E F W p n p) (k : Nat) :
    Walk E F W p (n*k) p := by
  induction k with
  | zero => rw [Nat.mul_zero]; exact .nil
  | succ k ih => rw [Nat.mul_succ]; exact append ih h

end UHM.CarrierNeed
