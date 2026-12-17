import ActicaChart
import ActicaTrack
set_option autoImplicit false

/-! Measure how a preparation responds to swapping the order with a
reference command. A single undirected edge test suffices to make each
answer stable under future commands. -/
namespace OperationalNetwork.Actica
variable {A : Type} {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

def Quiet (G : Arena A) (x : A) := ∀ y, G.mul x y = G.mul y x

variable [DecidableEq A]

def agrees (G : Arena A) (a x : A) := decide (G.mul a x = G.mul x a)

namespace Track
variable (law : Track G) (ne : G.mul a b ≠ G.mul b a)
include law

theorem question (a : A) : G.Question (agrees G a) := by
  have formula (c x : A) :
      a ◇ (c ◇ x) = (c ◇ x) ◇ a ↔ (a ◇ c = c ◇ a ↔ a ◇ x = x ◇ a) := by
    by_cases p : a ◇ c = c ◇ a
    · rw [← G.assoc,p,G.assoc,G.assoc c x]
      exact ⟨fun e => iff_of_true rfl (G.sameLeft e),
        fun h => congrArg (G.mul c) (h.mp rfl)⟩
    by_cases q : a ◇ x = x ◇ a
    · rw [← G.assoc,G.assoc c x,← q,← G.assoc]
      exact iff_of_false (fun e => p (G.sameRight e)) (fun e => p (e.mpr rfl))
    have u := (law a c).resolve_left p
    have v := (law a x).resolve_left q
    rw [G.assoc] at v
    have h : (c ◇ x) ◇ a = a ◇ (c ◇ x) := by
      calc
        _ = ((a ◇ c) ◇ a) ◇ (x ◇ a) := by rw [u,G.assoc]
        _ = _ := by rw [G.assoc,v,G.assoc]
    exact iff_of_true h.symm (iff_of_false p q)
  intro c x y same
  simp only [agrees,decide_eq_decide] at same ⊢
  rw [formula,formula,same]

theorem fixed (x : A) (sq : x ◇ x = G.e) : Quiet G x := by
  intro y
  rcases law x y with e|h
  · exact e
  apply G.sameRight (a := x)
  rw [h,G.assoc,sq,G.right]

theorem silent (x : A) (hidden : G.point x = G.point G.e) : Quiet G x := by
  intro y
  have h := (G.pointEq _ _).mp hidden _ (law.question y)
  simp only [agrees,G.left,G.right,decide_eq_decide,iff_true] at h
  exact h.symm

include ne

def embed (law : Track G) (ne : G.mul a b ≠ G.mul b a) : Chart G a b :=
  chart ne ((law a b).resolve_left ne) ((law b a).resolve_left (Ne.symm ne))

theorem signal : ∃ x, G.point x ≠ G.point G.e :=
  ⟨a,fun h => ne (law.silent a h b)⟩

theorem joint : a ◇ a = b ◇ b := by
  let C := law.embed ne
  have e : C.map (Witness.G.mul EchoGroup.ix EchoGroup.ix) =
      C.map (Witness.G.mul EchoGroup.iy EchoGroup.iy) := rfl
  rwa [C.link,C.link,C.first,C.second] at e

theorem active : a ◇ a ≠ G.e := fun e => ne (law.fixed _ e b)

theorem fourth : (a ◇ a) ◇ (a ◇ a) = G.e := by
  let C := law.embed ne
  have t : C.map (Witness.G.mul Witness.j Witness.j) = C.map Witness.G.e := rfl
  change C.map (Witness.G.mul (Witness.G.mul EchoGroup.ix EchoGroup.ix)
    (Witness.G.mul EchoGroup.ix EchoGroup.ix)) = C.map Witness.G.e at t
  rwa [C.link,C.link,C.first,C.one] at t

/-- Commands commuting with two noncommuting references form precisely
the centre, and every central command is its own inverse. -/
theorem squares (x : A) :
    (x ◇ a = a ◇ x ∧ x ◇ b = b ◇ x ∧ x ◇ x = G.e) ∨
    ((x ◇ a ≠ a ◇ x ∨ x ◇ b ≠ b ◇ x) ∧ x ◇ x = a ◇ a) := by
  by_cases p : x ◇ a = a ◇ x
  · by_cases q : x ◇ b = b ◇ x
    · have t : a ◇ (x ◇ b) ≠ (x ◇ b) ◇ a := by
        intro h
        rw [← G.assoc,← p,G.assoc,G.assoc] at h
        exact ne (G.sameLeft h)
      have s := (law.joint t).symm.trans (law.joint ne)
      rw [G.assoc,← G.assoc b,← q,G.assoc x b,← G.assoc] at s
      exact .inl ⟨p,q,G.sameRight (s.trans (G.left _).symm)⟩
    exact .inr ⟨.inr q,(law.joint q).trans (law.joint ne).symm⟩
  exact .inr ⟨.inl p,law.joint p⟩

theorem quietIff (x : A) : Quiet G x ↔ x ◇ x = G.e := by
  refine ⟨fun h => ?_,law.fixed x⟩
  rcases law.squares ne x with r|r
  · exact r.2.2
  exact False.elim (r.1.elim (fun p => p (h a)) (fun p => p (h b)))

theorem twoTests (x : A) :
    Quiet G x ↔ x ◇ a = a ◇ x ∧ x ◇ b = b ◇ x := by
  refine ⟨fun h => ⟨h a,h b⟩,fun h => ?_⟩
  rcases law.squares ne x with r|r
  · exact law.fixed x r.2.2
  exact False.elim (r.1.elim (fun p => p h.1) (fun p => p h.2))

end Track
#print axioms Track.question
#print axioms Track.squares
#print axioms Track.twoTests
end OperationalNetwork.Actica
