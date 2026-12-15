import EchoEdges
import EchoEdgeExample
set_option autoImplicit false

/-! Same labels, reversal, cascade table, port destinations and pulse
magnitudes. Forget just the sign. Reciprocity and connectivity survive.
Every signed observation now vanishes on all continuations. -/
namespace OperationalNetwork.EchoUnsigned
open EchoSource EchoGroup
open OperatorModel (I)

def plain : Menu A I where
  run a v i := v (a.2 ^^^ i)
  link := link
  back := back
  twice := twice
  reverse := reverse
  wire a b v := by
    have law : ∀ j k i : I, (j ^^^ k) ^^^ i = k ^^^ (j ^^^ i) := by decide +kernel
    funext i
    exact congrArg v (law a.2 b.2 i)
  add _ _ _ _ := rfl

theorem reciprocal : plain.Reciprocal := by
  rintro ⟨s,t⟩
  revert s t
  decide +kernel

theorem identicalPower (a : A) (v : I → Int) (i : I) :
    (plain.run a v i)^2 = (menu.run a v i)^2 := by
  have e (c : A) : v c.2 ^ 2 = (EchoGroup.read c v)^2 := by
    rcases c with ⟨s,t⟩
    cases s <;> simp [EchoGroup.read,Int.pow_succ, Int.neg_mul_neg]
  exact e (link (back a) (false,i))

theorem destinations (a : A) (i j : I) : plain.Hits a i j ↔ menu.Hits a i j := by
  have e (c : A) : pulse i c.2 ≠ 0 ↔ EchoGroup.read c (pulse i) ≠ 0 := by
    rcases c with ⟨s,t⟩
    cases s <;> simp [EchoGroup.read]
  exact e (link (back a) (false,j))

theorem connected (o i : I) : plain.Path o i := by
  by_cases ne : o = i
  · subst i
    exact .start
  obtain ⟨a,h⟩ := EchoSplit.connected o i ne
  exact .step .start ((destinations a o i).mpr h)

theorem forks (i : I) (a b : A) : plain.Fork i a b ↔ menu.Fork i a b := by
  simp only [Menu.Fork,destinations]

theorem fails : ¬ plain.Local := by
  intro h
  have bad := h ix 0 1 (by decide)
  exact (by decide +kernel : ¬ (plain.run ix (pulse 0) 1 +
    plain.run (plain.back ix) (pulse 0) 1 = 0)) bad

theorem silent (x : List A) (v : I → Int) (i : I) : plain.drive x v i = 0 := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    have same : plain.run (plain.back a) v = plain.run a v := rfl
    simp only [Menu.drive,same,Int.sub_self,ih,Int.add_zero]

theorem indistinguishable (v : I → Int) (i : I) (x y t : List A) :
    observe plain.drive v i (x ++ t) = observe plain.drive v i (y ++ t) := by
  simp only [observe,silent]

theorem signedPaths (i : I) : menu.Path 0 i := by
  by_cases ne : (0 : I) = i
  · subst i
    exact .start
  obtain ⟨a,h⟩ := EchoSplit.connected 0 i ne
  exact .step .start (a := a) h

def signed : menu.Connected where
  ports := ports
  full := portsFull
  port := 0
  reached := signedPaths
  reciprocal := transpose
  cancel := (menu.addressIff ports portsFull 0 signedPaths).mp blind

theorem contrast :
    plain.Fork 0 ix iy ∧ menu.Fork 0 ix iy ∧
    signed.source.bench.q (menu.wiring.turn [ix] [iy]) = 64 ∧
    observe plain.drive (ones I) 0 (plain.wiring.turn [ix] [iy]) = 0 := by
  have f : menu.Fork 0 ix iy :=
    ⟨1,2,by decide,by decide,by decide,by unfold Menu.Hits; decide +kernel,by unfold Menu.Hits; decide +kernel⟩
  exact ⟨(forks _ _ _).mpr f,f,(f.forecast signed.source labels full).2.2.2.2,
    by rw [observe,silent,Int.neg_zero]⟩

#print axioms reciprocal
#print axioms identicalPower
#print axioms connected
#print axioms indistinguishable
#print axioms contrast
end OperationalNetwork.EchoUnsigned
