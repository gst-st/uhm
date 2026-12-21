import ActicaControlOrder
set_option autoImplicit false

/-! Two involutions that commute before individual validity checks.
Repeating the same ordered pair of attempts removes all adaptive
scheduling. The period is determined by the admissible corners. -/
namespace UHM.ControlCycle
open BondTree ControlOrder
variable {V : Type} (K : Field V → Bool) (A B : Field V → Field V)

def round (x : Field V) := attempt K B (attempt K A x)
def Third (G : Field V → Field V) (x : Field V) := G (G (G x)) = x ∧ G x ≠ x

def Missing (x : Field V) :=
  K x = true ∧ K (A x) = true ∧ K (B x) = true ∧ K (B (A x)) = false

variable {K A B}
variable (a : ∀ x, A (A x) = x) (b : ∀ x, B (B x) = x) (c : ∀ x, A (B x) = B (A x))

include a b in
theorem reverse (x : Field V) :
    round K B A (round K A B x) = x := by
  unfold round
  rw [undo _ b,undo _ a]

include a b c

theorem orbit {x : Field V} (h : Missing K A B x) :
    let G := round K A B
    G x = A x ∧ G (A x) = B x ∧ G (B x) = x ∧ Third G x := by
  intro G
  obtain ⟨p,q,r,t⟩ := h
  have one : G x = A x := by unfold G round; rw [admitted p q,refused t]
  have two : G (A x) = B x := by
    unfold G round
    rw [admitted (G:=A) q (by rw [a,p]),a,admitted p r]
  have three : G (B x) = x := by
    unfold G round
    have no : K (A (B x)) = false := by rw [c,t]
    rw [refused no,admitted (G:=B) r (by rw [b,p]),b]
  refine ⟨one,two,three,by rw [one,two,three],?_⟩
  intro eq
  rw [← one,eq,r] at t
  contradiction

/-- Return the missing corner in its own orientation. This does not
assume the state was prepared at the point where both attempts work. -/
theorem classify (K : Field V → Bool) (x : Field V) :
    let G := round K A B
    G (G x) = x ∨ (Third G x ∧ ∃ y, Missing K A B y) := by
  intro G
  cases hx : K x with
  | false => left; simp [G,round,attempt,hx]
  | true =>
    cases ha : K (A x) <;> cases hb : K (B x) <;> cases ht : K (B (A x))
    · left; simp [G,round,attempt,hx,ha,hb]
    · left; simp [G,round,attempt,hx,ha,hb]
    · left; simp [G,round,attempt,hx,ha,hb,c,ht,b]
    · right
      have h : Missing K A B (B x) := ⟨hb,by rw [c,ht],by rw [b,hx],by rw [c,b,ha]⟩
      obtain ⟨l,m,n,_⟩ := orbit a b c h
      rw [b] at m n
      refine ⟨⟨?_,?_⟩,_,h⟩
      · unfold G; rw [n,l,m]
      intro eq
      have v : B x = x := n.symm.trans eq
      rw [← c,v,ha] at ht
      contradiction
    · left; simp [G,round,attempt,hx,ha,hb,ht,a]
    · right
      have h : Missing K A B (A x) := ⟨ha,by rw [a,hx],ht,by rw [a,hb]⟩
      obtain ⟨l,m,n,_⟩ := orbit a b c h
      rw [a] at l m
      refine ⟨⟨?_,?_⟩,_,h⟩
      · unfold G; rw [m,n,l]
      intro eq
      have v : B (A x) = x := m.symm.trans eq
      have u : B x = A x := by exact (congrArg B v.symm).trans (b _)
      rw [u,ha] at hb
      contradiction
    · exact .inr ⟨(orbit a b c (x:=x) (K:=K) ⟨hx,ha,hb,ht⟩).2.2.2,_,⟨hx,ha,hb,ht⟩⟩
    · left; simp [G,round,attempt,hx,ha,hb,ht,c,b,a]

theorem diagnostic (K : Field V → Bool) :
    (∃ x, Third (round K A B) x) ↔ ∃ x, Missing K A B x := by
  constructor
  · rintro ⟨x,t,u⟩
    rcases classify a b c K x with two|triple
    · rw [two] at t
      exact False.elim (u t)
    exact triple.2
  rintro ⟨x,h⟩
  exact ⟨x,(orbit a b c h).2.2.2⟩

end UHM.ControlCycle
