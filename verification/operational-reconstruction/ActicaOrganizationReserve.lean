import ActicaOrganizationSource
import ActicaCriterionGate
set_option autoImplicit false

/-! No exchange rate between pairs and observations. On a fixed
instrument, compare the additional experiments still possible under
each joint supply of permanent slots and output turns. -/
namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {a c : X} {ps qs : Path X} {m n : Nat} {load : Load X}

theorem supplies (i j : Nat × Nat) :
    (∀ r, Criterion.atLeast r i j) ↔ i.1 ≤ j.1 ∧ i.2 ≤ j.2 := by
  constructor
  · intro h
    have same : Criterion.can [j] j.1 j.2 :=
      ⟨j,List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩
    obtain ⟨v,m,l,k⟩ := (Criterion.adequate _ _ _ (h [j])).1 same
    rw [List.mem_singleton.mp m] at l k
    exact ⟨l,k⟩
  rintro ⟨l,k⟩ r p q ok
  exact Criterion.mono ok (Nat.add_le_add_right l _) (Nat.add_le_add_right k _)

theorem reserve [DecidableEq X] {q r : X × X} {F : X → X}
    (e : Encounter L a c) (g : OrbitSupport.Chain L a c)
    (span : e.frame.Spans a) (b : Bench L lamp t) (clock : Period L (a,c) m)
    (spare : X × X) (ok : plan L lamp t (a,c) m ps load spare = some (qs,q))
    (cq : Period L q n) (hs : Sends F (effect L (a,c)) (effect L r))
    (x : X) (rs : Path X) (fit : Fit L t (unionLine ps load) load rs)
    (other : List (X × X))
    (covers : ∀ u v, Joint L (a,c) r rs x (F x) u v → (u,v) ∈ other) :
    ∀ stock, Criterion.atLeast stock (qs.length,m*n) (rs.length,other.length) := by
  have h := flat e g.faithful span
  have all := visits e g.faithful span
  obtain ⟨_,_,keep,member,back,_,small⟩ := selected e g span b clock spare ok
  have cost := small rs fit
  obtain ⟨rev,_,p,i,k⟩ := fit
  have carry := Organization.through k (passive b i)
  have eq := (sameTests carry rev h (a,c) r F x (F x))
  refine (supplies _ _).mpr ⟨cost,?_⟩
  exact JointTour.least h all clock cq (synchronize h (all t) clock q)
    hs keep (Organization.through member back) x other
    (fun u v hit => covers u v ((eq u v).2.mp hit))

end UHM.Organization
