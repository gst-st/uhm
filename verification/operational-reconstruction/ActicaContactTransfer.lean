import ActicaContactSearch
set_option autoImplicit false

/-! Held-out challenges overwrite the incident trace. Equality of
signatures is a theorem about the two actual taps. The source has
no built-in comparison with the training label. -/
namespace UHM.ContactTrace
open ContactTransport

variable {X : Type} {L : X → X → X} {s : Device X} {P Q E : X → X}
variable (lamp : X → Bool) {a : X}

def Single : Prop := ∀ x y, lamp x = true → lamp y = true → x = y

theorem onePoint (single : Single lamp) (f : Function.Injective P)
    (g : Function.Injective Q) (u v : X) (seen : (lamp (Q u) || lamp (P (Q u))) = true) :
    taps lamp P Q u = taps lamp P Q v ↔ u = v := by
  constructor
  · intro eq
    unfold taps at eq
    have pair := Prod.mk.inj eq
    rw [Bool.or_eq_true] at seen
    rcases seen with h|h
    · exact g (single _ _ h (pair.1.symm.trans h))
    · exact g (f (single _ _ h (pair.2.symm.trans h)))
  · rintro rfl
    rfl

variable (law : Law L)
include law

theorem faithful (p : X × X) : Function.Injective (effect L p) :=
  (law.cancel p.2).comp (law.cancel p.1)

/-- The effective answer depends on private schedules only through
their length, even after overwriting the trace. -/
theorem Frame.synchronous (h : Frame L P Q E s) {t : Device X} (k : Frame L P Q E t)
    (ds es : List Pause) (len : ds.length = es.length) (y : X) :
    test L lamp a (run L lamp a s ds) y = test L lamp a (run L lamp a t es) y := by
  induction ds generalizing Q s t es with
  | nil =>
    cases es with
    | nil => exact (h.transfer lamp law y).trans (k.transfer lamp law y).symm
    | cons e es => exact False.elim (Nat.succ_ne_zero _ len.symm)
  | cons d ds ih =>
    cases es with
    | nil => exact False.elim (Nat.succ_ne_zero _ len)
    | cons e es =>
      exact ih (h.step (a := a) lamp law d) (k.step (a := a) lamp law e) es (Nat.succ.inj len)

theorem Frame.closed (h : Frame L P Q E s) (ds : List Pause) (a : X) :
    ∃ W, Frame L P W E (run L lamp a s ds) := by
  induction ds generalizing Q s with
  | nil => exact ⟨Q,h⟩
  | cons d ds ih => exact ih (h.step (a := a) lamp law d)

/-- The later count of rounds on the stored signal and all private
renewal counts are arbitrary. Only the head and drive are tested. -/
theorem Frame.readAfter (h : Frame L P Q E s) (yes : hit L lamp a s = true)
    (later : List Pause) (d : Pause) (y : X) :
    test L lamp a (idle L (run L lamp a s later) d) y =
      taps lamp P Q (L y (L a a)) :=
  ((h.retains lamp law ((h.signal lamp).symm.trans yes) later).durable law d).transfer lamp law y

theorem acquired (single : Single lamp) (a b x : X)
    (ha : ∀ z, L a (L a z) = z) (hb : ∀ z, L b (L b z) = z)
    (s : Device X) (ds : List Pause) (found : Covers lamp (L b ∘ L a) (L x (L a a)) ds.length)
    (later other : List Pause) (d e : Pause) (y : X) :
    let u := run L lamp a (start L a b x s) ds
    test L lamp a (idle L (run L lamp a u later) d) x =
      test L lamp a (idle L (run L lamp a u other) e) y ↔
      L x (L a a) = L y (L a a) := by
  have h := beginAt law a b x ha hb s
  obtain ⟨W,f⟩ := h.closed lamp law ds a
  have yes := (reaches lamp law a b x ha hb s ds).mpr found
  have inj : Function.Injective W := by rw [← f.head]; exact faithful law _
  dsimp only
  rw [f.readAfter lamp law yes later d x, f.readAfter lamp law yes other e y]
  exact onePoint lamp single ((law.cancel b).comp (law.cancel a)) inj _ _
    ((f.signal lamp).symm.trans yes)

/-- No number of certified renewals alone creates a different view.
Rewiring is necessary on previously unresolved probes. -/
theorem passive (s : Device X) (d : Pause) (x : X) :
    test L lamp a (idle L s d) x = test L lamp a s x := by
  have fresh (t : X × X) : effect L (imprint L t a x) = L x ∘ L a :=
    (formed law.consistency t a x 0).2
  simp only [test,ports,idle,fresh,stable law.consistency]

end UHM.ContactTrace
