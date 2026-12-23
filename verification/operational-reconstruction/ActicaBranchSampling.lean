import ActicaBranchLaw
set_option autoImplicit false

/-! An orbit law constrains the sampling protocol. Comparing every
admissible phase has a serial implementation. A phase-locked readout
does not measure that law. -/
namespace UHM.BranchSampling
open MathFoundations.Autogeny BranchDriver BranchExecution BranchCounts BranchLaw
open ActionFrequency (hits Limit copies Stationary)
universe v

variable (s : Stock) (ne : s.left ≠ s.right)
include ne

theorem opposite : advance (width s) s = mirror s := by
  obtain ⟨b,p,r⟩ := phase s ne
  have commute (x : Stock) (i : Nat) : advance i (mirror x) = mirror (advance i x) := by
    induction i with
    | zero => rfl
    | succ i ih => exact (congrArg tick ih).trans (exchange _).2
  have halfTurn : advance (width s) (port b (floor s) (width s) 0) =
      mirror (port b (floor s) (width s) 0) := by
    rw [reversePort _ _ _ _ p,Nat.zero_add]
    cases b <;> rfl
  exact (congrArg (advance (width s)) r).trans
    (by rw [← append,Nat.add_comm,append,halfTurn,commute,← r])

theorem active (i : Nat) :
    (advance i s).left ≠ (advance i s).right ∧ width (advance i s) = width s := by
  induction i with
  | zero => exact ⟨ne,rfl⟩
  | succ i ih =>
    let t := advance i s
    have e : t.left ≠ t.right := ih.1
    refine ⟨?_,(conserve t).2.2.trans ih.2⟩
    change (tick t).left ≠ (tick t).right
    obtain ⟨j,_,p,v⟩ := represented t e
    have pos : 0 < width t - t.store := by omega
    generalize width t - t.store = m at pos v
    have nz (q z : Nat) : (tick (port j q m z)).left ≠ (tick (port j q m z)).right := by
      match m with
      | 0 => omega
      | 1 =>
        rw [turn]
        cases j <;> dsimp [port] <;> omega
      | l+2 =>
        rw [spend]
        cases j <;> dsimp [port] <;> omega
    exact (congrArg (fun a => (tick a).left ≠ (tick a).right) v).mpr (nz _ _)

theorem choose : ∃ b, pick s = some b := by
  cases a : pick s with
  | some b => exact ⟨b,rfl⟩
  | none => exact (ne (congrArg Stock.right ((tie s).mp a))).elim

/-- If the first two samples are independent, a third at the same
spacing MUST be the complement of the first, throughout the orbit. -/
theorem third {k : Nat} (hk : k ≤ width s) (ind : Independent k s) (i : Nat) :
    let x := advance i s
    ∃ b, pick x = some b ∧ pick (advance k (advance k x)) = some (!b) := by
  obtain ⟨a,w⟩ := active s ne i
  obtain ⟨b,u⟩ := choose _ a
  refine ⟨b,u,?_⟩
  rw [← append,(independentIff s ne hk).mp ind,← w,opposite _ a,(exchange _).1,u]
  rfl

/-- Counting on a complete orbit is forced on *every* additive,
shift-invariant evaluation supported on that orbit. No initial law
on phases is an argument. -/
theorem forced {Y : Type v} [Zero Y] [Add Y] {L : (Stock → Nat) → Y}
    (law : Stationary tick s L) (d : Scale) {k : Nat} (hk : k ≤ width s) (z : Int) :
    copies (width s+width s) (L (fun x => if event d k z x then 1 else 0)) =
      copies (total (width s) k (fun i j => decide (outcome i j = z))) (L (fun _ => 1)) := by
  rw [ActionFrequency.stationary tick (event d k z) s (cycle s ne) law,
      count (test d k z) s ne hk]

/-- Each trial settles two contacts, taking 2k ticks. Advance the
reservoir during the slack time, restoring only the contact plan.
For k ≤ h the next start is one tick later modulo the actual period. -/
def stride (h k rest : Nat) (x : Stock) :=
  advance (h+h-(k+k)+rest) (advance k (advance k x))

theorem serial {k : Nat} (hk : k ≤ width s) (rest : Nat) :
    stride (width s) k rest s = advance rest s := by
  unfold stride
  rw [← append,← append,← Nat.add_assoc,show k+k+(width s+width s-(k+k)+rest) =
        width s+width s+rest by omega,append,cycle s ne]

theorem serialTrace {k : Nat} (hk : k ≤ width s) (i : Nat) :
    Nat.repeat (stride (width s) k 1) i s = advance i s := by
  induction i with
  | zero => rfl
  | succ i ih =>
    obtain ⟨e,w⟩ := active s ne i
    rw [Nat.repeat,ih]
    exact (congrArg (fun h => stride h k 1 (advance i s)) w.symm).trans
      (serial _ e (by rwa [w]) 1)

theorem serialCount {k : Nat} (hk : k ≤ width s) (E : Stock → Bool) (n : Nat) :
    hits (stride (width s) k 1) E s n = hits tick E s n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [ActionFrequency.append _ _ _ n 1,ActionFrequency.append tick E _ n 1,ih,
        serialTrace s ne hk]
    rfl

theorem locked {k : Nat} (hk : k ≤ width s) (E : Stock → Bool) (n : Nat) :
    hits (stride (width s) k 0) E s n = weight n (E s) := by
  have r : stride (width s) k 0 s = s := serial s ne hk 0
  induction n with
  | zero => simp [hits,weight]
  | succ n ih =>
    rw [hits,r,ih]
    cases e : E s <;> simp [weight,Nat.add_comm]

end UHM.BranchSampling
