import ActicaExistenceLaw
import ActicaStockCircuit
import ActicaStockWord
set_option autoImplicit false

/-! An independently observed ledger. Each transfer is counted at
both ends, with withdrawals funded before deposits. The same stock
must determine the same measured routing if the route is to recur. -/
namespace UHM.SelfSupply
open ExistenceLaw StockCircuit StockWord
open OperationalNetwork.Inquiry.Waiting (Path)
variable {X : Type} {d : Nat} (P : Source X d)

structure Meter (d : Nat) where
  move : Stock d → Fin d → Fin d → Nat
  leak : Stock d → Fin d → Nat

variable (M : Meter d)

def entry (s : Stock d) (i : Fin d) : Contact :=
  ⟨sum (M.move s i) + M.leak s i, sum (fun j => M.move s j i)⟩

structure Checked : Prop where
  funded : ∀ x i, (entry M (P.read x) i).take ≤ P.read x i
  balance : ∀ x i, P.read (tick P x) i + (entry M (P.read x) i).take =
    P.read x i + (entry M (P.read x) i).give

theorem passive (h : Checked P M) (x : X) :
    sum (P.read (tick P x)) + sum (M.leak (P.read x)) = sum (P.read x) := by
  have eq := congrArg sum (funext (h.balance x))
  simp only [entry,sumAdd] at eq
  rw [transpose (M.move (P.read x))] at eq
  omega

variable (x : X)
local notation "v" => stock P x

theorem account (h : Checked P M) : Account P x sum := by
  refine ⟨fun _ _ le bound => totalExact le bound,?_⟩
  intro n
  exact Nat.le.intro (passive P M h (state P x n))

def total (n : Nat) : Nat → Fin d → Fin d → Nat
  | 0, _, _ => 0
  | k+1, i, j => total n k i j + M.move (v (n+k)) i j

def waste (n : Nat) : Nat → Fin d → Nat
  | 0, _ => 0
  | k+1, i => waste n k i + M.leak (v (n+k)) i

theorem ledger (h : Checked P M) (n k : Nat) (i : Fin d) :
    v (n+k) i + sum (total P M x n k i) + waste P M x n k i =
      v n i + sum (fun j => total P M x n k j i) := by
  induction k with
  | zero => simp only [total,waste,sumZero,Nat.add_zero]
  | succ k ih =>
    have step : v (n+k+1) i + (entry M (v (n+k)) i).take =
        v (n+k) i + (entry M (v (n+k)) i).give := h.balance _ _
    simp only [entry] at step
    simp only [total,waste,sumAdd,← Nat.add_assoc]
    omega

def routes := total P M x (start P x) (span P x)
def lost := waste P M x (start P x) (span P x)

theorem circulation (h : Checked P M) : Balance (routes P M x) (lost P M x) := by
  intro i
  have a := ledger P M x h (start P x) (span P x) i
  rw [← returned P x (closed P x (account P M x h)),Nat.add_assoc] at a
  exact (Nat.add_left_cancel a).symm

theorem lossless (h : Checked P M) (i : Fin d) : lost P M x i = 0 :=
  noLoss (circulation P M x h) i

theorem occurrence (n k : Nat) (i j : Fin d) :
    0 < total P M x n k i j ↔ ∃ t, t < k ∧ 0 < M.move (v (n+t)) i j := by
  induction k with
  | zero =>
    refine ⟨fun h => False.elim (Nat.lt_irrefl _ h),?_⟩
    rintro ⟨_,l,_⟩
    exact False.elim (Nat.not_lt_zero _ l)
  | succ k ih =>
    rw [total]
    constructor
    · intro a
      by_cases last : 0 < M.move (v (n+k)) i j
      · exact ⟨k,Nat.lt_succ_self _,last⟩
      obtain ⟨t,l,e⟩ := ih.mp (by omega)
      exact ⟨t,Nat.lt_succ_of_lt l,e⟩
    · rintro ⟨t,l,e⟩
      rcases Nat.eq_or_lt_of_le (Nat.le_of_lt_succ l) with rfl|lt
      · omega
      have := ih.mpr ⟨_,lt,e⟩
      omega

