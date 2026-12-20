import ActicaSelective
import ActicaLawInterval
import ObservationDepth
import LawEmergence
set_option autoImplicit false

namespace UHM.LawSource
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry Threshold Point
open UHM.ActicaProduction UHM.SelfTrace UHM.LawScale UHM.LawInterval

theorem finite_decision {X O : Type} {D : Dynamics X} {read : O → X → Bool}
    {E : Rel X} {n : Nat} (cap : ObservationDepth.Capacity (experiments D read) n) :
    (∃ R, Law D read E R) ↔ Incl E (ObservationDepth.Same (experiments D read) (n-2)) := by
  rw [exists_iff]
  exact ⟨fun h _ _ xy => (ObservationDepth.saturated cap).mpr (h xy),
         fun h _ _ xy => (ObservationDepth.saturated cap).mp (h xy)⟩

variable (p : Int → Int)

/-- The same arbitrary threshold function at both interfaces. Provision
is explicit. This is a model of the axioms, not a classification of all
their models. -/
abbrev machine : AutRealObj :=
  { plant 0 with
    ev := fun a x => some (Selective.table p a x)
    prod := fun x a r => if r = 0 then none else some (Selective.table p a x) }

def certificate : SelfReproCert (machine p) where
  witnessRes _ := (1 : Nat)
  admissible _ _ := Nat.zero_lt_succ 0
  defined_next s _ := by
    refine ⟨Selective.table p s s,rfl,trivial,?_⟩
    change organization (Selective.table p s s) = organization s
    cases s <;> rfl

theorem family : SatAll13Act (Selective.system p) ∧ SatA5_inj (Selective.system p) ∧
    ∀ i j, (Selective.system p).act (cell i) (cell j) = cell (gate p i j) :=
  ⟨(Selective.signature p).1,(Selective.signature p).2,fun _ _ => rfl⟩

def powered (i : Int) : Nat → State (machine p)
  | 0 => ⟨cell i,trivial⟩
  | n+1 => update (certificate p) (powered i n)

theorem produced (i : Int) (n : Nat) :
    (powered p i n).val = cell (addr p true i n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have eq : (powered p i (n+1)).val =
        Selective.table p (powered p i n).val (powered p i n).val :=
      (Option.some.inj (executes (certificate p) (powered p i n)).2.1).symm
    rw [eq,ih]
    rfl

def signal (i j : Int) : Nat → Point
  | 0 => cell j
  | n+1 => (Selective.system p).act (powered p i n).val (signal i j n)

theorem response (i j : Int) (n : Nat) :
    signal p i j n = cell (block p true i j n) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [signal,produced,ih]; rfl

/-- A statement directly about the executed signal. The projection is
only required on interior cells. -/
def observed (H : Table) :=
  ∀ m : Nat, ∃ n : Nat, ∀ b : Nat, n < b → ∀ i j a, ∃ z, signal p i j b = cell z ∧
    (m:Int) * sumPhase (fun s => dist (bin b s z) (H (bin b s i) (bin b s j))) a b < (b:Int)

theorem selection {c : Int} (h : Bounded p c) (H : Table) :
    observed p H ↔ ((∀ i, i < p i) ∧ H = gate (offset 1)) ∨
      ((∃ L, Travel p true L) ∧ H = gate (offset 0)) := by
  have bridge : observed p H ↔ Emerges p true H := by
    simp only [observed,response,cell.injEq,exists_eq_left',Emerges,loss]
  rw [bridge,emergence h]
  simp [Live]

end UHM.LawSource
