import ActicaWorkMotion
import ActicaWorkControl
set_option autoImplicit false

namespace UHM.Work.Scale
open Powered Development
open MathFoundations.Autogeny.ActionObservation

variable {X O V Y : Type} {P : System X X O V} {R : X → X → Prop}
    {work : Work X} {x : Nat → X} {p : Nat → Bool}

theorem unbounded (recur : ∀ i, ∃ j, i ≤ j ∧ p j = true) (k : Nat) :
    ∃ n, k ≤ issued p n := by
  have later {i j : Nat} (le : i ≤ j) : issued p i ≤ issued p j := by
    induction le with
    | refl => exact Nat.le_refl _
    | step _ ih => exact Nat.le_trans ih (Nat.le_add_right _ _)
  induction k with
  | zero => exact ⟨0,Nat.zero_le _⟩
  | succ k ih =>
    obtain ⟨i,hi⟩ := ih
    obtain ⟨j,le,hj⟩ := recur i
    refine ⟨j+1,?_⟩
    rw [issued,hj]
    exact Nat.succ_le_succ (Nat.le_trans hi (later le))

def total (input : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => total input n + input n

/-- The prescribed load consumes at least one fixed unit on each
successful call. The medium and the source may be correlated. -/
theorem imports (W : Wired work P) (L : OrderLaw P R)
    (up : R (P.step (x 0) (x 0)) (x 0))
    (move : ∀ i, x (i+1) = (work (x i) (p i).toNat).getD (x i))
    (develop : Continues R x)
    {T : Menu Y} {E : Y → Nat} (storage : store T E)
    (s : Nat → Y) (e : Nat → Offer Y) (allowed : ∀ i, e i ∈ T (s i))
    (next : ∀ i, (e i).dst = s (i+1)) (cost : ∀ i, (p i).toNat ≤ (e i).out) :
    ∀ b, ∃ n, b < total (fun i => (e i).supplied) n := by
  have law (n) : issued p n + E (s n) ≤ E (s 0) + total (fun i => (e i).supplied) n := by
    induction n with
    | zero => simp [issued,total]
    | succ n ih =>
      have h := storage _ _ (allowed n)
      rw [next] at h
      have := cost n
      rw [issued,total]
      omega
  intro b
  have recur := ((stream (p := p) W L up move).mp develop).2
  obtain ⟨n,h⟩ := unbounded recur (b+E (s 0)+1)
  have := law n
  exact ⟨n,by omega⟩

/-- Even an adaptive controller cannot fund more paid calls than
the extractable stock. Every prefix, not just the terminal balance,
has to be feasible. -/
theorem port_limit (s : Nat → ReturnPort.Body) (e : Nat → Offer ReturnPort.Body)
    (allowed : ∀ i, e i ∈ Port.table (s i)) (next : ∀ i, (e i).dst = s (i+1))
    (cost : ∀ i, (p i).toNat ≤ (e i).out) (n : Nat) :
    issued p n + Port.capacity (s n) ≤ Port.capacity (s 0) := by
  induction n with
  | zero => rw [issued,Nat.zero_add]; exact Nat.le_refl _
  | succ n ih =>
    have h := Port.storage _ _ (allowed n)
    have free : (e n).supplied = 0 := by
      have cases := allowed n
      simp [Port.table] at cases
      rcases cases with eq|eq <;> rw [eq] <;> rfl
    rw [next,free,Nat.zero_add] at h
    rw [issued]
    exact Nat.le_trans (Nat.le_of_eq (Nat.add_assoc _ _ _))
      (Nat.le_trans (Nat.add_le_add_left
        (Nat.le_trans (Nat.add_le_add_right (cost n) _) h) _) ih)

/-- Change of unit, not creation. The remaining share is split
symmetrically into b pieces. One stays, the other b-1 are spent.
All earlier transfers are re-expressed in the new denominator. -/
def spent (b : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => b * spent b n + (b-1)

theorem balance (b : Nat) (hb : 1 < b) (n : Nat) : spent b n + 1 = b^n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [spent,Nat.pow_succ,Nat.mul_comm (b^n),← ih,Nat.mul_add,Nat.mul_one]
    omega

theorem refines (b : Nat) (hb : 1 < b) (n : Nat) :
    spent b n < b^n ∧ b * spent b n < spent b (n+1) := by
  have := balance b hb n
  rw [spent]
  exact ⟨by omega,by omega⟩

/-- For every proposed fixed minimum 1/k of the initial stock,
at some step even the entire residual is strictly smaller. -/
theorem no_floor (b : Nat) (hb : 1 < b) (k : Nat) : ∃ n, k < b^n := by
  refine ⟨k,?_⟩
  induction k with
  | zero => exact Nat.zero_lt_one
  | succ k ih =>
    rw [Nat.pow_succ]
    have le := Nat.mul_le_mul_left (b^k) hb
    omega

open OperationalNetwork.Inquiry.Threshold Point

structure Fine where
  state : Point
  denominator : Nat
  used : Nat

def release (b : Nat) (s : Fine) := b * (s.denominator - s.used) - 1

/-- The product consumes the actual number of granted subunits. The
receiver accepts any positive grant regardless of the new unit size. -/
def pay (b : Nat) (s : Fine) : Fine :=
  let r := release b s
  ⟨(actual 1 s.state r).getD s.state, b*s.denominator, b*s.used+r⟩

def ledger (b n : Nat) : Fine := ⟨cell n,b^n,spent b n⟩

theorem allocation (b : Nat) (hb : 1 < b) (n : Nat) :
    release b (ledger b n) = b-1 := by
  have h := balance b hb n
  have residual : b^n - spent b n = 1 := by omega
  simp only [release,ledger,residual,Nat.mul_one]

theorem split_source (b : Nat) (hb : 1 < b) (n : Nat) :
    Nat.repeat (pay b) n ⟨cell 0,1,0⟩ = ledger b n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change pay b (Nat.repeat (pay b) n ⟨cell 0,1,0⟩) = _
    rw [ih,pay,allocation b hb n]
    have eq : actual 1 (cell n) (b-1) = some (cell ((n : Int)+1)) := by
      change (if b-1 = 0 then none else some (closed 1 (cell n))) = _
      rw [ite_eq_right (by omega),(OperationalNetwork.Inquiry.Iteration.bilateral n).1]
    simp only [ledger,eq,Option.getD_some,spent,Nat.pow_succ,Int.natCast_succ]
    rw [Nat.mul_comm b (b^n)]

theorem indivisible (s : Point) : pay 1 ⟨s,1,0⟩ = ⟨s,1,0⟩ := rfl

end UHM.Work.Scale
