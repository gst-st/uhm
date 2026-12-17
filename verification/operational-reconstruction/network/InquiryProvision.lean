import Std
set_option autoImplicit false

/-! A witness that a resource would be admissible does not own the
resource. A debit precedes the return. Failed calls are not padded. -/
namespace OperationalNetwork.Inquiry.Provision
variable {X : Type}

structure Ledger (X : Type) where
  step : X → X
  debit : X → Nat
  credit : X → Nat

variable (g : Ledger X)

def pay (x : X) (b : Nat) := b - g.debit x + g.credit x

def run : Nat → X → Nat → Option (X × Nat)
  | 0,x,b => some (x,b)
  | n+1,x,b =>
    if g.debit x ≤ b then run n (g.step x) (pay g x b) else none

/-- Minimal prepayment. Tomorrow's credit cannot fund today's debit. -/
def need : Nat → X → Nat
  | 0,_ => 0
  | n+1,x => g.debit x + (need n (g.step x) - g.credit x)

theorem sufficient (n : Nat) (x : X) (b : Nat) :
    (∃ z, run g n x b = some z) ↔ need g n x ≤ b := by
  induction n generalizing x b with
  | zero => exact iff_of_true ⟨_,rfl⟩ (Nat.zero_le _)
  | succ n ih =>
    rw [run,need]
    split
    · rename_i paid
      rw [ih,pay,← Nat.sub_le_iff_le_add, Nat.add_comm (g.debit x)]
      exact ⟨Nat.add_le_of_le_sub paid,Nat.le_sub_of_add_le⟩
    · rename_i lt
      exact ⟨fun ⟨_,e⟩ => (nomatch e),fun le => False.elim (lt (Nat.le_trans (Nat.le_add_right _ _) le))⟩

theorem push (F : X → X) (n : Nat) (x : X) :
    Nat.repeat F n (F x) = Nat.repeat F (n+1) x := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg F ih

theorem realized (n : Nat) (x : X) (b : Nat) (z : X × Nat)
    (ok : run g n x b = some z) : z.1 = Nat.repeat g.step n x := by
  induction n generalizing x b with
  | zero => exact congrArg Prod.fst (Option.some.inj ok.symm)
  | succ n ih =>
    rw [run] at ok
    split at ok
    · exact (ih _ _ ok).trans (push _ _ _)
    contradiction

def Forever (x : X) (b : Nat) := ∀ n, ∃ z, run g n x b = some z

def Closed (I : X → Nat → Prop) :=
  ∀ x b, I x b → g.debit x ≤ b ∧ I (g.step x) (pay g x b)

theorem viable : Closed g (Forever g) := by
  intro x b safe
  have paid := (sufficient g 1 x b).mp (safe 1)
  rw [need,need,Nat.zero_sub,Nat.add_zero] at paid
  refine ⟨paid,fun n => ?_⟩
  have more := safe (n+1)
  rwa [run,ite_eq_left paid] at more

theorem invariant (x : X) (b : Nat) :
    Forever g x b ↔ ∃ I, I x b ∧ Closed g I := by
  refine ⟨fun h => ⟨_,h,viable g⟩,?_⟩
  rintro ⟨I,init,closed⟩ n
  induction n generalizing x b with
  | zero => exact ⟨_,rfl⟩
  | succ n ih =>
    obtain ⟨paid,more⟩ := closed x b init
    rw [run,ite_eq_left paid]
    exact ih _ _ more

/-- Tariffs determined by preserved organization have constant net
loss along a certified orbit. -/
theorem stationary (x : X) (n : Nat)
    (cost : ∀ y, g.debit (g.step y) = g.debit y)
    (back : ∀ y, g.credit (g.step y) = g.credit y) :
    need g (n+1) x = g.debit x + n * (g.debit x - g.credit x) := by
  induction n generalizing x with
  | zero => simp [need]
  | succ n ih =>
    rw [need,ih,cost,back,Nat.succ_mul]
    by_cases h : g.debit x ≤ g.credit x
    · simp [Nat.sub_eq_zero_of_le h]
    rw [Nat.add_comm (g.debit x) (n * _),Nat.add_sub_assoc (Nat.le_of_not_ge h)]

theorem steady (x : X) (b : Nat)
    (cost : ∀ y, g.debit (g.step y) = g.debit y)
    (back : ∀ y, g.credit (g.step y) = g.credit y) :
    Forever g x b ↔ g.debit x ≤ b ∧ g.debit x ≤ g.credit x := by
  constructor
  · intro h
    have u := (sufficient g (b+2) x b).mp (h _)
    rw [stationary g x (b+1) cost back] at u
    refine ⟨(viable g x b h).1,Nat.le_of_not_gt (fun lt => ?_)⟩
    have bad := Nat.mul_le_mul_left (b+1) (Nat.sub_pos_of_lt lt)
    rw [Nat.mul_one] at bad
    exact Nat.not_succ_le_self b (Nat.le_trans bad (Nat.le_trans (Nat.le_add_left _ _) u))
  rintro ⟨init,gain⟩ (_|n)
  · exact ⟨_,rfl⟩
  apply (sufficient g _ _ _).mpr
  rw [stationary g x n cost back,Nat.sub_eq_zero_of_le gain,Nat.mul_zero,Nat.add_zero]
  exact init
end OperationalNetwork.Inquiry.Provision
