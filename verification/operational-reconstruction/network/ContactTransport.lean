import Std
set_option autoImplicit false

/-! Offspring as actions. A crossing sends (a,b) to (a ▷ b,a). The
three-crossing test is local. It asserts nothing about arbitrary schedules. -/
namespace UHM.ContactTransport
variable {X : Type} (L : X → X → X)

def first : X × X × X → X × X × X
  | (a,b,c) => (L a b,a,c)

def last : X × X × X → X × X × X
  | (a,b,c) => (a,L b c,b)

def Braid := ∀ p, first L (last L (first L p)) = last L (first L (last L p))

def Transport := ∀ a b x, L (L a b) (L a x) = L a (L b x)

theorem overlap : Braid L ↔ Transport L := by
  constructor
  · intro h a b x
    exact congrArg Prod.fst (h (a,b,x))
  · rintro h ⟨a,b,x⟩
    simp only [first,last,h a b x]

def D (x : X) := L x x
def Clash (a b : X) := L a ∘ L b ≠ L b ∘ L a

structure Law : Prop where
  onto : ∀ a y, ∃ x, L a x = y
  cancel : ∀ a, Function.Injective (L a)
  consistency : Braid L

variable {L} (h : Law L)
namespace Law
include h

theorem moves (a b x : X) : L (L a b) (L a x) = L a (L b x) :=
  (overlap L).mp h.consistency a b x

/-- No law for the action of a composite is supplied. All probes are
covered by transporting probes for its second operand. -/
theorem unique (a b : X) (F : X → X) :
    (∀ x, F (L a x) = L a (L b x)) ↔ F = L (L a b) := by
  constructor
  · intro e
    funext y
    obtain ⟨x,rfl⟩ := h.onto a y
    exact (e x).trans (h.moves a b x).symm
  · rintro rfl
    exact h.moves a b

theorem stable (x : X) : L (D L x) = L x :=
  ((h.unique x x (L x)).mp (fun _ => rfl)).symm

theorem carried (a x : X) : D L (L a x) = L a (D L x) := h.moves a x x

theorem same (a b : X) : L (L a b) = L b ↔ L a ∘ L b = L b ∘ L a := by
  constructor
  · intro e
    funext x
    exact (h.moves a b x).symm.trans (congrFun e _)
  · intro e
    exact ((h.unique a b (L b)).mp (fun x => (congrFun e x).symm)).symm

theorem fresh (a b : X) : Clash L a b ↔ L (L a b) ≠ L a ∧ L (L a b) ≠ L b := by
  constructor
  · intro c
    refine ⟨fun e => c ?_,fun e => c ((h.same a b).mp e)⟩
    have eq : L b = L a := by
      funext x
      apply h.cancel a
      rw [← h.moves a b x,e]
    rw [eq]
  · exact fun e c => e.2 ((h.same a b).mpr c)

omit h in
theorem exchange (a b : X) : Clash L a b ↔ Clash L b a :=
  ⟨fun e c => e c.symm,fun e c => e c.symm⟩

theorem commuteD (n : Nat) (x : X) : L (Nat.repeat (D L) n x) = L x := by
  induction n with
  | zero => rfl
  | succ n ih => exact (h.stable _).trans ih

theorem honest (faithful : Function.Injective L) (x : X) : D L x = x :=
  faithful (h.stable x)

end Law

/-- A manufacturing history, with arbitrary branching, no state-to-program
assignment, and no constants beyond the supplied participants. -/
inductive Recipe (I : Type) where
  | leaf (i : I)
  | join (a b : Recipe I)
  deriving Repr

namespace Recipe
variable {I : Type}

def make (L : X → X → X) (feed : I → X) : Recipe I → X
  | .leaf i => feed i
  | .join a b => L (make L feed a) (make L feed b)

def heightRight : Recipe I → Nat
  | .leaf _ => 0
  | .join _ b => b.heightRight + 1

theorem one (law : Law L) (x : X) (t : Recipe I) :
    t.make L (fun _ => x) = Nat.repeat (D L) t.heightRight x := by
  induction t with
  | leaf => rfl
  | join a b ha hb =>
    rw [make,ha,hb,law.commuteD,heightRight]
    change L x _ = L (Nat.repeat _ _ _) (Nat.repeat _ _ _)
    rw [law.commuteD]

def Available (L : X → X → X) (feed : I → X) (a : X) := ∃ t : Recipe I, t.make L feed = a

theorem least (feed : I → X) (Q : X → Prop) (init : ∀ i, Q (feed i))
    (close : ∀ a b, Q a → Q b → Q (L a b)) (a : X) (ok : Available L feed a) : Q a := by
  obtain ⟨t,rfl⟩ := ok
  induction t with
  | leaf i => exact init i
  | join a b ha hb => exact close _ _ ha hb

/-- Complete test on the seeds, not on an a priori list of interactions. -/
theorem growth (law : Law L) (feed : I → X) :
    (∀ i j, L (feed i) ∘ L (feed j) = L (feed j) ∘ L (feed i)) →
    (∀ a, Available L feed a → ∃ i, L a = L (feed i)) := by
  intro all
  apply least feed (fun a => ∃ i, L a = L (feed i)) (fun i => ⟨i,rfl⟩)
  rintro a b ⟨i,hi⟩ ⟨j,hj⟩
  exact ⟨j,((law.same a b).mpr (by rw [hi,hj]; exact all i j)).trans hj⟩

/-- A clash need not enlarge a pre-saturated pool of three or more
seeds. The strict enlargement equivalence is for a pair. -/
def pair (a b : X) (i : Bool) : X := if i then b else a

theorem pairGrowth (law : Law L) (a b : X) :
    Clash L a b ↔ ∃ c, Available L (pair a b) c ∧ L c ≠ L a ∧ L c ≠ L b := by
  constructor
  · exact fun e => ⟨L a b,⟨.join (.leaf false) (.leaf true),rfl⟩,(law.fresh a b).mp e⟩
  · rintro ⟨c,ok,ca,cb⟩ comm
    have all : ∀ i j, L (pair a b i) ∘ L (pair a b j) = L (pair a b j) ∘ L (pair a b i) := by
      intro i j
      cases i <;> cases j
      · rfl
      · exact comm
      · exact comm.symm
      · rfl
    obtain ⟨i,e⟩ := growth law (pair a b) all c ok
    cases i
    · exact ca e
    · exact cb e

end Recipe
end UHM.ContactTransport
