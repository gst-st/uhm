import ActicaInheritance
import InquiryReserve
set_option autoImplicit false

/-! Count occupied places, independently of how payloads are copied.
The Reserve projection forgets the payload, including all mutations.
One simultaneous carrier needs one place. There is no fuel tariff. -/
namespace UHM.Source.Feedback.Capacity
open OperationalNetwork.Inquiry Reserve
open Pool Transmission

/-- Sharp occupancy bound at one census. This is not a sufficiency
claim for producing arbitrary payloads or for earlier deadlines. -/
theorem housing (x : State) (p budget : Nat) :
    (∃ es y, Reserve.run x es = some y ∧ inflow es ≤ budget ∧ p ≤ live y) ↔
    p ≤ x.blanks + live x + budget := by
  constructor
  · rintro ⟨es,y,ok,le,room⟩
    have h := conservation ok
    omega
  intro h
  obtain ⟨a,b⟩ := fill (x.blanks+budget) x.copies
  refine ⟨Event.supply budget :: List.replicate (x.blanks+budget) .copy,⟨0,x.copies+(x.blanks+budget)⟩,?_,?_,?_⟩
  · exact b
  · change inflow ([Event.supply budget] ++ List.replicate (x.blanks+budget) .copy) ≤ budget
    rw [inflow_append,a]
    simp [inflow]
  simp only [live] at h ⊢
  omega

/-- Time can be reindexed freely. The physical run may recycle and
provision at any instants, but must fit every reported census. -/
def Houses (x : State) (events : Nat → Event) (clock p : Nat → Nat) :=
  ∀ t, ∃ y, Reserve.run x (trace events (clock t)) = some y ∧ p t ≤ live y

theorem required {x : State} {f : Nat → Event} {clock p : Nat → Nat}
    (ok : Houses x f clock p) (t : Nat) :
    p t ≤ x.blanks + live x + inflow (trace f (clock t)) := by
  obtain ⟨y,h,fits⟩ := ok t
  have := conservation h
  omega

theorem growth {e : Trial} (win : e.Advantage) {x : State} {f : Nat → Event}
    {clock : Nat → Nat} (ok : Houses x f clock e.size) (k : Nat) :
    ∃ t, ∀ n ≥ t, k < inflow (trace f (clock n)) := by
  obtain ⟨t,h⟩ := win (x.blanks + live x + k)
  refine ⟨t,fun n le => ?_⟩
  have pos : 0 < e.control n := by
    rw [(e.paired n).1]
    exact Brood.Stream.positive _ _ _ (e.open_room win)
  have hi := Nat.lt_of_le_of_lt (Nat.le_mul_of_pos_right _ pos) (h n le)
  have := required ok n
  omega

def mass (xs : List Rule) (s t : Nat) := Pool.total (Pool.closed xs s t) (fun _ => 1)

private theorem each (w : World) (s t : Nat) (r : Rule) (b : Bool) :
    Pool.total (w t) (fun _ => 1) ≤ Pool.rate w s r b t := by
  unfold Pool.rate Pool.total
  induction w t with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    simp only [List.map_cons,List.sum_cons]
    apply Nat.add_le_add _ ih
    apply Nat.mul_le_mul_left
    by_cases h : Apart r s b t
    · rw [split_birth _ _ _ _ _ h];decide
    rw [fused_birth _ _ _ _ _ h]
    exact Nat.le_add_right _ _

/-- In the fully mixed construction each whole ordered encounter gives
at least one child, even if *all* distinctions have been erased. -/
theorem square (xs : List Rule) (s t : Nat) :
    mass xs s t * mass xs s t ≤ mass xs s (t+1) := by
  let w := Pool.closed xs s
  have one (r : Rule) (b : Bool) :
      mass xs s t * generation xs s t r b ≤ generation xs s (t+1) r b := by
    rw [ancestry,ancestry]
    change _ ≤ copies w s r b t * Pool.rate w s r b (0+t)
    rw [Nat.zero_add,Nat.mul_comm (mass xs s t)]
    exact Nat.mul_le_mul_left _ (each _ _ _ _ _)
  have sub (ys : List Rule) :
      mass xs s t * Pool.total (partners ys (generation xs s t)) (fun _ => 1) ≤
      Pool.total (partners ys (generation xs s (t+1))) (fun _ => 1) := by
    induction ys with
    | nil => simp [Pool.total,partners]
    | cons r rs ih =>
      change mass xs s t * ((_ + _) * 1 + _) ≤ (_ + _) * 1 + _
      rw [Nat.mul_one,Nat.mul_one,Nat.mul_add,Nat.mul_add]
      exact Nat.add_le_add (Nat.add_le_add (one r false) (one r true)) ih
  exact sub xs

theorem floor (xs : List Rule) (h : xs ≠ []) (s t : Nat) :
    2^(2^t) ≤ mass xs s t := by
  induction t with
  | zero =>
    cases xs with
    | nil => contradiction
    | cons x xs =>
      change 2^(2^0) ≤ (1+1)*1 + _
      exact Nat.le_add_right _ _
  | succ t ih =>
    rw [Nat.pow_succ 2 t,Nat.mul_two,Nat.pow_add]
    exact Nat.le_trans (Nat.mul_le_mul ih ih) (square xs s t)

theorem pool_cost {xs : List Rule} (livePool : xs ≠ []) {s : Nat}
    {x : State} {f : Nat → Event} {clock : Nat → Nat}
    (ok : Houses x f clock (mass xs s)) (t : Nat) :
    2^(2^t) ≤ x.blanks + live x + inflow (trace f (clock t)) :=
  Nat.le_trans (floor xs livePool s t) (required ok t)

end UHM.Source.Feedback.Capacity
