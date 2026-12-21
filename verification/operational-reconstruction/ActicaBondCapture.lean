import ActicaBondPress
import ActicaBondPulse
set_option autoImplicit false

/-! Only the last three sites exchange, the first is the local reference.
The first return to the idle port carries a three-valued time tag.
Removing that tag is an irreversible coarse graining. -/
namespace UHM.BondCapture
open BondCell BondPress
open CarrierContact (idle digit Cell)
open ReturnTest ReturnBridge

def forward (p : Patch) := swapB (swapA p)
def backward (p : Patch) := swapA (swapB p)
def turn (x : Cell) := CarrierContact.flip (CarrierContact.load x)
def revertTurn (x : Cell) := CarrierContact.load (CarrierContact.flip x)

theorem conserved (p : Patch) : charge (forward p) = charge p := by simp [forward]

theorem movement (p : Patch) (full : charge p = 2) : turn (mode p) ≠ mode p := by
  rcases (CarrierContact.valid_iff _).mp ((valid_mode_iff _).mpr full) with e|e|e <;>
    rw [e] <;> decide

theorem branch (p : Patch) (full : charge p = 2) :
    Continues turn revertTurn (mode p) ready := by
  rw [self_supply _ _ _ ReturnLocal.sockets ReturnLocal.all_sockets,
      grows _ _ _ ReturnLocal.sockets ReturnLocal.all_sockets]
  exact (BondPulse.active (l:=turn) (r:=revertTurn) (fun _ => rfl) (fun _ => rfl) _).mpr
    (movement p full)

theorem projection (p : Patch) (n : Nat) :
    mode (ReturnQueue.q forward backward p n) =
      ReturnQueue.q turn revertTurn (mode p) n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases hz : n = 0
    · rw [hz]; rfl
    by_cases odd : n%2=1
    · rw [show n=2*(n/2)+1 by omega,ReturnQueue.q_left,ReturnQueue.q_left]
      exact congrArg turn (ih _ (show n/2<n by omega))
    rw [show n=2*((n-2)/2)+2 by omega,ReturnQueue.q_right,ReturnQueue.q_right]
    exact congrArg revertTurn (ih _ (show (n-2)/2<n by omega))

/-- The first contact with the port. Inspection of an already open
port costs zero exchanges. The tag is part of the output. -/
def delay (p : Patch) : Nat :=
  if mode p = idle then 0 else if mode (forward p) = idle then 1 else 2

def arrival (p : Patch) := Nat.repeat forward (delay p) p

theorem mode_iter (p : Patch) (n : Nat) :
    mode (Nat.repeat forward n p) = Nat.repeat turn n (mode p) := by
  induction n with
  | zero => rfl
  | succ _ ih => exact congrArg turn ih

theorem entered (p : Patch) (h : charge p = 2) :
    delay p ≤ 2 ∧ mode (arrival p) = idle ∧
    ∀ n < delay p, mode (Nat.repeat forward n p) ≠ idle := by
  have e : mode (forward p) = turn (mode p) := rfl
  unfold arrival
  simp only [delay,e,mode_iter]
  rcases (CarrierContact.valid_iff _).mp ((valid_mode_iff _).mpr h) with f|f|f <;>
    rw [f] <;> simp [turn]
  · rfl
  · decide
  refine ⟨rfl,?_⟩
  intro n lt
  rcases (show n=0 ∨ n=1 by omega) with rfl|rfl <;> decide

theorem restore (p : Patch) :
    Nat.repeat backward (delay p) (arrival p) = p := by
  unfold arrival delay
  split
  · rfl
  split <;> rfl

theorem phases {p q : Patch} (hp : charge p = 2) (hq : charge q = 2)
    (pole : p.1 = q.1) (h : delay p = delay q) : p = q := by
  have ref (x : Patch) : (arrival x).1 = x.1 := by
    unfold arrival delay
    split
    · rfl
    split <;> rfl
  have e := BondCell.ext ((ref p).trans (pole.trans (ref q).symm))
    ((entered p hp).2.1.trans (entered q hq).2.1.symm)
  have a := restore p
  rw [e,h,restore] at a
  exact a.symm

/-- No injective preparation of this port at fixed polarity can
leave fewer than three distinguishable side outputs. -/
theorem cost {Y : Type} (f : Patch → Patch) (report : Patch → Y)
    (injective : Function.Injective (fun x => (f x,report x)))
    (fixed : ∀ p, charge p = 2 → (f p).1 = p.1 ∧ mode (f p) = idle) (b : Bool) :
    Function.Injective (fun c : {c : Cell // CarrierContact.Valid c} => report (assemble b c.val)) := by
  intro c d eq
  have x := fixed _ ((charge_assemble_iff b c.val).mpr c.property)
  have y := fixed _ ((charge_assemble_iff b d.val).mpr d.property)
  have same := BondCell.ext (x.1.trans y.1.symm) (x.2.trans y.2.symm)
  have p : assemble b c.val = assemble b d.val := injective (Prod.ext same eq)
  exact Subtype.ext (by simpa using congrArg mode p)

end UHM.BondCapture
