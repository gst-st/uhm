import InquiryEventBoundary
set_option autoImplicit false

/-! A release opportunity precedes each proposed wait. The wait is paid
only if taken. The index counts opportunities, while elapsed time is a
sum of durations. Nothing here schedules an event at an accumulation point. -/
namespace OperationalNetwork.Inquiry.WaitingTime
open EventBoundary
variable {T : Type}

def total (C : Clock T) (d : Nat → T) : Nat → T
  | 0 => C.zero
  | n+1 => C.add (total C d n) (d n)

def Quiet (release : Nat → Prop) (n : Nat) := ∀ i, i < n → ¬ release i
def First (release : Nat → Prop) (n : Nat) := Quiet release n ∧ release n

/-- At each still open opportunity either release occurs, or the entire
prefix including this wait fits in the initial budget. Equality is allowed.
No constraint is imposed after the first release. -/
def Legal (C : Clock T) (budget : T) (cost : Nat → T) (release : Nat → Prop) :=
  ∀ n, Quiet release n → release n ∨
    (¬ release n ∧ ¬ C.lt budget (total C cost (n+1)))

variable {C : Clock T} {budget : T} {cost delay : Nat → T} {release : Nat → Prop}

theorem Legal.prefix_cases (law : Legal C budget cost release) (n : Nat) :
    (∃ k, k < n ∧ First release k) ∨
      (Quiet release n ∧ ¬ C.lt budget (total C cost n)) := by
  induction n with
  | zero => exact .inr ⟨fun i h => False.elim (Nat.not_lt_zero i h),C.initial budget⟩
  | succ n ih =>
    rcases ih with ⟨k,lt,first⟩|⟨quiet,_⟩
    · exact .inl ⟨k,Nat.lt_succ_of_lt lt,first⟩
    rcases law n quiet with hit|⟨no,paid⟩
    · exact .inl ⟨n,Nat.lt_succ_self _,quiet,hit⟩
    refine .inr ⟨?_,paid⟩
    intro i lt
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with h|rfl
    · exact quiet i h
    exact no

theorem Legal.paid (law : Legal C budget cost release) {n : Nat} (quiet : Quiet release n) :
    ¬ C.lt budget (total C cost n) := by
  rcases law.prefix_cases n with ⟨k,lt,_,hit⟩|⟨_,paid⟩
  · exact False.elim (quiet k lt hit)
  exact paid

/-- The strategy that waits whenever it can afford to is itself legal. -/
theorem wait_until_overrun (C : Clock T) (budget : T) (cost : Nat → T) :
    Legal C budget cost (fun k => C.lt budget (total C cost (k+1))) := by
  intro k _
  rcases C.compare budget (total C cost (k+1)) with h|h|h
  · exact .inl h
  · have no : ¬ C.lt budget (total C cost (k+1)) := by rw [← h]; exact C.irrefl _
    exact .inr ⟨no,no⟩
  have no : ¬ C.lt budget (total C cost (k+1)) := fun lt => C.irrefl _ (C.trans h lt)
  exact .inr ⟨no,no⟩

/-- Exact finite deadline. At least one proposed prefix has to exceed
the budget. No uniform lower bound on individual prices is needed. -/
theorem deadline_iff (C : Clock T) (budget : T) (cost : Nat → T) (n : Nat) :
    (∀ r, Legal C budget cost r → ∃ k, k < n ∧ First r k) ↔
    ∃ j, j ≤ n ∧ C.lt budget (total C cost j) := by
  constructor
  · intro forced
    obtain ⟨k,lt,_,over⟩ := forced _ (wait_until_overrun C budget cost)
    exact ⟨k+1,lt,over⟩
  rintro ⟨j,le,over⟩ r law
  rcases law.prefix_cases j with ⟨k,lt,first⟩|⟨_,paid⟩
  · exact ⟨k,Nat.lt_of_lt_of_le lt le,first⟩
  exact False.elim (paid over)

/-- At fixed prices and budget, universal eventual release already
has a finite deadline common to all legal choices. -/
theorem eventual_iff (C : Clock T) (budget : T) (cost : Nat → T) :
    (∀ r, Legal C budget cost r → ∃ k, First r k) ↔
    ∃ j, C.lt budget (total C cost j) := by
  constructor
  · intro forced
    obtain ⟨k,_,over⟩ := forced _ (wait_until_overrun C budget cost)
    exact ⟨k+1,over⟩
  rintro ⟨j,over⟩ r law
  obtain ⟨k,_,first⟩ := (deadline_iff C budget cost j).mpr ⟨j,Nat.le_refl _,over⟩ r law
  exact ⟨k,first⟩

def Unbounded (C : Clock T) (delay : Nat → T) :=
  ∀ b, ∃ n, C.lt b (total C delay n)

/-- Units are normalized to a minimum price of one per unit of time.
Only a cumulative lower bound is needed, so early overpayment counts. -/
def CoversTime (C : Clock T) (delay cost : Nat → T) :=
  ∀ n, ¬ C.lt (total C cost n) (total C delay n)

private theorem extend {a b c : T} (lt : C.lt a b) (le : ¬ C.lt c b) : C.lt a c := by
  rcases C.compare b c with h|rfl|h
  · exact C.trans lt h
  · exact lt
  exact False.elim (le h)

