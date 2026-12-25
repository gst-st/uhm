import ActicaYardstickLoop
import ActicaMotiveTransfer
set_option autoImplicit false

/-! The preimage is a consequence of a physical update. None of
the controller's transitions computes a modular inverse or an order. -/
namespace UHM.Yardstick
open OwnGoal IndividuationBus
open InternalValue (More)

theorem addition (m : Nat) (emit : Nat → Nat) (line : List Nat) (child z : Nat) :
    pulse (cell m emit (child::line)) z =
      pulse ⟨m,emit child⟩ (pulse (cell m emit line) z) := by
  simp only [pulse,response,hear,cell,List.map_cons,List.sum_cons,Nat.mul_one,
    Nat.mod_add_mod,Nat.add_assoc,Nat.add_comm (emit child)]

theorem unchanged (m x : Nat) (hx : x < m) (emit : Nat → Nat) (line : List Nat)
    (child : Nat) (connect : Bool) :
    back (cell m emit (join connect child line)) x = back (cell m emit line) x ↔
      connect = false ∨ m ∣ emit child := by
  cases connect
  · exact iff_of_true rfl (.inl rfl)
  let a := cell m emit line
  have ok : pulse a (back a x) = x :=
    (inverse _ _ _ hx (below a x (Nat.zero_lt_of_lt hx))).mpr rfl
  rw [eq_comm,← preimage (cell m emit (join true child line)) x _ hx (below a x (Nat.zero_lt_of_lt hx)),writes]
  change pulse (cell m emit (child::line)) (back a x) = x ↔ _
  rw [addition,ok,pulse,inverse ⟨m,emit child⟩ x x hx hx,eq_comm,fixed _ _ hx]
  simp

theorem changeAt (m x : Nat) (hx : x < m) (emit : Nat → Nat) (line : List Nat)
    (child : Nat) (connect : Bool) :
    ready (cell m emit (join connect child line)) x (back (cell m emit line) x) ↔
      connect = false ∨ m ∣ emit child := by
  rw [preimage (cell m emit (join connect child line)) x _ hx (below (cell m emit line) x (Nat.zero_lt_of_lt hx)),eq_comm,
    unchanged _ _ hx]

theorem best (a : Cell) (x z : Nat) (hx : x < a.period) (hz : z < a.period) :
    More (budgets a x (back a x)) (budgets a x z) ↔ z ≠ back a x := by
  have top (n : Nat) : budgets a x (back a x) n :=
    ⟨0,Nat.zero_le _,(preimage a x _ hx (below a _ (Nat.zero_lt_of_lt hx))).mpr rfl⟩
  constructor
  · rintro ⟨_,n,_,no⟩ rfl
    exact no (top n)
  intro miss
  refine ⟨fun n _ => top n,0,top 0,fun h => miss ?_⟩
  exact (preimage a x z hx hz).mp ((zero (pulse a) (ready a x) z).mp h)

def Reversal (a b : Cell) (x u v : Nat) :=
  More (budgets a x u) (budgets a x v) ∧ More (budgets b x v) (budgets b x u)

/-- Complete test with both offers held fixed. The witnesses are
derived phases. Neither an external target nor a preferred phase was
supplied at run time. -/
theorem pivot (m x : Nat) (hx : x < m) (emit : Nat → Nat) (line : List Nat)
    (child : Nat) (connect : Bool) :
    let a := cell m emit line
    let b := cell m emit (join connect child line)
    Reversal a b x (back a x) (back b x) ↔ connect = true ∧ ¬ m ∣ emit child := by
  dsimp only [Reversal]
  let a := cell m emit line
  let b := cell m emit (join connect child line)
  rw [best a x (back b x) hx (below b x (Nat.zero_lt_of_lt hx)),
      best b x (back a x) hx (below a x (Nat.zero_lt_of_lt hx))]
  have eq := unchanged m x hx emit line child connect
  constructor
  · intro h
    have no := mt eq.mpr h.1
    exact ⟨by cases connect <;> first | rfl | exact False.elim (no (.inl rfl)),fun d => no (.inr d)⟩
  rintro ⟨rfl,nd⟩
  have no := mt eq.mp (fun p => p.elim (by intro f; contradiction) nd)
  exact ⟨no,Ne.symm no⟩

/-- Transfer to the earlier operational question. Without production
pressure a choice of phase may be immaterial to the future reply. -/
theorem responseFlip (tests : List Motive.Event) (h : Motive.pressure tests)
    (a b : Cell) (x u v : Nat) :
    (More (Motive.possibleReply tests a x u) (Motive.possibleReply tests a x v) ∧
     More (Motive.possibleReply tests b x v) (Motive.possibleReply tests b x u)) ↔
      Reversal a b x u v := by
  simp only [Reversal,More,Motive.reduced tests h]

end UHM.Yardstick
