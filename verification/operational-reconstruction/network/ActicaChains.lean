import ActicaTrials
set_option autoImplicit false

/-! An undirected graph per nonidle command. Its edges are precisely
the pairs of trial endpoints. Connectivity admits a finite certificate
for forced loss of a specified contrast. -/
namespace OperationalNetwork.Actica.Trial
variable {A : Type} {G : Arena A} {x y t : A}
local infixl:70 " ◇ " => G.mul

inductive Joins (G : Arena A) (t : A) : A → A → Prop where
  | refl (u) : Joins G t u u
  | edge (w) : Joins G t (run G G.e w) (run G t w)
  | symm {u v} : Joins G t u v → Joins G t v u
  | trans {u v s} : Joins G t u v → Joins G t v s → Joins G t u s

theorem chainIff : Joins G t x y ↔ ∀ {B : Type} (f : A → B),
    (∀ w, f (run G G.e w) = f (run G t w)) → f x = f y := by
  constructor
  · intro h B f tied
    induction h with
    | refl => rfl
    | edge => exact tied _
    | symm _ ih => exact ih.symm
    | trans _ _ ih jh => exact ih.trans jh
  intro all
  have same := all (Joins G t) fun w =>
    funext fun _ => propext ⟨Joins.trans (Joins.symm (.edge w)),Joins.trans (.edge w)⟩
  exact Eq.mpr (congrFun same y) (.refl _)

/-- The graph tests all two-sided losses without enumerating them.
The test for a particular swap is just connectivity of its endpoints. -/
theorem graphIff [DecidableEq A] : ClosedFragile G ↔
    ∀ t, t ≠ G.e → ∀ a b, Joins G t (a ◇ b) (b ◇ a) := by
  constructor
  · intro h t live a b
    apply chainIff.mpr
    intro B f tied
    have j := recoverIff.mp h f G.e t (Ne.symm live) tied a b G.e
    rwa [G.right,G.right] at j
  intro graphs P l right a b
  obtain ⟨t,live,k⟩ := l.atStart
  have same {u v} (p : P u v) : P u = P v :=
    funext fun _ => propext ⟨l.trans (l.symm p),l.trans p⟩
  have tied : ∀ w, P (run G G.e w) = P (run G t w) :=
    bounded.mpr (complete.mp fun z c => same (l.step c _ _ (right z _ _ k)))
  have equal := chainIff.mp (graphs t live a b) P tied
  exact Eq.mpr (congrFun equal (b ◇ a)) (l.refl _)

/-- Two independent finite checks. Neither requires the number of
ports, a central sign, or a proposed square histogram. -/
theorem selection [DecidableEq A] :
    inventory G = true ↔ (∃ a b, a ◇ b ≠ b ◇ a) ∧
      (∀ t z, t ≠ G.e → ∃ i, t ◇ z = z ◇ Cycles.rep G t i) ∧
      (∀ t, t ≠ G.e → ∀ a b, Joins G t (a ◇ b) (b ◇ a)) := by
  rw [selfSelection,cyclicSelf,graphIff]

variable [DecidableEq A]

/-- Apply the already computed label changes, oldest first. -/
def color (x : A) : List (A × A) → A
  | [] => x
  | (u,v) :: rest =>
    let k := color x rest
    if k = u then v else k

/-- Materialize each pair once. Storing endpoints as suspended
functions would recursively repeat both lookups on every query. -/
def changes (G : Arena A) (t : A) : List (A × Option A) → List (A × A)
  | [] => []
  | w :: ws =>
    let tail := changes G t ws
    (color (run G G.e w) tail,color (run G t w) tail) :: tail

def mark (G : Arena A) (t : A) (ws : List (A × Option A)) (a : A) :=
  color a (changes G t ws)

theorem markCons (w : A × Option A) (ws : List (A × Option A)) (a : A) :
    mark G t (w :: ws) a =
      if mark G t ws a = mark G t ws (run G G.e w) then mark G t ws (run G t w)
      else mark G t ws a := rfl

theorem coalesces (ws : List (A × Option A)) :
    ∀ w ∈ ws, mark G t ws (run G G.e w) = mark G t ws (run G t w) := by
  induction ws with
  | nil => simp
  | cons v ws ih =>
    intro w mem
    rcases List.mem_cons.mp mem with rfl|inside
    · simp only [markCons,ite_true]
      split <;> rfl
    simp only [markCons,ih w inside]