/-- Even without divergence, the elapsed duration of every completed
silent prefix is bounded by the initial reserve. -/
theorem Legal.elapsed (law : Legal C budget cost release) (rate : CoversTime C delay cost)
    {n : Nat} (quiet : Quiet release n) : ¬ C.lt budget (total C delay n) :=
  fun over => law.paid quiet (extend over (rate n))

theorem forced (diverges : Unbounded C delay) (rate : CoversTime C delay cost)
    (law : Legal C budget cost release) :
    ∃ k, First release k ∧ ¬ C.lt budget (total C delay k) := by
  obtain ⟨n,over⟩ := diverges budget
  obtain ⟨k,first⟩ := (eventual_iff C budget cost).mpr
    ⟨n,extend over (rate n)⟩ release law
  exact ⟨k,first,law.elapsed rate first.1⟩

namespace Examples
open EventBoundary.Fractions

def drip (n : Nat) : Duration :=
  q ⟨1,(n+1)*(n+2),Nat.mul_pos (Nat.zero_lt_succ _) (Nat.zero_lt_succ _)⟩

def silent (_ : Nat) : Prop := False

theorem positive (n : Nat) : time.lt time.zero (drip n) := by
  change 0*((n+1)*(n+2)) < 1*1
  rw [Nat.zero_mul]
  exact Nat.zero_lt_succ _

private theorem square (n : Nat) : n*(n+2)+1 = (n+1)*(n+1) := by
  rw [Nat.mul_succ n (n+1),Nat.add_assoc,Nat.succ_mul]

/-- The sum of 1/((i+1)(i+2)) for i < n is exactly n/(n+1). -/
theorem partial_sum (n : Nat) :
    total time drip n = q ⟨n,n+1,Nat.zero_lt_succ _⟩ := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [total,ih]
    apply Quotient.sound
    change (n*((n+1)*(n+2))+1*(n+1))*(n+2) = (n+1)*((n+1)*((n+1)*(n+2)))
    calc
      _ = (n*(n+2)+1)*(n+1)*(n+2) := by rw [Nat.add_mul (n*(n+2)) 1 (n+1)]; ac_rfl
      _ = _ := by rw [square]; ac_rfl

theorem below_one (n : Nat) : time.lt (total time drip n) one := by
  rw [partial_sum]
  change n*1 < 1*(n+1)
  rw [Nat.mul_one,Nat.one_mul]
  exact Nat.lt_succ_self _

/-- Any rational strictly below one is exceeded by a finite partial sum. -/
theorem cofinal (b : Duration) (small : time.lt b one) :
    ∃ n, time.lt b (total time drip n) := by
  revert small
  refine Quotient.inductionOn b fun a h => ?_
  change a.num*1 < 1*a.den at h
  rw [Nat.mul_one,Nat.one_mul] at h
  refine ⟨a.num+1,?_⟩
  rw [partial_sum]
  change a.num*(a.num+2) < (a.num+1)*a.den
  exact Nat.le_trans (Nat.le_of_eq (square _)) (Nat.mul_le_mul_left _ h)

/-- The exact smallest budget for eternal silence on the indexed path.
No partial sum attains that budget. -/
theorem budget_iff (b : Duration) : Legal time b drip silent ↔ ¬ time.lt b one := by
  constructor
  · intro law low
    obtain ⟨n,over⟩ := cofinal b low
    exact law.paid (n := n) (fun _ _ h => h) over
  intro enough n _
  exact .inr ⟨fun h => h,fun over => enough (time.trans over (below_one _))⟩

/-- Every delay is positive and paid at unit rate. Infinitely many waits
fit into one time unit, so the divergence premise of forced matters. -/
theorem zeno :
    (∀ n, time.lt time.zero (drip n)) ∧ CoversTime time drip drip ∧
    Legal time one drip silent ∧ ¬ Unbounded time drip := by
  refine ⟨positive,fun _ => time.irrefl _,(budget_iff one).mpr (time.irrefl _),?_⟩
  intro diverges
  obtain ⟨n,h⟩ := diverges one
  exact time.irrefl _ (time.trans h (below_one n))

def unitWait (_ : Nat) := one

theorem unbounded_units : Unbounded time unitWait := by
  have count (n : Nat) : total time unitWait n = q ⟨n,1,by decide⟩ := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [total,ih]
      apply Quotient.sound
      change (n*1+1*1)*1 = (n+1)*(1*1)
      simp only [Nat.mul_one]
  intro b
  refine Quotient.inductionOn b fun a => ⟨a.num+1,?_⟩
  rw [count]
  change a.num*1 < (a.num+1)*a.den
  rw [Nat.mul_one]
  exact Nat.lt_of_lt_of_le (Nat.lt_succ_self _) (Nat.le_mul_of_pos_right _ a.pos)

/-- Keep the prices, replace the delays by unit durations. Each charge is
strictly positive, yet silence is now affordable for unbounded time. -/
theorem positive_only :
    Unbounded time unitWait ∧ (∀ n, time.lt time.zero (drip n)) ∧
    Legal time one drip silent ∧ ¬ CoversTime time unitWait drip := by
  refine ⟨unbounded_units,positive,zeno.2.2.1,?_⟩
  intro rate
  obtain ⟨_,⟨_,hit⟩,_⟩ := forced unbounded_units rate zeno.2.2.1
  exact hit

end Examples

end OperationalNetwork.Inquiry.WaitingTime
