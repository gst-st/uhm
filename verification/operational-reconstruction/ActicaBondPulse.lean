import ActicaCarrierLaw
import ActicaBondCell
set_option autoImplicit false

/-! The two returns now act on the same signal in opposite directions.
A period would force an invariant preparation, on any alphabet. -/
namespace UHM.BondPulse
open ReturnOrbit ReturnSelection ReturnTest ReturnQueue ReachableMemory

variable {X : Type} {l r : X → X} (back : ∀ x, r (l x) = x) (forth : ∀ x, l (r x) = x)
variable (s : X)

include back in
theorem laws : Returns l r Eq (q l r s) :=
  ⟨⟨Eq.refl,Eq.symm,Eq.trans⟩,q_left _ _ _,q_right _ _ _,fun x y =>
    ⟨by rintro rfl; exact ⟨rfl,rfl⟩,
      fun e => (back x).symm.trans ((congrArg r e.1).trans (back y))⟩⟩

include back forth

theorem period : Repeats Eq (q l r s) ↔ l s = s := by
  have H := laws back s
  constructor
  · rintro ⟨_,_,pos,tail⟩
    obtain ⟨p,oddP,per⟩ := ReturnOrbit.odd H pos (pure H tail)
    have next (i : Nat) : q l r s (i+1) = r (r (q l r s i)) := by
      have child (j : Nat) : q l r s (2*j+2) = r (r (q l r s (2*j+1))) := by
        rw [H.left,H.right,back]
      by_cases h : i%2=1
      · rw [show i=2*(i/2)+1 by omega]
        exact child _
      have e := child ((i+p)/2)
      rw [show 2*((i+p)/2)+2=i+1+p by omega,
          show 2*((i+p)/2)+1=i+p by omega] at e
      exact (per _).trans (e.trans (congrArg (fun x => r (r x)) (per i).symm))
    have f : Follows Eq (q l r s) := fun i j e =>
      (next i).trans ((congrArg (fun x => r (r x)) e).trans (next j).symm)
    have m : Meeting l r Eq s := ⟨0,(back _).trans (forth _).symm⟩
    exact ((meeting H m).mp f).1.symm
  intro h
  have rest : Rest l r Eq s :=
    ⟨h.symm,(back s).symm.trans (congrArg r h)⟩
  exact ⟨0,1,Nat.zero_lt_one,fun i _ =>
    (constant H rest i).symm.trans (constant H rest (i+1))⟩

theorem active : (∀ n, Growth (plant l r s) n) ↔ l s ≠ s := by
  unfold Ne
  rw [← period back forth,← finite]
  constructor
  · rintro g ⟨_,_,states,realized,all⟩
    exact Nat.not_succ_le_self _ (realized.lower (g states.length) states all)
  intro h
  exact unary_growth _ fun i j lt e => h ((unary_finite _).mpr ⟨i,j,lt,e⟩)

theorem lower {M : Type} (moves : l s ≠ s) (k : Nat)
    (F : M → M) (o : M → X) (z : M) (states : List M)
    (seen : ∀ i, i ≤ 2^k → Nat.repeat F i z ∈ states)
    (correct : ∀ i, i+1 < 2^k*7 → o (Nat.repeat F i z) = q l r s i) :
    2^k < states.length := by
  have H := laws back s
  have e : q l r s 4 = q l r s 5 := by
    rw [show 4=2*1+2 from rfl,show 5=2*2+1 from rfl,H.right,H.left]
    exact (back s).trans (forth s).symm
  exact CarrierWindow.witness F o z H (u:=4) (by decide) e
    (fun h => moves h.1.symm) k states seen correct

end UHM.BondPulse
