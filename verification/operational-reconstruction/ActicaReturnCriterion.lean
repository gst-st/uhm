import ActicaDepthKernel
import ActicaReturnOrbit
set_option autoImplicit false

/-! A finite alphabet and two feedback maps. Eventual periodicity is
equivalent to a local successor law after removing exactly those
distinctions lost by an entire generation. The length bound is for
a supplied finite cover and does not assume a primitive substitution. -/
namespace UHM.ReturnCriterion
open DepthKernel ReturnOrbit

variable {X : Type} (l r : X → X) (q : Nat → X)
  (left : ∀ i, q (2*i+1) = l (q i)) (right : ∀ i, q (2*i+2) = r (q i))

include left right

theorem spread (k a b : Nat) (e : Same l r k (q a) (q b)) :
    ∀ j : Nat, j < 2^k → q (2^k*(a+1)-1+j) = q (2^k*(b+1)-1+j) := by
  induction k generalizing a b with
  | zero =>
    intro j lt
    rw [Nat.pow_zero] at lt
    simpa [show j=0 by omega] using (show q a = q b from e)
  | succ k ih =>
    have lo := ih (2*a+1) (2*b+1) (by rw [left,left]; exact e.1)
    have hi := ih (2*a+2) (2*b+2) (by rw [right,right]; exact e.2)
    intro j lt
    rw [Nat.pow_succ] at lt ⊢
    by_cases jsmall : j < 2^k
    · rw [Nat.mul_assoc,Nat.mul_assoc,show 2*(a+1)=2*a+1+1 by omega,
        show 2*(b+1)=2*b+1+1 by omega]
      exact lo _ jsmall
    have idx (u : Nat) : 2^k*2*(u+1)-1+j = 2^k*(2*u+2+1)-1+(j-2^k) := by
      have aux (x y : Nat) (px : 0 < x) (le : y ≤ j) : x-1+j = x+y-1+(j-y) := by omega
      rw [Nat.mul_assoc,show 2*(u+1) = 2*u+2 by omega,Nat.mul_succ (2^k) (2*u+2)]
      exact aux _ _ (Nat.mul_pos (Nat.pow_pos (by decide)) (by omega)) (by omega)
    rw [idx a,idx b]
    exact hi _ (by omega)

/-- Descend from a period modulo depth n to equality of raw replies. -/
theorem expand (n : Nat) {p : Nat} (h : ∀ i, Same l r n (q i) (q (i+p))) :
    ∀ i, 2^n ≤ i+1 → q i = q (i+p*2^n) := by
  intro i le
  let a := (i+1)/2^n
  have pos : 0 < 2^n := Nat.pow_pos (by decide)
  have large : 1 ≤ a := (Nat.le_div_iff_mul_le pos).mpr (by simpa)
  have eq : (i+1)%2^n + 2^n*a = i+1 := Nat.mod_add_div _ _
  have h₁ := spread l r q left right n (a-1) (a-1+p) (h _) _ (Nat.mod_lt (i+1) pos)
  rw [show a-1+1 = a by omega,show a-1+p+1 = a+p by omega,
    Nat.mul_add,Nat.mul_comm (2^n) p] at h₁
  have := Nat.mul_pos pos large
  rwa [show 2^n*a-1+(i+1)%2^n = i by omega,
    show 2^n*a+p*2^n-1+(i+1)%2^n = i+p*2^n by omega] at h₁

variable [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
include full

theorem fixed : Returns l r (Same l r (xs.length-1)) q :=
  ⟨same_equivalence _ _ _,left,right,fun x y =>
    (same_stable l r xs full (Nat.le_succ (xs.length-1)) x y).symm⟩

theorem bound (successor : Follows (Same l r (xs.length-1)) q) :
    ∃ p : Nat, 0 < p ∧ p ≤ xs.length ∧
      ∀ i, 2^(xs.length-1) ≤ i+1 → q i = q (i+p*2^(xs.length-1)) := by
  obtain ⟨i,p,pos,le,e⟩ := PersistentCuts.collision xs (fun k => full (q k))
  have shift (j : Nat) (h : i ≤ j) : Same l r (xs.length-1) (q j) (q (j+p)) := by
    induction h with
    | refl => rw [e]; exact (same_equivalence _ _ _).refl _
    | step _ ih =>
      rw [Nat.succ_add]
      exact successor _ _ ih
  exact ⟨p,pos,by omega,expand l r q left right _
    (pure (fixed l r q left right xs full) shift)⟩

theorem criterion :
    Repeats Eq q ↔ Follows (Same l r (xs.length-1)) q := by
  constructor
  · rintro ⟨t,p,pos,h⟩
    apply deterministic (fixed l r q left right xs full) xs full
    refine ⟨t,p,pos,fun i hi => ?_⟩
    rw [h i hi]
    exact (same_equivalence _ _ _).refl _
  intro follow
  obtain ⟨p,pos,_,h⟩ := bound l r q left right xs full follow
  exact ⟨2^(xs.length-1)-1,_,Nat.mul_pos pos (Nat.pow_pos (by decide : 0 < 2)),
    fun i ge => h i (by omega)⟩

end UHM.ReturnCriterion
