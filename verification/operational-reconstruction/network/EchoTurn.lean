import EchoSource
set_option autoImplicit false

/-! The commutator is forced by signed reversal of an actual device
cascade. Triple responses follow by moving one factor through two
others, using only the measured double-pass identity. -/
namespace OperationalNetwork.EchoSource
open WordResponse TurnSelection
variable {A I R : Type} {D : Drive A I}

/-- One scalar probe always misses some distinction in future responses. -/
def Plural (q : List A → Int) :=
  ∀ b, ∃ x y, effect q x b = effect q y b ∧ ¬ ∀ t, q (x ++ t) = q (y ++ t)

theorem Plural.off {q : List A → Int} (p : Plural q) (h : WordResponse.Experiment q)
    (b : List A) : ∃ x, 0 < sq q x ∧ effect q x b = 0 := by
  obtain ⟨x,y,eq,diff⟩ := p b
  obtain ⟨u,back⟩ := h.inverse y
  have inv : Undo q y u := back
  have nn := h.positive (x ++ u)
  have ne : effect q (x ++ u) (x ++ u) ≠ 0 := fun e => diff ((h.separate x inv).mpr e)
  exact ⟨x ++ u,show 0 < effect q (x ++ u) (x ++ u) by omega,
    by rw [h.left,inv.first h.toPairLaw,eq,Int.add_right_neg]⟩

theorem Plural.start {q : List A → Int} (p : Plural q) (h : WordResponse.Experiment q) :
    ∃ x y, 0 < sq q x ∧ 0 < sq q y ∧ effect q x y = 0 := by
  obtain ⟨x,px,_⟩ := p.off h []
  obtain ⟨y,py,yx⟩ := p.off h x
  exact ⟨y,x,py,px,yx⟩

theorem Bench.move (B : Bench D) (a b c : List A) (v : I → Int) (i : I) :
    D a (D b (D c v)) i + D a (D c (D b v)) i = -effect B.q b c * D a v i := by
  rw [← B.add,show (fun j => D b (D c v) j + D c (D b v) j) =
     (fun j => -effect B.q b c * v j) from funext (B.polar _ _ _),B.scale]

theorem Wiring.expand (W : Wiring D R) (B : Bench D) (x y z : List A) (v : I → Int) (i : I) :
    D z (D (W.turn x y) v) i = D z (D x (D y v)) i - D z (D y (D x v)) i := by
  rw [show D (W.turn x y) v = (fun j => D x (D y v) j - D y (D x v) j)
    from funext (W.comm B _ _ _),B.sub]

/-- In the chosen normalization K is twice the scalar pairing. -/
theorem Wiring.double (W : Wiring D R) (B : Bench D)
    (x y z : List A) (v : I → Int) (i : I) :
    D (W.turn (W.turn x y) z) v i =
      2 * (effect B.q x z * D y v i - effect B.q y z * D x v i) := by
  have p := B.polar x z (D y v) i
  have r := B.polar y z (D x v) i
  have a := B.move x y z v i
  have b := B.move y x z v i
  rw [Int.neg_mul] at p r a b
  rw [W.comm B,W.comm B,W.expand B]
  omega

theorem Wiring.balanced (W : Wiring D R) (B : Bench D) :
    Balanced B.q W.turn := by
  have cy (x y z : List A) :
      effect B.q (W.turn x y) z = effect B.q (W.turn y z) x := by
    let v := ones I
    have p := B.polar y x (D z v) B.port
    have r := B.polar z x (D y v) B.port
    have a := B.move z y x v B.port
    have b := B.move y z x v B.port
    rw [B.expand,B.expand,W.comm B,W.expand B,W.comm B,W.expand B]
    unfold v at p r a b
    omega
  refine ⟨?_,cy,?_⟩
  · intro x y z w
    rw [cy,cy x,cy y,B.pair.right]
  intro x y
  rw [cy,cy,B.expand,W.comm B,W.expand B]
  omega

private theorem twiceLinear (B : Bench D) (z x y : List A) (a b : Int)
    (v : I → Int) (i : I) :
    D z (fun j => 2 * (a * D y v j - b * D x v j)) i =
      2 * (a * D z (D y v) i - b * D z (D x v) i) := by
  rw [B.scale,B.sub,B.scale,B.scale]

theorem Wiring.contraction (W : Wiring D R) (B : Bench D) (x y z t : List A) :
    effect B.q (W.turn x y) (W.turn z t) =
      2 * (effect B.q x z * effect B.q y t - effect B.q y z * effect B.q x t) := by
  have h := W.valid B
  rw [h.symm,(W.balanced B).cycle,(W.balanced B).cycle,B.expand,W.double B,
    show D (W.turn (W.turn x y) z) (ones I) =
      (fun i => 2 * (effect B.q x z * D y (ones I) i - effect B.q y z * D x (ones I) i))
      from funext (W.double B _ _ _ _), twiceLinear B,B.expand y t,B.expand x t,
      Int.mul_neg,Int.mul_neg,Int.mul_add, Int.mul_add]
  omega

theorem Wiring.law (W : Wiring D R) (B : Bench D) (p : Plural B.q) : Law B.q W.turn := by
  have h := W.valid B
  refine ⟨W.balanced B,?_,?_,?_,p.start h⟩
  · intro x y z t
    rw [W.contraction B,W.contraction B,W.contraction B,
      h.symm z x,h.symm z y,h.symm y x]
    omega
  · intro a x y ax ay xy
    rw [W.contraction B,xy,h.symm x a,ax,Int.mul_zero,Int.zero_mul]
    rfl
  intro x y px py xy
  unfold sq
  rw [W.contraction B,xy,Int.mul_zero,Int.sub_zero]
  exact Int.mul_pos (by decide) (Int.mul_pos px py)

theorem Wiring.dimension (W : Wiring D R) (B : Bench D) (p : Plural B.q)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    Growth B.q steps 3 ∧ Growth B.q (ball B.q) 3 :=
  (W.law B p).dimension (W.valid B) alphabet full

#print axioms Wiring.double
#print axioms Wiring.contraction
#print axioms Wiring.dimension
end OperationalNetwork.EchoSource
