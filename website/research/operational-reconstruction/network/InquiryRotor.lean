import InquiryCollision
import InquiryBranching
set_option autoImplicit false

/-! Probe rotation and reflection explicitly. Cyclic symmetry leaves
room for spreading. Symmetry under every permutation of the three ports
forces both singleton responses to fix their input port. -/
namespace OperationalNetwork.Inquiry
namespace Branching

theorem small {n : Nat} {F : State n → State n} (rev : Reversible F) (mass : Conserves F)
    (tiny : n ≤ 2) : Wires F := by
  rcases classify rev mass with w|h
  · exact w
  obtain ⟨_,_,_,a,b,c,_,u,v,w,_⟩ := h
  exfalso
  omega

#print axioms small
end Branching

namespace Collision
open Port Frame

def turn : Cable where
  atPort
    | a => b
    | b => c
    | c => a
  unique := by intro i j h; cases i <;> cases j <;> first | rfl | contradiction

def neutral : Cable where
  atPort := id
  unique := fun _ _ eq => eq

def scatter (p q : Cable) : Law where
  fire
    | empty => empty
    | full => full
    | mark i => mark (p.atPort i)
    | hole i => hole (q.atPort i)
  balance z := by cases z <;> rfl
  inj := by
    intro x y e
    cases x <;> cases y <;> first
      | rfl
      | contradiction
      | exact congrArg mark (p.unique (Frame.mark.inj e))
      | exact congrArg hole (q.unique (Frame.hole.inj e))

theorem entire (f : Law) :
    ∃ p q, ∀ z, f.fire z = (scatter p q).fire z := by
  refine ⟨⟨rays f,singleInj f⟩,⟨pits f,vacancyInj f⟩,?_⟩
  intro z
  cases z with
  | mark i => exact single f i
  | hole i => exact vacancy f i
  | empty =>
    have h := f.balance empty
    cases e : f.fire empty <;> simp only [e,weight] at h <;> first | rfl | contradiction
  | full =>
    have h := f.balance full
    cases e : f.fire full <;> simp only [e,weight] at h <;> first | rfl | contradiction

def naturalAt (f : Law) (p : Cable) :=
  ∀ z, f.fire (connect p z) = connect p (f.fire z)

def opposite : Frame → Frame
  | empty => full
  | full => empty
  | mark i => hole i
  | hole i => mark i

theorem asymmetry (f : Law) :
    (∃ l r, Copies (fit f l r)) ↔
      ∃ i, f.fire (opposite (mark i)) ≠ opposite (f.fire (mark i)) := by
  rw [criterion,split]
  simp only [opposite,vacancy,single,ne_eq,Frame.hole.injEq]
  exact ⟨fun ⟨i,e⟩ => ⟨i,Ne.symm e⟩,fun ⟨i,e⟩ => ⟨i,Ne.symm e⟩⟩

private def mirror (i : Port) : Cable where
  atPort j := if i = j then j else third i j
  unique := by
    intro u v h
    cases i <;> cases u <;> cases v <;> first
      | rfl
      | exact False.elim (absurd h (by decide))

private theorem fixed (i j : Port) (h : j = (mirror i).atPort j) : j = i := by
  cases i <;> cases j <;> first | rfl | exact False.elim (absurd h (by decide))

theorem unpolarized (f : Law) (symm : ∀ p, naturalAt f p) : ¬ Cross f := by
  rw [split]
  rintro ⟨i,diff⟩
  have center : (mirror i).atPort i = i := by simp [mirror]
  have u := symm (mirror i) (mark i)
  have v := symm (mirror i) (hole i)
  rw [connect,center,single,connect] at u
  rw [connect,center,vacancy,connect] at v
  exact diff ((fixed i _ (Frame.mark.inj u)).trans (fixed i _ (Frame.hole.inj v)).symm)

/-- A local motion with no readout or command. Only a solitary vacancy
moves one place in the cyclic order. -/
def drift := scatter neutral turn

theorem homogeneous : naturalAt drift turn := by
  intro z
  cases z <;> rfl

theorem duplicate : Copies drift := by
  intro x
  cases x <;> rfl

theorem reset (s : Raw) : run drift (run drift (run drift s)) = s := by
  rcases s with ⟨x,y,z⟩
  cases x <;> cases y <;> cases z <;> rfl

#print axioms entire
#print axioms asymmetry
#print axioms unpolarized
#print axioms homogeneous
#print axioms duplicate
#print axioms reset
end Collision
end OperationalNetwork.Inquiry
