import Std
set_option autoImplicit false

/-! Even a shortest implementation of a known pass need not identify
the contacts. Here the sites are labelled and the alphabet is arbitrary.
The intermediate test uses a single marked site and reads all three. -/
namespace UHM.PassAmbiguity

inductive Edge where
  | ab | bc | ac

def next : Edge → Edge
  | .ab => .bc
  | .bc => .ac
  | .ac => .ab

abbrev Frame (X : Type) := X × X × X
variable {X : Type}

def swap : Edge → Frame X → Frame X
  | .ab, (a,b,c) => (b,a,c)
  | .bc, (a,b,c) => (a,c,b)
  | .ac, (a,b,c) => (c,b,a)

def run : List Edge → Frame X → Frame X
  | [], x => x
  | a :: w, x => run w (swap a x)

inductive Effect where
  | still | left | right

def classify : Edge → Edge → Effect
  | .ab, .ab | .bc, .bc | .ac, .ac => .still
  | .ab, .bc | .bc, .ac | .ac, .ab => .left
  | .ab, .ac | .bc, .ab | .ac, .bc => .right

def applyEffect : Effect → Frame X → Frame X
  | .still, x => x
  | .left, (a,b,c) => (b,c,a)
  | .right, (a,b,c) => (c,a,b)

theorem evaluate (a b : Edge) (x : Frame X) :
    run [a,b] x = applyEffect (classify a b) x := by
  cases a <;> cases b <;> rfl

def marker : Frame Bool := (true,false,false)

theorem detect : Function.Injective (fun e => applyEffect e marker) := by
  intro e f same
  cases e <;> cases f <;> first | rfl | contradiction

theorem classes (a b c d : Edge) :
    (∀ x : Frame Bool, run [a,b] x = run [c,d] x) ↔ classify a b = classify c d := by
  constructor
  · intro h
    exact detect ((evaluate a b marker).symm.trans ((h _).trans (evaluate c d marker)))
  intro h x
  rw [evaluate,evaluate,h]

theorem rotation (a : Edge) (x : Frame X) :
    run [a,next a] x = applyEffect .left x := by
  cases a <;> rfl

theorem indistinguishable (a b : Edge) (n : Nat) (x : Frame X) :
    Nat.repeat (run [a,next a]) n x = Nat.repeat (run [b,next b]) n x := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.repeat,Nat.repeat,rotation,rotation,ih]

theorem lower (w : List Edge) (h : ∀ x : Frame Bool, run w x = applyEffect .left x) :
    2 ≤ w.length := by
  cases w with
  | nil => exact False.elim ((by decide : run [] marker ≠ applyEffect .left marker) (h _))
  | cons a w =>
    cases w with
    | cons b w => exact Nat.succ_le_succ (Nat.succ_le_succ (Nat.zero_le _))
    | nil =>
      have eq := h (true,false,false)
      have eq' := h (false,true,false)
      cases a <;> contradiction

theorem shortest (w : List Edge) :
    (w.length = 2 ∧ ∀ x : Frame Bool, run w x = applyEffect .left x) ↔
    ∃ a, w = [a,next a] := by
  constructor
  · rintro ⟨len,h⟩
    obtain _ | ⟨a,_ | ⟨b,_ | ⟨_,_⟩⟩⟩ := w
    · exact False.elim (Nat.noConfusion len)
    · exact False.elim (Nat.noConfusion (Nat.succ.inj len))
    · have left : classify a b = .left :=
        detect ((evaluate a b marker).symm.trans (h marker))
      exact ⟨a,by cases a <;> cases b <;> first | rfl | contradiction⟩
    · exact False.elim (Nat.noConfusion (Nat.succ.inj (Nat.succ.inj len)))
  rintro ⟨a,rfl⟩
  exact ⟨rfl,rotation _⟩

theorem intermediate : Function.Injective (fun a => swap a marker) := by
  intro a b same
  cases a <;> cases b <;> first | rfl | contradiction

end UHM.PassAmbiguity
