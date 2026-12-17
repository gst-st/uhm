import InquiryFixed
set_option autoImplicit false

/-! A mode is public information, not necessarily the whole source.
Each command faces all possible replies. The two edge predicates must
be justified by the physical record; see InquiryTransport. -/
namespace OperationalNetwork.Inquiry
variable {X A : Type}

structure Arena (X A : Type) where
  modes : List X
  full : ∀ x, x ∈ modes
  menu : X → List A
  replies : X → A → List X
  keeps : X → A → X → Bool
  splits : X → A → X → Bool

namespace Arena
variable (g : Arena X A)

def size := g.modes.length

def pass (z y : Region X) (x : X) (a : A) (u : X) : Bool :=
  g.keeps x a u && (if g.splits x a u then z u else y u)

def safe (z y : Region X) (x : X) (a : A) : Bool :=
  !(g.replies x a).isEmpty && (g.replies x a).all (g.pass z y x a)

def step (z y : Region X) (x : X) := (g.menu x).any (g.safe z y x)

theorem safeIff (z y : Region X) (x : X) (a : A) :
    g.safe z y x a = true ↔
    g.replies x a ≠ [] ∧ (∀ u ∈ g.replies x a, g.pass z y x a u = true) := by
  simp only [safe,Bool.and_eq_true,List.all_eq_true]
  cases g.replies x a <;> simp

theorem monotone {z z' y y' : Region X} (outer : Sub z z') (inner : Sub y y') :
    Sub (g.step z y) (g.step z' y') := by
  intro x h
  obtain ⟨a,act,k⟩ := List.any_eq_true.mp h
  obtain ⟨live,b⟩ := (g.safeIff ..).mp k
  refine List.any_eq_true.mpr ⟨a,act,(g.safeIff ..).mpr ⟨live,fun u m => ?_⟩⟩
  have p := Bool.and_eq_true_iff.mp (b u m)
  refine Bool.and_eq_true_iff.mpr ⟨p.1,?_⟩
  split at p <;> rename_i e
  · simp only [e,↓reduceIte]; exact outer _ p.2
  simp only [e]; exact inner _ p.2

variable [DecidableEq X]
/-- Both iterations return data. A function-valued recursive accumulator
can re-run the whole previous iteration on every membership query. -/
def layer (z : Region X) : Nat → List X
  | 0 => []
  | n+1 => g.modes.filter (g.step z (members (layer z n)))

/-- Force a first split into z within the indicated number of steps. -/
def reach (z : Region X) (n : Nat) := members (g.layer z n)

theorem next (z : Region X) (n : Nat) :
    g.reach z (n+1) = g.step z (g.reach z n) := table _ g.full _

theorem longer (z : Region X) (n : Nat) :
    Sub (g.reach z n) (g.reach z (n+1)) := by
  induction n with
  | zero => intro _ h; exact False.elim (Bool.false_ne_true h)
  | succ n ih =>
    rw [g.next _ (n+1),g.next _ n]
    rw [g.next] at ih
    exact g.monotone (fun _ h => h) ih

theorem lift {z z' : Region X} (sub : Sub z z') (n : Nat) :
    Sub (g.reach z n) (g.reach z' n) := by
  induction n with
  | zero => exact fun _ h => h
  | succ n ih => rw [g.next,g.next]; exact g.monotone sub ih

theorem reached (z : Region X) :
    g.reach z g.size = g.step z (g.reach z g.size) := by
  have eq := saturation g.modes g.full (g.reach z) (g.longer z) (by
    intro i h
    rw [g.next z (i+1),← h]
    exact h.trans (g.next z i))
  exact eq.trans (g.next z g.size)

/-- Demand a fresh split, then repeat. Intermediate steps may be silent. -/
def region : Option (List X) → Region X
  | none => fun _ => true
  | some xs => members xs

def outer : Nat → Option (List X)
  | 0 => none
  | n+1 => some (g.layer (region (outer n)) g.size)

def rounds (n : Nat) := region (g.outer n)

theorem harder (n : Nat) : Sub (g.rounds (n+1)) (g.rounds n) := by
  induction n with
  | zero => exact fun _ _ => rfl
  | succ n ih => exact g.lift ih _

def selected := g.rounds g.size

private theorem cancelNot {i j : Bool} (e : (!i) = !j) : i = j := by
  simpa only [Bool.not_not] using congrArg Bool.not e

theorem closed : g.selected = g.reach g.selected g.size := by
  let fail := fun n x => !(g.rounds n x)
  have inc (n : Nat) : Sub (fail n) (fail (n+1)) := by
    intro x u
    cases e : g.rounds (n+1) x
    · exact congrArg Bool.not e
    exact False.elim (Bool.false_ne_true ((congrArg Bool.not (g.harder n x e)).symm.trans u))
  have eq := saturation g.modes g.full fail inc (by
    intro i h
    have e : g.rounds i = g.rounds (i+1) := by
      funext x
      exact cancelNot (congrFun h x)
    have w : g.rounds (i+1) = g.rounds (i+2) :=
      congrArg (fun z => g.reach z g.size) e
    exact congrArg (fun k => fun x => !(k x)) w)
  funext x
  exact cancelNot (congrFun eq x)

theorem firstSplit {x : X} (h : g.selected x = true) :
    g.reach g.selected g.size x = true := (congrFun g.closed x).symm.trans h

#print axioms reached
#print axioms closed
end Arena
end OperationalNetwork.Inquiry
