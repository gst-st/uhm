import ActicaContactRewire
set_option autoImplicit false

/-! A source composed of three pairs. The signal x occurs once at the
input to start. Neither it nor a loop counter is an input to round.
The two tests are fixed taps on one route, before and after the drive. -/
namespace UHM.ContactTrace
open ContactTransport

variable {X : Type}
structure Device (X : Type) where
  drive : X × X
  head : X × X
  trace : X × X

structure Pause where
  drive : Nat
  head : Nat
  trace : Nat

variable (L : X → X → X) (lamp : X → Bool) (a : X)

def start (b x : X) (s : Device X) : Device X :=
  ⟨imprint L s.drive a b,imprint L s.head a a,imprint L s.trace a x⟩

def idle (s : Device X) (d : Pause) : Device X :=
  ⟨wait L s.drive d.drive,wait L s.head d.head,wait L s.trace d.trace⟩

def ports (s : Device X) (z : X) :=
  let y := effect L s.head z
  (lamp y,lamp (effect L s.drive y))

def hit (s : Device X) :=
  let r := ports L lamp s (effect L s.trace a)
  r.1 || r.2

def round (s : Device X) (d : Pause) : Device X :=
  let u := idle L s d
  if hit L lamp a u then u else {u with head := feedback L u.drive u.head}

def run (s : Device X) (ds : List Pause) := ds.foldl (round L lamp a) s

/-- The old trace is overwritten by a fresh pair of contacts, while
the orientation and the head remain untouched. No further search. -/
def test (s : Device X) (y : X) :=
  let r := imprint L s.trace a y
  ports L lamp s (effect L r a)

variable {L a}
structure Frame (L : X → X → X) (P Q E : X → X) (s : Device X) : Prop where
  drive : effect L s.drive = P
  head : effect L s.head = Q
  trace : effect L s.trace = E
  aligned : Aligned L P s.head

def taps (P Q : X → X) (z : X) := (lamp (Q z),lamp (P (Q z)))

def fires (P Q E : X → X) (a : X) := lamp (Q (E a)) || lamp (P (Q (E a)))

variable {P Q E : X → X} {s : Device X}

theorem Frame.signal (h : Frame L P Q E s) :
    hit L lamp a s = fires lamp P Q E a := by
  simp only [hit,ports,h.drive,h.head,h.trace,fires]

variable (law : Law L)
include law

theorem beginAt (a b x : X) (ha : ∀ z, L a (L a z) = z) (hb : ∀ z, L b (L b z) = z)
    (s : Device X) :
    Frame L (L b ∘ L a) id (L x ∘ L a) (start L a b x s) := by
  obtain ⟨r,t⟩ := ready law a b ha hb s.head
  exact ⟨(formed law.consistency s.drive a b 0).2,t,
    (formed law.consistency s.trace a x 0).2,r⟩

theorem Frame.durable (h : Frame L P Q E s) (d : Pause) :
    Frame L P Q E (idle L s d) := by
  have onto : Function.Surjective P := by
    rw [← h.drive]
    exact Function.Surjective.comp (law.onto s.drive.2) (law.onto s.drive.1)
  exact ⟨(stable law.consistency _ d.drive).trans h.drive,
    (stable law.consistency _ d.head).trans h.head,
    (stable law.consistency _ d.trace).trans h.trace,
    h.aligned.waits law onto d.head⟩

theorem Frame.transfer (h : Frame L P Q E s) (y : X) :
    test L lamp a s y = taps lamp P Q (L y (L a a)) := by
  have recoded : effect L (imprint L s.trace a y) = L y ∘ L a :=
    (formed law.consistency s.trace a y 0).2
  simp only [test,ports,recoded,h.drive,h.head,taps,Function.comp_apply]

theorem Frame.step (h : Frame L P Q E s) (d : Pause) :
    Frame L P (if fires lamp P Q E a then Q else P ∘ P ∘ Q) E
      (round L lamp a s d) := by
  have k := h.durable law d
  unfold round
  dsimp only
  rw [k.signal lamp]
  split
  · exact k
  · have onto : Function.Surjective P := by
      rw [← h.drive]
      exact Function.Surjective.comp (law.onto s.drive.2) (law.onto s.drive.1)
    obtain ⟨aligned,next⟩ := k.aligned.advances law _ k.drive onto
    rw [k.head] at next
    exact ⟨k.drive,funext next,k.trace,aligned⟩

/-- Success closes only the routing path. All three pairs can continue
moving independently. -/
theorem Frame.retains (h : Frame L P Q E s) (ok : fires lamp P Q E a = true)
    (ds : List Pause) : Frame L P Q E (run L lamp a s ds) := by
  induction ds generalizing s with
  | nil => exact h
  | cons d ds ih =>
    have k := h.step (a := a) lamp law d
    rw [ite_eq_left ok] at k
    exact ih k

end UHM.ContactTrace
