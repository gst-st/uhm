import ActicaReturnBridge
import ActicaReturnBinary
set_option autoImplicit false

/-! What a finite experiment can establish given a binary, stationary
two-return rule. Neither the identities of the rules nor the initial bit
are supplied to the detector. -/
namespace UHM.ReturnEvidence
open ReturnQueue ReturnTest ReturnBinary ReturnBridge ReturnWindow ReachableMemory
variable (l r : Bool → Bool) (s : Bool)

def detects (w : Nat → Bool) :=
  (w 1,w 2) ≠ (w 3,w 4) ∨ (w 1,w 2) ≠ (w 5,w 6)

private theorem output_pair (n : Nat) :
    (q l r s (2*n+1),q l r s (2*n+2)) = (l (q l r s n),r (q l r s n)) :=
  Prod.ext (q_left _ _ _ _) (q_right _ _ _ _)

theorem seven : Continues l r s ready ↔ detects (q l r s) := by
  rw [self_supply l r s bits full,local_test]
  have a := output_pair l r s 0
  have b := output_pair l r s 1
  have c := output_pair l r s 2
  have l1 : q l r s 1 = l s := q_left _ _ _ 0
  have r1 : q l r s 2 = r s := q_right _ _ _ 0
  change _ ↔ (q l r s (2*0+1),q l r s (2*0+2)) ≠
    (q l r s (2*1+1),q l r s (2*1+2)) ∨
    (q l r s (2*0+1),q l r s (2*0+2)) ≠ (q l r s (2*2+1),q l r s (2*2+2))
  rw [a,b,c,q_zero,l1,r1]
  constructor
  · rintro ⟨inj,h|h⟩
    · exact .inl (fun e => h (inj e).symm)
    exact .inr (fun e => h (inj e).symm)
  intro h
  have hit : ∃ t, (l s,r s) ≠ (l t,r t) :=
    h.elim (fun e => ⟨_,e⟩) (fun e => ⟨_,e⟩)
  constructor
  · rw [pair]
    obtain ⟨t,ne⟩ := hit
    cases s <;> cases t <;> first | exact ne | exact Ne.symm ne | exact False.elim (ne rfl)
  exact h.imp (fun e same => e (congrArg (fun x => (l x,r x)) same.symm))
    (fun e same => e (congrArg (fun x => (l x,r x)) same.symm))

theorem six_fail :
    let a := q (fun _ => false) (fun _ => true) false
    let b := q (fun _ => false) (!·) false
    (∀ i, i < 6 → a i = b i) ∧ ¬ detects a ∧ detects b := by
  refine ⟨?_,by unfold detects; decide,by unfold detects; decide⟩
  intro i hi
  have h : i ∈ [0,1,2,3,4,5] := by simp; omega
  simp only [List.mem_cons,List.not_mem_nil,or_false] at h
  rcases h with rfl|rfl|rfl|rfl|rfl|rfl <;> rfl

private def byBit (a b x : Bool) := if x then b else a
private def edges (w : Nat → Bool) :=
  [(w 0,w 1),(w 1,w 2),(w 2,w 3),(w 3,w 4),(w 4,w 5)]

private theorem short (a b c d s : Bool) :
    let u := byBit a b
    let v := byBit c d
    (ReturnPairs.catalogue u v s bits).all (fun z => decide (z ∈ edges (q u v s))) = true := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases s <;> decide

theorem cover_five : Covers (q l r s) 5 := by
  have eta (f : Bool → Bool) : byBit (f false) (f true) = f := by
    funext x; cases x <;> rfl
  have h := short (l false) (l true) (r false) (r true) s
  dsimp only at h
  rw [eta,eta] at h
  intro i
  have occ := ReturnPairs.occurs l r (q l r s) (q_left l r s) (q_right l r s) bits full
  rw [q_zero] at occ
  have m := of_decide_eq_true (List.all_eq_true.mp h _ ((occ _).mpr ⟨i,rfl⟩))
  simp only [edges,List.mem_cons,List.not_mem_nil,or_false] at m
  rcases m with h|h|h|h|h
  · exact ⟨0,by decide,Prod.mk.inj h⟩
  · exact ⟨1,by decide,Prod.mk.inj h⟩
  · exact ⟨2,by decide,Prod.mk.inj h⟩
  · exact ⟨3,by decide,Prod.mk.inj h⟩
  exact ⟨4,by decide,Prod.mk.inj h⟩

theorem experiment {M : Type} (F : M → M) (o : M → Bool) (z : M) (states : List M)
    (all : ∀ i, Nat.repeat F i z ∈ states) (new : detects (q l r s))
    (k : Nat) (correct : ∀ i, i+1 < 7*2^k → o (Nat.repeat F i z) = q l r s i) :
    2^k ≤ states.length := by
  have nt : ¬ ReturnOrbit.Repeats Eq (q l r s) := by
    intro loop
    have neg := (self_supply l r s bits full).mp ((seven _ _ _).mpr new)
    rw [(decision l r s bits full).mpr ((finite _ _ _).mpr loop)] at neg
    contradiction
  have pos : 0 < 2^k := Nat.pow_pos (by decide)
  have h := finite_cost l r _ (q_left l r s) (q_right l r s) F o z states all
    (cover_five l r s) (by omega : 2^k-1 < 2^k) nt
    (fun i hi => correct i (by rw [Nat.mul_comm]; exact hi))
  omega

end UHM.ReturnEvidence
