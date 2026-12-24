import ActicaPersistentFrame
import ActicaFreeLaw
set_option autoImplicit false

/-! Two embedded tables. The detector is the Actica refusal test,
not a freely chosen observable that sees the answer. -/
namespace UHM.FrameWitness
open MathFoundations.Autogeny.ActionObservation ActicaRealization ActicaCountermodels FreeLaw
open PersistentFrame

def overwrite (a _ : Bool) := a

theorem collapse : Joint (lift overwrite) ∧
    ¬Equivalent (full (table overwrite)) (embed false) (embed true) ∧
    (lift overwrite).act (embed false) (embed false) =
      (lift overwrite).act (embed false) (embed true) ∧
    ¬ ∃ x y, ∀ p, ¬Equivalent (localSystem overwrite)
      (run (localSystem overwrite) p x) (run (localSystem overwrite) p y) := by
  refine ⟨liftJoint _,?_,rfl,?_⟩
  · intro h
    have e := (closure overwrite false true 0 0).mp h
    exact Bool.noConfusion (e _ (.seed false))
  · rintro ⟨x,y,h⟩
    exact h [false] (equivalent_refl _ false)

def copy (a x : Bool × Bool) := (x.1, if a.1 then x.1 else a.2)
abbrev S := localSystem copy
def clear := [(false,false)]

theorem keep (w : List (Bool × Bool)) (x : Bool × Bool) :
    (run S w x).1 = x.1 := by
  induction w generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (copy a x)

theorem reveal {x y : Bool × Bool} (h : Equivalent S x y) : x.1 = y.1 := by
  have e := (equivalent_iff_all_words S x y).mp h (true,false) clear
  cases x with
  | mk i j =>
    cases y with
    | mk k l =>
      cases i <;> cases k <;> first | rfl | exact Bool.noConfusion e

theorem partialLoss : Joint (lift copy) ∧ ¬ Stable S [] ∧ Stable S clear ∧
    (∃ a b : Frame S clear, a ≠ b) := by
  have stable : Stable S clear := by
    intro x y q e
    have h := reveal e
    rw [keep,keep,keep,keep] at h
    change Equivalent S (x.1,false) (y.1,false)
    rw [h]
    exact equivalent_refl _ _
  refine ⟨liftJoint _,?_,stable,(nontrivial S stable).mpr ?_⟩
  · intro h
    have e := h (false,false) (false,true) clear (equivalent_refl S (false,false))
    exact Bool.noConfusion (e _ (.seed (false,false)))
  · refine ⟨(false,false),(true,false),?_⟩
    intro w h
    have e := reveal h
    rw [keep,keep] at e
    exact Bool.noConfusion e

end UHM.FrameWitness
