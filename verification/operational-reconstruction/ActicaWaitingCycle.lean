import MathFoundations.Metatheory.FoundationalReconstructionV2
import InquiryWaiting
set_option autoImplicit false

/-! Two irredundant, loopless generators of one ActEnv. The directed
cycle forces a different reading on the second edge. The bidirectional
line permits indefinite alternation without a change of reading. -/
namespace UHM.ActicaWaitingCycle
open MathFoundations.Metatheory
open OperationalNetwork.Inquiry.Occurrence (Complete)
open OperationalNetwork.Inquiry.Waiting (Path)

inductive Node where
  | X | Y | Z
open Node

abbrev env : ActEnv.{0} where
  State := Node
  initState := X
  Step _ _ := True
  step_refl _ := trivial
  step_trans _ _ := trivial
  pres := {
    Obs := Bool
    initObs := false
    Entails := fun _ _ => True
    entails_refl := fun _ => trivial
    entails_trans := fun _ _ => trivial }
  observe
    | X | Y => false
    | Z => true
  obs_init := rfl
  obs_step _ := trivial

/-- Every transition in the closure is reversible. -/
theorem grade_zero : ActCostGrade 0 env := by
  rintro ⟨_,⟨_,irreversible,_⟩,_⟩
  exact irreversible trivial

inductive C : Node → Node → Prop where
  | xy : C X Y
  | yz : C Y Z
  | zx : C Z X

inductive B : Node → Node → Prop where
  | xy : B X Y
  | yx : B Y X
  | yz : B Y Z
  | zy : B Z Y

theorem loopless (x : Node) : ¬ C x x ∧ ¬ B x x := by
  constructor <;> intro e <;> cases e

private theorem routes : ∀ x y, Path C x y ∧ Path B x y
  | X,X | Y,Y | Z,Z => ⟨.nil,.nil⟩
  | X,Y => ⟨.single .xy,.single .xy⟩
  | X,Z => ⟨.cons .xy (.single .yz),.cons .xy (.single .yz)⟩
  | Y,X => ⟨.cons .yz (.single .zx),.single .yx⟩
  | Y,Z => ⟨.single .yz,.single .yz⟩
  | Z,X => ⟨.single .zx,.cons .zy (.single .yx)⟩
  | Z,Y => ⟨.cons .zx (.single .xy),.single .zy⟩

theorem generates (x y : Node) :
    (Path C x y ↔ env.Step x y) ∧ (Path B x y ↔ env.Step x y) :=
  ⟨⟨fun _ => trivial,fun _ => (routes x y).1⟩,⟨fun _ => trivial,fun _ => (routes x y).2⟩⟩

def delete (G : Node → Node → Prop) (a b x y : Node) :=
  G x y ∧ ¬ (x = a ∧ y = b)

def Irredundant (G : Node → Node → Prop) :=
  ∀ a b, G a b → ¬ Path (delete G a b) a b

private theorem preserve {G : Node → Node → Prop} {x y : Node}
    (P : Node → Prop) (step : ∀ i j, G i j → P i → P j) (p : Path G x y) : P x → P y := by
  induction p with
  | nil => exact id
  | cons e _ ih => exact fun hx => ih (step _ _ e hx)

/-- Deletion isolates the tail or cuts off the head. -/
private theorem essential {G : Node → Node → Prop} {a b : Node} (diff : a ≠ b)
    (unique : (∀ t, G a t → t = b) ∨ (∀ s, G s b → s = a)) :
    ¬ Path (delete G a b) a b := by
  intro path
  rcases unique with out|into
  · have stay : b = a := by
      refine preserve (fun x => x = a) ?_ path rfl
      rintro _ j ⟨edge,kept⟩ rfl
      exact False.elim (kept ⟨rfl,out j edge⟩)
    exact diff stay.symm
  have away : b ≠ b := by
    refine preserve (fun x => x ≠ b) ?_ path diff
    rintro i _ ⟨edge,kept⟩ _ rfl
    exact kept ⟨into i edge,rfl⟩
  exact away rfl

theorem irredundant : Irredundant C ∧ Irredundant B := by
  constructor
  · intro a b edge
    refine essential (by rintro rfl; exact (loopless _).1 edge) (.inl ?_)
    intro t e
    cases edge <;> cases e <;> rfl
  intro a b edge
  refine essential (by rintro rfl; exact (loopless _).2 edge) ?_
  cases edge with
  | xy | zy => exact .inl (by intro t e; cases e; rfl)
  | yx | yz => exact .inr (by intro s e; cases e; rfl)

def next : Node → Node
  | X => Y
  | Y => Z
  | Z => X

theorem complete_cycle : Complete C X (fun n => Nat.repeat next n X) := by
  have step : ∀ s, C s (next s)
    | X => .xy
    | Y => .yz
    | Z => .zx
  exact ⟨rfl,fun _ => .inl (step _)⟩

theorem visible {f : Nat → Node} (h : Complete C X f) :
    env.observe (f 1) = env.observe X ∧ env.observe (f 2) ≠ env.observe X := by
  have unique {x y : Node} (e : C x y) : y = next x := by cases e <;> rfl
  have x := h.2 0
  rw [h.1] at x
  have first : f 1 = Y := unique (x.resolve_right (fun dead => dead.1 Y .xy))
  have y := h.2 1
  rw [first] at y
  have second : f 2 = Z := unique (y.resolve_right (fun dead => dead.1 Z .yz))
  rw [first,second]
  exact ⟨rfl,Ne.symm Bool.false_ne_true⟩

private def flip : Node → Node
  | X | Z => Y
  | Y => X

def swing (n : Nat) := Nat.repeat flip n X

theorem invisible : Complete B X swing ∧
    ∀ n, B (swing n) (swing (n+1)) ∧ env.observe (swing n) = env.observe X := by
  have advance {s : Node} (h : s = X ∨ s = Y) :
      (flip s = X ∨ flip s = Y) ∧ B s (flip s) ∧ env.observe s = env.observe X := by
    rcases h with rfl|rfl
    · exact ⟨.inr rfl,.xy,rfl⟩
    exact ⟨.inl rfl,.yx,rfl⟩
  have pair (n : Nat) : swing n = X ∨ swing n = Y := by
    induction n with
    | zero => exact .inl rfl
    | succ n ih => exact (advance ih).1
  exact ⟨⟨rfl,fun n => .inl (advance (pair n)).2.1⟩,fun n => (advance (pair n)).2⟩

#print axioms grade_zero
#print axioms loopless
#print axioms generates
#print axioms irredundant
#print axioms complete_cycle
#print axioms visible
#print axioms invisible

end UHM.ActicaWaitingCycle
