import ActicaPriorityChoice
import ActicaPrincipleContact
set_option autoImplicit false

namespace UHM.Aim
open LearningLoop Recontact InternalValue

/-- Counts are for analysis. The physical state contains no horizon. -/
def tally (w : Nat → Bool) (a : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => tally w a n + (if w (a+n+2) then 1 else 0)

def total (g : Nat → Nat) (w : Nat → Bool) : Nat → Nat
  | 0 => 0
  | m+1 => total g w m + tally w (g m) (m-g m)

def First (g : Nat → Nat) (w : Nat → Bool) (m : Nat) :=
  m < total g w m ∧ ∀ k < m, total g w k ≤ k

/-- The original connection transmits when the trace receiver moves.
Equality conducts. The refusal line alone switches to the peer. -/
def localPort (m x : Nat) := !(refused m x)

theorem conducts (m x : Nat) : localPort m x = true ↔ x ≤ m := by
  simp only [localPort,Bool.not_eq_true',Bool.eq_false_iff,Ne,bit,Nat.not_lt]

theorem reroutes (m x : Nat) : localPort m x = false ↔ m < x := by
  simp only [localPort,Bool.not_eq_false',bit]

/-- A fresh probe is excited by the main port and missed by the peer.
w supplies the physically connected thresholds. -/
def missed (w : Nat → Bool) (b p : Nat) :=
  let t := hit p p
  w t && refused p t && !(refused b t)

theorem logged (w : Nat → Bool) (b p : Nat) :
    missed w b p = true ↔ w (p+1) = true ∧ p < b := by
  have eq : hit p p = p+1 := ite_eq_left (Nat.le_refl _)
  simp only [missed,eq,Bool.and_eq_true,Bool.not_eq_true',Bool.eq_false_iff,Ne,
    bit,Nat.lt_succ_self,and_true,Nat.not_lt]
  rfl

/-- A receiver just beyond what the peer can move is the least
target distinguishing the two outputs, whenever any such target exists. -/
theorem least (b p : Nat) :
    (∃ t, hit b t ≠ t ∧ hit p t = t) ↔
      (hit b (hit p p) ≠ hit p p ∧ hit p (hit p p) = hit p p ∧
       ∀ t, hit b t ≠ t → hit p t = t → hit p p ≤ t) := by
  rw [show hit p p = p+1 from ite_eq_left (Nat.le_refl _)]
  constructor
  · rintro ⟨t,yes,no⟩
    have bound (u : Nat) (stays : hit p u = u) : p+1 ≤ u :=
      Nat.lt_of_not_ge (fun le => (response _ _).mpr le stays)
    exact ⟨(response _ _).mpr (Nat.le_trans (bound t no) ((response _ _).mp yes)),
      ite_eq_right (Nat.not_succ_le_self _),fun u _ => bound u⟩
  exact fun h => ⟨_,h.1,h.2.1⟩

end UHM.Aim
