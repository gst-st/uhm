import JunctionAccess
import EncounterRecurrence
set_option autoImplicit false

/-! The switches obtained by testing a joint visit after a delay.
Delays index possible trials. No access to an address or phase counter
is needed at the detector. -/
namespace UHM.JunctionAccess
open EncounterRecurrence
variable {X : Type} {T : X → X} (A B : Route T)

def touch (x : X) := decide (A.phase x = 0 ∧ B.phase x = 0)
def gate (t : Nat) (x : X) := touch A B (Nat.repeat T t x)
def Compatible (x : X) := (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x

theorem detected (x : X) (t : Nat) : gate A B t x = true ↔ Meeting A B x t :=
  by simp only [gate,touch,Meeting,decide_eq_true_eq]

private theorem origin {x y : X} {t : Nat}
    (u : A.phase (Nat.repeat T t x) = 0) (v : A.phase (Nat.repeat T t y) = 0) :
    A.phase x = A.phase y := by
  have q := u.trans v.symm
  rw [A.motion,A.motion,← Int.natCast_inj,Int.natCast_emod,Int.natCast_emod,
    Int.emod_eq_emod_iff_emod_sub_eq_zero,Int.natCast_add,Int.natCast_add,
    Int.add_sub_add_right,← Int.emod_eq_emod_iff_emod_sub_eq_zero,← Int.natCast_emod,
    ← Int.natCast_emod,Int.natCast_inj,Nat.mod_eq_of_lt (A.reduced x),
    Nat.mod_eq_of_lt (A.reduced y)] at q
  exact q

def Together (x y : X) :=
  (A.phase x = A.phase y ∧ B.phase x = B.phase y) ∨
  (¬ Compatible A B x ∧ ¬ Compatible A B y)

theorem traceEq (x y : X) :
    (∀ t, gate A B t x = gate A B t y) ↔ Together A B x y := by
  constructor
  · intro same
    by_cases h : (Nat.gcd A.period B.period : Int) ∣ (A.phase x : Int) - B.phase x
    · obtain ⟨t,u⟩ := (accessible A B x).mpr h
      have v := (detected A B y t).mp ((same t).symm.trans ((detected A B x t).mpr u))
      exact .inl ⟨origin A u.1 v.1,origin B u.2 v.2⟩
    · refine .inr ⟨h,fun q => ?_⟩
      obtain ⟨t,v⟩ := (accessible A B y).mpr q
      exact h ((accessible A B x).mp
        ⟨t,(detected A B x t).mp ((same t).trans ((detected A B y t).mpr v))⟩)
  · intro eq t
    apply Bool.eq_iff_iff.mpr
    rw [detected,detected]
    rcases eq with ⟨u,v⟩|⟨u,v⟩
    · simp only [Meeting,A.motion,B.motion,u,v]
    · exact ⟨fun h => False.elim (u ((accessible A B x).mp ⟨_,h⟩)),
             fun h => False.elim (v ((accessible A B y).mp ⟨_,h⟩))⟩

theorem distinguish :
    Distinguishes (gate A B) ↔ ∀ x y, Together A B x y → x = y := by
  simp only [Distinguishes,traceEq]

/-- Exactly the ambiguity left by endogenous phase probes. -/
theorem recurrentRoutes (xs : List X) (cover : ∀ x, x ∈ xs)
    {G H : X → X} (g : OpenContact.Permutes G) (h : OpenContact.Permutes H) :
    Robust (gate A B) G H ↔ ∀ x y, H x = G y → Together A B x y := by
  constructor
  · intro ok x y eq
    exact (traceEq A B x y).mp (fun t => sameGate (invertible (ok t)) g.1 h.1 eq)
  · intro ok t
    exact (characterize xs cover g h _).mpr fun x y eq => (traceEq A B x y).mpr (ok x y eq) t

/-- A single common period of gates already captures the full trace. -/
theorem bounded (x y : X)
    (short : ∀ t < Nat.lcm A.period B.period, gate A B t x = gate A B t y) :
    Together A B x y := by
  have shift (z : X) (t : Nat) : gate A B (t % Nat.lcm A.period B.period) z = gate A B t z := by
    apply Bool.eq_iff_iff.mpr
    rw [detected,detected]
    exact ⟨fun h => (spacing A B z h t).mpr (Nat.mod_mod _ _).symm,
           fun h => (spacing A B z h _).mpr (Nat.mod_mod _ _)⟩
  apply (traceEq A B x y).mp
  intro t
  exact (shift x t).symm.trans ((short _ (Nat.mod_lt _ (Nat.lcm_pos A.positive B.positive))).trans
    (shift y t))

end UHM.JunctionAccess