/-- A path in the aggregate graph can initially be in the wrong
temporal order. Each new hop must occur strictly after the last. -/
inductive Later (P : Source X d) (M : Meter d) (x : X) : Nat → Fin d → Fin d → Prop
  | done {n i} : Later P M x n i i
  | hop {n i j k t} : n ≤ t → 0 < M.move (stock P x t) i j →
      Later P M x (t+1) j k → Later P M x n i k

theorem again (h : Checked P M) (c : Complete P) {i j : Fin d}
    (edge : 0 < routes P M x i j) (n : Nat) :
    ∃ t, n ≤ t ∧ 0 < M.move (v t) i j := by
  obtain ⟨t,_,e⟩ := (occurrence P M x _ _ _ _).mp edge
  have b := Nat.le_mul_of_pos_right n (positive P x)
  refine ⟨start P x+t+n*span P x,Nat.le_trans b (Nat.le_add_left _ _),?_⟩
  rwa [laps P x c (closed P x (account P M x h)) t n]

theorem ordered (h : Checked P M) (c : Complete P) {i j : Fin d}
    (p : Path (fun a b => 0 < routes P M x a b) i j) (n : Nat) :
    Later P M x n i j := by
  induction p generalizing n with
  | nil => exact .done
  | cons e _ ih =>
    obtain ⟨t,l,a⟩ := again P M x h c e n
    exact .hop l a (ih (t+1))

theorem feedback (h : Checked P M) (c : Complete P) {i j : Fin d}
    (edge : 0 < routes P M x i j) (n : Nat) :
    ∃ t, n ≤ t ∧ 0 < M.move (v t) i j ∧ Later P M x (t+1) j i := by
  obtain ⟨t,l,a⟩ := again P M x h c edge n
  exact ⟨t,l,a,ordered P M x h c (back (circulation P M x h) edge) _⟩

def word (i : Fin d) (n : Nat) : Nat → List Contact
  | 0 => []
  | k+1 => entry M (v n) i :: word i (n+1) k

theorem paid (h : Checked P M) (i : Fin d) (n k : Nat) :
    Runs (word P M x i n k) (v n i) (v (n+k) i) := by
  induction k generalizing n with
  | zero => rfl
  | succ k ih =>
    have l : (entry M (v n) i).take ≤ v n i := h.funded _ _
    obtain ⟨t,e⟩ := Nat.exists_eq_add_of_le l
    have a : v (n+1) i + (entry M (v n) i).take = v n i + (entry M (v n) i).give :=
      h.balance _ _
    rw [word,Runs]
    refine ⟨t,e,?_⟩
    rw [show (entry M (v n) i).give + t = v (n+1) i by omega,← Nat.add_assoc,Nat.add_right_comm n k 1]
    exact ih _

def cycleWord (i : Fin d) := word P M x i (start P x) (span P x)

theorem repeated (h : Checked P M) (i : Fin d) :
    Runs (cycleWord P M x i) (v (start P x) i) (v (start P x) i) := by
  have a := paid P M x h i (start P x) (span P x)
  rwa [← returned P x (closed P x (account P M x h))] at a

def need (i : Fin d) := (summary (cycleWord P M x i)).take

theorem least (h : Checked P M) (y : Stock d) :
    (∀ i, Runs (cycleWord P M x i) (y i) (y i)) ↔ ∀ i, need P M x i ≤ y i :=
  ⟨fun r i => (returns (repeated P M x h i) _).mp (r i),
   fun b i => (returns (repeated P M x h i) _).mpr (b i)⟩

theorem fullTurnover (h : Checked P M) (i : Fin d) :
    need P M x i = v (start P x) i ↔
      Exhausts (cycleWord P M x i) (v (start P x) i) (v (start P x) i) := by
  apply tight (repeated P M x h i)
  unfold cycleWord
  cases e : span P x with
  | zero => exact False.elim (Nat.ne_of_gt (positive P x) e)
  | succ k => rw [word]; exact List.cons_ne_nil _ _

end UHM.SelfSupply
