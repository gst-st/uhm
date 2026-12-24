import ActicaAccessTour
import ActicaAccessProbe
import ActicaStockWitness
set_option autoImplicit false

/-! All countermodels carry the joint Actica and Autogeny certificate
on the very action used by the instrument. -/
namespace UHM.AccessWitness
open StockScale StockPool StockReturn StockBasis StockWitness AccessLoop AccessTour
open MathFoundations.Autogeny.ActionObservation

theorem natural : Scale Nat := by
  refine ⟨⟨1,by decide⟩,Nat.zero_add,Nat.add_comm,Nat.add_assoc,fun _ _ _ => Nat.add_left_cancel,
    fun x => Decidable.em _,?_,?_⟩
  · intro x y
    rcases Nat.le_total x y with h|h
    · exact .inl ⟨y-x,by omega⟩
    exact .inr ⟨x-y,by omega⟩
  intro u pos x
  have lower (n : Nat) : n ≤ copies u n := by
    induction n with
    | zero => exact Nat.le_refl _
    | succ n ih => rw [copies]; omega
  refine ⟨x+1,?_⟩
  rintro ⟨r,e⟩
  have h := lower (x+1)
  omega

/-- A command requests a refundable deposit of its own size. -/
def deposit : Trial (Bool × Nat) Nat 1 where
  act _ x := (!x.1,x.2)
  send a _ _ _ := a.2
  loss _ _ _ := 0

theorem unbounded : Active deposit Prod.fst ∧
    (∀ x y, Same deposit x y) ∧
    (∀ w x, spent deposit w x = made deposit w x) ∧
    ¬ ∃ B, Solvent deposit (false,0) B := by
  refine ⟨active _ _ (fun _ => rfl),?_,?_,?_⟩
  · intro x y
    rw [Same,equivalent_iff_all_words]
    exact fun _ _ => rfl
  · intro w x
    induction w generalizing x with
    | nil => rfl
    | cons a w ih =>
      funext i
      exact congrArg (a.2 + ·) (congrFun (ih (deposit.act a x)) i)
  rintro ⟨B,h⟩
  obtain ⟨r,e⟩ := h [] (false,B 0+1) 0
  change B 0 + 0 = 0 + (B 0+1) + r at e
  omega

/-- A second bit records that at least one command has taken place.
The observer sees both bits as the size of a refundable deposit. -/
def latch : Trial (Bool × Bool) Nat 1 where
  act _ x := (!x.1,true)
  send _ x _ _ := x.1.toNat + 2*x.2.toNat
  loss _ _ _ := 0

theorem irreversible : Active latch Prod.fst ∧ Solvent latch (false,false) (fun _ => 3) ∧
    (∀ x y, Same latch x y → x = y) ∧ ¬ Recovery (false,false) latch := by
  have inj (x y) (h : Same latch x y) : x = y := by
    have e := (reading _ h (false,false) 0).1
    rcases x with ⟨a,b⟩
    rcases y with ⟨c,d⟩
    cases a <;> cases b <;> cases c <;> cases d <;> first | rfl | contradiction
  refine ⟨active _ _ (fun _ => rfl),?_,inj,?_⟩
  · have h : Local latch (fun _ _ => 3) := by
      intro a x i
      suffices q : Fits (debit latch a x i) 3 from ⟨q,Nat.add_comm _ _⟩
      refine ⟨3 - debit latch a x i,?_⟩
      rcases x with ⟨u,v⟩
      cases u <;> cases v <;> rfl
    intro w a i
    rw [← accumulated latch natural h (false,false) w i]
    exact natural.add (natural.refl _) (h a _ i).1
  intro back
  obtain ⟨w,e⟩ := (ReachReturn.classReturn _ _).mp back [(false,false)]
  have stuck (p : Bool) : (run (panel latch) w (p,true)).2 = true := by
    clear e
    induction w generalizing p with
    | nil => rfl
    | cons a w ih => exact ih (!p)
  exact Bool.false_ne_true ((congrArg Prod.snd (inj _ _ e)).symm.trans (stuck true))

theorem blind : Active idle id ∧ Solvent idle false (fun _ => 1) ∧
    Returnable idle false ∧ (false : Bool) ≠ true ∧ Same idle false true := by
  refine ⟨falseGauge.1,falseGauge.2.1,?_,Bool.false_ne_true,?_⟩
  · intro x
    cases x
    · exact ⟨[],rfl⟩
    exact ⟨[false],rfl⟩
  rw [Same,equivalent_iff_all_words]
  exact fun _ _ => rfl

/-- The diagonal tour moves one unit out and back. One alternative
command at the far end either returns its own deposit or leaks a unit
to the other port, leaving the phase unchanged in both cases. -/
def detour (leak : Bool) : Trial Bool Nat 2 where
  act a x := if x then !a else true
  send a x i j := if i.val = x.toNat ∧ j.val = (if x then (!a && !leak) else true).toNat
    then 1 else 0
  loss _ _ _ := 0

def unitAt (x : Bool) (i : Fin 2) : Nat := if i.val = x.toNat then 1 else 0

theorem accessible (leak : Bool) : Active (detour leak) id ∧
    Returnable (detour leak) false ∧ (∀ x y, Same (detour leak) x y → x = y) ∧
    spent (detour leak) [false,true] false = made (detour leak) [false,true] false := by
  refine ⟨active _ _ (by intro x; cases x <;> rfl),?_,?_,?_⟩
  · intro x
    cases x
    · exact ⟨[],rfl⟩
    exact ⟨[true],rfl⟩
  · intro x y h
    have e := (reading _ h true 0).1
    cases x <;> cases y <;> first | rfl | contradiction
  funext i
  revert i
  simp only [Fin.forall_fin_succ,Fin.forall_fin_zero]
  cases leak <;> decide

theorem splice : Solvent (detour false) false (unitAt false) ∧
    (¬ ∃ B, Solvent (detour true) false B) ∧
    run (lab (detour true)) [false,false,true] false = false ∧
    spent (detour true) [false,false,true] false 1 = 2 ∧
    made (detour true) [false,false,true] false 1 = 1 := by
  refine ⟨?_,?_,rfl,rfl,rfl⟩
  · have h : Local (detour false) unitAt := by
      intro a x i
      revert i
      simp only [Fin.forall_fin_succ,Fin.forall_fin_zero]
      cases x <;> cases a <;>
        exact ⟨⟨⟨0,rfl⟩,rfl⟩,⟨⟨0,rfl⟩,rfl⟩,trivial⟩
    intro w a i
    rw [← accumulated _ natural h false w i]
    exact natural.add (natural.refl _) (h a _ i).1
  rintro ⟨B,h⟩
  have e : (2 : Nat) = 1 := congrFun (closes _ _ B natural h [false,false,true] rfl) 1
  contradiction

end UHM.AccessWitness
