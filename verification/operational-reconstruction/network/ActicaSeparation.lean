import ActicaCriterion
set_option autoImplicit false

/-! Evaluate the existing double-pass instrument after calibration onto
the embedded chart. Single instructions do not identify a calibration.
Two suffice, provided the comparison is a sum of signals on a common
preparation and not a cascade of the two instructions. -/
namespace OperationalNetwork.Actica.Split
open EchoGroup (ix iy)
open EchoSource (observe ones)
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A} {C : Chart G a b}
local infixl:70 " ◇ " => G.mul
local infixl:70 " ⋆ " => Witness.G.mul

def base : Pairing.Frame Witness.V where
  rep i := (false,i)
  sectionAt _ := rfl

def meter := observe (Witness.good.menu base).drive (ones (Fin 4)) 0

theorem meterTests : meter [] = 0 ∧ meter [ix] = 4 ∧
    meter [Witness.j ⋆ ix] = 4 ∧ meter [ix,ix] = 16 ∧
    meter [ix,Witness.j ⋆ ix] = 0 := by decide

theorem partnerTest (u : EchoGroup.A) : meter [u] = meter [u ⋆ Witness.j] := by
  rcases u with ⟨s,i⟩
  revert s i
  decide

variable (D E : Split C)
def reading (D : Split C) (w : List A) := meter (w.map D.read)

theorem sharedFrame (u : EchoGroup.A) : D.read (C.map u) = E.read (C.map u) := by
  rw [D.keep,E.keep]

theorem quietImage {z : A} (quiet : Quiet G z) :
    D.read z = Witness.G.e ∨ D.read z = Witness.j := by
  have comm (u : EchoGroup.A) : D.read z ⋆ u = u ⋆ D.read z := by
    have p := congrArg D.read (quiet (C.map u))
    rwa [D.link,D.link,D.keep] at p
  have t : ∀ s : Bool, ∀ i : Fin 4, (s,i) ⋆ ix = ix ⋆ (s,i) →
      (s,i) ⋆ iy = iy ⋆ (s,i) → (s,i) = Witness.G.e ∨ (s,i) = Witness.j := by decide
  exact t _ _ (comm ix) (comm iy)

theorem singles (x : A) : D.reading [x] = E.reading [x] := by
  have p := congrArg E.read (D.recover x)
  rw [E.link,E.keep] at p
  change meter [D.read x] = meter [E.read x]
  rw [← p]
  rcases E.quietImage (show Quiet G (D.drift x) from D.rest x) with h|h
  · rw [h,Witness.G.right]
  rw [h,partnerTest]

/-- A quiet switch isolates the disagreement between two projections.
Use only the first reference command and the switched command. -/
theorem separate {x : A} (diff : D.read x ≠ E.read x) :
    ∃ z, Quiet G z ∧ D.read z = Witness.G.e ∧ E.read z = Witness.j ∧
      D.reading [a] = 4 ∧ E.reading [a] = 4 ∧
      D.reading [z ◇ a] = 4 ∧ E.reading [z ◇ a] = 4 ∧
      D.reading [a,z ◇ a] = 16 ∧ E.reading [a,z ◇ a] = 0 := by
  let z := D.drift x
  have quiet : Quiet G z := D.rest x
  have h : D.read z = Witness.G.e := D.remove x
  have k : E.read z = Witness.j := by
    apply (E.quietImage quiet).resolve_left
    intro unit
    have p := congrArg E.read (D.recover x)
    rw [E.link,E.keep,show E.read (D.drift x) = _ from unit,Witness.G.right] at p
    exact diff p
  have t (P : Split C) : P.read a = ix := (congrArg P.read C.first.symm).trans (P.keep ix)
  refine ⟨z,quiet,h,k,?_⟩
  simp only [reading,List.map_cons,List.map_nil,D.link,E.link,h,k,t,Witness.G.left]
  obtain ⟨_,u,v,w,s⟩ := meterTests
  exact ⟨u,u,u,v,w,s⟩

theorem pairIff :
    (∀ y, D.reading [a,y] = E.reading [a,y]) ↔ (∀ x, D.read x = E.read x) := by
  constructor
  · intro h x
    by_cases eq : D.read x = E.read x
    · exact eq
    obtain ⟨z,_,_,_,_,_,_,_,v,w⟩ := D.separate E eq
    have impossible := h (z ◇ a)
    rw [v,w] at impossible
    contradiction
  intro h y
  simp only [reading,funext h]

/-- The common, already calibrated chart is blind even for long
programs. A distinguishing test must involve an outside instruction. -/
theorem inside (w : List EchoGroup.A) :
    D.reading (w.map C.map) = E.reading (w.map C.map) := by
  have same : D.read ∘ C.map = E.read ∘ C.map := funext (D.sharedFrame E)
  rw [reading,reading,List.map_map,List.map_map,same]

theorem agreementIff (law : Track G) (ne : a ◇ b ≠ b ◇ a) (C : Chart G a b) :
    (∀ D E : Split C, ∀ y, D.reading [a,y] = E.reading [a,y]) ↔ FromOrder G := by
  rw [(law.orderTest ne C).1]
  exact ⟨fun h D E => (D.pairIff E).mp (h D E),fun h D E => (D.pairIff E).mpr (h D E)⟩

#print axioms agreementIff
#print axioms inside
#print axioms meterTests
#print axioms singles
#print axioms separate
#print axioms pairIff
end OperationalNetwork.Actica.Split
