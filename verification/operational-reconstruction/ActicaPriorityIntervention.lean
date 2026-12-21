import ActicaPriorityLimit
import ActicaPriorityTest
set_option autoImplicit false

namespace UHM.Priority
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

/-- Change just the weaker trace. The action, both loads during
recovery and every contact opportunity of the pair stay the same. -/
theorem matched {g : Nat → Nat} {m x : Nat} (room : 2 ≤ g m)
    (high : g m < x) (cap : x ≤ m+1) :
    let a := g m
    let old := fun y => orient true m x y
    let u := fun y => coupledTurn g (old y)
    (∀ y, y ≤ a → choice (old y) = some true ∧ (u y).level = m+1) ∧
    choice (u (a-2)) = some true ∧ choice (u (a-1)) = none ∧
    choice (u a) = some false := by
  have low : g m ≤ m := by omega
  have state (y : Nat) (h : y ≤ g m) :
      coupledTurn g (orient true m x y) = orient true (m+1) (m+1) (m+2-(g m-y)) := by
    rw [formula low true (Nat.lt_of_le_of_lt h high) cap]
    simp only [residue,ite_true,Nat.sub_eq_zero_of_le (Nat.le_of_lt high),Nat.sub_zero]
  dsimp only
  refine ⟨fun y h => ⟨selects _ (Nat.lt_of_le_of_lt h high),by rw [state y h]; rfl⟩,?_⟩
  rw [state _ (Nat.sub_le _ _),state _ (Nat.sub_le _ _),state _ (Nat.le_refl _)]
  have eq : m+2-(g m-(g m-1)) = m+1 := by omega
  rw [eq]
  exact ⟨selects _ (by omega),(tied _).1,
    selects false (m:=m+1) (x:=m+2-(g m-g m)) (y:=m+1) (by omega)⟩

/-- A step of the second realization is a complete recovery, not a
primitive tick. No evaluation of future utility enters that step. -/
theorem coupled_source (g : Nat → Nat) (s : Frame) :
    let F := coupledTurn g
    SatAll13Act (Rooted.rooted F s) ∧ SatA5_inj (Rooted.rooted F s) ∧
      ∃ C : SelfReproCert (Rooted.realization F (fun _ => ())),
        ∀ n, let S := Rooted.rooted F s
             let a : State (Rooted.realization F (fun _ => ())) := ⟨s,trivial⟩
             (Nat.repeat (update C) n a).val = Nat.repeat F n s ∧
             Nat.repeat (fun y => S.act y y) n (Loom.loc s) = Loom.loc (Nat.repeat F n s) := by
  intro F
  have h := Rooted.axioms F s
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ (fun _ => rfl),
    fun n => ⟨(Rooted.same F s (fun _ => ()) (fun _ => rfl) n).1,Rooted.iterate F s n⟩⟩

end UHM.Priority
