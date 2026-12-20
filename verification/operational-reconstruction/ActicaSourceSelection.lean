import ActicaSourceExperiment
set_option autoImplicit false

/-! Selection from one capped trial and successive resource observations.
Unique resource requirements are explicit here. Set-valued profiles use
the more general intersection criterion in Link.selection. -/
namespace UHM.Source
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open MathFoundations.Metatheory.DualActica13
open SelfTrace ActicaSupport

variable {R : Type} [DecidableEq R] {m : Table} {n k : Nat}

/-- Last change of required resource witnessed up to and including h. -/
def lastChange (a : Nat → R) : Nat → Nat
  | 0 => 0
  | h+1 => if a h = a (h+1) then lastChange a h else h+1

theorem past (a : Nat → R) (h : Nat) : lastChange a h ≤ h := by
  induction h with
  | zero => exact Nat.le_refl _
  | succ h ih => rw [lastChange];split <;> omega

theorem changes (a : Nat → R) :
    (∀ h, lastChange a h ≤ k) ↔ ∀ i, k ≤ i → a i = a k := by
  constructor
  · intro bound i hi
    induction hi with
    | refl => rfl
    | @step j hj ih =>
      have b := bound (j+1)
      rw [lastChange] at b
      split at b
      · rename_i same
        exact same.symm.trans ih
      exact False.elim ((Nat.not_lt_of_le hj) b)
  intro constant h
  induction h with
  | zero => exact Nat.zero_le _
  | succ h ih =>
    by_cases before : h < k
    · exact Nat.le_trans (past a (h+1)) before
    have same := (constant h (by omega)).trans (constant (h+1) (by omega)).symm
    rw [lastChange,ite_eq_left same]
    exact ih

/-- The capped response at the budget boundary tests every smaller cut. -/
theorem lower (h : Candidate 0 m) (le : k ≤ n) :
    min (m n 0) n + 1 ≤ k ↔ m k 0 < k := by
  have := h.profile le
  constructor <;> intro step <;> omega

/-- obs is the result of the calibrated (n,0) trial at cutoff n. -/
def floorAt (obs : Nat) (a : Nat → R) (h : Nat) :=
  max (obs+1) (lastChange a h)

theorem persists (obs : Nat) (a : Nat → R) (h : Nat) :
    floorAt obs a h ≤ floorAt obs a (h+1) := by
  have := past a h
  unfold floorAt
  rw [lastChange]
  split <;> omega

theorem bound_iff (h : Candidate 0 m) (a : Nat → R) (le : k ≤ n) :
    (∀ t, floorAt (min (m n 0) n) a t ≤ k) ↔ m k 0 < k ∧ ∀ i, k ≤ i → a i = a k := by
  rw [← lower h le,← changes a]
  exact ⟨fun b => ⟨Nat.le_trans (Nat.le_max_left _ _) (b 0),
    fun t => Nat.le_trans (Nat.le_max_right _ _) (b t)⟩,
    fun b t => Nat.max_le.mpr ⟨b.1,b.2 t⟩⟩

/-- Exact pruning of proposed cuts on an actual orbit. The right side
tests successive lower bounds. One strict violation is final. -/
theorem Link.online {M : AutRealObj} [DecidableEq M.Obs] [DecidableEq M.R]
    {C : SelfReproCert M} {x : State M} {S : Actica13Sig} {c : Nat → S.C.Obj}
    {place : State M → S.C.Obj} (h : Link S c C x m place) (ord : OrderedRay S c)
    {t : Nat} {q : Nat → Nat} (meter : Survey m t q) (miss : Miss S c)
    (retains : ∀ i j, Arrow S (S.act (c i) (c j)) (c j)) (trial : Cross C x m)
    (a : Nat → M.R) (unique : ∀ i r, usable C x i r ↔ r = a i) (n : Nat) :
    (∃ d : Device C x m n, Resolves d) ↔ ∃ k, k ≤ n ∧ Visible (sensor C x) k ∧
      ∀ j, floorAt (min (m n 0) n) a j ≤ k := by
  rw [h.selection ord meter miss retains trial n]
  have cand := h.candidate ord meter miss
  constructor
  · rintro ⟨k,le,v,⟨r,w⟩,lt⟩
    refine ⟨k,le,v,(bound_iff cand a le).mpr ⟨lt,fun i hi => ?_⟩⟩
    exact ((unique i r).mp (w i hi)).symm.trans ((unique k r).mp (w k (Nat.le_refl _)))
  rintro ⟨k,le,v,b⟩
  obtain ⟨lt,same⟩ := (bound_iff cand a le).mp b
  exact ⟨k,le,v,⟨a k,fun i hi => (unique i _).mpr (same i hi).symm⟩,lt⟩

end UHM.Source

namespace UHM.SourceCases
open Source

/-- Any finite supply record of a successful constant device can be
matched by a later failure, even with the same action law and port. -/
theorem delayed_failure {n : Nat} (room : 2 ≤ n) (horizon : Nat) :
    ∃ a b : Nat → Nat, (∀ i, i ≤ horizon → a i = b i) ∧
      (∃ d : Controller a n, Resolves d) ∧ ¬ Nonempty (Controller b n) := by
  let j := max n horizon + 1
  refine ⟨fun _ => 0,fun i => if i < j then 0 else 1,?_,
    (diagnose _ n).mpr ⟨room,fun _ _ => rfl⟩,?_⟩
  · intro i hi
    exact (ite_eq_left (by unfold j;omega : i < j)).symm
  exact fun device => (show ¬ j ≤ n by unfold j;omega) ((delayed j n).mp device)

end UHM.SourceCases
