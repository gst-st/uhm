import ActicaPrincipleIdentity
import ActicaPrincipleSource
import ActicaPrinciplePrice
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- The fringe consists precisely of one self-contact on one of the
two independently addressable receivers of a stored context. -/
theorem contact (w : Book) (z : Nat × Nat) :
    z ∈ fringe w ↔ ∃ e ∈ w, z = (LearningLoop.hit e.1 e.1,e.2) ∨
      z = (e.1,LearningLoop.hit e.2 e.2) := by
  have self (x : Nat) : LearningLoop.hit x x = x+1 := ite_eq_left (Nat.le_refl _)
  simp only [fringe,List.mem_flatMap,List.mem_cons,List.not_mem_nil,or_false,self]

/-- Any sound evaluation relation reusable after each elementary
operation must retract this particular approval. No assumption that
the competing relation is represented by a book of tests. -/
def sound (r : Book) (R : Nat × Nat → Nat × Nat → Prop) :=
  (∀ u v, R u v → can r v.1 v.2 → can r u.1 u.2) ∧
  stableUnder R

theorem bound {r : Book} {R : Nat × Nat → Nat × Nat → Prop}
    (h : sound r R) (u v : Nat × Nat) (l : R u v) : atLeast r u v := by
  exact fun p q => h.1 _ _ (translations h.2 u v l p q)

theorem obliges {w r : Book} (init : (0,0) ∈ w) {z : Nat × Nat}
    (h : inspect w r = some z) :
    ∃ u v, law w r u v ∧ ¬ law (z::w) r u v ∧
      ∀ R, sound r R → ¬ R u v := by
  obtain ⟨u,v,g,bad⟩ := (caught init h).2.2.2
  exact ⟨u,v,g,bad,fun _ ok rel => bad (restrict (bound ok _ _ rel))⟩

/-- Same physical capacities at each release as the frozen control.
Each review and each acquisition costs one transition of this model. -/
theorem cost (n : Nat) : ∃ i,
    (run i).1 = (Nat.repeat frozen n initial).1 ∧
    inspect (run i).2 (run i).1 = none ∧
    n ≤ (run i).2.length ∧ n+n ≤ i+1 := by
  obtain ⟨i,eq,good,_⟩ := release n
  have len := (congrArg List.length eq).trans (alive n).2
  have k := history_bound (r:=(run i).1) (by rw [eq]; exact (alive n).1) good
  have clk := (faithful i).2.2.2
  exact ⟨i,by rw [frozen_path]; exact eq,(silent (faithful i).1).mpr good,by omega,by omega⟩

theorem always_again (i : Nat) :
    ∃ j ≥ i, (run (j+1)).1 = (run j).1 ∧
      ¬ agreesAfter (run j).1 (run j).2 (run (j+1)).2 ∧
      ∃ u v, law (run j).2 (run j).1 u v ∧ ¬ law (run (j+1)).2 (run j).1 u v ∧
        ∀ R, sound (run j).1 R → ¬ R u v := by
  have occurs : ∃ j ≥ i, ∃ z, inspect (run j).2 (run j).1 = some z := by
    have eitherWay (j : Nat) (le : i ≤ j) :
        (run j).2 = (run i).2 ∨ ∃ t ≥ i, ∃ z, inspect (run t).2 (run t).1 = some z := by
      induction le with
      | refl => exact .inl rfl
      | @step n low ih =>
        rcases ih with eq|done
        · change (tick (run n)).2 = _ ∨ _
          rw [tick]
          cases h : inspect (run n).2 (run n).1 with
          | none => exact .inl eq
          | some z => exact .inr ⟨n,low,z,h⟩
        exact .inr done
    obtain ⟨j,_,_,l,k⟩ := cost (i+2)
    apply (eitherWay j (by omega)).resolve_left
    intro eq
    rw [eq] at l
    have := (faithful i).2.2.2
    omega
  obtain ⟨j,le,z,hit⟩ := occurs
  have upd : run (j+1) = ((run j).1,z::(run j).2) := by
    change tick (run j) = _
    rw [tick,hit]
  have init := (faithful j).1
  refine ⟨j,le,?_,?_,?_⟩
  · rw [upd]
  · rw [upd,identification (show valid (run j).1 from by
      rw [(faithful j).2.2.1]; exact (alive _).1)]
    exact fun h => (caught init hit).2.2.1 ((h z).mpr List.mem_cons_self)
  rw [upd]
  exact obliges init hit

end UHM.Principle
