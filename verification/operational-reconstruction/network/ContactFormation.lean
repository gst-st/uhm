import ContactChoice
set_option autoImplicit false

/-! Operational formation by successive contacts. The preserved
organization is the effect of a pair on every outside probe. -/
namespace UHM.ContactTransport
open Recipe
variable {X : Type} (L : X → X → X)

def effect (p : X × X) := L p.2 ∘ L p.1
def renew (p : X × X) := (p.2,L p.2 p.1)

theorem organization : (∀ p, effect L (renew L p) = effect L p) ↔ Braid L := by
  rw [overlap]
  constructor
  · exact fun e a b x => congrFun (e (b,a)) x
  · exact fun h p => funext (h p.2 p.1)

/- Keeping the second actor and replacing the first is the architecture
of this contact. The response of the new actor is then forced. -/
theorem successor (onto : ∀ a y, ∃ x, L a x = y)
    (a b : X) (g k : X → X) (u : g ∘ L b = effect L (a,b))
    (v : k ∘ L b = effect L (a,b)) : g = k := by
  funext y
  obtain ⟨x,rfl⟩ := onto b y
  exact congrFun (u.trans v.symm) x

def line (a b : X) (n : Nat) := Nat.repeat (renew L) n (a,b)

theorem builds (a b : X) (n : Nat) :
    line L a b n =
    ((adjacent n).1.make L (pair a b),(adjacent n).2.make L (pair a b)) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change renew L (line L a b n) = _
    rw [ih]
    rfl

variable {L} {a b : X}
namespace Encounter
variable (e : Encounter L a b)

/- Every new contact on a line of two different responses is an open
one. Even a missing self-contact cannot hide the selected response. -/
include e in
theorem openLine (diff : L a ≠ L b) (n : Nat) :
    (line L a b n).1 ≠ (line L a b n).2 := by
  suffices ∀ n, L (line L a b n).1 ≠ L (line L a b n).2 by
    exact fun eq => this n (congrArg L eq)
  intro m
  induction m with
  | zero => exact diff
  | succ m ih =>
    let x := (line L a b m).1
    let y := (line L a b m).2
    change L y ≠ L (L y x)
    intro eq
    apply ih
    funext z
    apply e.cancel y
    exact ((e.moves y x z).symm.trans (congrFun eq.symm _))

theorem meet (n : Nat) :
    L (line L a b n).2 = L (line L b a n).2 ↔
      ∀ x, Nat.repeat e.frame.step (2*n+1) x = x := by
  rw [builds,builds]
  change L ((adjacent n).2.make _ _) = L ((adjacent n).2.make _ _) ↔ _
  rw [← e.flip,(e.represent (adjacent n).2).1,eq_comm,e.frame.selected,(indices n).2,
      show 2*((n:Int)+1)-1 = ↑(2*n+1:Nat) by omega]
  rfl

include e in
theorem exhaustive (W : X → X) :
    Neutral L a b W ↔ ∃ n, L (line L a b n).2 = W ∧ L (line L b a n).2 = W := by
  have generated (n : Nat) (h : L (line L a b n).2 = L (line L b a n).2) :
      Neutral L a b (L (line L a b n).2) := by
    rw [builds,builds] at h
    rw [builds]
    exact ⟨(adjacent n).2,rfl,h.symm⟩
  constructor
  · intro ok
    obtain ⟨n,ret⟩ := e.exactChoice.mp ⟨W,ok⟩
    have h := (e.meet n).mpr ret
    have same := e.only (generated n h) ok
    exact ⟨n,same,h.symm.trans same⟩
  · rintro ⟨n,rfl,h⟩
    exact generated n h.symm

/- A different realization with identical seed responses has the same
response at every stage. Its intermediate states may have different names. -/
include e in
theorem portable {M : X → X → X} {c d : X} (g : Encounter M c d)
    (u : L a = M c) (v : L b = M d) (t : Recipe Bool) :
    L (t.make L (pair a b)) = M (t.make M (pair c d)) := by
  rw [(e.represent t).1,(g.represent t).1]
  have same : e.frame = g.frame := by
    unfold frame
    congr
  rw [same]

end Encounter
end UHM.ContactTransport
