import OrbitSupport
set_option autoImplicit false

/-! Reversal is inferred from the images of a pair under arbitrary
actors. The vertices carry no metric, order or numerical addresses. -/
namespace UHM.OrbitSupport

open ContactTransport EncounterGeneration

variable {X : Type} {R : X → X → Prop}

structure Motion (R : X → X → Prop) (f : X → X) : Prop where
  cancel : Function.Injective f
  keep : ∀ ⦃x y⦄, R x y → R (f x) (f y)

variable {f g : X → X}

theorem Motion.comp (u : Motion R f) (v : Motion R g) : Motion R (f ∘ g) :=
  ⟨u.cancel.comp v.cancel,fun _ _ e => u.keep (v.keep e)⟩

/-- An injective motion fixing a vertex can only permute its at
most two neighbours. Its square fixes every such neighbour. -/
theorem squareNear (thin : Thin R) (u : Motion R f) {x y : X}
    (home : f x = x) (edge : R x y) : f (f y) = y := by
  have e : R x (f y) := home ▸ u.keep edge
  have t : R x (f (f y)) := home ▸ u.keep e
  rcases thin x y (f y) (f (f y)) edge e t with h|h|h
  · rw [← h,← h]
  · exact h.symm
  · exact h.symm.trans (u.cancel h).symm

variable [DecidableEq X]
theorem rigid (thin : Thin R) (conn : Connected R) (symm : ∀ {x y}, R x y → R y x)
    (u : Motion R f) (v : Motion R g) {x y : X}
    (edge : R x y) (a : f x = g x) (b : f y = g y) : f = g := by
  have follow {z w : X} (d : R z w) (fz : f z = g z) (fw : f w = g w)
      (t : X) (p : R z t) : f t = g t := by
    by_cases h : w = t
    · exact h ▸ fw
    have m : R (g z) (f t) := fz ▸ u.keep p
    rcases thin (g z) (g w) (f t) (g t) (v.keep d) m (v.keep p) with r|r|r
    · exact False.elim (h (u.cancel (fw.trans r)))
    · exact False.elim (h (v.cancel r))
    · exact r
  have line (z : X) : f z = g z ∧ ∀ t, R z t → f t = g t := by
    induction conn x z with
    | start => exact ⟨a,follow edge a b⟩
    | @add w t _ d ih =>
      have same := ih.2 t d
      exact ⟨same,follow (symm d) same ih.1⟩
  exact funext fun z => (line z).1

variable {L : X → X → X} {a b : X}

/- No self-pairs are introduced by diagonal transport. -/
omit [DecidableEq X] in
theorem apart (h : Law L) (ne : a ≠ b) {x y : X} (d : Bond L a b x y) : x ≠ y := by
  induction d with
  | seed => exact ne
  | flip _ ih => exact Ne.symm ih
  | move z _ ih => exact fun e => ih (h.cancel z e)

structure Chain (L : X → X → X) (a b : X) : Prop where
  law : Law L
  faithful : Function.Injective L
  distinct : a ≠ b
  connected : Connected (Bond L a b)
  thin : Thin (Bond L a b)

namespace Chain
variable (h : Chain L a b)
include h

omit [DecidableEq X] in
theorem acts (z : X) : Motion (Bond L a b) (L z) :=
  ⟨h.law.cancel z,fun _ _ e => .move z e⟩

omit [DecidableEq X] in
theorem center (z : X) : L z z = z := h.law.honest h.faithful z

omit [DecidableEq X] in
theorem neighbor (z : X) : ∃ y, Bond L a b z y := by
  have extendPath (w : X) (path : Path (Bond L a b) a w) : ∃ y, Bond L a b w y := by
    cases path with
    | start => exact ⟨b,.seed⟩
    | add _ e => exact ⟨_,.flip e⟩
  exact extendPath z (h.connected a z)

theorem twice (z : X) : Twice L z := by
  obtain ⟨y,d⟩ := h.neighbor z
  have sq := (h.acts z).comp (h.acts z)
  have eq : L z ∘ L z = id := rigid h.thin h.connected Bond.flip sq
    ⟨fun _ _ e => e,fun _ _ e => e⟩ d (by simp only [Function.comp_apply,h.center,id_eq])
      (squareNear h.thin (h.acts z) (h.center z) d)
  exact fun t => congrFun eq t

theorem active (z : X) : L z ≠ id := by
  intro dead
  obtain ⟨y,d⟩ := h.neighbor z
  have fixed : L y z = z := by
    apply h.faithful
    exact (h.law.same y z).mpr (by rw [dead]; rfl)
  have eq := rigid h.thin h.connected Bond.flip (h.acts y) (h.acts z) d
    (fixed.trans (h.center z).symm) ((h.center y).trans (congrFun dead y).symm)
  exact apart h.law h.distinct d (h.faithful eq.symm)

theorem swaps {x y : X} (d : Bond L a b x y) : L x y ≠ y := by
  intro eq
  exact h.active x (rigid h.thin h.connected Bond.flip (h.acts x)
    (g := id) ⟨fun _ _ e => e,fun _ _ e => e⟩ d (h.center x) eq)

/-- A point stabilizer has at most two motions. Two actors fixing
the same point and exchanging its neighbours must be the same actor. -/
theorem onlyCenter {x y : X} (eq : L x y = y) : x = y := by
  obtain ⟨z,d⟩ := h.neighbor y
  have moved : L x z ≠ z := fun k => h.active x (rigid h.thin h.connected Bond.flip
    (h.acts x) (g := id) ⟨fun _ _ e => e,fun _ _ e => e⟩ d eq k)
  have u : Bond L a b y (L x z) := eq ▸ (h.acts x).keep d
  have v : Bond L a b y (L y z) := by
    have e := (h.acts y).keep d
    rw [h.center y] at e
    exact e
  apply h.faithful
  apply rigid h.thin h.connected Bond.flip (h.acts x) (h.acts y) d (eq.trans (h.center y).symm)
  rcases h.thin _ _ _ _ d u v with k|k|k
  · exact False.elim (moved k.symm)
  · exact False.elim (h.swaps d k.symm)
  · exact k

end Chain
end UHM.OrbitSupport
