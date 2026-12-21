import ActicaMotionLaw
set_option autoImplicit false

/-! A single deterministic state feedback works simultaneously for every
initial state and every deadline up to the chosen planning horizon. The
goal and finite list of commands are supplied. List order breaks ties. -/
namespace UHM.MotionPolicy
open BondTree MotionLaw
variable {A V : Type} (F : A → Field V → Field V) (cs : List A) (q : Field V → Bool)

def can : Nat → Field V → Bool
  | 0, x => q x
  | n+1, x => q x || cs.any (fun a => can n (F a x))

def policy : Nat → Field V → Field V
  | 0, x => x
  | n+1, x =>
    if can F cs q n x then policy n x
    else match cs.find? (fun a => can F cs q n (F a x)) with
         | none => x
         | some a => F a x

theorem legal (n : Nat) (x : Field V) :
    policy F cs q n x = x ∨ ∃ a ∈ cs, policy F cs q n x = F a x := by
  induction n with
  | zero => exact .inl rfl
  | succ n ih =>
    rw [policy]
    split
    · exact ih
    cases e : cs.find? (fun a => can F cs q n (F a x)) with
    | none => exact .inl rfl
    | some a => exact .inr ⟨a,List.mem_of_find?_eq_some e,rfl⟩

theorem ready (x : Field V) (done : q x = true) (n : Nat) : can F cs q n x = true := by
  cases n <;> simp [can,done]

theorem stop (x : Field V) (done : q x = true) (n : Nat) : policy F cs q n x = x := by
  induction n with
  | zero => rfl
  | succ n ih => rw [policy,ready F cs q x done,ite_eq_left rfl,ih]

variable {F cs q}

theorem later {n m : Nat} (l : n ≤ m) (x : Field V) (h : can F cs q n x = true) :
    can F cs q m x = true := by
  induction m generalizing n x with
  | zero => obtain rfl := Nat.eq_zero_of_le_zero l; exact h
  | succ m ih =>
    cases n with
    | zero => exact ready F cs q x h _
    | succ n =>
      simp only [can,Bool.or_eq_true,List.any_eq_true] at h ⊢
      rcases h with e|⟨a,t,p⟩
      · exact .inl e
      exact .inr ⟨a,t,ih (by omega) _ p⟩

theorem advance {H n : Nat} (b : n < H) (x : Field V)
    (h : can F cs q (n+1) x = true) : can F cs q n (policy F cs q H x) = true := by
  induction H generalizing n with
  | zero => exact False.elim (Nat.not_lt_zero _ b)
  | succ H ih =>
    rw [policy]
    split
    · next ok =>
      by_cases l : n < H
      · exact ih l h
      have eq : H = n := by omega
      subst H
      cases n with
      | zero => rw [policy]; exact ok
      | succ n => exact later (Nat.le_succ _) _ (ih (Nat.lt_succ_self _) ok)
    · next no =>
      have e : n = H := by
        by_cases l : n < H
        · exact False.elim (no (later l _ h))
        omega
      subst n
      simp only [can,Bool.or_eq_true,List.any_eq_true] at h
      rcases h with done|⟨a,t,p⟩
      · exact False.elim (no (ready F cs q x done _))
      cases e : cs.find? (fun a => can F cs q H (F a x)) with
      | none => exact False.elim ((List.find?_eq_none.mp e) a t p)
      | some c => exact List.find?_some (p:=fun a => can F cs q H (F a x)) e

theorem first {X : Type} (f : X → X) (n : Nat) (x : X) :
    Nat.repeat f (n+1) x = Nat.repeat f n (f x) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

theorem run {H n : Nat} (b : n ≤ H) (x : Field V)
    (h : can F cs q n x = true) : q (Nat.repeat (policy F cs q H) n x) = true := by
  induction n generalizing x with
  | zero => exact h
  | succ n ih =>
    rw [first]
    exact ih (by omega) _ (advance b _ h)

theorem record (F : A → Field V → Field V) (cs : List A) (q : Field V → Bool)
    (H n : Nat) (x : Field V) : Trial F x (Nat.repeat (policy F cs q H) n x) n := by
  induction n generalizing x with
  | zero => exact ⟨[],rfl,Nat.le_refl _⟩
  | succ n ih =>
    rw [first]
    rcases legal F cs q H x with idle|⟨a,_,e⟩
    · rw [idle]
      obtain ⟨w,p,l⟩ := ih x
      exact ⟨w,p,by omega⟩
    rw [e]
    obtain ⟨w,p,l⟩ := ih (F a x)
    exact ⟨a::w,p,by simp; omega⟩

theorem exact {H n : Nat} (all : ∀ a, a ∈ cs) (b : n ≤ H) (x : Field V) :
    q (Nat.repeat (policy F cs q H) n x) = true ↔
      ∃ y, Trial F x y n ∧ q y = true := by
  constructor
  · intro e
    exact ⟨_,record F cs q H n x,e⟩
  rintro ⟨_,⟨w,rfl,l⟩,p⟩
  apply run b
  apply later l
  induction w generalizing x with
  | nil => exact p
  | cons a w ih =>
    simp only [List.length_cons,can,Bool.or_eq_true,List.any_eq_true]
    exact .inr ⟨a,all a,ih (F a x) (by simp at l; omega) p⟩

end UHM.MotionPolicy
