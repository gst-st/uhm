import ActicaNecessitySplit
set_option autoImplicit false

/-! A single bounded reading with relative uncertainty. The intervals
are open at the lower endpoint and closed at the upper endpoint, so
adjacent intervals share no attainable residual. -/
namespace UHM.NecessityRelative
open StockScale Necessity NecessityTwin
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection

section Family
variable {Q : Type} [Zero Q] [Add Q] (s : Scale Q) (f : Nat → Q)
  (half : ∀ n, f (n+1) + f (n+1) = f n)
include s half

private theorem decreasing {i j : Nat} (le : i ≤ j) : Fits (f j) (f i) := by
  induction le with
  | refl => exact s.refl _
  | step h ih => exact s.trans ⟨_,(half _).symm⟩ ih

theorem disjoint {i j : Nat} {z : Q} (a : Band (f i) (f i) z)
    (b : Band (f j) (f j) z) : i = j := by
  have order {k l : Nat} (p : Band (f k) (f k) z) (q : Band (f l) (f l) z) : l ≤ k := by
    apply Nat.le_of_not_gt
    intro lt
    have d := decreasing s f half (i := k+1) lt
    have h := s.add d d
    rw [half] at h
    exact p.1 (s.trans q.2 h)
  exact Nat.le_antisymm (order b a) (order a b)

/-- No positive amount is smaller than every width in the family. -/
theorem noFloor (u : Q) (pos : u ≠ 0) : ¬ ∀ n, Fits u (f n) := by
  intro lo
  obtain ⟨n,bad⟩ := s.arch u pos (f 0)
  have bound (i : Nat) : Fits (copies u n) (f i) := by
    clear bad
    induction n generalizing i with
    | zero => exact ⟨f i,(s.empty _).symm⟩
    | succ n ih =>
      rw [copies,← half i]
      exact s.add (lo _) (ih _)
  exact bad (bound 0)
end Family

/-- All histories permit an exact return. The device sees only the
residual in (c,2c], with no independent record of the withdrawn part. -/
theorem relative (x : Nat) :
    let S := instrument none
    let o := FreeLaw.embed x
    ∃ c : List Bool → Fraction, (∀ p, Fits (c p + c p) 1) ∧
      (∃ D, Reliable S o (fun p => Band (c p) (c p)) D) ∧
      (∀ p, ∃ w, atWord S o (p++w) = atWord S o []) ∧ ¬ PredictClosure.Finite S o := by
  intro S o
  obtain ⟨f,pos,one,half⟩ := descendingFamily
  let c (p : List Bool) := f (run (lab none) p x)
  have same (p q : List Bool) (z : Fraction) (a : Band (c p) (c p) z)
      (b : Band (c q) (c q) z) : run (lab none) p x = run (lab none) q x :=
    disjoint fractionScale f half a b
  refine ⟨c,?_,?_,?_,unbounded x⟩
  · intro p
    rw [← one]
    have h := decreasing fractionScale f half (Nat.zero_le (run (lab none) p x))
    exact fractionScale.add h h
  · apply (feasible _ _ _).mpr
    refine ⟨fun p => ⟨_,high fractionScale (c p) (pos _)⟩,?_,?_⟩
    · rintro p q ⟨z,a,b⟩ i
      unfold S o
      rw [realize,realize,same p q z a b]
    rintro z ⟨p,a⟩ u
    refine ⟨c (p++[u]) + c (p++[u]),fun q b => ?_⟩
    have e : c (p++[u]) = c (q++[u]) := by
      unfold c
      rw [append,append,same p q z a b]
    rw [e]
    exact high fractionScale _ (pos _)
  intro p
  obtain ⟨back,h⟩ := control none (run (lab none) p x)
  refine ⟨back x,?_⟩
  unfold S o
  rw [classes,append,h]
  exact equivalent_refl _ _

end UHM.NecessityRelative
