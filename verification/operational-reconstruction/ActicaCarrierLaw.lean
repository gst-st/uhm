import ActicaCarrierWindow
import ActicaReturnBridge
set_option autoImplicit false

/-! End-to-end statements. The simulator has the same observations
as the self-acting source. All counts are at reply boundaries. -/
namespace UHM.CarrierLaw

open CarrierBank CarrierSupply ReturnOrbit ReturnQueue ReturnSelection ReturnLocal
open PathAddress ReturnTest ReturnBridge

variable {A B M : Type} (f : A → A) (g : B → B) (a : A) (b : B)

theorem lower (moves : f a ≠ a ∨ g b ≠ b) (k : Nat)
    (F : M → M) (o : M → A × B) (z : M) (states : List M)
    (seen : ∀ i, i ≤ 2^k → Nat.repeat F i z ∈ states)
    (matchesPrefix : ∀ i, i+1 < 2^k*7 →
      o (Nat.repeat F i z) = q (first f) (second g) (a,b) i) :
    2^k < states.length := by
  have H : Returns (first f) (second g) Eq (q (first f) (second g) (a,b)) :=
    ⟨⟨Eq.refl,Eq.symm,Eq.trans⟩,q_left _ _ _,q_right _ _ _,fun _ _ =>
      ⟨by rintro rfl; exact ⟨rfl,rfl⟩,fun e => recover f g (Prod.ext e.1 e.2)⟩⟩
  have meet : q (first f) (second g) (a,b) 4 = q (first f) (second g) (a,b) 5 := by
    rw [show 4 = 2*1+2 from rfl,show 5 = 2*2+1 from rfl,H.right,H.left]
    rfl
  have away : ¬ Rest (first f) (second g) Eq (a,b) := by
    rintro ⟨u,v⟩
    exact moves.elim (fun e => e (congrArg Prod.fst u.symm)) (fun e => e (congrArg Prod.snd v.symm))
  exact CarrierWindow.witness F o z H (u:=4) (by decide) meet away k states seen matchesPrefix

theorem upper {X : Type} (l r : X → X) (s : X) (k i : Nat) (hi : i+1 < 2^k*7) :
    (CarrierBank.run (k+2) i).map (read l r s) = some (q l r s i) := by
  have lt : i+1 < 2^(k+2+1) := by
    rw [show k+2+1=k+3 from rfl,Nat.pow_add]
    exact Nat.lt_of_lt_of_le hi (Nat.mul_le_mul_left _ (by decide))
  rw [simulation,ite_eq_left lt]

theorem observed_supply {X : Type} (l r : X → X) (s : X) (v : Nat → Nat) :
    (∀ i, (trace v i).map (read l r s) = some (q l r s i)) ↔
      ∀ i, i+1 < 2^(stock v i+1) := by
  rw [← live]
  constructor
  · intro h i
    cases e : trace v i with
    | some cells => exact ⟨_,rfl⟩
    | none =>
      have eq := h i
      rw [e] at eq
      cases eq
  intro h i
  obtain ⟨cells,e⟩ := h i
  rw [e,((schedule v i cells).mp e).2]
  simp [unpack,readout_eq_q,index]

theorem combined [DecidableEq A] [DecidableEq B] (xs : List A) (ys : List B)
    (allA : ∀ x, x ∈ xs) (allB : ∀ y, y ∈ ys) (v : Nat → Nat) :
    (Continues (first f) (second g) (a,b) ready ∧
      ∀ i, (trace v i).map (read (first f) (second g) (a,b)) =
        some (q (first f) (second g) (a,b) i)) ↔
    (f a ≠ a ∨ g b ≠ b) ∧ ∀ i, i+1 < 2^(stock v i+1) := by
  let cover := xs.flatMap fun x => ys.map fun y => (x,y)
  have full (x : A × B) : x ∈ cover :=
    List.mem_flatMap.mpr ⟨_,allA x.1,List.mem_map.mpr ⟨_,allB x.2,rfl⟩⟩
  rw [observed_supply,self_supply _ _ _ cover full,grows _ _ _ cover full,
    local_law f g a b xs ys allA allB]

end UHM.CarrierLaw
