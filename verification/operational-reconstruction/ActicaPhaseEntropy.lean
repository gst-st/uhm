import ActicaParityCycle
import ActicaReadyOrder
import ActicaReadinessEntropy
set_option autoImplicit false

/-! The same autonomous contact that converts the hidden parity
attains the unrestricted permutation bound for the favourable sign.
Correlations pay for the first drop in uncertainty without any
simultaneous increase in the entropy of the environmental bit. -/
namespace UHM.PhaseEntropy
open OrientationBias ParityCycle EntropyLedger

def agree (z : Site) := !diff z

theorem optimum (a b : Nat) (bias : b ≤ a) (T : Site → Site) (closed : Closed sites T) :
    mass sites (hidden a b) (agree ∘ T) ≤ mass sites (hidden a b) (agree ∘ tick) ∧
    mass sites (hidden a b) (agree ∘ tick) = 4*a := by
  have event : agree ∘ tick = detector := by
    funext z
    change (!diff (tick z)) = !parity z
    rw [(rotate z).1]
  rw [event]
  have order : ReadyOrder.Sorted (hidden a b) detector := by
    intro x y no yes
    cases hx : parity x <;> cases hy : parity y <;>
      simp [detector,hidden,hx,hy] at no yes ⊢
    exact bias
  refine ⟨ReadyOrder.bound order agree (by decide) T closed,?_⟩
  simp [mass,restrict,hidden,sites,detector,parity,diff,bit]
  omega

/-- Sum over the unused absolute sign. For a specified disagreement
there are precisely two possible pairs of record parities. -/
def table (w : Table) (d e : Bool) := w (false,d,e) + w (true,!d,e)

theorem conversion (a b : Nat) :
    let h := table (hidden a b)
    let p := table (paired a b)
    let r := table (ready a b)
    (cells bits bits h).Perm (cells bits bits p) ∧
    (cells bits bits p).Perm (cells bits bits r) ∧
    cols bits bits h = cols bits bits p ∧
    rows bits bits h = rows bits bits r ∧
    rows bits bits p = cols bits bits r ∧
    Independent bits bits p ∧ Independent bits bits r := by
  dsimp only
  refine ⟨?_,?_,?_,?_,?_,?_,?_⟩
  · exact .cons (a+a) ((List.Perm.cons (b+b) (List.Perm.swap (a+a) (b+b) [])).trans
      (.swap (a+a) (b+b) [b+b]))
  · exact .cons _ (.swap _ _ _)
  · simp [table,cols,col,bits,hidden,paired,parity,diff,bit,Nat.add_comm]
  · simp [table,rows,row,bits,hidden,ready,parity,diff,bit,Nat.add_comm]
  · rfl
  · rw [binary]
    rfl
  rw [binary]
  exact Nat.mul_comm _ _

theorem spend (a b : Nat) (bias : b < a) :
    let h := table (hidden a b)
    let p := table (paired a b)
    weight (rows bits bits h) < weight (rows bits bits p) ∧
    joint bits bits h * weight (rows bits bits h) =
      marginal bits bits h * weight (rows bits bits p) ∧
    ¬ Independent bits bits h := by
  dsimp only
  obtain ⟨perm,_,same,_,_,ind,_⟩ := conversion a b
  have drop : weight (rows bits bits (table (hidden a b))) <
      weight (rows bits bits (table (paired a b))) := by
    change weight [a+a+(b+b+0),b+b+(a+a+0)] <
      weight [a+a+(a+a+0),b+b+(b+b+0)]
    apply ReadinessEntropy.concentration <;> omega
  refine ⟨drop,?_,?_⟩
  · rw [invariant perm,independent ind,marginal,marginal,same]
    ac_rfl
  intro fact
  have h := (fromIndependent perm fact).1
  rw [marginal,marginal,same] at h
  exact Nat.not_le_of_gt (Nat.mul_lt_mul_of_pos_right drop (weight_pos _)) h

end UHM.PhaseEntropy
