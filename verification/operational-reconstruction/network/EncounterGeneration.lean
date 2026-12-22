import EncounterScan
set_option autoImplicit false

/-! All response laws from at most two trials per participant.
No hypothesis is supplied about any other row, even its injectivity. -/
namespace UHM.EncounterGeneration
open ContactTransport EncounterScan OpenContact

variable {X : Type} (L : X → X → X)

def Twice (z : X) := ∀ t, L z (L z t) = t
def Moves (z : X) := ∀ y t, L (L z y) (L z t) = L z (L y t)

theorem reversible {z : X} (i : Twice L z) : Permutes (L z) :=
  ⟨Function.LeftInverse.injective (g := L z) i,fun y => ⟨_,i y⟩⟩

theorem liftTwice {s z : X} (i : Twice L s) (j : Twice L z)
    (eq : ∀ t, L (L s z) (L s t) = L s (L z t)) : Twice L (L s z) := by
  intro t
  obtain ⟨u,rfl⟩ := (reversible L i).2 t
  rw [eq,eq,j]

theorem liftMoves {s z : X} (i : Twice L s) (h : Moves L s) (k : Moves L z) :
    Moves L (L s z) := by
  intro y t
  obtain ⟨u,rfl⟩ := (reversible L i).2 y
  obtain ⟨v,rfl⟩ := (reversible L i).2 t
  rw [h z,h z,h,h u v,h z,k]

variable [DecidableEq X] {a b : X} (i : Twice L a) (j : Twice L b)
abbrev frame := Mirror.mk (L a) (L b) i j

/-- Fix the marker at a with its next action A. Each trial fixes the
two physical routes, then lets the marker and the probe move jointly. -/
def Trial (z s : X) :=
  Repeatable (turn (frame L i j)) Prod.snd (effect L (z,s))
    (effect L (renew L (z,s))) (false,a)

def Tests := ∀ z, Trial L i j z a ∧ Trial L i j z b

variable (xs : List X) (full : ∀ z, z ∈ xs) (span : (frame L i j).Spans a)

include xs full span in
theorem transfer {s z : X} (hs : Twice L s) (hz : Twice L z) :
    Trial L i j z s ↔ ∀ t, L (L s z) (L s t) = L s (L z t) := by
  have g : Permutes (effect L (z,s)) :=
    ⟨(reversible L hs).1.comp (reversible L hz).1,
      (reversible L hs).2.comp (reversible L hz).2⟩
  unfold Trial
  rw [component _ xs full g]
  exact ⟨fun e t => e t (span t),fun e t _ => e t⟩

include xs full span in
theorem generated : Tests L i j ↔ Law L ∧ ∀ z, Twice L z := by
  constructor
  · intro ok
    have all (z : X) : Twice L z := by
      induction span z with
      | start => exact i
      | @left w _ ih =>
        exact liftTwice L i ih ((transfer L i j xs full span i ih).mp (ok w).1)
      | @right w _ ih =>
        exact liftTwice L j ih ((transfer L i j xs full span j ih).mp (ok w).2)
    have left : Moves L a := fun z => (transfer L i j xs full span i (all z)).mp (ok z).1
    have right : Moves L b := fun z => (transfer L i j xs full span j (all z)).mp (ok z).2
    refine ⟨⟨fun z => (reversible L (all z)).2,fun z => (reversible L (all z)).1,
      (overlap L).mpr ?_⟩,all⟩
    intro z
    change Moves L z
    induction span z with
    | start => exact left
    | left _ ih => exact liftMoves L i left ih
    | right _ ih => exact liftMoves L j right ih
  · rintro ⟨law,all⟩ z
    exact ⟨(transfer L i j xs full span i (all z)).mpr (law.moves a z),
      (transfer L i j xs full span j (all z)).mpr (law.moves b z)⟩

include xs full span in
theorem exact : Tests L i j ↔ Law L := by
  rw [generated L i j xs full span]
  refine ⟨And.left,fun law => ⟨law,?_⟩⟩
  intro z
  induction span z with
  | start => exact i
  | @left w _ ih => exact liftTwice L i ih (law.moves a w)
  | @right w _ ih => exact liftTwice L j ih (law.moves b w)

/- The two seeds need only be connected to one another. Conjugating
a response of even index along either edge leaves the index even.
On arriving at b its row also has index one. -/
omit [DecidableEq X] in
theorem oddFromPath (e : Encounter L a b) (path : e.frame.Reaches a b) :
    e.frame.OddReturn := by
  have even (z : X) (w : e.frame.Reaches a z) : ∃ k : Int, L z = e.frame.row (2*k) := by
    induction w with
    | start => exact ⟨0,rfl⟩
    | @left y _ ih =>
      obtain ⟨k,copy⟩ := ih
      refine ⟨-k,?_⟩
      funext t
      change L (L a y) t = _
      have u := e.moves a y (L a t)
      rw [e.twiceA,copy] at u
      rw [u,show 2*(-k)=2*0-2*k by omega,← e.frame.conjugate]
      rfl
    | @right y _ ih =>
      obtain ⟨k,copy⟩ := ih
      refine ⟨1-k,?_⟩
      funext t
      change L (L b y) t = _
      have u := e.moves b y (L b t)
      rw [e.twiceB,copy] at u
      rw [u,show 2*(1-k)=2*1-2*k by omega,← e.frame.conjugate,e.frame.seedB]
      rfl
  obtain ⟨k,eq⟩ := even b path
  exact e.frame.odd k ((e.frame.coincidence (2*k) 1).mp (eq.symm.trans e.frame.seedB.symm))

end UHM.EncounterGeneration
