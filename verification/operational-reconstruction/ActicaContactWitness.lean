import ActicaContactReverse
import ActicaContactHidden
set_option autoImplicit false

/-! A local replacement certificate without a global orbit census.
Only changed routes need to offer their two positive witnesses. -/
namespace UHM.ContactTrace.Panel
open ContactTransport
variable {X : Type} (L : X → X → X) (lamp : X → Bool) (a : X)

def leftProbe (s : Device X) := effect L s.head.swap a

def rightProbe (s : Device X) := effect L s.head.swap (effect L s.drive.swap a)

def challenge (q : List (Device X)) (s : Device X) :=
  visible L lamp q (leftProbe L a s) && visible L lamp q (rightProbe L a s)

def audit (p q : List (Device X)) := p.all (challenge L lamp a q)

variable {L lamp a} {s : Device X} {p q : List (Device X)}

theorem witnesses (h : Ready L s) :
    effect L s.head (leftProbe L a s) = a ∧
    effect L s.drive (effect L s.head (rightProbe L a s)) = a := by
  refine ⟨h.2.undo _,?_⟩
  unfold rightProbe
  rw [h.2.undo,h.1.undo]

theorem triggered (p : List (Device X)) (x : X) :
    visible L lamp p x = true ↔
      ∃ s ∈ p, ((ports L lamp s x).1 || (ports L lamp s x).2) = true := by
  induction p with
  | nil =>
    constructor
    · intro e; cases e
    · rintro ⟨_,e,_⟩; cases e
  | cons t ts ih =>
    change ((ports L lamp t x).1 || (ports L lamp t x).2 || visible L lamp ts x) = true ↔ _
    rw [Bool.or_eq_true,ih]
    constructor
    · rintro (e|⟨s,m,e⟩)
      · exact ⟨t,List.mem_cons_self,e⟩
      · exact ⟨s,List.mem_cons_of_mem _ m,e⟩
    · rintro ⟨s,m,e⟩
      rcases List.mem_cons.mp m with rfl|inTail
      · exact .inl e
      · exact .inr ⟨s,inTail,e⟩

variable (law : Law L) (single : Single lamp) (on : lamp a = true)
include law single on

theorem identifies (h : Ready L s) (x : X) :
    ((ports L lamp s x).1 || (ports L lamp s x).2) = true ↔
    x = leftProbe L a s ∨ x = rightProbe L a s := by
  have w := witnesses (a := a) h
  change (lamp (effect L s.head x) || lamp (effect L s.drive (effect L s.head x))) = true ↔ _
  rw [Bool.or_eq_true]
  constructor
  · rintro (l|r)
    · exact .inl (faithful law _ ((single _ _ l on).trans w.1.symm))
    · exact .inr (faithful law _ (faithful law _ ((single _ _ r on).trans w.2.symm)))
  · rintro (rfl|rfl)
    · exact .inl (by rw [w.1,on])
    · exact .inr (by rw [w.2,on])

/-- No hypothesis about how q was made, the number of states, cycle
coverage or finiteness of the ambient set. -/
theorem complete (ready : ∀ s ∈ p, Ready L s) :
    audit L lamp a p q = true ↔
      ∀ x, visible L lamp p x = true → visible L lamp q x = true := by
  rw [audit,List.all_eq_true]
  constructor
  · intro ok x litX
    obtain ⟨t,m,e⟩ := (triggered p x).mp litX
    have both := (Bool.and_eq_true _ _).mp (ok t m)
    rcases (identifies law single on (ready _ m) x).mp e with rfl|rfl
    · exact both.1
    · exact both.2
  · intro noLoss t m
    rw [challenge,Bool.and_eq_true]
    exact ⟨noLoss _ ((triggered _ _).mpr ⟨t,m,
      (identifies law single on (ready _ m) _).mpr (.inl rfl)⟩),
      noLoss _ ((triggered _ _).mpr ⟨t,m,
      (identifies law single on (ready _ m) _).mpr (.inr rfl)⟩)⟩

theorem protectedEdit (ready : ∀ s ∈ p, Ready L s) :
    audit L lamp a p q = true ↔
      Keeps (Hidden.act L) (Hidden.detector lamp) (p.map Hidden.liftRoute) (q.map Hidden.liftRoute) :=
  (complete law single on ready).trans (Hidden.robust law single p q).symm

/-- Retained routes common to both panels need no examination. -/
theorem edit (rest : List (Device X)) (ready : ∀ s ∈ p, Ready L s)
    (pass : audit L lamp a p q = true)
    (untouched : ∀ t ∈ rest, t ∈ q) :
    Keeps L lamp (p ++ rest) q := by
  have noLoss := (complete law single on ready).mp pass
  have transfer (x : X) (off : visible L lamp q x = false) :
      visible L lamp (p ++ rest) x = false := by
    cases e : visible L lamp (p ++ rest) x with
    | false => rfl
    | true =>
      obtain ⟨t,m,z⟩ := (triggered _ _).mp e
      have yes : visible L lamp q x = true := by
        rcases List.mem_append.mp m with m|m
        · exact noLoss _ ((triggered _ _).mpr ⟨t,m,z⟩)
        · exact (triggered _ _).mpr ⟨t,untouched _ m,z⟩
      exact Bool.noConfusion (yes.symm.trans off)
  exact (keepsIff law single _ _).mpr fun x y u v => .inr ⟨transfer x u,transfer y v⟩

end UHM.ContactTrace.Panel
