import ActicaOrder
import ActicaRefinement
import ActicaTrack
set_option autoImplicit false

/-! Separate the transport test from the uniqueness of the nontrivial
involution. The direct product also admits two lifts of the same port
projection fixing the original pair. -/
namespace OperationalNetwork.Actica.ContextCases
open EchoGroup (ix iy)

section
open Witness

theorem q8Context : Track G := by
  intro a b
  by_cases eq : G.mul a b = G.mul b a
  · exact .inl eq
  right
  have sq := squared a (fun h => eq (finest.central h b)) j fibre.1 fibre.2.1
  have flip := (good.relative a b G.e).mp eq
  rw [G.right,G.right] at flip
  apply G.sameRight (a := a)
  rw [G.assoc (G.mul a b),sq]
  exact flip.symm

theorem q8Only : OnlySquare G ix := by
  intro t sq
  by_cases trivial : t = G.e
  · exact .inl trivial
  exact .inr ((finest.involution trivial sq fibre.1).resolve_left fibre.2.1).symm

end

section
open Refinement

theorem q16Only : OnlySquare G b := by
  intro t sq
  by_cases trivial : t = G.e
  · exact .inl trivial
  have loss := blendLoss trivial sq
  have h : j = G.e ∨ j = G.mul G.e t := loss.symm (shared loss)
  rw [G.left] at h
  exact .inr (h.resolve_left (by decide)).symm

/-- The commands b and a² invert each other. -/
theorem q16Pair :
    let c := G.mul a a
    G.mul b c ≠ G.mul c b ∧ G.mul (G.mul b c) b = c ∧ G.mul (G.mul c b) c = b := by
  decide

/-- Keeping b fixed, the noncommuting commands b and ab fail both tests. -/
theorem q16Apart :
    let c := G.mul a b
    G.mul b c ≠ G.mul c b ∧ G.mul (G.mul b c) b ≠ c ∧ G.mul (G.mul c b) c ≠ b := by
  decide

theorem q16Failure : ¬ Track G :=
  fun h => q16Apart.2.1 ((h b (G.mul a b)).resolve_left q16Apart.1)

/-- Continuing the b-edge out of the identity by ab breaks adjacency. -/
theorem q16Edge :
    let c := G.mul a b
    Adjacent G b G.e b ∧ ¬ Adjacent G b (G.mul c G.e) (G.mul c b) := by
  refine ⟨.inl (G.right b),?_⟩
  rw [Adjacent,G.right,← G.assoc]
  exact fun h => q16Apart.2.1 (h.resolve_left q16Apart.1)

end

section
open Parallel

theorem parallelContext : Track H := by
  rintro ⟨a,p⟩ ⟨b,q⟩
  rcases q8Context a b with eq | inv
  · exact .inl (Prod.ext eq (Bool.xor_comm p q))
  exact .inr (Prod.ext inv ((show ∀ x y : Bool, ((x ^^ y) ^^ x) = y by decide) p q))

theorem parallelExtra : ¬ OnlySquare H first :=
  fun h => (by decide : extra ≠ H.mul first first)
    ((h extra extraSquare.2).resolve_left (by decide))

/-- A homomorphism to the original eight commands which takes the
two chosen commands and the port projection to their prescribed values. -/
structure Extension (f : State → EchoGroup.A) : Prop where
  unit : f H.e = Witness.G.e
  product : ∀ x y, f (H.mul x y) = Witness.G.mul (f x) (f y)
  firstImage : f first = ix
  secondImage : f second = iy
  ports : ∀ x, Witness.V.atPort (f x) = (port x).1

def twist (x : State) : EchoGroup.A :=
  if x.2 then Witness.G.mul x.1 Witness.j else x.1

theorem projection : Extension Prod.fst :=
  ⟨rfl,fun _ _ => rfl,rfl,rfl,fun _ => rfl⟩

theorem twisted : Extension twist := by
  refine ⟨rfl,?_,rfl,rfl,?_⟩
  · rintro ⟨x,p⟩ ⟨y,q⟩
    have central := Witness.finest.central Witness.fibre.1 y
    cases p <;> cases q
    · rfl
    · exact Witness.G.assoc x y Witness.j
    · change Witness.G.mul (Witness.G.mul x y) Witness.j =
        Witness.G.mul (Witness.G.mul x Witness.j) y
      rw [Witness.G.assoc,Witness.G.assoc,central]
    change Witness.G.mul x y =
      Witness.G.mul (Witness.G.mul x Witness.j) (Witness.G.mul y Witness.j)
    rw [← Witness.G.assoc, Witness.G.assoc x,central,← Witness.G.assoc x]
    exact (Witness.good.twice _).symm
  intro x
  unfold twist
  split
  · exact Witness.fibre.1.shift x.1
  rfl

theorem ambiguity :
    Extension Prod.fst ∧ Extension twist ∧
    Prod.fst extra = Witness.G.e ∧ twist extra = Witness.j ∧ Prod.fst ≠ twist :=
  ⟨projection,twisted,rfl,rfl,fun eq => Witness.fibre.2.1 (congrFun eq.symm extra)⟩

end

theorem independence :
    (Transport Witness.G ∧ OnlySquare Witness.G ix) ∧
    (Transport Parallel.H ∧ ¬ OnlySquare Parallel.H Parallel.first) ∧
    (¬ Transport Refinement.G ∧ OnlySquare Refinement.G Refinement.b) :=
  ⟨⟨trackIff.mpr q8Context,q8Only⟩,⟨trackIff.mpr parallelContext,parallelExtra⟩,
    ⟨fun h => q16Failure (trackIff.mp h),q16Only⟩⟩

#print axioms q8Context
#print axioms q8Only
#print axioms q16Only
#print axioms q16Pair
#print axioms q16Apart
#print axioms q16Failure
#print axioms q16Edge
#print axioms parallelContext
#print axioms parallelExtra
#print axioms projection
#print axioms twisted
#print axioms ambiguity
#print axioms independence
end OperationalNetwork.Actica.ContextCases
