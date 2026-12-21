import ActicaReciprocalChoice
import ActicaMovingGoal
set_option autoImplicit false

/-! A wired source. The load is never used as the controller's input
or as a command. The only feedback wire carries refusal. -/
namespace UHM.LearningLoop
open OperationalNetwork.Inquiry Threshold Point
open ReciprocalChoice

def hit (b s : Nat) := if s ≤ b then s+1 else s
def refused (b s : Nat) := decide (hit b s = s)

theorem bit (b s : Nat) : refused b s = true ↔ b < s := by
  unfold refused
  rw [decide_eq_true_iff]
  unfold hit
  split
  · rename_i le
    exact ⟨fun e => False.elim (Nat.succ_ne_self _ e),
      fun lt => False.elim (Nat.not_le_of_gt lt le)⟩
  exact ⟨fun _ => Nat.lt_of_not_ge (by assumption),fun _ => rfl⟩

theorem physical (b s : Nat) :
    (ActicaProduction.plant 1).ev (cell b) (cell s) = some (cell (hit b s)) ∧
    ActicaProduction.next 1 (cell b) = some (cell (hit b b)) ∧
    Iteration.refusal ((b : Int)+1) (cell s) = refused b s := by
  have ev (u v : Nat) : law 1 (cell u) (cell v) = cell (hit u v) := by
    simp only [law,applyAt,shift,hit]
    split <;> split <;> first | omega | exact congrArg cell (by omega)
  exact ⟨congrArg some (ev b s),congrArg some (ev b b),
    Bool.eq_iff_iff.mpr (by rw [Iteration.reached,bit]; exact Int.add_one_le_iff.trans Int.ofNat_lt)⟩

theorem route (b s : Nat) (back : hit s b ≠ b) :
    let f := Fires (fun i => i+1)
    (Grow f b s ↔ refused b s = true) ∧ (Probe f b s ↔ refused b s = false) := by
  have h : b ≤ s := by unfold hit at back; split at back <;> omega
  simp only [Grow,Probe,lookup,Bool.eq_false_iff,Ne,bit]
  constructor <;> constructor <;> intro e
  · exact by omega
  · exact ⟨by omega,by omega⟩
  · exact fun lt => by omega
  · exact ⟨by omega,by omega⟩

/-- The two successors coincide. Sampling only after the contact loses the cut. -/
theorem erasure (i : Nat) :
    hit i i = hit i (i+1) ∧ refused i i ≠ refused i (i+1) := by
  constructor
  · unfold hit
    rw [ite_eq_left (Nat.le_refl _),ite_eq_right (Nat.not_succ_le_self _)]
  intro eq
  exact Nat.lt_irrefl _ ((bit _ _).mp (eq.trans ((bit _ _).mpr (Nat.lt_succ_self i))))

/-- Even the entire resulting load is inadequate if sampled too late.
At each level the two trials require opposite routing decisions. -/
theorem late (i : Nat) (choose : Nat → Nat → Bool) :
    ¬ ∀ s, i ≤ s → choose i (hit i s) = refused i s := by
  intro correct
  have e := correct i (Nat.le_refl _)
  rw [(erasure i).1,correct (i+1) (Nat.le_succ _)] at e
  exact (erasure i).2 e.symm

structure State where
  handle : Nat
  load : Nat
  count : Nat
  prev : Bool

def start (w : Nat) : State := ⟨0,w,0,true⟩

def tick (x : State) : State :=
  let b := x.handle
  let s := x.load
  let r := refused b s
  ⟨if r then hit b b else b, hit b s,
   if r && x.prev then hit x.count x.count else x.count, r⟩

def after (w : Nat) : Nat → State
  | 0 => start w
  | t+1 => tick (after w t)

theorem seek (w t : Nat) (h : t ≤ w) : after w t = ⟨t,w,t,true⟩ := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [after,ih (Nat.le_of_succ_le h)]
    simp [tick,refused,hit,Nat.not_le_of_gt (show t < w from h)]

theorem track (w k : Nat) :
    after w (w+2*k) = ⟨w+k,w+k,w,true⟩ ∧
    after w (w+2*k+1) = ⟨w+k,w+k+1,w,false⟩ := by
  have same : after w (w+2*k) = ⟨w+k,w+k,w,true⟩ := by
    induction k with
    | zero => exact seek w w (Nat.le_refl _)
    | succ k ih =>
      rw [show w+2*(k+1) = w+2*k+1+1 by omega,after,after,ih]
      simp only [tick,refused,hit, Nat.le_refl,ite_eq_left,
        ite_eq_right (Nat.not_succ_le_self _),decide_eq_false (Nat.succ_ne_self _),
        Bool.false_and,Bool.and_false,Bool.false_eq_true,ite_false]
      rfl
  exact ⟨same,by rw [after,same]; simp only [tick,refused,hit,Nat.le_refl,
    ite_true,decide_eq_false (Nat.succ_ne_self _),Bool.false_and,Bool.false_eq_true,ite_false]⟩

theorem record (w t : Nat) : (after w t).count = min t w := by
  by_cases h : t ≤ w
  · rw [seek w t h,Nat.min_eq_left h]
  rw [Nat.min_eq_right (by omega : w ≤ t)]
  let k := (t-w)/2
  have e : t = w+2*k ∨ t = w+2*k+1 := by unfold k; omega
  rcases e with e|e
  · rw [e,(track w k).1]
  rw [e,(track w k).2]

theorem partition (w v t : Nat) :
    (after w t).count = (after v t).count ↔ w = v ∨ t ≤ w ∧ t ≤ v := by
  rw [record,record]
  constructor
  · intro e
    by_cases h : w = v
    · exact .inl h
    exact .inr ⟨by omega,by omega⟩
  rintro (rfl|⟨a,b⟩)
  · rfl
  rw [Nat.min_eq_left a,Nat.min_eq_left b]

theorem continues (w n : Nat) :
    ∃ t, n ≤ t ∧ n ≤ (after w t).handle ∧ n ≤ (after w t).load ∧
      (after w t).prev = true ∧ (after w (t+1)).prev = false := by
  refine ⟨w+2*n,by omega,?_⟩
  rw [(track w n).1,(track w n).2]
  exact ⟨Nat.le_add_left _ _,Nat.le_add_left _ _,rfl,rfl⟩

end UHM.LearningLoop
