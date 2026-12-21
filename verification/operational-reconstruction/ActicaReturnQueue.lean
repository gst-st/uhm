import Std
set_option autoImplicit false

namespace UHM.ReturnQueue

variable {X : Type} (l r : X → X) (s : X)

/-- Process only the oldest entry. Its two returns go behind all waiting entries. -/
def step : List X → List X
  | [] => []
  | x :: xs => xs ++ [l x,r x]

theorem step_injective (pair : Function.Injective (fun x => (l x,r x))) :
    Function.Injective (step l r) := by
  intro xs ys eq
  cases xs with
  | nil => cases ys <;> simp [step] at eq ⊢
  | cons x xs =>
    cases ys with
    | nil => simp [step] at eq
    | cons y ys =>
      simp only [step] at eq
      obtain ⟨same,ends⟩ := List.append_inj' eq rfl
      obtain ⟨left,tail⟩ := List.cons.inj ends
      have head : x = y := pair (Prod.ext left (List.cons.inj tail).1)
      rw [same,head]

def state : Nat → List X
  | 0 => [s]
  | n+1 => step l r (state n)

theorem state_length (n : Nat) : (state l r s n).length = n + 1 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [state]
    cases h : state l r s n <;> rw [h] at ih
    · cases ih
    · rw [step,List.length_append]
      exact congrArg Nat.succ ih

/-- The entry read immediately before the step. The seed default is unreachable. -/
def q (n : Nat) : X := (state l r s n).headD s

theorem q_zero : q l r s 0 = s := rfl

theorem state_split (n : Nat) :
    ∃ xs : List X, xs.length = n ∧ state l r s n = q l r s n :: xs := by
  have len := state_length l r s n
  unfold q
  cases h : state l r s n with
  | nil => rw [h] at len; cases len
  | cons x xs =>
    rw [h] at len
    exact ⟨xs,Nat.succ.inj len,rfl⟩

/-- After serving a prefix, the unchanged suffix leads the queue.
All returns of the prefix follow it in their original order. -/
theorem fifo (xs : List X) {n : Nat} {ys : List X} (h : state l r s n = xs ++ ys) :
    state l r s (n + xs.length) = ys ++ xs.flatMap (fun x => [l x,r x]) := by
  induction xs generalizing n ys with
  | nil => simpa using h
  | cons x xs ih =>
    have next : state l r s (n+1) = xs ++ (ys ++ [l x,r x]) := by
      rw [state,h,List.cons_append,step,List.append_assoc]
    rw [List.length_cons,Nat.add_succ,← Nat.succ_add,ih next,
      List.flatMap_cons,List.append_assoc]

/-- Exactly n older entries precede the pair produced on step n. -/
theorem return_pair (n : Nat) :
    ∃ zs, state l r s (2*n+1) = l (q l r s n) :: r (q l r s n) :: zs := by
  obtain ⟨xs,len,head⟩ := state_split l r s n
  have next : state l r s (n+1) = xs ++ [l (q l r s n),r (q l r s n)] := by
    rw [state,head,step]
  have served := fifo l r s xs next
  rw [len,show n+1+n = 2*n+1 by rw [Nat.two_mul,Nat.succ_add]] at served
  exact ⟨_,served⟩

theorem q_left (n : Nat) : q l r s (2*n+1) = l (q l r s n) := by
  obtain ⟨zs,h⟩ := return_pair l r s n
  exact congrArg (fun xs => xs.headD s) h

theorem q_right (n : Nat) : q l r s (2*n+2) = r (q l r s n) := by
  obtain ⟨zs,h⟩ := return_pair l r s n
  change (step l r (state l r s (2*n+1))).headD s = _
  rw [h,step,List.cons_append,List.headD_cons]

end UHM.ReturnQueue
