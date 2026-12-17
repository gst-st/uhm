import TripleBlindDeterminant
set_option autoImplicit false

/-! A uniform preparation and one unrestricted second preparation always
share a blind direction. The determinant curve is auxiliary. Its endpoint
need not be an admissible preparation, since no data are taken along it. -/
namespace UHM.Triples
open Lean.Grind Blind

theorem blind {F : Type} [Field F] [IsCharP F 0] [DecidableEq F] (p : Fin 7 → F) :
    ∃ z : Fin 35 → F, (∃ i, z i ≠ 0) ∧
      ∀ e, pairSum z e = 0 ∧ pairSum (fun i => mass p i * z i) e = 0 := by
  let q : Fin 7 → F := fun i => #[0,1,2,0,1,2,3][i.val]
  have endPoint : path p q 1 = q := by
    funext i
    unfold path
    blind_ring
  apply specialize p q (n := 9) (fun b t => minor (path p q t) b) (minorDegree p q)
  · rw [endPoint]
    exact anchor
  · exact fun t => minorKernel (path p q t)

end UHM.Triples
