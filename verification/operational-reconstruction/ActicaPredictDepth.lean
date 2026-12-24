import ActicaPredictScope
set_option autoImplicit false

/-! Exact probing depth from the location of a stored bit. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionReflection PredictClosure
variable {V : Type} (g : V → V → Bool) (s d : V) [DecidableEq V]

omit [DecidableEq V] in
theorem widen {n k : Nat} {i} (p : Near g n i d) (le : n ≤ k) : Near g k i d := by
  induction le with
  | refl => exact p
  | step _ ih => exact .wait ih

theorem light (p q : List (Cmd g)) (k : Nat) :
    Row (lab g s d) blank k p q ↔
      ∀ i, Near g k i d → fire g s d p blank i = fire g s d q blank i := by
  constructor
  · intro e i h
    obtain ⟨w,b,m⟩ := relay g s d h
    have a := e () w b
    rw [append,append] at a
    exact (m _).symm.trans (a.trans (m _))
  intro h _ w b
  rw [append,append]
  apply Decidable.byContradiction
  intro bad
  obtain ⟨i,r,ne⟩ := backwards g s d w (fire g s d p blank) (fire g s d q blank)
    (i:=d) bad
  exact ne (h i (widen g d r b))

/-- Negative form avoids assuming decidable bounded reachability on
an infinitely branching graph. A single distant bit suffices. -/
theorem depth (k : Nat) : Stops (lab g s d) blank k ↔
    ¬ ∃ i, Core g s d i ∧ ¬ Near g k i d := by
  constructor
  · rintro stop ⟨i,c,late⟩
    obtain ⟨p,e⟩ := isolate g s d i c
    have short : Row (lab g s d) blank k p [] := by
      apply (light g s d p [] k).mpr
      intro j near
      exact (e j).trans (decide_eq_false (fun m => late (m ▸ near)))
    have eq := (predicts _ _ stop _ _).mp short
    have t := (exactClass g s d p []).mp eq i c
    rw [e,decide_eq_true rfl] at t
    contradiction
  intro none p q r
  apply rowOfEq
  apply (exactClass g s d p q).mpr
  intro i c
  apply Decidable.byContradiction
  intro bad
  exact none ⟨i,c,fun h => bad ((light g s d p q k).mp r i h)⟩

end UHM.PredictWire
