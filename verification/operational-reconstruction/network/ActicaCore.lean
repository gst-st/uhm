import ActicaFusion
import ActicaQuestions
import ActicaParallel
set_option autoImplicit false

/-! The dimension test can be made on the original commands.
The ports may be inferred from stable questions, without naming a
coordinate, a sign, an axis or a number of ports. -/
namespace OperationalNetwork.Actica
open EchoSource WordResponse
variable {A I : Type} [DecidableEq A] [DecidableEq I] {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul

namespace Pairing
variable (P : Pairing V) (F : Frame V) (all : Finest G V)

include all in
theorem fork {a b : A} (ne : a ◇ b ≠ b ◇ a) :
    (P.menu F).Fork (V.atPort G.e) a b := by
  have r : Inside G V (F.rep (V.atPort G.e)) := F.sectionAt _
  refine ⟨V.atPort a,V.atPort b,fun h => ne (all.central h b),
    fun h => ne (all.central h a).symm,?_,(P.hits F a _ _).mpr (r.shift a),
    (P.hits F b _ _).mpr (r.shift b)⟩
  intro eq
  have back := all.central ((V.diff a b).mp eq) a
  apply ne
  have e := congrArg (G.mul a) back
  rw [← G.assoc, G.restore] at e
  exact e.symm

theorem growthIffOrder :
    Growth (P.connected F all).source.bench.q steps 3 ↔ ∃ a b, a ◇ b ≠ b ◇ a := by
  let c := P.connected F all
  rw [c.source.growthIffFork G.names G.full c.port]
  constructor
  · rintro ⟨a,b,f⟩
    obtain ⟨_,_,z,p⟩ := f.generate c.source (c.source.classify G.names G.full)
    refine ⟨a,b,fun eq => z.notZero c.port ?_⟩
    intro v i
    have swap : (P.menu F).link a b = (P.menu F).link b a := eq
    have t := p v i
    rw [← (P.menu F).wire,← (P.menu F).wire,← swap] at t
    omega
  rintro ⟨a,b,ne⟩
  exact ⟨a,b,P.fork F all ne⟩

theorem branches (order : ∃ a b, a ◇ b ≠ b ◇ a) : (P.connected F all).branches :=
  ((P.connected F all).cubic G.names G.full).mp ((P.growthIffOrder F all).mpr order)
end Pairing

namespace Arena
variable (G : Arena A) (order : ∃ a b, G.mul a b ≠ G.mul b a)
  (signal : ∃ x, G.point x ≠ G.point G.e)

def visible := G.view (G.hiddenOfNoncommuting order) signal

theorem readIff :
    Finest G (G.visible order signal) ↔
    ∀ R, Loss G R → ∀ x y, (∀ f, G.Question f → f x = f y) → R x y :=
  ⟨fun h R l x y e => h R l x y ((G.pointEq x y).mpr e),
   fun h R l x y e => h R l x y ((G.pointEq x y).mp e)⟩

/-- A synthesis theorem from the record tests. The result holds in every local frame. -/
theorem reconstruct (shared : Missing G) (maximal : Maximal G (G.visible order signal)) :
    ∃ (P : Pairing (G.visible order signal)) (all : Finest G (G.visible order signal)),
      ∀ F, (P.menu F).Reciprocal ∧ (P.menu F).Local ∧
        Growth (P.connected F all).source.bench.q steps 3 := by
  have h := (fusionIff G _).mpr ⟨shared,maximal⟩
  let P := pair h
  exact ⟨P,h,fun F => ⟨P.reciprocal F,P.compensation F h,(P.growthIffOrder F h).mpr order⟩⟩
end Arena

namespace Witness
def good : Pairing Witness.V := ⟨j,fibre.1,fibre.2.1,fibre.2.2⟩
def bad : Pairing U := ⟨j,flatFibre.1,flatFibre.2.1,flatFibre.2.2⟩
theorem controls (F : Pairing.Frame Witness.V) (D : Pairing.Frame U) :
    (good.menu F).Local ∧ ¬ (bad.menu D).Local :=
  ⟨good.compensation F finest,fun h => notFinest ((bad.localIff D).mp h)⟩
end Witness

theorem Parallel.repairable : ¬ Missing Parallel.H :=
  fun ok => Parallel.notLocal _ ((Parallel.P.indivisible (Pairing.frame Parallel.V)).mpr ok)

#print axioms Pairing.growthIffOrder
#print axioms Arena.reconstruct
#print axioms Witness.controls
#print axioms Parallel.repairable
end OperationalNetwork.Actica
