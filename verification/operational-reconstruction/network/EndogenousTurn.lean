import EndogenousTour
set_option autoImplicit false

/-! A port choosing the direction of a reversible motion.
The controller has no separate phase or writable register. -/
namespace UHM.EndogenousTurn
open OperationalNetwork.Bell
open EffectRetention (plus)
variable {X : Type} (F G : X → X) (b : X → Bool)

def go (v : Bool) := if v then F else G
def drive (x : X) := go F G (b x) x
local notation "D" => drive F G b

def Locked (x : X) := D (D x) = x ∧ b (D x) ≠ b x

theorem persists {x : X} (hit : Locked F G b x) (n : Nat) :
    Locked F G b (orbit D n x) := by
  induction n with
  | zero => exact hit
  | succ n ih =>
    rw [orbit]
    exact ⟨congrArg D ih.1,by rw [ih.1]; exact Ne.symm ih.2⟩

variable (gf : ∀ x, G (F x) = x) (fg : ∀ x, F (G x) = x)
include gf fg

theorem lock {x : X} (flip : b (D x) ≠ b x) : Locked F G b x := by
  refine ⟨?_,flip⟩
  have h : b (D x) = !(b x) := by
    exact (show ∀ a c : Bool, a ≠ c → a = !c by decide) _ _ flip
  change go F G (b (D x)) (D x) = x
  rw [h]
  cases u : b x <;> simp only [drive,go,u,Bool.not_false,Bool.not_true,ite_true,
    Bool.false_eq_true,ite_false,gf,fg]

theorem firstChange (x : X) (j : Nat)
    (change : b (orbit (go F G (b x)) j x) ≠ b x) :
    Locked F G b (orbit D (j-1) x) := by
  induction j generalizing x with
  | zero => exact False.elim (change rfl)
  | succ j ih =>
    by_cases same : b (D x) = b x
    · have next : b (orbit (go F G (b (D x))) j (D x)) ≠ b (D x) := by
        rw [same]
        change b (orbit (go F G (b x)) j (orbit (go F G (b x)) 1 x)) ≠ b x
        rw [plus,Nat.add_comm]
        exact change
      cases j with
      | zero => exact False.elim (next rfl)
      | succ j =>
        have h := ih (D x) next
        change Locked F G b (orbit D j (orbit D 1 x)) at h
        rw [plus,Nat.add_comm] at h
        exact h
    · exact persists F G b (lock F G b gf fg same) _

omit fg in
theorem inverse (j : Nat) (x : X) : orbit G j (orbit F j x) = x := by
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [Nat.add_comm j 1,← plus G,Nat.add_comm 1 j]
    change orbit G j (G (F (orbit F j x))) = x
    rw [gf,ih]

/-- A single contrasting position somewhere on the forward orbit suffices,
even if the initial reading selects the reverse direction. -/
theorem settle {x : X} {n j : Nat} (lap : orbit F n x = x) (lt : j < n)
    (contrast : b (orbit F j x) ≠ b x) :
    Locked F G b (orbit D (n-2) x) := by
  have pos : 0 < j := Nat.pos_of_ne_zero (fun eq => contrast (eq ▸ rfl))
  have witness : ∃ k < n, b (orbit (go F G (b x)) k x) ≠ b x := by
    cases u : b x with
    | true => exact ⟨j,lt,by rw [u] at contrast; exact contrast⟩
    | false =>
      have back := inverse F G gf (n-j) (orbit F j x)
      rw [plus,Nat.add_sub_of_le (Nat.le_of_lt lt),lap] at back
      refine ⟨n-j,by omega,?_⟩
      change b (orbit G (n-j) x) ≠ false
      rw [back,← u]
      exact contrast
  obtain ⟨k,sm,diff⟩ := witness
  have h := persists F G b (firstChange F G b gf fg x k diff) (n-2-(k-1))
  rwa [plus,Nat.add_sub_of_le (show k-1 ≤ n-2 by omega)] at h

/-- A bit appended to the output always suffices for a single inverse step. -/
theorem restore (x : X) : go F G (!(b x)) (D x) = x := by
  cases u : b x <;> simp only [drive,go,u,Bool.not_false,Bool.not_true,ite_true,
    Bool.false_eq_true,ite_false,gf,fg]

omit fg in
/-- Exact collision witness and necessary separation in any proposed record. -/
theorem lost {x : X} (yes : b x = true) (no : b (F (F x)) = false) :
    x ≠ F (F x) ∧ D x = D (F (F x)) ∧
    ∀ {Z : Type} (record : X → Z), Function.Injective (fun y => (D y, record y)) →
      record x ≠ record (F (F x)) := by
  have apart : x ≠ F (F x) := by
    intro eq
    have h := congrArg b eq
    rw [yes,no] at h
    cases h
  have same : D x = D (F (F x)) := by
    unfold drive
    rw [yes,no]
    exact (gf (F x)).symm
  exact ⟨apart,same,fun _ inj eq => apart (inj (Prod.ext same eq))⟩

theorem faithful :
    Function.Injective D ↔ ∀ x, b x = true → b (F (F x)) = true := by
  constructor
  · intro inj x yes
    cases u : b (F (F x)) with
    | true => rfl
    | false =>
      have fail := lost F G b gf yes u
      exact False.elim (fail.1 (inj fail.2.1))
  · intro closed x y eq
    have mixed (u v : X) (a : b u = true) (c : b v = false) (e : D u = D v) : False := by
      unfold drive at e
      rw [a,c] at e
      have ne := closed u a
      change F u = G v at e
      rw [e,fg,c] at ne
      cases ne
    by_cases same : b x = b y
    · have r := restore F G b gf fg x
      rw [same,eq,restore F G b gf fg] at r
      exact r.symm
    cases p : b x <;> cases q : b y
    · exact False.elim (same (p.trans q.symm))
    · exact False.elim (mixed y x q p eq.symm)
    · exact False.elim (mixed x y p q eq)
    · exact False.elim (same (p.trans q.symm))

end UHM.EndogenousTurn
