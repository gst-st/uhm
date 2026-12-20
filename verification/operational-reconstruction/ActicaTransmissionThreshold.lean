import ActicaInheritance
set_option autoImplicit false

/-! The boundary is a comparison of two counts of actual successors.
The common number of contacts, admission pattern and program can vary. -/
namespace UHM.Source.Feedback.Transmission.Trial
open OperationalNetwork.Inquiry.Brood Stream
variable (e : Trial) {a b d : Nat}

theorem control_step (t : Nat) :
    e.control (t+1) = e.B t * e.control t := by
  rw [(e.paired (t+1)).1,(e.paired t).1,count,Nat.zero_add,Nat.mul_comm]

/-- A supersolution controls all future advantage. K is a price per
remaining distinct carrier, independent of the two evolving censuses. -/
theorem cap (K : Nat) (budget : ∀ t, e.D t + K * e.A t ≤ e.B t * K) (t : Nat) :
    e.size t + K * e.kept t ≤ (1+K) * e.control t := by
  induction t with
  | zero => simp [size,kept,cohort,population,control,distinct,initial_gain]
  | succ t ih =>
    rw [(e.balance t).1,(e.balance t).2,e.control_step]
    calc
      _ = e.B t * e.size t + (e.D t + K * e.A t) * e.kept t := by
        rw [Nat.add_mul,Nat.mul_assoc K,Nat.add_assoc]
      _ ≤ e.B t * e.size t + (e.B t * K) * e.kept t :=
        Nat.add_le_add_left (Nat.mul_le_mul_right _ (budget t)) _
      _ = e.B t * (e.size t + K * e.kept t) := by rw [Nat.mul_add,Nat.mul_assoc]
      _ ≤ _ := by rw [Nat.mul_left_comm (1+K)];exact Nat.mul_le_mul_left _ ih

theorem blocked (K : Nat) (budget : ∀ t, e.D t + K * e.A t ≤ e.B t * K) :
    ¬ e.Advantage := by
  intro win
  obtain ⟨t,h⟩ := win (1+K)
  exact Nat.not_lt_of_ge (Nat.le_trans (Nat.le_add_right _ _) (e.cap K budget t))
    (h t (Nat.le_refl _))

/-- The transmitted stock can shrink as a *fraction* of all descendants.
It need only keep pace with the control, given recurring substantial
opportunities. This estimate uses the latter at each round. -/
theorem linear (K : Nat) (net : ∀ t, e.B t ≤ e.A t)
    (access : ∀ t, e.B t ≤ K * e.D t) (t : Nat) :
    e.control t ≤ e.kept t ∧ t * e.control t ≤ K * e.size t := by
  induction t with
  | zero =>
    simp [control,kept,cohort,population,distinct,initial_gain]
  | succ t ih =>
    rw [e.control_step,(e.balance t).1,(e.balance t).2]
    refine ⟨Nat.mul_le_mul (net t) ih.1,?_⟩
    rw [Nat.succ_mul,Nat.mul_add]
    apply Nat.add_le_add
    · rw [Nat.mul_left_comm, Nat.mul_left_comm K]
      exact Nat.mul_le_mul_left _ ih.2
    rw [← Nat.mul_assoc K]
    exact Nat.mul_le_mul (access t) ih.1

theorem grows (K : Nat) (live : ∀ t, 0 < e.B t) (net : ∀ t, e.B t ≤ e.A t)
    (access : ∀ t, e.B t ≤ K * e.D t) : e.Advantage := by
  intro k
  refine ⟨K*k+1,fun t late => ?_⟩
  have pos : 0 < e.control t := by rw [(e.paired t).1];exact positive _ 0 t live
  have lt := Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right late pos)
    (e.linear K net access t).2
  rw [Nat.mul_assoc] at lt
  exact Nat.lt_of_not_ge fun bad => Nat.not_lt_of_ge (Nat.mul_le_mul_left K bad) lt

/-- Stationary *counts* suffice. Neither programs nor physical partners
are required to stay identical. The equality case is included. -/
theorem threshold (rates : ∀ t, e.B t = b ∧ e.D t = d ∧ e.A t = a) :
    e.Advantage ↔ 0 < b ∧ 0 < d ∧ b ≤ a := by
  constructor
  · intro win
    obtain ⟨t,_,h,_⟩ := e.pressure win 0
    rw [(rates t).2.1] at h
    refine ⟨(rates 0).1 ▸ e.open_room win 0,h,Nat.le_of_not_gt fun lt => ?_⟩
    apply e.blocked d _ win
    intro k
    rw [(rates k).1,(rates k).2.1,(rates k).2.2,Nat.mul_comm d a,Nat.add_comm,← Nat.succ_mul]
    exact Nat.mul_le_mul_right d lt
  rintro ⟨p,h,le⟩
  apply e.grows b <;> intro t
  · rwa [(rates t).1]
  · rwa [(rates t).1,(rates t).2.2]
  rw [(rates t).1,(rates t).2.1]
  exact Nat.le_mul_of_pos_right b h
end UHM.Source.Feedback.Transmission.Trial
