import OrbitImage
set_option autoImplicit false

/-! Can two previously silent lineages start to affect each other's
actions? A contact is the existing adjacent renewal. Its input names
track ancestry and never enter a decision. -/
namespace UHM.SelfExperiment
open ContactTransport OrbitImage
variable {X : Type} (L : X → X → X)

/-- Equality concerns the whole subsequent action, not the carrier label. -/
def Quiet (x r : X) := L (L x r) = L r

def Insulated := ∀ x r z, Quiet L x r → Quiet L x (L z r)
def Rigid := ∀ x r y s, Walk L x y → Walk L r s → (Quiet L y s ↔ Quiet L x r)

variable {L} (law : Law L)
include law

theorem symmetric (x r : X) : Quiet L x r ↔ Quiet L r x :=
  (law.same x r).trans (eq_comm.trans (law.same r x).symm)

theorem shift (a x r : X) : Quiet L (L a x) (L a r) ↔ Quiet L x r := by
  unfold Quiet
  rw [law.moves]
  constructor
  · intro eq
    funext t
    apply law.cancel a
    rw [← law.moves,← law.moves a r t,eq]
  intro eq
  funext t
  obtain ⟨u,rfl⟩ := law.onto a t
  rw [law.moves,law.moves a r,eq]

/-- Invariance in one direction already excludes both creation and
loss, even for histories without an inverse operation. -/
theorem rigid : Insulated L ↔ Rigid L := by
  constructor
  · intro stop
    have along (x r z : X) : Quiet L x (L z r) ↔ Quiet L x r := by
      refine ⟨fun hit => ?_,stop x r z⟩
      apply (shift law z x r).mp
      exact (symmetric law _ _).mp (stop _ _ z ((symmetric law _ _).mp hit))
    have path (a r s : X) (run : Walk L r s) : Quiet L a s ↔ Quiet L a r := by
      induction run with
      | start => exact Iff.rfl
      | act z _ ih => exact (along _ _ z).trans ih
    intro x r y s left right
    exact (path y r s right).trans ((symmetric law y r).trans
      ((path r x y left).trans (symmetric law r x)))
  intro fix x r z before
  exact (fix x r x _ .start (.act z .start)).mpr before

/-- An isolated pair cannot acquire this capacity at any depth. -/
theorem two (r x : X) (n : Nat) :
    Quiet L (line L r x n).2 (line L r x n).1 ↔ Quiet L x r := by
  induction n with
  | zero => exact Iff.rfl
  | succ n ih =>
    suffices ∀ p : X × X, Quiet L (L p.2 p.1) p.2 ↔ Quiet L p.2 p.1 from
      (this (line L r x n)).trans ih
    intro p
    exact (symmetric law _ _).trans (by
      have e := shift law p.2 p.2 p.1
      unfold Quiet at e ⊢
      rw [show L (L p.2 p.2) = L p.2 from law.stable p.2] at e
      exact e)

end UHM.SelfExperiment
