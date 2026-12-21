import ActicaCriterionOrbit
import ActicaCriterionMemory
set_option autoImplicit false

namespace UHM.Criterion

/-- Once a given joint requirement becomes available, it stays so. -/
theorem keep {p q i j : Nat} (ij : i ≤ j) (h : can (orbit i) p q) :
    can (orbit j) p q := by
  induction ij with
  | refl => exact h
  | step _ ih => exact (progress _).2 _ _ ih

theorem reaches {m : Nat} {d : Bool} (e : endpoint m d)
    (p q : Nat) (fit : 2*(p+q) ≤ m) :
    can (orbit (m+1)) p q := by
  obtain ⟨t,eq,_,shape⟩ := e
  rw [eq]
  cases d
  · exact (shape p q).mpr (by omega)
  exact (swap _ _ _).mp ((shape q p).mpr (by omega))

/-- Every finite demand is eventually supported. No bound on all
future tests is needed by the source. -/
theorem growth (p q : Nat) : ∃ n, ∀ k ≥ n, can (orbit k) p q := by
  have le (s : Nat) : s+1 ≤ 2^s := by
    induction s with
    | zero => exact Nat.le_refl _
    | succ s ih => rw [Nat.pow_succ]; omega
  let b := 2*(p+q)
  have yes := reaches (recurring b) p q (Nat.le_of_succ_le (le b))
  exact ⟨_,fun _ ge => keep ge yes⟩

theorem finite_blind (b : Nat) :
    ∃ n, ∀ k ≥ n, ∀ p q, p ≤ b → q ≤ b →
      can (orbit k) (p+1) q ∧ can (orbit k) p (q+1) := by
  obtain ⟨n,h⟩ := growth (b+1) (b+1)
  exact ⟨n,fun k ge _ _ a c => ⟨mono (h k ge) (by omega) (by omega),
    mono (h k ge) (by omega) (by omega)⟩⟩

theorem distinguishes {r : Book} {n : Nat} (h : plane r n) (p q : Nat) :
    (can r p (q+1) ∧ ¬ can r (p+1) q) ↔ 2*p+q+1 = n := by
  rw [h,h]
  constructor
  · rintro ⟨yes,no⟩
    omega
  intro eq
  exact ⟨by omega,by omega⟩

theorem cheapest {r : Book} {n : Nat} (h : plane r n) (pos : 0 < n) :
    (∀ p q, can r p (q+1) → ¬ can r (p+1) q → n/2 ≤ p+q) ∧
    ∃ p q, p+q = n/2 ∧ can r p (q+1) ∧ ¬ can r (p+1) q := by
  constructor
  · intro p q yes no
    have := (distinguishes h _ _).mp ⟨yes,no⟩
    omega
  exact ⟨(n-1)/2,(n-1)%2,by omega,(distinguishes h _ _).mpr (by omega)⟩

/-- Both base actions are available. Transfer to new conflicts compares
entire families of residual demands at the *same* decision interface. -/
theorem compare_scale {r : Book} {n : Nat} (h : plane r n) (big : 2 ≤ n) :
    can r 1 0 ∧ can r 0 1 ∧ favors r ∧ ¬ favors (mirror r) ∧
    ∀ u v : Nat × Nat, can r v.1 v.2 →
      (atLeast r u v ↔ 2*u.1+u.2 ≤ 2*v.1+v.2) := by
  refine ⟨(h _ _).mpr (by omega),(h _ _).mpr (by omega),orientation h,
    opposite h (by omega),?_⟩
  intro u v yes
  have le := (h _ _).mp yes
  exact (slope h u v).trans ⟨fun a => a.resolve_left (Nat.not_lt_of_ge le),Or.inr⟩

end UHM.Criterion
