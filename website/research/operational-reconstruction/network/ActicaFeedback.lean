import ActicaBasis
set_option autoImplicit false

namespace OperationalNetwork.Actica
def RightStable {A : Type} (G : Arena A) (R : A → A → Prop) :=
  ∀ t x y, R x y → R (G.mul x t) (G.mul y t)

def ClosedFragile {A : Type} (G : Arena A) :=
  ∀ R, Loss G R → RightStable G R → ∀ x y, R (G.mul x y) (G.mul y x)

/-- Test a preparation as a command on all possible inputs. -/
def Feedback {A : Type} (G : Arena A) (R : A → A → Prop) (x y : A) :=
  ∀ z, R (G.mul x z) (G.mul y z)

def SelfStable {A : Type} (G : Arena A) (R : A → A → Prop) :=
  ∀ x y, R x y → R (G.mul x x) (G.mul y y)

variable {A : Type} {G : Arena A} {R : A → A → Prop} {x y : A}
local infixl:70 " ◇ " => G.mul

namespace Feedback
variable (eqv : Equivalence R) (shift : ∀ a u v, R u v → R (G.mul a u) (G.mul a v))

theorem forget (h : Feedback G R x y) : R x y := by
  have j := h G.e
  rwa [G.right,G.right] at j

theorem right : RightStable G (Feedback G R) := by
  intro t u v h z
  rw [G.assoc,G.assoc]
  exact h _

theorem greatest {P : A → A → Prop} (rightP : RightStable G P)
    (finer : ∀ u v, P u v → R u v) (h : P x y) : Feedback G R x y :=
  fun z => finer _ _ (rightP z _ _ h)

theorem fixed : Feedback G (Feedback G R) x y ↔ Feedback G R x y :=
  ⟨forget,greatest right (fun _ _ => id)⟩

include eqv in
theorem equivalence : Equivalence (Feedback G R) :=
  ⟨fun _ _ => eqv.refl _,fun h z => eqv.symm (h z),fun h k z => eqv.trans (h z) (k z)⟩

include shift in
theorem left (a : A) (h : Feedback G R x y) : Feedback G R (a ◇ x) (a ◇ y) := by
  intro z
  rw [G.assoc,G.assoc]
  exact shift a _ _ (h z)

include eqv shift
theorem compose {u v : A} (h : Feedback G R x y) (k : Feedback G R u v) :
    Feedback G R (x ◇ u) (y ◇ v) :=
  (equivalence eqv).trans (right u _ _ h) (left shift y k)

/-- Given an existing tie, the change of variable z = a*x pairs
the two experiments pointwise. No search over terms or quotients. -/
theorem squareAt (h : R x y) (a : A) :
    R ((a ◇ x) ◇ (a ◇ x)) ((a ◇ y) ◇ (a ◇ y)) ↔ R (x ◇ (a ◇ x)) (y ◇ (a ◇ x)) := by
  have k := shift (a ◇ y) _ _ (shift a _ _ h)
  constructor
  · intro j
    obtain ⟨b,undo⟩ := G.access a
    have t := shift b _ _ (eqv.trans j (eqv.symm k))
    rwa [G.assoc a,G.assoc a,← G.assoc b,← G.assoc b,undo,G.left,G.left] at t
  intro j
  apply eqv.trans _ k
  rw [G.assoc a,G.assoc a]
  exact shift a _ _ j

theorem test : Feedback G R x y ↔ R x y ∧
    ∀ a, R ((a ◇ x) ◇ (a ◇ x)) ((a ◇ y) ◇ (a ◇ y)) := by
  refine ⟨fun h => ⟨forget h,fun a => (squareAt eqv shift (forget h) a).mpr (h _)⟩,?_⟩
  rintro ⟨h,k⟩ z
  obtain ⟨b,undo⟩ := G.access x
  have j := (squareAt eqv shift h (z ◇ b)).mp (k _)
  rwa [G.assoc z,undo,G.right] at j

