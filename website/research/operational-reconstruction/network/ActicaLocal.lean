import ActicaPulse
set_option autoImplicit false

/-! A single preparation tests whether all lossy deterministic
descriptions together retain exactly the port information. -/
namespace OperationalNetwork.Actica
open EchoSource WordResponse
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul
namespace Pairing
variable [DecidableEq A] (P : Pairing V) (F : Frame V)

/-- A change of detailed state in place has no other endpoint.
A real departure and its reverse differ by the unique hidden change. -/
theorem anti (all : Finest G V) {a : A} (moves : ¬ Inside G V a) (v : I → Int) (i : I) :
    (P.menu F).run a v i = -(P.menu F).run (G.rev a) v i := by
  have square := all.squareLaw a moves P.j P.hidden P.live
  have back : G.rev a = a ◇ P.j := by
    symm
    exact G.unique (by rw [← G.assoc,square,P.returns])
  change lift F v (G.rev a ◇ F.rep i) = -lift F v (G.rev (G.rev a) ◇ F.rep i)
  rw [G.twice,back,G.assoc,all.central P.hidden,← G.assoc,P.opposite]

variable [DecidableEq I]

theorem inPlace (all : Finest G V) {a : A} (same : Inside G V a) (i j : I) (d : i ≠ j) :
    (P.menu F).run a (pulse i) j = 0 := by
  apply Decidable.byContradiction
  intro h
  have e := (P.hits F a i j).mp h
  rw [all.central same,same.shift,F.sectionAt] at e
  exact d e

theorem compensation (all : Finest G V) : (P.menu F).Local := by
  intro a i j d
  change (P.menu F).run a (pulse i) j + (P.menu F).run (G.rev a) (pulse i) j = _
  by_cases same : V.atPort a = V.atPort G.e
  · rw [P.inPlace F all same i j d,P.inPlace F all (Inside.back same) i j d,Int.add_zero]
  rw [P.anti F all same,Int.add_left_neg]

def atStart (P : Pairing V) (F : Frame V) :=
  ∀ a, ¬ Inside G V a →
    (P.menu F).run a (pulse (V.atPort G.e)) (V.atPort a) +
      (P.menu F).run (G.rev a) (pulse (V.atPort G.e)) (V.atPort a) = 0

theorem centralTest (tests : P.atStart F) : Finest G V := by
  apply Square.finest
  intro a out k h ne
  have r : Inside G V (F.rep (V.atPort G.e)) := F.sectionAt _
  have hit := (P.hits F a (V.atPort G.e) (V.atPort a)).mpr (r.shift a)
  rcases P.only _ (V.square a) with short|long
  · have rev : G.rev a = a := (G.unique short).symm
    have e := tests a out
    rw [rev] at e
    apply False.elim
    apply hit
    omega
  exact long.trans ((P.only _ h).resolve_left ne).symm

theorem startIff : P.atStart F ↔ Finest G V :=
  ⟨P.centralTest F,fun h a out => P.compensation F h a _ _ (fun e => out e.symm)⟩

theorem localIff : (P.menu F).Local ↔ Finest G V :=
  ⟨fun t => P.centralTest F (fun a out => t a _ _ (fun e => out e.symm)),P.compensation F⟩

theorem frameIndependent (B : Frame V) :
    (P.menu F).Local ↔ (P.menu B).Local := (P.localIff F).trans (P.localIff B).symm

def connected (all : Finest G V) : (P.menu F).Connected where
  ports := G.names.map V.atPort
  full i := by
    obtain ⟨a,atI⟩ := V.onto i
    exact List.mem_map.mpr ⟨a,G.full _,atI⟩
  port := V.atPort G.e
  reached i := by
    obtain ⟨a,hit⟩ := P.reached F (V.atPort G.e) i
    exact .step .start hit
  reciprocal := P.reciprocal F
  cancel := P.compensation F all

#print axioms anti
#print axioms compensation
#print axioms localIff
#print axioms startIff
end Pairing

variable [DecidableEq A] [DecidableEq I]

/-- A finite decision test. This uses no enumeration of partitions,
no signs, no measured transfers and no target dimension. -/
def decideLoss (G : Arena A) (V : View G I) :=
  G.names.all fun a => decide (V.atPort a = V.atPort G.e) ||
    G.names.all fun k => decide (V.atPort k ≠ V.atPort G.e) ||
      decide (k = G.e) || decide (G.mul a a = k)

theorem exactTest : decideLoss G V = true ↔ Finest G V := by
  rw [lossIff]
  simp only [decideLoss,List.all_eq_true,Bool.or_eq_true,decide_eq_true_iff]
  constructor
  · intro t a out k h ne
    exact (((t _ (G.full a)).resolve_left out k (G.full k)).resolve_left
      (fun r => r.resolve_right ne h))
  intro rule a _
  by_cases p : V.atPort a = V.atPort G.e
  · exact .inl p
  right
  intro k _
  by_cases q : V.atPort k = V.atPort G.e
  · by_cases same : k = G.e
    · exact .inl (.inr same)
    exact .inr (rule a p k q same)
  exact .inl (.inl q)

#print axioms exactTest
end OperationalNetwork.Actica
