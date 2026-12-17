import ComparisonAccess
set_option autoImplicit false

/-! The same action and the same universal selection rule on a larger
carrier. The concrete names in this file are test inputs only. -/
namespace UHM.SelectionControls
open UHM.EndogenousActions UHM.EndogenousExamples UHM.GeneratedClosure UHM.FreeLayer
open UHM.InternalSignal UHM.ActionGate UHM.SuccessfulMemory
open UHM.OrderOrganization UHM.ComparisonAccess
open OperationalNetwork.Refusal
open MathFoundations.Metatheory.DualActica13

variable {k : Nat} {p q z : Point k}

theorem laws (width : 2 ≤ k) (ne : p ≠ q) : Laws (@step k) := by
  have many : ∃ a b : Point k, a ≠ b := ⟨p,q,ne⟩
  have t := (InformationLaws.characterize (census k) many).mpr
    ⟨direct k,checks k,active width⟩
  exact ⟨fun x => (refusal x x).mpr rfl,t.1,t.2.1,t.2.2,many⟩

/-- The full profile updates even where local organization is impossible.
The size is only used to exhibit a countermodel, never by the selector. -/
theorem wider (large : 4 ≤ k) (ne : p ≠ q) :
    SatAll13Act (ActicaCountermodels.source (ActicaRealization.table (@step k))) ∧
    ¬ Local (@step k) ∧
    (∀ u x, stepBoard (census k) step u (board step x) = some (board step (step u x))) ∧
    (∀ p q : Point k, p ≠ q → ∃ x, agree step p q x = true) := by
  obtain ⟨sat,_,_,_,_,varies,_,_,no⟩ := VariationLimits.independence large
  obtain ⟨x,ok⟩ := (varies p q ne).2
  have same : agree step p q x = true :=
    decide_eq_true (Decidable.byContradiction (mt (ActicaSelection.orderTest (VariationLimits.sector k) p q x).mpr ok))
  have frame := laws (by omega) ne
  exact ⟨sat,mt (localIff (census k) frame ne same).mp no,
    shared (census k) frame ne same,everyPair (census k) frame ne same⟩

theorem optimumAt (width : 2 ≤ k) (ne : p ≠ q) :
    let l := history (census k) step [p,q]
    ∃ R : List (Point k), 4 * R.length = 2^k ∧
      (∀ x, ∃ y ∈ R, SuccessfulMemory.code (census k) step l y =
        SuccessfulMemory.code (census k) step l x) ∧
      ∀ (K : Type) (M : Monitor step l K), (R.map M.encode).Nodup := by
  have frame := laws width ne
  have g := generated (census k) (direct k) (checks k) (active width) [p,q]
  obtain ⟨R,n,covers,bound⟩ := optimum (census k) frame g.1 ⟨p,g.2.1 (by simp)⟩
  have len : (census k).states.length = 2^k - 1 := List.length_finRange
  rw [line (census k) frame ne,len] at n
  have pos : 0 < 2^k := Nat.pow_pos (by decide)
  refine ⟨R,?_,covers,bound⟩
  change 4 * R.length = 2^k - 1 + 1 at n
  omega

abbrev Q := Point 4
def lamp : Q → Bool := agree step 0 1

/-- The first offered independent action determines which layer is
accessible. Keeping the same action table, both histories reach seven. -/
theorem distinctHistories :
    accept step (0 : Q) 1 [3,7] = [0,1,2,3,4,5,6] ∧
    accept step (0 : Q) 1 [7,3] = [0,1,2,7,8,9,10] ∧
    (history (census 4) step [0,1,3,7]).length = 15 := by decide +kernel

/-- All three positions initially agree. Two successful commands distinguish
them by the next observed answer. -/
theorem measured :
    ([3,7,11] : List Q).map lamp = [true,true,true] ∧
    ([3,7,11] : List Q).map (fun x => lamp (step 4 x)) = [false,true,true] ∧
    ([3,7,11] : List Q).map (fun x => lamp (step 8 x)) = [true,false,true] := by
  decide +kernel

/-- A visible answer plus one hidden bit cannot distinguish three
required states in the same visible fibre. -/
theorem notOneSpareBit (b : Q → Bool) :
    ¬ Predicts step (fun x => (lamp x,b x)) := by
  intro stable
  have sep {x y u : Q} (eq : lamp x = lamp y) (a : u ≠ x) (d : u ≠ y)
      (neq : lamp (step u x) ≠ lamp (step u y)) : b x ≠ b y := by
    intro same
    exact neq (congrArg Prod.fst (stable u x y a d (Prod.ext eq same)))
  have xy : b 3 ≠ b 7 := sep (u := 4) (by decide) (by decide) (by decide) (by decide)
  have xz : b 3 ≠ b 11 := sep (u := 4) (by decide) (by decide) (by decide) (by decide)
  have yz : b 7 ≠ b 11 := sep (u := 8) (by decide) (by decide) (by decide) (by decide)
  exact (show ∀ i j k : Bool, i ≠ j → i ≠ k → j ≠ k → False by decide) _ _ _ xy xz yz

open Lean Elab Command in
run_cmd
  for decl in [``laws, ``wider, ``optimumAt, ``distinctHistories, ``measured, ``notOneSpareBit] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms laws
#print axioms wider
#print axioms optimumAt
#print axioms distinctHistories
#print axioms measured
#print axioms notOneSpareBit
end UHM.SelectionControls
