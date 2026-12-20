import ActicaTransmissionThreshold
set_option autoImplicit false

/-! Each address reuses the partner's operation and the address itself
as the common signal. A whole adjacent pair can return internally.
There is no sensor reading a difference to choose the better output. -/
namespace UHM.Source.Feedback.Transmission
open Pool

def reciprocal (r : Rule) : Visit := ⟨r,⟨r,false⟩,⟨r,true⟩⟩
def relay (s : Nat) (f : Nat → Rule) : Trial :=
  ⟨s,fun t => [reciprocal (f t)]⟩

theorem returns_pair (i : Nat) (x : Pair) (h : band i x) :
    gain x = 1 ↔ x = fresh i := by
  constructor
  · intro ok
    rcases either_pair h with rfl|rfl|rfl
    · rfl
    · simp [gain] at ok
    · simp [gain] at ok
  rintro rfl
  exact initial_gain i

theorem sends (r : Rule) (i : Nat) :
    0 < sent i (reciprocal r) ↔ slot r i (i+1) = 0 := by
  simp only [sent,reciprocal,slot,gain,carry,stage,Bool.false_eq_true,ite_false,
    ite_true,fresh,r.law.sync i,r.law.sync (i+1)]
  by_cases a : r.act i (i+1) = i+1+1 <;>
    by_cases b : r.act (i+1) i = i+1 <;> simp [a,b,Ne.symm]

theorem recycled (r : Rule) (i : Nat) :
    fresh (i+1) ∈ litter i (fresh i) (reciprocal r) ↔ ¬ Together r.act i (i+1) := by
  have ok : band i (fresh i) := by simp [band,fresh]
  have h (l : Linkage) :
      fresh (i+1) = carry l i (fresh i) ↔ gain (carry l i (fresh i)) = 1 :=
    eq_comm.trans (returns_pair _ _ (forward l ok)).symm
  have l : ∀ a : Pair, gain a ≤ 1 := by intro a; unfold gain;split <;> decide
  have xs : litter i (fresh i) (reciprocal r) =
      [carry (reciprocal r).left i (fresh i),carry (reciprocal r).right i (fresh i)] := by
    simp [litter,fresh,diagonal]
  have a := l (carry (reciprocal r).left i (fresh i))
  have b := l (carry (reciprocal r).right i (fresh i))
  have zero : slot r i (i+1) = 0 ↔ ¬ Together r.act i (i+1) := by simp [slot,Together]
  rw [xs,← zero,← sends]
  simp only [List.mem_cons,List.not_mem_nil,or_false,h,sent]
  constructor
  · rintro (hit|hit) <;> omega
  intro pos
  by_cases e : gain (carry (reciprocal r).left i (fresh i)) = 1
  · exact Or.inl e
  exact Or.inr (by omega)

theorem relay_rates (s t : Nat) (f : Nat → Rule) :
    let e := relay s f
    let j := slot (f t) (s+t) (s+t+1)
    e.B t = 1 + j ∧ e.D t = 1 - j ∧ (0 < e.A t ↔ j = 0) := by
  simp only [Trial.B,Trial.D,Trial.A,Trial.rate,relay,rows,List.map_cons,List.map_nil,
    List.sum_cons,List.sum_nil,Nat.add_zero,sends]
  exact ⟨rfl,rfl,True.intro⟩

/-- This characterization concerns the two addressed returns. Access
to a new pair follows from the preceding products along a live line. -/
theorem relay_iff (s : Nat) (f : Nat → Rule) :
    (relay s f).Advantage ↔ ∀ t, fresh (s+t+1) ∈
      litter (s+t) (fresh (s+t)) (reciprocal (f t)) := by
  have test (t : Nat) : fresh (s+t+1) ∈ litter (s+t) (fresh (s+t)) (reciprocal (f t)) ↔
      slot (f t) (s+t) (s+t+1) = 0 := by
    rw [recycled];simp [slot,Together]
  constructor
  · intro win t
    exact (test t).mpr ((relay_rates s t f).2.2.mp ((relay s f).inheritance win t))
  intro returns
  have law (t : Nat) := (test t).mp (returns t)
  apply (relay s f).grows 1
  · intro t; rw [(relay_rates s t f).1,law t]; decide
  · intro t; rw [(relay_rates s t f).1,law t]
    exact (relay_rates s t f).2.2.mpr (law t)
  intro t
  rw [(relay_rates s t f).1,(relay_rates s t f).2.1,law t]
  decide

/-- A valid single corridor is recovered from local production, even
if no identification of future partners is available. -/
theorem self_supply (s : Nat) (f : Nat → Rule) (win : (relay s f).Advantage) (t : Nat) :
    fresh (s+t) ∈ (relay s f).cohort t := by
  induction t with
  | zero => simp [Trial.cohort,population,relay]
  | succ t ih =>
    apply List.mem_flatMap.mpr
    exact ⟨_,ih,List.mem_flatMap.mpr ⟨reciprocal (f t),by simp [relay],
      (relay_iff s f).mp win t⟩⟩

end UHM.Source.Feedback.Transmission
