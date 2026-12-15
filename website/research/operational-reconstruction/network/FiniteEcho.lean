import EchoOrigin
import RawExample
import EchoLine
import ActionSpan
set_option autoImplicit false

/-! Two closed menus on the same physical ports, and the effect of
forgetting the sign convention of the primitive trials. -/
namespace OperationalNetwork.EchoSource
open WordResponse

/-- A positive determinant forces a nonzero *measured* triple
correlation outside even the divisible closure of the input pair. -/
theorem outside {A I R : Type} {D : Drive A I} (W : Wiring D R) (B : Bench D)
    (x y : List A) (p : 0 < area B.q x y) :
    0 < sq B.q (W.turn x y) ∧ ¬ ActionSpan.Made B.q [x,y] (W.turn x y) := by
  have live : 0 < sq B.q (W.turn x y) := by rw [W.areaLaw B]; omega
  refine ⟨live,?_⟩
  intro built
  apply Int.ne_of_gt live
  apply built.vanish (W.valid B)
  intro i m
  rcases List.mem_cons.mp m with e | last
  · rw [e]; exact (W.balanced B).normal _ _
  rw [List.mem_singleton.mp last]
  exact (W.balanced B).normalRight _ _

theorem reverseAll {A I : Type} (M : Menu A I) (B : Bench M.drive) (x y t : List A) :
    let f := fun w : List A => w.map M.back
    B.q (f x) = B.q x ∧
    effect B.q (f x) (f y) = effect B.q x y ∧
    effect B.q (M.wiring.turn (f x) (f y)) (f t) =
      -effect B.q (M.wiring.turn x y) t := by
  intro f
  have neg (a : List A) (v : I → Int) :
      M.drive (f a) v = fun i => -M.drive a v i := funext (M.flipped _ _)
  have eq (a : List A) : B.q (f a) = B.q a := by
    simp only [Bench.q,neg,B.negative,Int.neg_neg]
  have swap (a b : List A) : effect B.q (f a) (f b) = effect B.q a b := by
    rw [effect,effect,← show f (a ++ b) = f a ++ f b from List.map_append,eq,eq,eq]
  have row : M.drive (M.wiring.turn (f x) (f y)) = M.drive (M.wiring.turn x y) := by
    funext v i
    rw [M.wiring.comm B,M.wiring.comm B]
    simp only [neg,B.negative,Int.neg_neg]
  refine ⟨eq x,swap x y,?_⟩
  simp only [B.expand,row,neg,B.negative]
  omega

/-- A short scalar test, without a supplied interaction or an
orthogonal frame. Repeating a single command is not needed. -/
def determinant {A : Type} (q : List A → Int) (a b : A) :=
  4 * (q [a] * q [b]) - (q [a,b] - q [a] - q [b])^2

theorem Bench.twice {A I : Type} {D : Drive A I} (B : Bench D) (x : List A) :
    sq B.q x = 2 * B.q x := by
  rw [sq,B.expand,Bench.q]
  omega

theorem selection {A I : Type} [DecidableEq I] {M : Menu A I}
    (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels) :
    Growth s.bench.q steps 3 ↔ ∃ a b, 0 < determinant s.bench.q a b := by
  have e (a b : A) : area s.bench.q [a] [b] = determinant s.bench.q a b := by
    rw [area,determinant,s.bench.twice,s.bench.twice,Int.mul_assoc,Int.mul_left_comm (s.bench.q [a]) 2,
      ← Int.mul_assoc,Int.pow_succ,Int.pow_succ,Int.pow_zero,Int.one_mul]
    rfl
  simp only [M.wiring.cubicIff s.bench labels full,e]

/-- Reversing the laboratory convention preserves every two-word
measurement. Testing against the actual output detects the sign. -/
theorem handed {A I : Type} [DecidableEq I] {M : Menu A I} (s : M.Source)
    (x y : List A) (live : 0 < area s.bench.q x y) :
    let f := fun w : List A => w.map M.back
    let z := M.wiring.turn x y
    effect s.bench.q (M.wiring.turn (f x) (f y)) (f z) < 0 ∧
      0 < effect s.bench.q (M.wiring.turn x y) z := by
  intro f z
  have p := (outside M.wiring s.bench x y live).1
  have pos : 0 < effect s.bench.q (M.wiring.turn x y) z := p
  exact ⟨by rw [(reverseAll M s.bench x y z).2.2]; omega,pos⟩

#print axioms selection
#print axioms handed

end OperationalNetwork.EchoSource

namespace OperationalNetwork.EchoGroup
open EchoSource WordResponse OperatorModel

def source : menu.Source where
  ports := ports
  full := portsFull
  port := 0
  reciprocal := transpose
  unaddressed := blind

theorem measured :
    sq source.bench.q [ix] = 8 ∧ sq source.bench.q [iy] = 8 ∧
    effect source.bench.q [ix] [iy] = 0 := by decide +kernel

theorem areaTest : area source.bench.q [ix] [iy] = 64 := by
  rw [area,measured.1,measured.2.1,measured.2.2]
  rfl

theorem plural : Plural source.bench.q :=
  (menu.wiring.detector source.bench).mpr ⟨ix,iy,by rw [areaTest]; decide⟩

theorem growth : Growth source.bench.q steps 3 ∧ Growth source.bench.q (ball source.bench.q) 3 :=
  menu.wiring.dimension source.bench plural labels full

theorem orderSignal :
    sq source.bench.q (menu.wiring.turn [ix] [iy]) = 128 ∧
    ¬ ActionSpan.Made source.bench.q [[ix],[iy]] (menu.wiring.turn [ix] [iy]) := by
  have p : 0 < area source.bench.q [ix] [iy] := by rw [areaTest]; decide
  exact ⟨by rw [menu.wiring.areaLaw source.bench,areaTest]; rfl,
    (outside menu.wiring source.bench _ _ p).2⟩

def line : EchoLine.menu.Source where
  ports := ports
  full := portsFull
  port := 0
  reciprocal := EchoLine.transpose
  unaddressed := EchoLine.blind

theorem restriction :
    Growth line.bench.q steps 1 ∧ Growth line.bench.q (ball line.bench.q) 1 ∧
    line.bench.q [EchoLine.ix] = 4 ∧ ¬ Plural line.bench.q :=
  ⟨(EchoLine.growth _).1,(EchoLine.growth _).2,EchoLine.live _,EchoLine.single _⟩

#print axioms measured
#print axioms growth
#print axioms orderSignal
#print axioms restriction
#print axioms EchoSource.reverseAll
end OperationalNetwork.EchoGroup
