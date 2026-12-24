import ActicaStockOrder
import ActicaFreeLaw
set_option autoImplicit false

/-! A return is computed on the orbit of self-application. No outside
controller, successful branch, chosen period or time bound is supplied.
The stock may be a projection of an infinite state. -/
namespace UHM.ExistenceLaw
open MathFoundations.Autogeny.ActionObservation
open FreeLaw
variable {X : Type} {d : Nat}

abbrev Stock (d : Nat) := Fin d → Nat

structure Source (X : Type) (d : Nat) where
  act : X → X → X
  read : X → Stock d

variable (P : Source X d)

def tick (x : X) := P.act x x
def state (x : X) (n : Nat) := Nat.repeat (tick P) n x
def stock (x : X) (n : Nat) := P.read (state P x n)

/-- The class of binary tables really does embed. It also includes
inactive tables, so the axioms alone cannot imply a survivor. -/
theorem actual : Joint (lift P.act) ∧ ∀ x n,
    Nat.repeat (fun a => (lift P.act).act a a) n (embed x) = embed (state P x n) := by
  refine ⟨liftJoint _,?_⟩
  intro x n
  induction n with
  | zero => rfl
  | succ n ih =>
    change (lift P.act).act _ _ = _
    rw [ih]
    rfl

def instrument : System X Unit (Fin d) Nat := ⟨fun _ => tick P,fun i x => P.read x i⟩
def Complete := ∀ x y, P.read x = P.read y → P.read (tick P x) = P.read (tick P y)

theorem predictive : Complete P ↔ ∀ x y,
    P.read x = P.read y → Equivalent (instrument P) x y := by
  constructor
  · intro h x y e
    apply (equivalent_iff_all_words _ _ _).mpr
    intro i w
    induction w generalizing x y with
    | nil => exact congrFun e i
    | cons _ _ ih => exact ih _ _ (h x y e)
  · intro h x y e
    funext i
    exact (equivalent_iff_all_words _ _ _).mp (h x y e) i [()]

variable (x : X)

theorem shift (i n : Nat) : state P x (i+n) = state P (state P x i) n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg (tick P) ih

theorem transport (h : Complete P) {i j : Nat} (e : stock P x i = stock P x j) (n : Nat) :
    stock P x (i+n) = stock P x (j+n) := by
  induction n with
  | zero => exact e
  | succ n ih => exact h _ _ ih

/-- Independent local test: e.g. sum of commensurate meter readings.
Strict order is only required on comparable stocks. -/
def Account (V : Stock d → Nat) :=
  (∀ s t, (∀ a, s a ≤ t a) → V t ≤ V s → s = t) ∧
  ∀ n, V (stock P x (n+1)) ≤ V (stock P x n)

def NoGain := ∀ i j, i < j → (∀ a, stock P x i a ≤ stock P x j a) →
    stock P x i = stock P x j

theorem closed {V : Stock d → Nat} (a : Account P x V) : NoGain P x := by
  intro i j lt le
  apply a.1 _ _ le
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt lt)
  clear lt le
  induction k with
  | zero => exact Nat.le_refl _
  | succ k ih => exact Nat.le_trans (a.2 _) ih

def start := (StockOrder.search (stock P x)).val.1
def stop := (StockOrder.search (stock P x)).val.2
def span := stop P x - start P x

theorem found : start P x < stop P x ∧
    ∀ a, stock P x (start P x) a ≤ stock P x (stop P x) a :=
  (StockOrder.search (stock P x)).property

theorem positive : 0 < span P x := Nat.sub_pos_of_lt (found P x).1

theorem returned (ng : NoGain P x) :
    stock P x (start P x) = stock P x (start P x + span P x) := by
  obtain ⟨lt,le⟩ := found P x
  rw [span,Nat.add_sub_of_le (Nat.le_of_lt lt)]
  exact ng _ _ lt le

theorem period (h : Complete P) (ng : NoGain P x) (n : Nat) :
    stock P x (start P x+n) = stock P x (start P x+n+span P x) := by
  have e := transport P x h (returned P x ng) n
  rwa [Nat.add_right_comm (start P x) (span P x) n] at e

theorem laps (h : Complete P) (ng : NoGain P x) (n k : Nat) :
    stock P x (start P x+n+k*span P x) = stock P x (start P x+n) := by
  induction k with
  | zero => rw [Nat.zero_mul,Nat.add_zero]
  | succ k ih =>
    rw [Nat.succ_mul,← Nat.add_assoc, Nat.add_assoc (start P x) n (k*span P x),
        ← period P x h ng (n+k*span P x),← Nat.add_assoc]
    exact ih

def Changes (n : Nat) := stock P x n ≠ stock P x (n+1)
def Persists := ∀ n, ∃ m, n ≤ m ∧ Changes P x m
def selects := !(decide (∀ a, stock P x (start P x) a = stock P x (start P x+1) a))

theorem absorbing (h : Complete P) {n : Nat} (e : stock P x n = stock P x (n+1)) :
    ∀ m, n ≤ m → stock P x m = stock P x (m+1) := by
  intro m le
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le le
  rw [Nat.add_right_comm n k 1]
  exact transport P x h e k

theorem allSteps (h : Complete P) : Persists P x ↔ ∀ n, Changes P x n := by
  refine ⟨?_,fun a n => ⟨n,Nat.le_refl _,a n⟩⟩
  intro p n e
  obtain ⟨m,le,diff⟩ := p n
  exact diff (absorbing P x h e m le)

theorem selection (h : Complete P) (ng : NoGain P x) :
    selects P x = true ↔ Persists P x := by
  have atStart : selects P x = true ↔ Changes P x (start P x) := by
    simp only [selects,Bool.not_eq_true',decide_eq_false_iff_not,Changes,Ne]
    exact ⟨fun a e => a (congrFun e),fun a e => a (funext e)⟩
  rw [atStart]
  refine ⟨?_,fun p => (allSteps P x h).mp p _⟩
  intro diff n
  refine ⟨start P x+0+n*span P x,
    Nat.le_trans (Nat.le_mul_of_pos_right n (positive P x)) (Nat.le_add_left _ _),?_⟩
  intro e
  rw [laps P x h ng 0 n, Nat.add_right_comm _ (n*span P x) 1,
      Nat.add_zero, laps P x h ng 1 n] at e
  exact diff e

/-- Greatest forward-closed subset of changing states. No fitness
ranking or growth probability is built into the definition. -/
theorem maximal (h : Complete P) (budget : ∀ z, NoGain P z) :
    selects P x = true ↔ ∃ K : X → Prop, K x ∧
      ∀ y, K y → P.read y ≠ P.read (tick P y) ∧ K (tick P y) := by
  rw [selection P x h (budget x),allSteps P x h]
  constructor
  · intro good
    refine ⟨fun y => ∃ n, y = state P x n,⟨0,rfl⟩,?_⟩
    rintro _ ⟨n,rfl⟩
    exact ⟨good n,⟨n+1,rfl⟩⟩
  · rintro ⟨K,hx,k⟩ n
    have holds (i : Nat) : K (state P x i) := by
      induction i with
      | zero => exact hx
      | succ i ih => exact (k _ ih).2
    exact (k _ (holds n)).1

end UHM.ExistenceLaw
