import ActicaWireStream
set_option autoImplicit false

/-! The order test is forced by the observation interface. Even
unbounded adaptive repetitions of short words provide no advantage. -/
namespace OperationalNetwork.Actica.Wire
open Autonomy
abbrev Letter := Site × Bool

structure Pair (K : Type) where
  G : Arena K
  a : K
  b : K
  first : G.mul a a = G.e
  second : G.mul b b = G.e
  liveA : a ≠ G.e
  liveB : b ≠ G.e
  diff : a ≠ b

variable {K J A B M : Type} [DecidableEq K] [DecidableEq J]
  (R : Pair K) (S : Pair J) (D : Arena A)

def Pair.contact := triangle R.G R.a R.b

theorem sameShort (w : List Letter) (lt : w.length < 4) (a : Option A) (z : Site → A) :
    through R.G R.contact D w a z = through S.G S.contact D w a z := by
  funext i
  have same := (triangleShort R.first R.second R.liveA R.liveB R.diff i lt).trans
    (triangleShort S.first S.second S.liveA S.liveB S.diff i lt).symm
  unfold through Pair.contact
  by_cases e : pattern R.G (triangle R.G R.a R.b) w i = R.G.e
  · simp [e,same.mp e]
  simp [e,mt same.mpr e]

/-- The adaptive experiment may even see the full payload between
attempts. Only the internal field is hidden. -/
def experiment (policy : M → (Site → A) → List Letter × Option A × M)
    (s : M × (Site → A)) :=
  let q := policy s.1 s.2
  (q.2.2,through R.G R.contact D q.1 q.2.1 s.2)

theorem blind (policy : M → (Site → A) → List Letter × Option A × M)
    (short : ∀ m z, (policy m z).1.length < 4) (s : M × (Site → A)) (n : Nat) :
    run (experiment R D policy) n s = run (experiment S D policy) n s := by
  have e : experiment R D policy = experiment S D policy := by
    funext t
    unfold experiment
    dsimp only
    rw [sameShort R S D _ (short _ _)]
  rw [e]

variable [DecidableEq A] [DecidableEq B] (f : A → B)

/-- A specified, previously unused word and only the observed changes
at the three recipients decide the order law. -/
theorem distinguishes (h : Contrast f) (i : Site) (z : Site → A) :
    accept R.G R.contact D f slots i (triangleWord i) z = true ↔
    R.G.mul R.a R.b ≠ R.G.mul R.b R.a := by
  rw [acceptIff R.G R.contact D f slots List.mem_finRange h]
  exact ⟨fun hit eq => triangleBlocked R.first R.second eq i _ hit,
    fun ne => (triangleFour R.first R.second ne i).2⟩

open SquareMotion
def skew : Pair State :=
  ⟨SquareMotion.G,(true,0),(true,1),by decide,by decide,by decide,by decide,by decide⟩

def parallelPair : Pair State :=
  ⟨SquareMotion.G,(true,0),(true,2),by decide,by decide,by decide,by decide,by decide⟩

def laboratory (X : Pair State) (n : Nat) := Bus.tri X.G X.a X.b n

/-- On square symmetries the same calibrated source can support the
whole stream. The depth in the existence proof is never passed to it. -/
theorem squareTest (X : Pair State) (n : Nat) :
    (laboratory X n).Viable SquareMotion.G Prod.snd ↔
    X.G.mul X.a X.b ≠ X.G.mul X.b X.a ∧ 4 ≤ n := by
  obtain ⟨d,hit,_⟩ := SingleRun.Inquiry.Engine.squareCompiles
  obtain ⟨blank,C,p,_,ok⟩ :=
    SingleRun.Inquiry.Engine.compilationIff.mp (Option.isSome_iff_exists.mpr ⟨d,hit⟩)
  unfold Bus.Viable laboratory
  rw [Bus.triIff X.first X.second]
  exact ⟨And.left,fun law => ⟨law,blank,C,p,ok⟩⟩

#print axioms blind
#print axioms distinguishes
#print axioms squareTest
end OperationalNetwork.Actica.Wire
