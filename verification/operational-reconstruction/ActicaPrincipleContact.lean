import ActicaPrinciplePair
set_option autoImplicit false

namespace UHM.Principle
open Criterion LearningLoop Recontact InternalValue

/-- After an approved change, each of the two test pairs must remain
able to act, using one common record. This quantifies over actual
contact experiments and imposes no order on the offers. -/
def viable (g : Nat → Nat) (w r : Book) :=
  ∀ u v, law w r u v → ∀ p q, trial g r (v.1+p) (v.2+q) 2 →
    ∃ e ∈ r, ∀ n, Future g (gate e.1 (u.1+p)) n ∧ Future g (gate e.2 (u.2+q)) n

theorem release_iff {g : Nat → Nat} (low : ∀ i, g i ≤ i) {w r : Book}
    (zero : (0,0) ∈ w) : inspect w r = none ↔ viable g w r := by
  rw [silent zero]
  constructor
  · intro eq u v l p q yes
    exact (witness low _ _ _).2.mp ((eq u v).mp l p q ((witness low _ _ _).1.mp yes))
  intro h u v
  refine ⟨?_,restrict⟩
  intro l p q yes
  exact (witness low _ _ _).2.mpr (h u v l p q ((witness low _ _ _).1.mpr yes))

/-- An actual failed review has a two-change witness against the
proposed replacement. It invalidates a guarantee, not every possible
realization of the original requirements. -/
theorem disabling {g : Nat → Nat} (low : ∀ i, g i ≤ i) {w r : Book}
    (zero : (0,0) ∈ w) {z : Nat × Nat} (hit : inspect w r = some z) :
    ∃ u v, law w r u v ∧ trial g r (v.1+z.1) (v.2+z.2) 2 ∧
      ¬ trial g r (u.1+z.1) (u.2+z.2) 2 := by
  obtain ⟨u,v,h,yes,no⟩ := (faulty zero z).mp (List.find?_some hit)
  exact ⟨u,v,h,(witness low _ _ _).1.mpr yes,fun k => no ((witness low _ _ _).1.mp k)⟩

/-- Even switching between a bounded repertoire of explicit test books
cannot indefinitely guarantee viability on a growing source. -/
theorem bounded_library {g : Nat → Nat} (low : ∀ i, g i ≤ i)
    (books : List Book) (r : Book) (ok : valid r)
    (limit : ∀ w ∈ books, w.length < r.length) :
    ∀ w ∈ books, (0,0) ∈ w → ¬ viable g w r := by
  intro w mem zero h
  obtain ⟨z,fail⟩ := eventual_fault zero ok (limit w mem)
  rw [(release_iff low zero).mpr h] at fail
  contradiction

end UHM.Principle