theorem selfIff : SelfStable G R ↔ RightStable G R := by
  refine ⟨fun d t u v h => (test eqv shift).mpr ⟨h,fun a => d _ _ (shift a _ _ h)⟩ t,?_⟩
  intro rightR u v h
  exact eqv.trans (rightR u _ _ h) (shift v _ _ h)

end Feedback

/-- Can every memory stable under future commands also update on
the action of the current state on itself? -/
def Autonomous (G : Arena A) := ∀ R, Loss G R → SelfStable G R

theorem splitFragile : Fragile G ↔ Autonomous G ∧ ClosedFragile G := by
  constructor
  · intro h
    refine ⟨?_,fun P l _ => h P l⟩
    intro P l u v p
    exact l.trans (l.step u _ _ p) (l.trans (h P l u v) (l.step v _ _ p))
  rintro ⟨self,closed⟩ P l
  exact closed P l ((Feedback.selfIff l.toEquivalence l.step).mp (self P l))

theorem transportSelf (h : Transport G) : Autonomous G := by
  intro P l
  apply (Feedback.selfIff l.toEquivalence l.step).mpr
  intro t u v p
  obtain ⟨b,undo⟩ := G.access u
  have k := l.step b _ _ p
  rw [undo] at k
  have j : P t ((b ◇ v) ◇ t) := by
    rcases trackIff.mp h (b ◇ v) t with same|back
    · have s := l.step t _ _ k
      rwa [G.right,← same] at s
    have s := l.step (b ◇ v ◇ t) _ _ k
    rw [G.right,back] at s
    exact l.symm s
  obtain ⟨a,undo'⟩ := G.access b
  have eq : a = u := by
    calc
      a = a ◇ (b ◇ u) := by rw [undo,G.right]
      _ = u := by rw [← G.assoc,undo',G.left]
  subst a
  have s := l.step u _ _ j
  rwa [← G.assoc,← G.assoc u b,undo',G.left] at s

theorem memorySplit [DecidableEq A] : Essential G ↔ Autonomous G ∧ ClosedFragile G :=
  essentialIff.trans splitFragile

/-- It suffices to check a cyclic loss at the start for each
command. The exponents can depend on both commands. -/
theorem cyclicSelf [DecidableEq A] : Autonomous G ↔
    ∀ t z, t ≠ G.e → ∃ i, t ◇ z = z ◇ Cycles.rep G t i := by
  constructor
  · intro autonomous t z live
    have l := Cycles.cyclicLoss live
    have right := (Feedback.selfIff l.toEquivalence l.step).mp (autonomous _ l)
    have j := right z t G.e (by exact ⟨1,by rw [Cycles.one,G.left]⟩)
    rw [G.left] at j
    exact j
  intro cycle P l
  apply (Feedback.selfIff l.toEquivalence l.step).mpr
  intro z u v p
  have h := l.step (G.rev u) _ _ p
  rw [G.undo] at h
  have k : P ((G.rev u ◇ v) ◇ z) z := by
    by_cases e : G.rev u ◇ v = G.e
    · rw [e,G.left]
      exact l.refl _
    obtain ⟨i,eq⟩ := cycle _ z e
    rw [eq]
    exact lossOfCycle l h z i
  have j := l.step u _ _ (l.symm k)
  rwa [← G.assoc,G.restore] at j

theorem selfSelection (G : Arena A) [DecidableEq A] :
    inventory G = true ↔
      (∃ a b, G.mul a b ≠ G.mul b a) ∧ Autonomous G ∧ ClosedFragile G := by
  rw [resolution,memorySplit]

#print axioms Feedback.test
#print axioms Feedback.compose
#print axioms Feedback.selfIff
#print axioms memorySplit
#print axioms transportSelf
#print axioms cyclicSelf
#print axioms selfSelection
end OperationalNetwork.Actica
