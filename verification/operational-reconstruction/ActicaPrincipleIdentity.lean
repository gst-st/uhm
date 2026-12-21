import ActicaPrincipleLaw
import ActicaPrincipleProbe
set_option autoImplicit false

namespace UHM.Principle
open Criterion

/-- Compare the same two offers across all preparations extending t.
The test books are clamped during readout. -/
def agreesAfter (t w s : Book) :=
  ∀ f : Book, valid (f ++ t) →
    (law w (f ++ t) (t.length,t.length+1) (t.length+1,t.length) ↔
     law s (f ++ t) (t.length,t.length+1) (t.length+1,t.length))

theorem readout {t : Book} (ok : valid t) (a b : Nat) :
    ∃ f : Book, valid (f ++ t) ∧ ∀ w : Book,
    (law w (f ++ t) (t.length,t.length+1) (t.length+1,t.length) ↔ (a,b) ∉ w) := by
  obtain ⟨f,g,only⟩ := after_prefix t ok a b
  refine ⟨f,g,fun w => ⟨?_,?_⟩⟩
  · intro h mem
    obtain ⟨yes,no⟩ := (only a b).mpr ⟨rfl,rfl⟩
    exact no (h _ mem yes)
  rintro away ⟨p,q⟩ inside yes
  letI : Decidable (can (f ++ t) (t.length+p) (t.length+1+q)) := by unfold can; infer_instance
  by_cases h : can (f ++ t) (t.length+p) (t.length+1+q)
  · exact h
  have eq := (only p q).mp ⟨yes,h⟩
  exact False.elim (away (eq.1 ▸ eq.2 ▸ inside))

theorem identification {t : Book} (ok : valid t) (w s : Book) :
    agreesAfter t w s ↔ ∀ z, z ∈ w ↔ z ∈ s := by
  constructor
  · rintro h ⟨x,y⟩
    obtain ⟨f,g,test⟩ := readout ok x y
    have neg := (test w).symm.trans ((h f g).trans (test s))
    by_cases l : (x,y) ∈ w <;> by_cases k : (x,y) ∈ s
    · exact ⟨fun _ => k,fun _ => l⟩
    · exact False.elim (neg.mpr k l)
    · exact False.elim (neg.mp l k)
    exact ⟨fun e => False.elim (l e),fun e => False.elim (k e)⟩
  intro h f _
  exact ⟨stricter (fun z => (h z).mpr) _ _ _,stricter (fun z => (h z).mp) _ _ _⟩

/-- Uniform compatibility with a further operation is exactly
closure of the protected contexts under that operation. -/
theorem shift_law (w : Book) (a b : Nat) :
    (∀ r, valid r → ∀ u v, law w r u v →
       law w r (move u (a,b)) (move v (a,b))) ↔
    ∀ z ∈ w, (a+z.1,b+z.2) ∈ w := by
  constructor
  · rintro h ⟨p,q⟩ mem
    obtain ⟨r,ok,only⟩ := pinpoint (a+p) (b+q)
    by_cases inside : (a+p,b+q) ∈ w
    · exact inside
    have before : law w r (0,1) (1,0) := by
      rintro ⟨i,j⟩ pos yes
      simp only [Nat.zero_add,Nat.one_add] at yes ⊢
      letI : Decidable (can r i (j+1)) := by unfold can; infer_instance
      by_cases good : can r i (j+1)
      · exact good
      obtain ⟨ei,ej⟩ := (only i j).mp ⟨yes,good⟩
      exact False.elim (inside (ei ▸ ej ▸ pos))
    have after := h r ok _ _ before (p,q) mem
    simp only [move,Nat.zero_add,Nat.succ_add] at after
    obtain ⟨yes,no⟩ := (only (a+p) (b+q)).mpr ⟨rfl,rfl⟩
    exact False.elim (no (after yes))
  intro h r _ u v l z mem
  simpa only [move,Nat.add_assoc] using l _ (h z mem)

end UHM.Principle
