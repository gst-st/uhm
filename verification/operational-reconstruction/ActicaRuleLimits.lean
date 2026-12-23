import ActicaUniformRule
set_option autoImplicit false

namespace UHM.Uniform
open FreeLaw
variable {I X Y : Type}

theorem diagonal (m : Op X) (p : I → X) (x y : X) :
    GeneratedHere (parallel m m) (zip p p) (x,y) ↔ x = y ∧ GeneratedHere m p x := by
  constructor
  · rintro ⟨t,h⟩
    rw [split,Prod.mk.injEq] at h
    exact ⟨h.1.symm.trans h.2,t,h.1⟩
  · rintro ⟨rfl,t,rfl⟩
    exact ⟨t,split _ _ _ _ _⟩

/-- Independent draws with two different possible reports cannot
both be reproduced by a single synchronised use of identical inputs. -/
theorem rectangle (m : Op X) (p : I → X) (read : X → Y) (support : Y → Prop)
    (all : ∀ a b, support a → support b →
      ∃ x y, GeneratedHere (parallel m m) (zip p p) (x,y) ∧ read x = a ∧ read y = b)
    (a b : Y) (ha : support a) (hb : support b) : a = b := by
  obtain ⟨x,y,h,rfl,rfl⟩ := all a b ha hb
  exact congrArg read ((diagonal _ _ _ _).mp h).1

/-- A law which ever produces a bare input on a free sector can
only be a projection. No assumption on the other experiments. -/
theorem leaf (k : Rule I) (ok : Internal k ∧ Coherent k) {J : Type}
    (p : I → Tree J) (j : J) (e : k _ Tree.app p = .var j) :
    ∃ i, ∀ X m q, k X m q = q i := by
  have h := (universal k).mp ok
  rw [h] at e ⊢
  cases hc : code k with
  | var i => exact ⟨i,fun _ _ _ => rfl⟩
  | app u v => rw [hc] at e; contradiction

theorem reversible (k : Rule Unit) (ok : Internal k ∧ Coherent k)
    (onto : ∀ (X : Type) (m : Op X) (x : X), ∃ a, k _ m (fun _ => a) = x)
    (m : Op X) (x : X) : k _ m (fun _ => x) = x := by
  obtain ⟨_,e⟩ := onto (Tree Unit) Tree.app (.var ())
  obtain ⟨_,h⟩ := leaf k ok _ _ e
  exact h _ _ _

theorem recombine (k : Rule I) (ok : Internal k ∧ Coherent k)
    (same : ∀ (X : Type) (m : Op X) (x : X), k _ m (fun _ => x) = x) :
    ∃ i, ∀ X m p, k X m p = p i :=
  leaf k ok _ () (same (Tree Unit) Tree.app (.var ()))

end UHM.Uniform
