import InformationLaws
import RawDiagonal
set_option autoImplicit false

/-! The observational hypotheses have different jobs. Each negative
control is a sector of an actual model of the Actica conditions. -/
namespace UHM.InformationControls
open UHM.InformationLaws UHM.ActicaSelection UHM.EndogenousActions
open UHM.ActicaRealization (table realized)
open UHM.ActicaCountermodels (source)
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Refusal (Count)
open OperationalNetwork.ChangeSpectrum

private theorem small {n : Nat} (lt : n < 7) {W : Fin n → Prop} : ¬ Count (Subtype W) 7 := by
  rintro ⟨l,nd,len,_⟩
  have once : (l.map Subtype.val).Nodup := List.pairwise_map.mpr
    (nd.imp (fun ne e => ne (Subtype.ext e)))
  have sub : l.map Subtype.val ⊆ List.finRange n := fun {_} _ => List.mem_finRange _
  have low := Gap.subsetLength once sub
  rw [List.length_map,len,List.length_finRange] at low
  exact Nat.not_le_of_gt lt low

section Four
/-- At each input permute the offsets 1 and 2 before acting. -/
def twist (p x : Fin 4) :=
  let t := p - x
  x + (if t = 1 then 2 else if t = 2 then 1 else t)

private theorem seen : ∀ x y, x ≠ y → ∃ a, ¬ (twist a x = x ↔ twist a y = y) := by decide

theorem losesPartition :
    let B := embed twist seen
    SatAll13Act (source (table twist)) ∧ Reflects B ∧ (∀ p, B.op p p = p) ∧
      ¬ Disagree B 0 1 2 ∧ ¬ Sufficient B.op ∧
      ¬ Count {x // Terms B 0 1 2 x} 7 := by
  let B := embed twist seen
  have sat := (realized twist).1
  have f : Faithful twist := by unfold Faithful;decide
  have self : ∀ p, twist p p = p := by decide
  have ok : ¬ conflict twist 0 1 2 := by unfold conflict;decide
  have no : ¬ Sufficient twist := by
    intro yes
    let c : Census (Fin 4) := ⟨List.finRange _,List.nodup_finRange _,List.mem_finRange⟩
    have j := jointly f self (show (0 : Fin 4) ≠ 1 by decide) ok
    obtain ⟨d,h,_⟩ := recovered c f j yes ⟨0,1,by decide⟩
    exact (by decide : twist 0 (twist 0 1) ≠ 1) (undo d h _ _)
  exact ⟨sat,(faithfulIff B sat).mpr f,self,
    fun e => ok ((orderTest B _ _ _).mp e),no,small (by decide)⟩
end Four

section Five
/-- The spoke labels are cycled so that every command fixes its own
position. Independent positions can still have identical effects at a start. -/
def spokes (p x : Fin 5) :=
  SourceGuards.star (if p = 4 then 4 else Fin.ofNat 5 ((p.val+1)%4)) x

private theorem viewed : ∀ x y, x ≠ y → ∃ a, ¬ (spokes a x = x ↔ spokes a y = y) := by decide

def lamp (j : Fin 3) (x : Fin 5) := (SourceGuards.point x).getLsbD j.val

theorem losesInput :
    let B := embed spokes viewed
    SatAll13Act (source (table spokes)) ∧ Sufficient B.op ∧ (∀ p, B.op p p = p) ∧
      ¬ Disagree B 0 1 3 ∧ ¬ Reflects B ∧ ¬ Count {x // Terms B 0 1 3 x} 7 := by
  let B := embed spokes viewed
  have sat := (realized spokes).1
  have stable : ∀ j p x u, spokes p x ≠ x → spokes p u ≠ u →
      (lamp j x = lamp j u ↔ lamp j (spokes p x) = lamp j (spokes p u)) := by decide
  have suff : Sufficient spokes := by
    intro x y ne
    obtain ⟨j,hit⟩ := (show ∀ x y, x ≠ y → ∃ j, lamp j x ≠ lamp j y by decide) x y ne
    refine ⟨lamp j,?_,hit⟩
    rintro p x y u v ⟨rfl,a⟩ ⟨rfl,b⟩
    exact stable j p x u (Ne.symm a) (Ne.symm b)
  have ok : ¬ conflict spokes 0 1 3 := by unfold conflict;decide
  exact ⟨sat,suff,(by decide : ∀ p, spokes p p = p),
    fun e => ok ((orderTest B _ _ _).mp e),
    fun r => (by decide : (0 : Fin 5) ≠ 1)
      ((faithfulIff B sat).mp r 0 1 3 (by decide : spokes 0 3 = spokes 1 3)),small (by decide)⟩
end Five

section Fifteen
open UHM.RawDiagonal

theorem losesSelf :
    SatAll13Act (source (table act)) ∧ Reflects Q ∧ Sufficient Q.op ∧
      (∀ p, Q.op p p ≠ p) ∧
      ∀ p q, p ≠ q → ∃ y, ¬ Disagree Q p q y ∧ ∀ z, Terms Q p q y z := by
  have sat := (realized act).1
  have d : Direct act := access (EndogenousExamples.direct 4) RawDiagonal.onto
  have h : Checks act := circuits (EndogenousExamples.checks 4) inj
  have a : Active act := fun p => EndogenousExamples.active (by decide : 2 ≤ 4) (address p)
  have info := (characterize (EndogenousExamples.census 4)
    (show ∃ x y : P, x ≠ y from ⟨0,1,by decide⟩)).mpr ⟨d,h,a⟩
  refine ⟨sat,(faithfulIff Q sat).mpr info.1,info.2.2,
    (by decide : ∀ p, act p p ≠ p),?_⟩
  intro p q ne
  obtain ⟨y,ok⟩ := (counterexample.2.2.2.2.1 p q ne).2
  refine ⟨y,ok,?_⟩
  intro z W first _ _ cl
  exact generates W p first (fun x hx => cl x x hx hx) z
end Fifteen

open Lean Elab Command in
run_cmd
  for decl in [``losesPartition, ``losesInput, ``losesSelf] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms losesPartition
#print axioms losesInput
#print axioms losesSelf
end UHM.InformationControls
