import InquiryIsotropy
import InquiryProduct
set_option autoImplicit false

/-! A symmetric contact on two ordered pairs of bits. The translation
between the two four-site descriptions keeps the order of all four sites.
Only after the common contact do we exchange the two sites inside each pair. -/
namespace OperationalNetwork.Inquiry.Port

def toState (q : Product.Four) : Branching.State 4
  | 0 => q.1
  | 1 => q.2.1
  | 2 => q.2.2.1
  | 3 => q.2.2.2

def ofState (s : Branching.State 4) : Product.Four := (s 0,s 1,s 2,s 3)

theorem of_to (q : Product.Four) : ofState (toState q) = q := rfl

theorem to_of (s : Branching.State 4) : toState (ofState s) = s := by
  funext i
  have all : ∀ j : Fin 4, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by decide
  rcases all i with rfl|rfl|rfl|rfl <;> rfl

theorem weight_state (q : Product.Four) :
    Branching.weight (toState q) = Product.weight q := by
  rcases q with ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

theorem flip_state (q : Product.Four) :
    toState (Product.flip q) = Branching.invert (toState q) := by
  funext i
  have all : ∀ j : Fin 4, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by decide
  rcases all i with rfl|rfl|rfl|rfl <;> rfl

/-- The contact in the product-law calculation is precisely the
nonidentity isotropic step in dimension four. -/
theorem step_middle (q : Product.Four) :
    toState (Product.step q) = Branching.middle (toState q) := by
  rw [Product.step,Branching.middle,weight_state]
  by_cases two : Product.weight q = 2
  · rw [ite_eq_left two,ite_eq_left (by omega),flip_state]
  rw [ite_eq_right two,ite_eq_right (by omega)]

theorem middle_step (s : Branching.State 4) :
    ofState (Branching.middle s) = Product.step (ofState s) := by
  have eq := step_middle (ofState s)
  rw [to_of] at eq
  rw [← eq,of_to]

abbrev Pair := Bool × Bool

def Uniform (a : Pair) := a.1 = a.2

instance (a : Pair) : Decidable (Uniform a) := inferInstanceAs (Decidable (a.1 = a.2))

def flip (a : Pair) : Pair := (!a.1,!a.2)

def pack (a b : Pair) : Product.Four := (a.1,a.2,b.1,b.2)

def crossed (q : Product.Four) : Pair × Pair := ((q.2.1,q.1),(q.2.2.2,q.2.2.1))

def contact (a b : Pair) := crossed (Product.step (pack a b))

theorem contact_middle (a b : Pair) :
    contact a b = crossed (ofState (Branching.middle (toState (pack a b)))) := by
  rw [← step_middle,of_to]
  rfl

theorem preserves (a b : Pair) :
    Product.weight (pack (contact a b).1 (contact a b).2) = Product.weight (pack a b) := by
  have same (q : Product.Four) :
      Product.weight (pack (crossed q).1 (crossed q).2) = Product.weight q := by
    simp only [Product.weight,pack,crossed]
    omega
  exact (same _).trans (Product.preserves _)

/-- All sixteen inputs. Equal uniform pairs are included in the exchange
case, where swapping them is observationally the identity. -/
theorem table (a b : Pair) :
    contact a b =
      if Uniform a then
        if Uniform b then (b,a) else (a,flip b)
      else
        if Uniform b then (flip a,b) else (a,b) := by
  rcases a with ⟨x,y⟩
  rcases b with ⟨z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;> rfl

theorem symmetric (a b : Pair) : contact b a = (contact a b).swap := by
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;> simp [table,ha,hb,Prod.swap]

private theorem flip_ne (a : Pair) : flip a ≠ a := by
  intro eq
  exact (Bool.not_eq_self a.1).mp (congrArg Prod.fst eq)

private theorem flip_twice (a : Pair) : flip (flip a) = a := by simp [flip]

theorem flip_uniform (a : Pair) : Uniform (flip a) ↔ Uniform a := by
  simp [Uniform,flip]

/-- A contact can change the values while preserving the equality status
at each port separately. The two roles therefore persist under repetition. -/
theorem preserves_roles (a b : Pair) :
    (Uniform (contact a b).1 ↔ Uniform a) ∧ (Uniform (contact a b).2 ↔ Uniform b) := by
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;> simp [table,ha,hb,flip_uniform]

theorem involutive (a b : Pair) :
    contact (contact a b).1 (contact a b).2 = (a,b) := by
  rw [table a b]
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;>
    simp [table,ha,hb,flip_uniform,flip_twice]

/-- The left pair is an unchanged control and the right pair changes
exactly when the left pair alone has equal bits. -/
theorem right_changes_iff (a b : Pair) :
    (contact a b).1 = a ∧ (contact a b).2 ≠ b ↔ Uniform a ∧ ¬ Uniform b := by
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;>
    simp [table,ha,hb,flip_ne]
  exact fun eq => eq.symm

theorem left_changes_iff (a b : Pair) :
    (contact a b).1 ≠ a ∧ (contact a b).2 = b ↔ ¬ Uniform a ∧ Uniform b := by
  have h := right_changes_iff b a
  rw [symmetric a b] at h
  exact and_comm.trans (h.trans and_comm)

theorem one_changes_iff (a b : Pair) :
    ((contact a b).1 = a ∧ (contact a b).2 ≠ b) ∨
      ((contact a b).1 ≠ a ∧ (contact a b).2 = b) ↔
    (Uniform a ∧ ¬ Uniform b) ∨ (¬ Uniform a ∧ Uniform b) :=
  or_congr (right_changes_iff a b) (left_changes_iff a b)

theorem both_change_iff (a b : Pair) :
    (contact a b).1 ≠ a ∧ (contact a b).2 ≠ b ↔ Uniform a ∧ Uniform b ∧ a ≠ b := by
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;> simp [table,ha,hb]
  exact fun ne => Ne.symm ne

theorem fixed_iff (a b : Pair) :
    contact a b = (a,b) ↔ a = b ∨ (¬ Uniform a ∧ ¬ Uniform b) := by
  by_cases eq : a = b
  · subst b
    by_cases ha : Uniform a <;> simp [table,ha]
  by_cases ha : Uniform a <;> by_cases hb : Uniform b <;> simp [table,ha,hb,eq,flip_ne]

def source (x r : Bool) : Pair := (!(x ^^ r),r)

def signal (y : Bool) : Pair := (y,!y)

theorem source_uniform (x r : Bool) : Uniform (source x r) ↔ x = true := by
  cases x <;> cases r <;> decide

theorem signal_mixed (y : Bool) : ¬ Uniform (signal y) := by
  cases y <;> decide

/-- The mask bit is arbitrary. The same symmetric rule preserves the
whole source pair and adds its equality bit to the other pair modulo two. -/
theorem xor_contact (x r y : Bool) :
    contact (source x r) (signal y) = (source x r,signal (x ^^ y)) := by
  cases x <;> simp [table,source_uniform,signal_mixed]
  simp [flip,signal]

theorem xor_reversed (x r y : Bool) :
    contact (signal y) (source x r) = (signal (x ^^ y),source x r) := by
  rw [symmetric,xor_contact]
  rfl

#print axioms step_middle
#print axioms middle_step
#print axioms contact_middle
#print axioms preserves
#print axioms table
#print axioms symmetric
#print axioms preserves_roles
#print axioms involutive
#print axioms one_changes_iff
#print axioms both_change_iff
#print axioms fixed_iff
#print axioms xor_contact
#print axioms xor_reversed
end OperationalNetwork.Inquiry.Port
