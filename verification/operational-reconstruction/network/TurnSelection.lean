import GrowthDimension
set_option autoImplicit false

/-! A second operation on programs. It is a controlled deflection,
not the commutator of concatenated words (that commutator is invisible
to this meter). All hypotheses are scalar tests on executable words.
No spatial dimension, multiplication table or vector norm is supplied. -/
namespace OperationalNetwork.TurnSelection
open WordResponse
abbrev Turn (A : Type) := List A → List A → List A

variable {A : Type} {q : List A → Int} {T : Turn A}

structure Balanced (q : List A → Int) (T : Turn A) : Prop where
  add : ∀ x y z w, effect q (T (x ++ y) z) w = effect q (T x z) w + effect q (T y z) w
  cycle : ∀ x y z, effect q (T x y) z = effect q (T y z) x
  normal : ∀ x y, effect q (T x y) x = 0

structure Law (q : List A → Int) (T : Turn A) : Prop extends Balanced q T where
  jacobi : ∀ x y z t, effect q (T x y) (T z t) + effect q (T y z) (T x t) +
    effect q (T z x) (T y t) = 0
  preserve : ∀ a x y, effect q a x = 0 → effect q a y = 0 → effect q x y = 0 →
    effect q (T a x) (T a y) = 0
  active : ∀ x y, 0 < sq q x → 0 < sq q y → effect q x y = 0 → 0 < sq q (T x y)
  start : ∃ x y, 0 < sq q x ∧ 0 < sq q y ∧ effect q x y = 0

theorem Balanced.normalRight (B : Balanced q T) (x y : List A) : effect q (T x y) y = 0 := by
  rw [B.cycle,B.cycle,B.normal]

theorem Balanced.flip (B : Balanced q T) (h : WordResponse.Experiment q) (x y z : List A) :
    effect q (T x y) z = -effect q (T y x) z := by
  have e := B.normal (x ++ z) y
  rw [B.add,h.right,h.right,B.normal,B.normal,B.cycle z y x] at e
  omega

/-- A paired response to x and z driving two perpendicular probes.
Null diagonal terms for x, z and their composition isolate the mixed
terms. This step uses no Jacobi identity. -/
theorem Law.mix (L : Law q T) (h : WordResponse.Experiment q) {x y z t : List A}
    (xy : effect q x y = 0) (zy : effect q z y = 0) (xt : effect q x t = 0)
    (zt : effect q z t = 0) (yt : effect q y t = 0) :
    effect q (T x y) (T z t) = effect q (T y z) (T x t) := by
  have swap (u : List A) : effect q u (T (x ++ z) t) =
      effect q u (T x t) + effect q u (T z t) := by
    rw [h.symm,L.add,h.symm _ u,h.symm _ u]
  have e := L.preserve (x ++ z) y t (by rw [h.left,xy,zy,Int.zero_add])
    (by rw [h.left,xt,zt,Int.zero_add]) yt
  rw [L.add,swap,swap,L.preserve _ _ _ xy xt yt,L.preserve _ _ _ zy zt yt,
    L.flip h z y (T x t)] at e
  omega

theorem Law.four (L : Law q T) (h : WordResponse.Experiment q) {x y z t : List A}
    (xy : effect q x y = 0) (xz : effect q x z = 0) (yz : effect q y z = 0)
    (xt : effect q x t = 0) (yt : effect q y t = 0) (zt : effect q z t = 0) :
    effect q (T x y) (T z t) = 0 := by
  have a := L.mix h xy ((h.symm _ _).trans yz) xt zt yt
  have b := L.mix h yz xz yt xt zt
  have c := L.jacobi x y z t
  omega

/-- Given an orthogonal triple, turn the first two into a probe
and test it against the third. Any output is perpendicular to all
three, so the four-way cancellation kills its own square. -/
theorem Law.nested (L : Law q T) (h : WordResponse.Experiment q) {x y z : List A}
    (xy : effect q x y = 0) (xz : effect q x z = 0) (yz : effect q y z = 0) :
    sq q (T (T x y) z) = 0 := by
  let t := T (T x y) z
  have xt : effect q x t = 0 := by
    rw [h.symm,show t = T (T x y) z from rfl,L.cycle,L.flip h z x,
      h.symm (T x z),L.preserve x y z xy xz yz,Int.neg_zero]
  have yt : effect q y t = 0 := by
    rw [h.symm,show t = T (T x y) z from rfl,L.cycle,L.flip h z y,
      h.symm (T y z),L.flip h x y,L.preserve y x z ((h.symm _ _).trans xy) yz xz,
      Int.neg_zero,Int.neg_zero]
  have zt : effect q z t = 0 := (h.symm _ _).trans (L.normalRight _ _)
  change effect q (T (T x y) z) t = 0
  rw [L.cycle,h.symm]
  exact L.four h xy xz yz xt yt zt

/-- No fourth live word can be orthogonal to x, y and their turn. -/
theorem Law.complete (L : Law q T) (h : WordResponse.Experiment q) {x y z : List A}
    (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0)
    (zx : effect q z x = 0) (zy : effect q z y = 0) (zp : effect q z (T x y) = 0) :
    sq q z = 0 := by
  have nn : 0 ≤ sq q z := h.positive z
  by_cases pos : 0 < sq q z
  · have nz := L.active _ _ (L.active _ _ px py xy) pos ((h.symm _ _).trans zp)
    have flat := L.nested h xy ((h.symm _ _).trans zx) ((h.symm _ _).trans zy)
    omega
  omega

theorem Law.frame (L : Law q T) (h : WordResponse.Experiment q) {x y : List A}
    (px : 0 < sq q x) (py : 0 < sq q y) (xy : effect q x y = 0) :
    Frame q [x,y,T x y] := by
  have axes : Axes q [x,y,T x y] := by
    refine ⟨px,?_,py,?_,L.active _ _ px py xy,(fun _ m => by cases m),True.intro⟩
    · intro v mem
      rcases List.mem_cons.mp mem with rfl|tail
      · exact xy
      rw [List.mem_singleton.mp tail,h.symm,L.normal]
    intro v mem
    rw [List.mem_singleton.mp mem,h.symm,L.normalRight]
  refine ⟨axes,?_⟩
  intro a b eq
  obtain ⟨u,p⟩ := h.inverse b
  have undo : Undo q b u := p
  have zero (i : List A) (m : i ∈ [x,y,T x y]) : effect q (a ++ u) i = 0 := by
    rw [h.left,undo.first h.toPairLaw,eq _ m,Int.add_right_neg]
  apply (h.separate a undo).mpr
  exact L.complete h px py xy (zero x (.head _)) (zero y (.tail _ (.head _)))
    (zero _ (.tail _ (.tail _ (.head _))))

theorem Law.dimension (L : Law q T) (h : WordResponse.Experiment q)
    (labels : List A) (full : ∀ a, a ∈ labels) :
    Growth q steps 3 ∧ Growth q (ball q) 3 := by
  obtain ⟨x,y,px,py,xy⟩ := L.start
  exact (L.frame h px py xy).growth h labels full

#print axioms Law.nested
#print axioms Law.dimension
end OperationalNetwork.TurnSelection
