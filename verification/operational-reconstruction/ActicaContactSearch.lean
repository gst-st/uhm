import ActicaContactLoop
set_option autoImplicit false

/-! Exact reach and transfer. The natural numbers index the proof and
the external cost ledger. No index is read by the device. -/
namespace UHM.ContactTrace
open ContactTransport

variable {X : Type} {L : X → X → X} {P Q E : X → X}
variable (lamp : X → Bool) {a : X} {s : Device X}

def Covers (P : X → X) (z : X) (n : Nat) :=
  ∃ j, j < 2*(n+1) ∧ lamp (Nat.repeat P j z) = true

private theorem jump (P : X → X) (z : X) (j : Nat) :
    Nat.repeat P (j+2) z = Nat.repeat P j (P (P z)) := by
  induction j with
  | zero => rfl
  | succ j ih => exact congrArg P ih

private theorem first (P : X → X) (z : X) :
    Covers lamp P z 0 ↔ (lamp z || lamp (P z)) = true := by
  rw [Bool.or_eq_true]
  constructor
  · rintro ⟨j,l,h⟩
    rcases (show j = 0 ∨ j = 1 from by omega) with rfl|rfl
    · exact .inl h
    · exact .inr h
  · rintro (h|h)
    · exact ⟨0,by decide,h⟩
    · exact ⟨1,by decide,h⟩

private theorem more (P : X → X) (z : X) (n : Nat) :
    Covers lamp P z (n+1) ↔
    (lamp z || lamp (P z)) = true ∨ Covers lamp P (P (P z)) n := by
  rw [← first]
  constructor
  · rintro ⟨j,l,h⟩
    by_cases small : j < 2
    · exact .inl ⟨j,small,h⟩
    · obtain ⟨i,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_gt small)
      rw [Nat.add_comm 2 i,jump] at h
      exact .inr ⟨i,by omega,h⟩
  · rintro (⟨j,l,h⟩|⟨j,l,h⟩)
    · exact ⟨j,by omega,h⟩
    · exact ⟨j+2,by omega,by rw [jump]; exact h⟩

variable (law : Law L)
include law

/-- Exact success of a physical run, with any independent renewal counts.
The final inspection after the last update is included. -/
theorem Frame.coverage (h : Frame L P Q E s) (ds : List Pause) :
    hit L lamp a (run L lamp a s ds) = true ↔
      Covers lamp P (Q (E a)) ds.length := by
  induction ds generalizing Q s with
  | nil =>
    change hit L lamp a s = true ↔ Covers lamp P (Q (E a)) 0
    rw [h.signal lamp,first]
    rfl
  | cons d ds ih =>
    rw [List.length_cons,more]
    change hit L lamp a (run L lamp a (round L lamp a s d) ds) = true ↔
      fires lamp P Q E a = true ∨ _
    by_cases ok : fires lamp P Q E a = true
    · exact ⟨fun _ => .inl ok,fun _ => ((h.retains lamp law ok (d::ds)).signal lamp).trans ok⟩
    · have step := h.step (a := a) lamp law d
      rw [ite_eq_right ok] at step
      rw [or_iff_right ok]
      exact ih step

/-- During refusals the entire head, including its answers on probes
never sent in training, advances by exactly two powers per round. -/
theorem Frame.advance (h : Frame L P Q E s) (ds : List Pause)
    (miss : ∀ j, j < 2*ds.length → lamp (Nat.repeat P j (Q (E a))) = false) :
    Frame L P (Nat.repeat P (2*ds.length) ∘ Q) E (run L lamp a s ds) := by
  induction ds generalizing Q s with
  | nil => exact h
  | cons d ds ih =>
    rw [List.length_cons] at *
    have ok : ¬ fires lamp P Q E a = true := by
      have v : lamp (Q (E a)) = false := miss 0 (by omega)
      have w : lamp (P (Q (E a))) = false := miss 1 (by omega)
      simp [fires,v,w]
    have step := h.step (a := a) lamp law d
    rw [ite_eq_right ok] at step
    have e : Nat.repeat P (2*(ds.length+1)) ∘ Q =
        Nat.repeat P (2*ds.length) ∘ (P ∘ P ∘ Q) := by
      funext t
      rw [Nat.mul_succ]
      exact jump P (Q t) (2*ds.length)
    rw [e]
    refine ih step ?_
    intro j hj
    have := miss (j+2) (by omega)
    rw [jump] at this
    exact this

/-- The first successful pair of positions becomes a permanent test
under this input. Remove the original trace and challenge it once. -/
theorem Frame.learned (h : Frame L P id E s) (ds later : List Pause)
    (miss : ∀ j, j < 2*ds.length → lamp (Nat.repeat P j (E a)) = false)
    (ok : Covers lamp P (E a) ds.length) (y : X) :
    test L lamp a (run L lamp a s (ds ++ later)) y =
      taps lamp P (Nat.repeat P (2*ds.length)) (L y (L a a)) := by
  have shape := h.advance (a := a) lamp law ds miss
  have yes := (h.coverage (a := a) lamp law ds).mpr ok
  rw [shape.signal lamp] at yes
  have held := shape.retains lamp law yes later
  unfold run
  rw [List.foldl_append]
  exact held.transfer lamp law y

theorem reaches (a b x : X) (ha : ∀ z, L a (L a z) = z) (hb : ∀ z, L b (L b z) = z)
    (s : Device X) (ds : List Pause) :
    hit L lamp a (run L lamp a (start L a b x s) ds) = true ↔
    Covers lamp (L b ∘ L a) (L x (L a a)) ds.length :=
  (beginAt law a b x ha hb s).coverage lamp law ds

end UHM.ContactTrace
