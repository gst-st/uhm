import ScaleLimit
set_option autoImplicit false

/-! A finite decision procedure and the optimal worst-case depth. -/
namespace UHM.ScaleTail
variable {A X : Type}

namespace Menu
variable (M : Menu A) (f : A → X → X) [DecidableEq X]

def verdict (xs : List X) : Bool :=
  let n := xs.length-1
  letI : DecidableRel (By f n) := M.check f n
  M.letters.all fun a => xs.all fun x => xs.all fun y =>
    decide (By f n (f a x) (f a y) → By f n x y)

theorem correct (xs : List X) (cover : ∀ x, x ∈ xs) :
    M.verdict f xs = true ↔ Common f := by
  letI : DecidableRel (By f (xs.length-1)) := M.check f _
  rw [ScaleTail.test (M.depth f xs cover)]
  constructor
  · intro h a x y
    have row := List.all_eq_true.mp h a (M.cover a)
    have col := List.all_eq_true.mp row x (cover x)
    exact of_decide_eq_true (List.all_eq_true.mp col y (cover y))
  · intro h
    exact List.all_eq_true.mpr (fun a _ => List.all_eq_true.mpr (fun x _ =>
      List.all_eq_true.mpr (fun y _ => decide_eq_true (h a x y))))

end Menu

namespace Ladder

def step (n : Nat) (_ : Unit) (i : Fin (n+1)) : Fin (n+1) :=
  ⟨i.val-1,by have := i.isLt; omega⟩

theorem value (n : Nat) (w : List Unit) (i : Fin (n+1)) :
    (run (step n) w i).val = i.val-w.length := by
  induction w generalizing i with
  | nil => rfl
  | cons a w ih =>
    change (run _ w (step n a i)).val = _
    rw [ih,List.length_cons]
    change i.val - 1 - w.length = _
    omega

theorem exactDepth (n m : Nat) : Flat (step n) m ↔ n ≤ m := by
  constructor
  · intro h
    let top : Fin (n+1) := ⟨n,Nat.lt_succ_self _⟩
    have equal : run (step n) (List.replicate (m+n) ()) top =
        run (step n) (List.replicate (m+n) ()) 0 := by
      apply Fin.ext
      rw [value,value,List.length_replicate]
      change n - (m+n) = 0 - (m+n)
      omega
    have same := congrArg Fin.val
      (h _ (List.replicate m ()) (by simp) (by simp) top 0 equal)
    rw [value,value,List.length_replicate] at same
    change n - m = 0 - m at same
    omega
  · intro le w v _ long x y _
    apply Fin.ext
    rw [value,value]
    have := x.isLt
    have := y.isLt
    omega

end Ladder

/-- Blocking can hide phase while keeping the partition intact. -/
theorem phase :
    let flip := fun (_ : Unit) => Bool.not
    let hold := fun (_ : Unit) => (id : Bool → Bool)
    flip () false ≠ hold () false ∧
    ∀ v : List Unit, v.length = 2 → ∀ b, run flip v b = run hold v b := by
  refine ⟨Ne.symm Bool.false_ne_true,?_⟩
  intro v h b
  match v with
  | [_,_] => exact Bool.not_not b
  | [] | [_] | _::_::_::_ => simp at h

end UHM.ScaleTail
