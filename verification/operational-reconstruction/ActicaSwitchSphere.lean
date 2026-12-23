import ActicaSwitchFour
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

variable (h : Experiment q)
include h

/-- A weighted sum of three settings is an executable probe. -/
theorem tripleBound (x a b c : List A)
    (ab : effect q a b = 0) (ac : effect q a c = 0) (bc : effect q b c = 0)
    (sa : sq q a = sq q x) (sb : sq q b = sq q x) (sc : sq q c = sq q x) :
    effect q a x * effect q a x + effect q b x * effect q b x +
      effect q c x * effect q c x ≤ sq q x * sq q x := by
  obtain ⟨u,r⟩ := h.signed a (effect q a x)
  obtain ⟨v,s⟩ := h.signed b (effect q b x)
  obtain ⟨w,t⟩ := h.signed c (effect q c x)
  let z := u ++ v ++ w
  let m := effect q a x * effect q a x + effect q b x * effect q b x +
    effect q c x * effect q c x
  have hit : effect q z x = m := by unfold z m; rw [h.left,h.left,r,s,t]
  have uv : effect q u v = 0 := by rw [r,h.symm a v,s,h.symm b a,ab,Int.mul_zero,Int.mul_zero]
  have uw : effect q u w = 0 := by rw [r,h.symm a w,t,h.symm c a,ac,Int.mul_zero,Int.mul_zero]
  have vw : effect q v w = 0 := by rw [s,h.symm b w,t,h.symm c b,bc,Int.mul_zero,Int.mul_zero]
  have cost : sq q z = sq q x * m := by
    unfold z m
    rw [h.plus,h.plus,h.left,uv,uw,vw,h.normMul r,h.normMul s,h.normMul t,sa,sb,sc]
    simp only [Int.mul_zero,Int.add_zero,Int.mul_add,Int.mul_assoc]
  have k := h.cauchy z x
  rw [hit,cost,Int.mul_comm (sq q x),Int.mul_assoc] at k
  change m ≤ _
  by_cases p : 0 < m
  · exact Int.le_of_mul_le_mul_left k p
  exact Int.le_trans (Int.le_of_not_gt p) (Int.mul_nonneg (h.positive _) (h.positive _))

theorem ball {u : A → List A}
    (l : SwitchTest q s) (r : SwitchTest q t) (k : SwitchTest q u)
    (a : Independent q s t) (b : Independent q s u) (c : Independent q t u)
    (x : List A) :
    observe q s x * observe q s x + observe q t x * observe q t x +
    observe q u x * observe q u x ≤ sq q x * sq q x :=
  tripleBound h x _ _ _ (perpendicular h a x) (perpendicular h b x) (perpendicular h c x)
    (size h l x) (size h r x) (size h k x)

namespace Double
open OperationalNetwork.Bell.Plane
omit h in
theorem sphere (x : List W) :
    observe read s₁ x * observe read s₁ x + observe read s₂ x * observe read s₂ x +
    observe read s₃ x * observe read s₃ x = sq read x * sq read x := by
  obtain ⟨a,b,c,d,e,f⟩ := ports x
  obtain ⟨g,k,_⟩ := ports (wire turn x)
  obtain ⟨_,_,i,j,_⟩ := ports (wire s₁ (wire turn x))
  simp only [observe,sq,mixed,s₃,compose,i,j,g,k,e,f,a,b,c,d,dot]
  simp only [Int.mul_add, Int.add_mul, Int.neg_mul, Int.mul_neg, Int.neg_neg,
    Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
  omega

end Double

end UHM.Switch
