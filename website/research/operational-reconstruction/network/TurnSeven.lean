import TurnSelection
set_option autoImplicit false

/-!
A finite test on seven oriented axes. Positive labels are 1 through 7,
negation reverses direction, and zero denotes a vanishing turn. These
checks concern the basis table. A separate argument below applies to
arbitrary experimental words realizing six of its rows.
-/
namespace OperationalNetwork.TurnSeven
open WordResponse TurnSelection

def lines : List (Nat × Nat × Nat) :=
  [(1,2,3),(1,4,5),(1,7,6),(2,4,6),(2,5,7),(3,4,7),(3,6,5)]

def forward := lines.flatMap fun (a,b,c) => [(a,b),(b,c),(c,a)]

def turn (i j : Nat) : Int :=
  let k : Int := (i ^^^ j : Nat)
  if (i,j) ∈ forward then k else -k

def pair (i j : Int) : Int :=
  if i = 0 then 0 else if i = j then 1 else if i = -j then -1 else 0

abbrev Axis := Fin 7
def label (i : Axis) := i.val + 1

/-- Each unordered pair occurs exactly once, with the indicated orientation. -/
theorem incidence :
    (∀ i j : Axis, forward.count (label i,label j) + forward.count (label j,label i) =
      if i = j then 0 else 1) ∧
    (∀ u ∈ lines, turn u.1 u.2.1 = u.2.2 ∧ turn u.2.1 u.2.2 = u.1 ∧
      turn u.2.2 u.1 = u.2.1) := by decide +kernel

/-- Skew, cyclic and transverse tests on the axes only. -/
theorem axes :
    (∀ i j : Axis, turn (label i) (label j) = -turn (label j) (label i)) ∧
    (∀ i j k : Axis,
      pair (turn (label i) (label j)) (label k) = pair (turn (label j) (label k)) (label i)) ∧
    (∀ i j k : Axis, pair (turn (label i) (label j)) (turn (label i) (label k)) =
      if i ≠ j ∧ j = k then 1 else 0) := by decide +kernel

def residual (i j k l : Nat) :=
  pair (turn i j) (turn k l) + pair (turn j k) (turn i l) + pair (turn k i) (turn j l)

theorem failure :
    (turn 1 2,turn 4 7) = (3,3) ∧ (turn 2 4,turn 1 7) = (6,6) ∧
    (turn 4 1,turn 2 7) = (-5,-5) ∧ residual 1 2 4 7 = 3 := by decide

/-- All 7^4 ordered tests. The failing sets are the four distinct
axes whose binary labels sum to zero over the two-element field. -/
theorem census : ∀ i j k l : Axis,
    (residual (label i) (label j) (label k) (label l)).natAbs =
    if [i,j,k,l].Nodup ∧ (label i ^^^ label j ^^^ label k ^^^ label l) = 0 then 3 else 0 := by
  decide +kernel

variable {A : Type} {q : List A → Int} {T : Turn A}
  {a b c d e f g : List A}

/-- The six rows used by cyclically transferring the last probe.
No orthogonality, common normalization, global seven-axis expansion
or equality of programs is required. -/
structure Rows (q : List A → Int) (T : Turn A) (a b c d e f g : List A) : Prop where
  ab : ∀ w, effect q (T a b) w = effect q c w
  cd : ∀ w, effect q (T c d) w = effect q g w
  bd : ∀ w, effect q (T b d) w = effect q f w
  fa : ∀ w, effect q (T f a) w = effect q g w
  da : ∀ w, effect q (T d a) w = -effect q e w
  eb : ∀ w, effect q (T e b) w = -effect q g w

theorem transfer (h : WordResponse.Experiment q) (B : Balanced q T)
    (r : Rows q T a b c d e f g) :
    effect q (T a b) (T d g) = sq q g ∧
    effect q (T b d) (T a g) = sq q g ∧
    effect q (T d a) (T b g) = sq q g := by
  refine ⟨?_,?_,?_⟩
  · rw [r.ab,h.symm,B.cycle,B.cycle,r.cd,sq]
  · rw [r.bd,h.symm,B.cycle,B.cycle,r.fa,sq]
  · rw [r.da,h.symm,B.cycle,B.cycle,r.eb,Int.neg_neg,sq]

theorem obstruction (h : WordResponse.Experiment q) (r : Rows q T a b c d e f g)
    (live : sq q g ≠ 0) : ¬ Law q T := by
  intro L
  obtain ⟨one,two,three⟩ := transfer h L.toBalanced r
  have contradiction := L.jacobi a b d g
  rw [one,two,three] at contradiction
  omega

/-- Reading the six required rows directly from the oriented table.
Only the programs named 1 through 7 are used. Negative directions
are specified by negating measured pairings. -/
theorem tableRows (v : Nat → List A)
    (test : ∀ i j : Axis, i ≠ j → ∀ w,
      let k := turn (label i) (label j)
      effect q (T (v (label i)) (v (label j))) w =
        if k < 0 then -effect q (v k.natAbs) w else effect q (v k.natAbs) w) :
    Rows q T (v 1) (v 2) (v 3) (v 4) (v 5) (v 6) (v 7) :=
  ⟨test 0 1 (by decide),test 2 3 (by decide),test 1 3 (by decide),
    test 5 0 (by decide),test 3 0 (by decide),test 4 1 (by decide)⟩

#print axioms incidence
#print axioms axes
#print axioms failure
#print axioms census
#print axioms transfer
#print axioms obstruction
#print axioms tableRows

end OperationalNetwork.TurnSeven
