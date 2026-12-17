import InquiryDescent
set_option autoImplicit false

/-! Compare a working two-switch apparatus before and after one
unconditioned contact. There is no filtering on observations or births. -/
namespace OperationalNetwork.Inquiry.Nucleation
open Descent Product

def firstTwo (q : Four) : Board Bool := fun i => if i then q.2.1 else q.1

/-- The test requires copying every unrelated bit on both ports in
every generation. Neither a dead fixed point nor one active link passes. -/
def Works (r : Bool) (q : Four) : Prop :=
  ∀ n i x, Assembly.run r (generation crossed r n (firstTwo q) i) x false = x

theorem test (r : Bool) (q : Four) : Works r q ↔ q.1 = true ∧ q.2.1 = true := by
  constructor
  · intro h
    constructor
    · simpa [generation,firstTwo,Assembly.response] using h 0 false true
    simpa [generation,firstTwo,Assembly.response] using h 0 true true
  rintro ⟨a,b⟩ n
  have e : firstTwo q = full := by funext i; simp [firstTwo,a,b,full]
  rw [e]
  exact (two r n).2

def incoming : Four := (false,false,true,true)
def outgoing : Four := (true,true,false,false)

theorem first (r : Bool) (q : Four) :
    (¬ Works r q ∧ Works r (step q)) ↔ q = incoming := by
  rw [test,test]
  rcases q with ⟨x,y,z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;> decide

theorem lost (r : Bool) (q : Four) :
    (Works r q ∧ ¬ Works r (step q)) ↔ q = outgoing := by
  have h := first r (step q)
  rw [involutive,and_comm] at h
  rw [h]
  exact ⟨fun e => (involutive q).symm.trans (congrArg step e),by rintro rfl; rfl⟩

def move (w : Four → Nat) (q : Four) := w (step q)
def both (w : Four → Nat) : Int := mass w (some true) (some true) none none
def left (w : Four → Nat) : Int := mass w (some true) none none none
def right (w : Four → Nat) : Int := mass w none (some true) none none
def flux (w : Four → Nat) : Int := (w incoming : Int) - (w outgoing : Int)

def cov (w : Four → Nat) : Int := both w * (total w : Int) - left w * right w

/-- All other fluxes across the membership boundary vanish. The two
mixed states 1001 and 1010 are exchanged with 0110 and 0101, so the
marginal fluxes need not be the membership flux. -/
theorem balance (w : Four → Nat) : both (move w) = both w + flux w := by
  change ((w incoming + w (true,true,true,false) +
    (w (true,true,false,true) + w (true,true,true,true)) : Nat) : Int) =
    ((w outgoing + w (true,true,true,false) +
    (w (true,true,false,true) + w (true,true,true,true)) : Nat) : Int) + flux w
  unfold flux
  omega

theorem grows (w : Four → Nat) : both w < both (move w) ↔ w outgoing < w incoming := by
  rw [balance,flux]
  constructor <;> intro h <;> omega

theorem reverse (w : Four → Nat) : flux (move w) = -flux w := by
  change (w outgoing : Int) - w incoming = -((w incoming : Int) - w outgoing)
  omega

theorem odds (a b c d : Bias) :
    both (input a b c d) < both (output a b c d) ↔
      a.mark * b.mark * c.blank * d.blank < a.blank * b.blank * c.mark * d.mark :=
  grows (input a b c d)

theorem no_certainty (a b c d : Bias) :
    0 < both (output a b c d) ∧ both (output a b c d) < (total (output a b c d) : Int) := by
  let w := output a b c d
  have h : 0 < w empty := input_pos a b c d _
  have k : 0 < w outgoing := input_pos a b c d _
  change 0 < both w ∧ both w < (total w : Int)
  let row (x y z t : Bool) := w (x,y,z,t)
  let col (z t : Bool) := row false false z t + row true false z t +
    (row false true z t + row true true z t)
  change 0 < row false false false false at h
  change 0 < row true true false false at k
  change 0 < ((row true true false false + row true true true false +
    (row true true false true + row true true true true) : Nat) : Int) ∧
    ((row true true false false + row true true true false +
    (row true true false true + row true true true true) : Nat) : Int) <
    ((col false false + col true false + (col false true + col true true) : Nat) : Int)
  dsimp only [col]
  constructor <;> omega

/-- Same direction of net creation, opposite signs of the output
pair covariance. The two receiving ports are chosen before the trial. -/
theorem controls :
    let l : Bias := ⟨1,2,by decide,by decide⟩
    let m : Bias := ⟨1,1,by decide,by decide⟩
    let h : Bias := ⟨2,1,by decide,by decide⟩
    let w := input l l h h
    let v := input m m h h
    (total w = 81 ∧ both w = 9 ∧ both (move w) = 24 ∧ cov (move w) = 180) ∧
    (total v = 36 ∧ both v = 9 ∧ both (move v) = 12 ∧ cov (move v) = -9) := by
  decide

#print axioms grows
#print axioms controls
#print axioms test
#print axioms first
#print axioms balance
#print axioms odds
#print axioms no_certainty
end OperationalNetwork.Inquiry.Nucleation