theorem preserves {B : Type} (f : A → B) (h : ∀ w, f (run G G.e w) = f (run G t w))
    (ws : List (A × Option A)) (u : A) : f (mark G t ws u) = f u := by
  induction ws generalizing u with
  | nil => rfl
  | cons v ws ih =>
    simp only [markCons]
    split
    · rename_i eq
      rw [ih,← h v,← ih (run G G.e v),← eq,ih]
    exact ih _

def label (G : Arena A) (t : A) := mark G t (menu G)

theorem labelIff : label G t x = label G t y ↔ Joins G t x y := by
  rw [chainIff]
  constructor
  · intro h B f tied
    change mark G t (menu G) x = mark G t (menu G) y at h
    exact (preserves f tied _ _).symm.trans ((congrArg f h).trans (preserves f tied _ _))
  intro all
  exact all (label G t) (fun w => coalesces _ _ (full w))

/-- If one swap fails the graph test, one bit sees that swap but
cannot tell the seed pair apart even with arbitrary duplication. -/
def bit (G : Arena A) (t u z : A) := decide (label G t u = label G t z)

theorem counter {a b : A} (apart : label G t (a ◇ b) ≠ label G t (b ◇ a)) :
    Detects G (bit G t (a ◇ b)) ∧ separate G (bit G t (a ◇ b)) G.e t = none := by
  constructor
  · refine ⟨a,b,G.e,?_⟩
    simp [G.right,bit,apart]
  rw [noneIff,← bounded]
  intro w
  unfold bit
  rw [labelIff.mpr (.edge w)]

def check (G : Arena A) :=
  G.names.all fun t =>
    let table := changes G t (menu G)
    let f := fun x => color x table
    decide (t = G.e) || G.names.all fun a => G.names.all fun b =>
      decide (f (G.mul a b) = f (G.mul b a))

theorem checkIff : check G = true ↔ ClosedFragile G := by
  rw [graphIff]
  change (G.names.all fun t => decide (t = G.e) || G.names.all fun a => G.names.all fun b =>
    decide (label G t (a ◇ b) = label G t (b ◇ a))) = true ↔ _
  simp only [List.all_eq_true,Bool.or_eq_true,decide_eq_true_iff,labelIff]
  constructor
  · intro h z live a b
    exact ((h z (G.full z)).resolve_left live) a (G.full a) b (G.full b)
  intro h z _
  by_cases e : z = G.e
  · exact .inl e
  exact .inr fun a _ b _ => h z e a b

theorem bitIff : ClosedFragile G ↔ ∀ f : A → Bool, Detects G f →
    ∀ u v, separate G f u v = none ↔ u = v := by
  refine ⟨fun h _ seen _ _ => noMiss h seen,?_⟩
  intro all
  apply graphIff.mpr
  intro z live a b
  apply labelIff.mp
  apply Decidable.byContradiction
  intro diff
  obtain ⟨seen,tied⟩ := counter diff
  exact live ((all _ seen _ _).mp tied).symm

def autonomous (G : Arena A) :=
  G.names.all fun t => decide (t = G.e) || G.names.all fun z => inCycle G t (G.mul t z) z

theorem autonomousIff : autonomous G = true ↔ Autonomous G := by
  rw [cyclicSelf]
  simp only [autonomous,List.all_eq_true,Bool.or_eq_true,decide_eq_true_iff,inCycleIff]
  constructor
  · intro h u z live
    exact ((h u (G.full u)).resolve_left live) z (G.full z)
  intro h u _
  by_cases e : u = G.e
  · exact .inl e
  exact .inr fun z _ => h u z e

theorem inventoryParts : inventory G = true ↔
    (∃ a b, a ◇ b ≠ b ◇ a) ∧ autonomous G = true ∧ check G = true := by
  rw [selfSelection,autonomousIff,checkIff]

#print axioms inventoryParts
#print axioms bitIff
#print axioms labelIff
#print axioms counter
#print axioms checkIff
#print axioms chainIff
#print axioms graphIff
#print axioms selection
end OperationalNetwork.Actica.Trial
