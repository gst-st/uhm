import ActicaSelectionTest
import ActicaExperiment
set_option autoImplicit false

/-! Two order tests are complete up to the centre. A chart and a
central remainder cover the source, with just one common bit.
No complement or choice of calibration is assumed. -/
namespace OperationalNetwork.Actica
open EchoGroup (ix iy)
variable {A : Type} {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul
local infixl:70 " ⋆ " => Witness.G.mul

theorem quietUnit (G : Arena A) : Quiet G G.e := by
  intro y
  rw [G.left,G.right]

theorem Quiet.product {x y : A} (hx : Quiet G x) (hy : Quiet G y) : Quiet G (x ◇ y) := by
  intro z
  rw [G.assoc,hy z,← G.assoc,hx z,G.assoc]

variable [DecidableEq A]
def profile (G : Arena A) (a b x : A) := (agrees G a x, agrees G b x)

namespace Chart
variable (C : Chart G a b)

omit [DecidableEq A] in
theorem square : C.map Witness.j = a ◇ a := by
  change C.map (ix ⋆ ix) = _
  rw [C.link,C.first]

theorem comparison (u : EchoGroup.A) :
    profile G a b (C.map u) = profile Witness.G ix iy u := by
  unfold profile agrees
  simp only [← C.first,← C.second,← C.link,C.injective.eq_iff]

theorem atCentre (u : EchoGroup.A) (h : Quiet G (C.map u)) :
    u = Witness.G.e ∨ u = Witness.j := by
  have test := C.comparison u
  rw [profile,agrees,agrees,← h a,← h b] at test
  have eq : (true,true) = profile Witness.G ix iy u := by simpa using test
  exact (show ∀ i : Bool, ∀ t : Fin 4, (true,true) = profile Witness.G ix iy (i,t) →
    (i,t) = Witness.G.e ∨ (i,t) = Witness.j by decide) u.1 u.2 eq

end Chart

namespace Track
variable (law : Track G) (ne : G.mul a b ≠ G.mul b a)
include law ne

theorem centreIff (x y : A) :
    profile G a b x = profile G a b y ↔ Quiet G (G.rev x ◇ y) := by
  rw [law.twoTests ne,profile,profile,Prod.mk.injEq,
    ← (law.question a).reflect (G.rev x),← (law.question b).reflect (G.rev x),G.undo]
  simp only [agrees,G.left,G.right,decide_eq_decide,true_iff]
  exact and_congr eq_comm eq_comm

theorem cover (C : Chart G a b) (x : A) :
    ∃ u z, Quiet G z ∧ x = C.map u ◇ z := by
  have full : ∀ p q : Bool, ∃ u : EchoGroup.A, profile Witness.G ix iy u = (p,q) := by
    intro p q
    cases p <;> cases q
    · exact ⟨EchoGroup.iz,rfl⟩
    · exact ⟨iy,rfl⟩
    · exact ⟨ix,rfl⟩
    exact ⟨Witness.G.e,rfl⟩
  obtain ⟨u,e⟩ := full (agrees G a x) (agrees G b x)
  have quiet := (law.centreIff ne (C.map u) x).mp ((C.comparison u).trans e)
  exact ⟨u,_,quiet,(G.restore _ _).symm⟩

/-- Which part of the full command space is forced by one pair? -/
theorem ontoIff (C : Chart G a b) :
    (∀ x, ∃ u, C.map u = x) ↔ OnlySquare G a := by
  constructor
  · intro onto t sq
    obtain ⟨u,rfl⟩ := onto t
    rcases C.atCentre u (law.fixed _ sq) with rfl|rfl
    · exact .inl C.one
    exact .inr C.square
  intro all x
  obtain ⟨u,z,q,rfl⟩ := law.cover ne C x
  rcases all z ((law.quietIff ne z).mp q) with rfl|rfl
  · exact ⟨u,(G.right _).symm⟩
  exact ⟨u ⋆ Witness.j,by rw [C.link,C.square]⟩
end Track

#print axioms Chart.atCentre
#print axioms Track.centreIff
#print axioms Track.cover
#print axioms Track.ontoIff
end OperationalNetwork.Actica
