import ActicaAutonomyDock
import ActicaNecessityRelay
set_option autoImplicit false

namespace UHM.Autonomy
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open ReceiverFactors
variable {X I Y : Type} (S : System X Unit (Bool × I) Y) (o : X)

/-- Both groups really change. An invisible group would give a
spurious example of isolation. -/
def Active := ∀ i, orbit S o i 1 ≠ orbit S o i 0

/-- No recurrence hypothesis. Recovery itself supplies two positive
return times and a common cycle, unless the left group is inert. -/
theorem recurrent (live : Active S o) (h : Dock S o 1) :
    ∃ r, Loop S o r := by
  obtain ⟨t,l,k⟩ := h
  have p : 0 < t := Nat.pos_of_ne_zero fun z => live false (by rw [z] at l; exact l)
  exact ⟨(1+t)*t,Nat.mul_pos (by omega) p,again S o l t,
    by rw [Nat.mul_comm]; exact again S o k (1+t)⟩

theorem finite {r : Nat} (h : Loop S o r) : Necessity.Size S o r := by
  refine ⟨(List.range r).map (fun i => atWord S o (pulses i)),by simp,fun p => ?_⟩
  refine List.mem_map.mpr ⟨p.length % r,List.mem_range.mpr (Nat.mod_lt _ h.1),?_⟩
  apply (joint S o _ _).mpr
  intro i
  have k : Returns S o i r := by cases i; exact h.2.1; exact h.2.2
  exact ((period S o k).reduce p.length).trans (congrArg (key S o i) (unary p).symm)

/-- One uniform time window then suffices for every loading delay. -/
theorem emergence [DecidableEq Y] {j : Bool → I} (det : Detects S o j) (live : Active S o)
    {d u v : Nat} (l : contact S o j d u = true) (k : contact S o j (d+1) v = true) :
    Local S o ∧ ∃ r, Loop S o r ∧ Necessity.Size S o r ∧ ∀ e, contact S o j e r = true := by
  have ready (x t) (h : contact S o j x t = true) : Dock S o x := by
    obtain ⟨w,_,p,q⟩ := (timed S o det x t).mp h
    exact ⟨w,p,q⟩
  have one := consecutive S o (ready _ _ l) (ready _ _ k)
  obtain ⟨r,loop⟩ := recurrent S o live one
  exact ⟨separate S o one,r,loop,finite S o loop,
    fun e => (within S o det loop (Nat.le_refl _) e).mpr ((all S o).mpr one e)⟩

/-- The delay set is closed under the Euclidean combination even on
an infinite hidden carrier. -/
theorem divisor {d e : Nat} (p : Dock S o d) (q : Dock S o e) :
    Dock S o (Nat.gcd d e) := by
  have k := (delayPeriod S o p).gcd (delayPeriod S o q) 0
  rw [Nat.zero_add] at k
  rw [k]
  exact ⟨0,rfl,rfl⟩

private theorem first [DecidableEq Y] {j : Bool → I} {r : Nat} (det : Detects S o j)
    (loop : Loop S o r) (n : Nat) :
    (∀ d, 0 < d → d ≤ n → ¬ Dock S o d) ∨
    ∃ d, 0 < d ∧ Dock S o d ∧ ∀ e, 0 < e → e < d → ¬ Dock S o e := by
  induction n with
  | zero => exact .inl (fun _ p b => False.elim (Nat.not_lt_of_ge b p))
  | succ n ih =>
    rcases ih with h|k
    · have test := within S o det loop (Nat.le_refl _) (n+1)
      cases z : contact S o j (n+1) r with
      | false =>
        left
        intro d p le
        rcases Nat.eq_or_lt_of_le le with rfl|lt
        · exact fun k => Bool.false_ne_true (z.symm.trans (test.mpr k))
        exact h d p (Nat.le_of_lt_succ lt)
      | true => exact .inr ⟨_,Nat.succ_pos _,test.mp z,fun e a l => h e a (Nat.le_of_lt_succ l)⟩
    exact .inr k

/-- All delays are decided by one modulus found from the runs.
No clock coordinates or least joint period supplied. -/
theorem spectrum [DecidableEq Y] {j : Bool → I} {r : Nat}
    (det : Detects S o j) (loop : Loop S o r) :
    ∃ g, 0 < g ∧ g ∣ r ∧ (∀ d, Dock S o d ↔ g ∣ d) ∧ (Local S o ↔ g = 1) := by
  have h : Dock S o r := ⟨0,loop.2.1,rfl⟩
  rcases first S o det loop r with bad|⟨g,p,k,minimal⟩
  · exact False.elim (bad r loop.1 (Nat.le_refl _) h)
  have exactSet (d) : Dock S o d ↔ g ∣ d := by
    constructor
    · intro success
      apply Nat.dvd_of_mod_eq_zero
      apply Nat.eq_zero_of_not_pos
      intro pos
      exact minimal _ pos (Nat.mod_lt _ p) (((delayPeriod S o k).reduce d).symm ▸ success)
    rintro ⟨m,rfl⟩
    exact repeatDock S o k m
  refine ⟨g,p,(exactSet _).mp h,exactSet,?_⟩
  refine ⟨fun ctrl => Nat.eq_one_of_dvd_one ((exactSet 1).mp
    ((origin S o).mpr ⟨ctrl,r,loop.1,loop.2.1⟩)),fun e => separate S o ?_⟩
  exact e ▸ k

end UHM.Autonomy
