import ActicaCriterion
import ActicaTransportCases
import ActicaTriangle
set_option autoImplicit false

/-! Search for *local* oriented interaction separately from global
reconstruction. The two searches have different counterexamples. -/
namespace OperationalNetwork.Actica
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul
local infixl:70 " ⋆ " => Witness.G.mul

open EchoGroup (ix iy)
theorem chartIff :
    Nonempty (Chart G a b) ↔ a ◇ b ≠ b ◇ a ∧ a ◇ b ◇ a = b ∧ b ◇ a ◇ b = a := by
  constructor
  · rintro ⟨C⟩
    have p : C.map (ix ⋆ iy) ≠ C.map (iy ⋆ ix) := fun h =>
        (by decide : ix ⋆ iy ≠ iy ⋆ ix) (C.injective h)
    have l : C.map (EchoGroup.ix ⋆ EchoGroup.iy ⋆ EchoGroup.ix) = C.map EchoGroup.iy := rfl
    have r : C.map (EchoGroup.iy ⋆ EchoGroup.ix ⋆ EchoGroup.iy) = C.map EchoGroup.ix := rfl
    rw [C.link,C.link,C.first,C.second] at p l r
    exact ⟨p,l,r⟩
  rintro ⟨diff,l,r⟩
  exact ⟨chart diff l r⟩

/-- One search on pairs of commands. An edge violation elsewhere
in the source cannot mask a valid local experiment. -/
def localPairs (G : Arena A) :=
  G.names.flatMap fun x => (G.names.filter fun y =>
    decide (G.mul x y ≠ G.mul y x ∧ G.mul (G.mul x y) x = y ∧ G.mul (G.mul y x) y = x)).map
      (Prod.mk x)

theorem localPairsIff : (a,b) ∈ localPairs G ↔ Nonempty (Chart G a b) := by
  rw [chartIff]
  constructor
  · intro h
    obtain ⟨x,_,m⟩ := List.mem_flatMap.mp h
    obtain ⟨y,h,eq⟩ := List.mem_map.mp m
    cases eq
    exact of_decide_eq_true (List.mem_filter.mp h).2
  rintro h
  exact List.mem_flatMap.mpr ⟨a,G.full a,List.mem_map.mpr
    ⟨b,List.mem_filter.mpr ⟨G.full b,decide_eq_true h⟩,rfl⟩⟩

def selected (G : Arena A) :=
  match G.names.find? (fun a => G.names.any (fun b => decide (G.mul a b ≠ G.mul b a))) with
  | none => false
  | some a => probe G a

theorem selectedIff :
    selected G = true ↔ ∃ (order : ∃ a b, a ◇ b ≠ b ◇ a) (vis : ∃ x, G.point x ≠ G.point G.e),
      Finest G (G.visible order vis) := by
  unfold selected
  split
  next no =>
    simp only [List.find?_eq_none,List.any_eq_true,decide_eq_true_iff] at no
    constructor
    · intro h; contradiction
    rintro ⟨⟨a,b,d⟩,_,_⟩
    exact False.elim (no a (G.full _) ⟨b,G.full _,d⟩)
  next a hit =>
    have pos := List.find?_some hit
    obtain ⟨b,_,h⟩ := List.any_eq_true.mp pos
    have d := of_decide_eq_true h
    rw [certificate d]
    exact ⟨fun ⟨v,p⟩ => ⟨⟨a,b,d⟩,v,p⟩,fun ⟨_,v,p⟩ => ⟨v,p⟩⟩

theorem localWithoutGlobal :
    (∃ a b, (a,b) ∈ localPairs Refinement.G) ∧ selected Refinement.G = false := by
  refine ⟨⟨_,_,localPairsIff.mpr (chartIff.mpr ContextCases.q16Pair)⟩,?_⟩
  apply Bool.eq_false_iff.mpr
  intro h
  obtain ⟨_,_,fine⟩ := selectedIff.mp h
  exact ContextCases.q16Failure (trackIff.mp fine.transport)

theorem orderWithoutChart :
    (∃ x y, Triangle.G.mul x y ≠ Triangle.G.mul y x) ∧
      ¬ ∃ a b, (a,b) ∈ localPairs Triangle.G :=
  ⟨Triangle.order,fun ⟨a,b,p⟩ => Triangle.absent ⟨a,b,chartIff.mp (localPairsIff.mp p)⟩⟩

#print axioms chartIff
#print axioms localPairsIff
#print axioms selectedIff
#print axioms orderWithoutChart
#print axioms localWithoutGlobal
end OperationalNetwork.Actica
