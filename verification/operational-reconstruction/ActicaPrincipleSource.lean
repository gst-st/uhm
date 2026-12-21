import ActicaPrincipleLoop
set_option autoImplicit false

namespace UHM.Principle
open Criterion
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

/-- The Autogeny label constrains the *two* records. It does not say
that all comparisons are correct, even on reachable states. -/
def intact (s : UHM.Principle.State) := valid s.1 ∧ (0,0) ∈ s.2 ∧ s.2.Nodup

def frozen (s : UHM.Principle.State) : UHM.Principle.State := (step s.1,s.2)

theorem unchanged (s : UHM.Principle.State) : intact (frozen s) = intact s := by
  simp only [intact,frozen,invariant active]

theorem written (s : UHM.Principle.State) : intact (tick s) = intact s := by
  rw [tick]
  cases h : inspect s.2 s.1 with
  | none => exact unchanged s
  | some z =>
    have mem := List.mem_of_find?_eq_some h
    have nz : (0,0) ≠ z := by
      intro eq
      rw [← eq] at mem
      obtain ⟨a,_,m⟩ := List.mem_flatMap.mp mem
      rcases List.mem_cons.mp m with l|r
      · exact Nat.zero_ne_add_one _ (congrArg Prod.fst l)
      exact Nat.zero_ne_add_one _ (congrArg Prod.snd (List.mem_singleton.mp r))
    apply propext
    constructor
    · rintro ⟨ok,has,nd⟩
      exact ⟨ok,(List.mem_cons.mp has).resolve_left nz,(List.nodup_cons.mp nd).2⟩
    rintro ⟨ok,has,nd⟩
    exact ⟨ok,List.mem_cons_of_mem _ has,List.nodup_cons.mpr ⟨(caught has h).2.2.1,nd⟩⟩

theorem anchor {f : UHM.Principle.State → UHM.Principle.State} (inv : ∀ s, intact (f s) = intact s) :
    SatAll13Act (Rooted.rooted f initial) ∧ SatA5_inj (Rooted.rooted f initial) ∧
    ∃ C : SelfReproCert (Rooted.realization f intact), ∀ n,
      let S := Rooted.rooted f initial
      let a : {x : UHM.Principle.State // (Rooted.realization f intact).Valid x} :=
        ⟨initial,trivial⟩
      (Nat.repeat (update C) n a).val = Nat.repeat f n initial ∧
      Nat.repeat (fun y => S.act y y) n (Loom.loc initial) =
        Loom.loc (Nat.repeat f n initial) := by
  have h := Rooted.axioms f initial
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ inv,
    fun n => ⟨(Rooted.same f initial intact inv n).1,Rooted.iterate f initial n⟩⟩

theorem frozen_path (n : Nat) :
    Nat.repeat frozen n initial = (orbit n,[(0,0)]) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg frozen ih

theorem growth_alone (p q : Nat) :
    ∃ i, ∀ j ≥ i, can (Nat.repeat frozen j initial).1 p q := by
  obtain ⟨i,h⟩ := growth p q
  exact ⟨i,fun j le => by rw [frozen_path]; exact h j le⟩

/-- Identical capabilities and different laws before and after the
first observed failure on the endogenous path. -/
theorem first_change :
    (run 2).1 = (run 3).1 ∧
    law (run 2).2 (run 2).1 (1,0) (0,0) ∧
    ¬ law (run 3).2 (run 3).1 (1,0) (0,0) := by
  rw [← judged,← judged]
  decide

end UHM.Principle
