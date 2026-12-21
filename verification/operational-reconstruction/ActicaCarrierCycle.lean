import ActicaCarrierCost
set_option autoImplicit false

/-! The obstruction is a labelled return, not just a repeated stock or
a coincidence of total scores. The schedule uses only two fixed edges. -/
namespace UHM.CarrierNeed
open ReciprocalChoice

variable {F W : Table} {V : Type} {E : V → V → Prop}

def CycleFree (F : Table) := ∀ (V : Type) (sites : List V), sites.Nodup →
  (∀ v, v ∈ sites) → ∀ E W (p : V → Slot) n, Walk E F W p (n+1) p → False

theorem excludes (law : UnitLaw F) : CycleFree F := by
  intro V sites nd full E W p n cycle
  have := forced sites nd full law cycle
  omega

inductive Port where
  | left | middle | right
  deriving DecidableEq

open Port

def link (i j : Port) := (i = right ∨ i = left) ∧ j = middle

def row (x : Nat) (y : Slot) : Port → Slot
  | left => some (x+1)
  | middle => y
  | right => some x

theorem shuttle {i : Nat} (f : F i (i+1)) (r : F (i+1) i) :
    Step link F Eq (row i none) (row i (some i)) ∧
    Step link F Eq (row i (some i)) (row i none) := by
  constructor
  · refine ⟨right,middle,by decide,⟨.inl rfl,rfl⟩,.write rfl,?_⟩
    intro k _ _
    cases k <;> first | rfl | contradiction
  refine ⟨left,middle,by decide,⟨.inr rfl,rfl⟩,.join r f,?_⟩
  intro k _ _
  cases k <;> first | rfl | contradiction

def NoShuttle (F : Table) :=
  ∀ i, ¬ Walk link F Eq (row i none) 2 (row i none)

theorem reflects (free : CycleFree F) : NoShuttle F := by
  intro i
  exact free Port [left,middle,right] (by decide) (by intro v; cases v <;> decide)
    link Eq _ 1

/-- Single-scale checks at every level detect all finite cycles.
The lower sets need not be monotone in the command. -/
theorem identifies (low : Lower F) (diag : ∀ i, F i i) (test : NoShuttle F) :
    UnitLaw F := by
  intro b s
  refine ⟨fun on => Nat.le_of_not_gt fun lt => ?_,fun le => low _ _ _ le (diag _)⟩
  have pair := shuttle (low b _ _ lt on) (low _ _ _ (Nat.le_succ b) (diag _))
  exact test b (.next (.next .nil pair.1) pair.2)

theorem local_iff (low : Lower F) (diag : ∀ i, F i i) :
    NoShuttle F ↔ CycleFree F :=
  ⟨fun test => excludes (identifies low diag test),reflects⟩

theorem choice_iff (low : Lower F) (diag : ∀ i, F i i) :
    CycleFree F ↔ Determined F :=
  ⟨fun free => (selects F low).mpr (identifies low diag (reflects free)),
    fun chosen => excludes ((selects F low).mp chosen)⟩

theorem threshold (p : Int → Int) (live : ∀ i : Nat, (i:Int) < p i) :
    CycleFree (Fires p) ↔ ∀ i : Nat, p i = (i:Int)+1 := by
  have low : Lower (Fires p) := by
    intro b s v le
    rw [lookup,lookup]
    omega
  exact (choice_iff low (fun i => (lookup p i i).mpr (live i))).trans (selection p)

/-- The weaker table and the cycling table agree at every self-contact. -/
theorem contrast :
    CycleFree (Fires (fun x => x+1)) ∧
    (∀ i : Nat, Fires (fun x => x+1) i i ∧ Fires (fun x => x+2) i i) ∧
    ∀ i k, Walk link (Fires (fun x => x+2)) Eq (row i none) (2*k) (row i none) := by
  refine ⟨(threshold _ (fun i => by omega)).mpr (fun _ => rfl),?_,?_⟩
  · intro i
    rw [lookup,lookup]
    exact ⟨by omega,by omega⟩
  intro i k
  have pair := shuttle (F := Fires (fun x => x+2)) (i := i)
    (by rw [lookup]; omega) (by rw [lookup]; omega)
  exact repeat_cycle (.next (.next .nil pair.1) pair.2) k

/-- Diagnostic power needs no prior bound on the table. No finite
prefix of the command rows can certify the global property. -/
def late (B : Nat) (x : Int) := if x ≤ (B:Int) then x+1 else x+2

theorem blind (B : Nat) :
    (∀ b s : Nat, b ≤ B → (Fires (late B) b s ↔ s ≤ b)) ∧
    (∀ b : Nat, Fires (late B) b b) ∧ ¬ CycleFree (Fires (late B)) := by
  have on (i : Nat) : (i:Int) < late B i := by unfold late; split <;> omega
  refine ⟨?_,fun i => (lookup _ _ _).mpr (on i),?_⟩
  · intro b s le
    rw [lookup,late,ite_eq_left (Int.ofNat_le.mpr le)]
    constructor <;> intro h <;> omega
  intro h
  have e := (threshold (late B) on).mp h (B+1)
  unfold late at e
  split at e <;> omega

end UHM.CarrierNeed
