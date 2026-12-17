import ActicaTrials
set_option autoImplicit false

/-! An odd return for each command gives a single power that recovers
every command from its square, even through a composable observation. -/
namespace OperationalNetwork.Actica
open Cycles
variable {A B : Type} {G : Arena A} {r : A → B} {x y : A}
local infixl:70 " ◇ " => G.mul

def OddReturns (G : Arena A) := ∀ x, ∃ n : Nat, rep G x (2*n+1) = G.e

namespace OddReturns

/-- Multiply the odd return lengths along a finite list. Repeated
names cause no problem and the returns need not be minimal. -/
private theorem common (odd : OddReturns G) (xs : List A) :
    ∃ n : Nat, ∀ x ∈ xs, rep G x (2*n+1) = G.e := by
  induction xs with
  | nil => exact ⟨0,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons a xs ih =>
    obtain ⟨m,head⟩ := odd a
    obtain ⟨n,tail⟩ := ih
    have prod : 2*(m*(2*n+1)+n)+1 = (2*m+1)*(2*n+1) := by
      rw [Nat.mul_add,← Nat.mul_assoc 2 m,Nat.add_assoc,Nat.add_mul,Nat.one_mul]
    refine ⟨m*(2*n+1)+n,?_⟩
    intro x mem
    rw [prod]
    rcases List.mem_cons.mp mem with rfl|h
    · rw [times,head,idle]
    rw [Nat.mul_comm,times,tail x h,idle]

theorem uniform (odd : OddReturns G) : ∃ k, ∀ x, rep G (x ◇ x) k = x := by
  obtain ⟨n,ret⟩ := common odd G.names
  refine ⟨n+1,fun x => ?_⟩
  rw [← two,← times,Nat.mul_succ,rep,ret x (G.full _),G.left]

theorem squareInjective (odd : OddReturns G) : Function.Injective (fun x => x ◇ x) := by
  obtain ⟨k,back⟩ := uniform odd
  intro x y same
  exact (back x).symm.trans ((congrArg (fun z => rep G z k) same).trans (back y))

/-- With any sensor, tying the squares in all programs is equivalent
to tying the original inputs in all programs. -/
theorem squareIff (odd : OddReturns G) :
    Feedback G (Trial.Future G r) (x ◇ x) (y ◇ y) ↔ Feedback G (Trial.Future G r) x y := by
  refine ⟨?_,fun h => Feedback.compose Trial.eqv Trial.shift h h⟩
  intro h
  obtain ⟨k,back⟩ := uniform odd
  have tied (n : Nat) : Feedback G (Trial.Future G r) (rep G (x ◇ x) n) (rep G (y ◇ y) n) := by
    induction n with
    | zero => exact (Feedback.equivalence Trial.eqv).refl _
    | succ n ih => exact Feedback.compose Trial.eqv Trial.shift ih h
  have t := tied k
  rwa [back,back] at t

#print axioms uniform
#print axioms squareInjective
#print axioms squareIff
end OddReturns
end OperationalNetwork.Actica
