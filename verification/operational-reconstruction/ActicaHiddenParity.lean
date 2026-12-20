import ActicaCorrelationLaw
set_option autoImplicit false

/-! No fixed order of simultaneous marginals suffices for the future
of this family. The comparison uses the same total and the same dynamics.
Omit any one variable and the two preparations agree pointwise. -/
namespace UHM.HiddenParity
open OrientationBias CorrelationAge CorrelationRing CorrelationLaw

/-- Double the marked sector to match the stationary weight one per state. -/
def memory (n : Nat) (x : Site) := 2 * aged ring (start 1 1) n x

private theorem unitWeight (l : List Bool) : weight 1 1 l = 1 := by
  induction l with
  | nil => rfl
  | cons b l ih => simp [weight,ih]

/-- At the midpoint the full hidden record predicts the next return.
The equilibrium comparison assigns weight one to each response. -/
theorem predicts (x : Site) :
    memory (width x) x = if mark (Nat.repeat tick (width x) x) then 2 else 0 := by
  have h := cancel ring (width x) (Nat.repeat tick (width x) x)
  change Nat.repeat ring.back (width x)
    (Nat.repeat tick (width x) (Nat.repeat tick (width x) x)) = _ at h
  rw [← join,echo] at h
  simp only [memory,aged,Function.comp_def,h,start,restrict,ambient,unitWeight]
  split <;> rfl

theorem paired (l : List Bool) :
    mark (Nat.repeat tick l.length (false,l)) ≠ mark (Nat.repeat tick l.length (true,l)) := by
  rw [lap,lap]
  cases parity l <;> simp [CorrelationLaw.mark]

theorem omitSpin (l : List Bool) :
    memory l.length (false,l) + memory l.length (true,l) = 1 + 1 := by
  unfold memory
  have h := unchanged 1 1 false _ l (Nat.le_refl _)
  rw [Bool.not_false] at h
  rw [← Nat.mul_add,h,unitWeight]

private theorem flip (u v : List Bool) :
    parity (u ++ true::v) = !parity (u ++ false::v) := by
  induction u with
  | nil => simp [parity]
  | cons c u ih =>
    rw [List.cons_append,List.cons_append,parity,parity,ih]
    cases c <;> simp

/-- u and v fix ALL the other sites on either side of the omitted bit.
The spin may itself be observed. -/
theorem omitCell (s : Bool) (u v : List Bool) :
    let n := u.length + (v.length + 1)
    memory n (s,u ++ false::v) + memory n (s,u ++ true::v) = 1 + 1 := by
  have atLap (c : Bool) :
      memory (u.length + (v.length+1)) (s,u ++ c::v) =
      if !(s ^^ parity (u ++ c::v)) then 2 else 0 := by
    have h := predicts (s,u ++ c::v)
    change memory (u ++ c::v).length _ =
        if mark (Nat.repeat tick (u ++ c::v).length _) then 2 else 0 at h
    rw [lap,List.length_append,List.length_cons] at h
    exact h
  dsimp only
  rw [atLap,atLap,flip]
  cases s <;> cases parity (u ++ false::v) <;> rfl

/-- The return can be recovered perfectly from the whole relation,
even with zero time orientation in BOTH preparations. -/
theorem neutral (n : Nat) :
    surplus (sites n) ring.turn (memory n) = 0 ∧
    surplus (sites n) ring.turn (ambient 1 1) = 0 := by
  have z := (surplusZero (catalogue n).2.2 ring.invol _).mp (blindLap 1 1 n)
  rw [surplusZero (catalogue n).2.2 ring.invol,surplusZero (catalogue n).2.2 ring.invol]
  exact ⟨fun x h => congrArg (2 * ·) (z x h), fun x _ => (invariant 1 1 x).2⟩

end UHM.HiddenParity
