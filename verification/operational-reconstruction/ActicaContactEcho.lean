import ActicaContactDecoder
set_option autoImplicit false

/-! A retained contact serves first as a stimulus, then as a preparation
or as a comparator. There is no equality test on the carrier type. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport
variable {X : Type}

abbrev Path (X : Type) := List (X × X)

structure Bench (L : X → X → X) (lamp : X → Bool) (a : X) : Prop where
  law : Law L
  mirror : ∀ x, Mirror L x
  single : Single lamp
  on : lamp a = true

variable (L : X → X → X) (lamp : X → Bool) (a : X)

def capture (spare : X × X) (x : X) := imprint L spare a x

-- (a,a) stands for arbitrary supplied scratch content. The two
-- writes erase it. Reversed pairs are constructible by 'wired'.
def bank (xs : List X) :=
  let pairs := xs.map (capture L a (a,a))
  pairs ++ pairs.map Prod.swap

def play : Path X → X → X
  | [], z => z
  | p::ps, z => effect L p (play ps z)

/-- Inverse wiring using the two actual emissions in reverse arrival order. -/
def undo (p : X × X) := imprint L (a,a) (renew L p).2 p.2

def back : Path X → X → X
  | [], z => z
  | p::ps, z => back ps (effect L (undo L a p) z)

def point (w : Path X) := play L w a
def echo (w v : Path X) := lamp (back L a w (point L a v))

variable {L lamp a} (h : Bench L lamp a)
include h

theorem wired (p : X × X) : undo L a p = p.swap :=
  Reversible.write (p := p) ⟨h.mirror _,h.mirror _⟩ _

theorem firstRead (s : X × X) (x z : X) (n : Nat) :
    effect L (wait L (capture L a s x) n) z = L x (L a z) :=
  congrFun (formed h.law.consistency s a x n).2 z

/-- To hold a path through unrelated delays it suffices to hold the
actions of its components. Occurrences may use different copies. -/
theorem renewPath (w : List ((X × X) × Nat)) (z : X) :
    play L (w.map fun p => wait L p.1 p.2) z = play L (w.map Prod.fst) z := by
  induction w with
  | nil => rfl
  | cons p ps ih => rw [List.map_cons,List.map_cons,play,play,stable h.law.consistency,ih]

theorem cancel (w : Path X) (z : X) : play L w (back L a w z) = z := by
  induction w generalizing z with
  | nil => rfl
  | cons p ps ih =>
    rw [play,back,ih,wired h]
    exact Reversible.undo ⟨h.mirror _,h.mirror _⟩ z

theorem restore (w : Path X) (z : X) : back L a w (play L w z) = z := by
  induction w with
  | nil => rfl
  | cons p ps ih =>
    rw [play,back,wired h]
    have swap : Reversible L p.swap := ⟨h.mirror _,h.mirror _⟩
    rw [show effect L p.swap (effect L p (play L ps z)) = play L ps z from swap.undo _,ih]

theorem matchesPoint (w v : Path X) :
    echo L lamp a w v = true ↔ point L a w = point L a v := by
  constructor
  · intro hit
    have e := h.single _ _ h.on hit
    exact (congrArg (play L w) e).trans (cancel h w _)
  intro e
  unfold echo
  rw [← e,point,restore h,h.on]

/-- The comparison still works with a delayed reference and new test.
No synchronization between renewals is assumed. -/
theorem delayed (w v : List ((X × X) × Nat)) :
    echo L lamp a (w.map fun p => wait L p.1 p.2) (v.map fun p => wait L p.1 p.2) =
      echo L lamp a (w.map Prod.fst) (v.map Prod.fst) := by
  apply Bool.eq_iff_iff.mpr
  rw [matchesPoint h,matchesPoint h,point,point,renewPath h,renewPath h]
  rfl

end UHM.ContactTrace.Panel.Echo
