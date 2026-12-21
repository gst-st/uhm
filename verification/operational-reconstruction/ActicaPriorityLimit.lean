import ActicaPriorityFeedback
set_option autoImplicit false

namespace UHM.Priority

variable {g : Nat → Nat}

/-- The gap is spent only on the branch that keeps its old lead.
It is independent of the clock duration and the degree of loss. -/
theorem contracts {m x y : Nat} (h : g m ≤ m) (i : Bool)
    (old : y < x) (cap : x ≤ m+1) :
    let u := coupledTurn g (orient i m x y)
    u = crest (m+1) (!i) ∨ u.x = u.y ∨
      ∃ X Y, u = orient i (m+1) X Y ∧ Y < X ∧ X ≤ m+1 ∧ X-Y < x-y := by
  rcases trichotomy h i old cap with a|b|⟨_,_,X,Y,e,lt,le,_⟩
  · exact .inl a.2
  · exact .inr (.inl b.2.2)
  refine .inr (.inr ⟨X,Y,e,lt,le,?_⟩)
  rw [formula h i old cap] at e
  have r : residue g i m ≤ m := by cases i; exact Nat.le_refl _; exact h
  cases i <;> simp only [orient,Bool.false_eq_true,ite_false,ite_true,Frame.mk.injEq] at e <;> omega

def locked (u : Frame) := u.x = u.y ∨ ∃ m i, u = crest m i

theorem flip (low : ∀ m, g m ≤ m) (m : Nat) (i : Bool) :
    coupledTurn g (crest m i) = crest (m+1) (!i) := by
  have b : residue g i m ≤ m := by cases i; exact Nat.le_refl _; exact low m
  rw [crest,formula (low m) i (Nat.lt_succ_self m) (Nat.le_refl _)]
  have e := Nat.sub_eq_zero_of_le b
  have f := Nat.sub_eq_zero_of_le (Nat.le_succ_of_le b)
  rw [e,f]
  cases i <;> rfl

theorem alternating (low : ∀ m, g m ≤ m) (m n : Nat) (i : Bool) :
    Nat.repeat (coupledTurn g) n (crest m i) = crest (m+n) (Nat.repeat Bool.not n i) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change coupledTurn g (Nat.repeat _ n _) = _
    rw [ih,flip low]
    rfl

theorem silent (g : Nat → Nat) (m x n : Nat) :
    Nat.repeat (coupledTurn g) n ⟨m,x,x⟩ = ⟨m,x+n,x+n⟩ := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change coupledTurn g (Nat.repeat _ n _) = _
    rw [ih]
    simp only [coupledTurn,choice,(tied _).1,(tied _).2]
    rfl

private theorem front (f : Frame → Frame) (z : Frame) (n : Nat) :
    Nat.repeat f (n+1) z = Nat.repeat f n (f z) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

theorem settles (low : ∀ m, g m ≤ m) (i : Bool) {m x y : Nat}
    (old : y < x) (cap : x ≤ m+1) :
    ∃ n ≤ x-y, locked (Nat.repeat (coupledTurn g) n (orient i m x y)) := by
  suffices aux : ∀ k m x y : Nat, y < x → x ≤ m+1 → x-y ≤ k →
      ∃ n ≤ k, locked (Nat.repeat (coupledTurn g) n (orient i m x y)) from
    aux _ _ _ _ old cap (Nat.le_refl _)
  intro k
  induction k with
  | zero => intro a b c lt _ small; exact False.elim (Nat.not_le_of_gt (Nat.sub_pos_of_lt lt) small)
  | succ k ih =>
    intro a b c lt bound small
    rcases contracts (low a) i lt bound with rev|tie|⟨X,Y,e,l,h,d⟩
    · exact ⟨1,Nat.succ_le_succ (Nat.zero_le _),.inr ⟨_,_,rev⟩⟩
    · exact ⟨1,Nat.succ_le_succ (Nat.zero_le _),.inl tie⟩
    obtain ⟨n,le,ok⟩ := ih (a+1) X Y l (Nat.le_succ_of_le h) (by omega)
    refine ⟨n+1,Nat.succ_le_succ le,?_⟩
    rwa [front,e]

/-- For full retention and a lead at or below the pair level, every
step up to and including the tie is forced. This attains the bound. -/
theorem sharp {m x y : Nat} (cap : x ≤ m) (n : Nat) (ok : y+n ≤ x) :
    Nat.repeat (coupledTurn id) n (orient true m x y) =
      orient true (m+n) (x+n) (y+2*n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change coupledTurn id (Nat.repeat _ n _) = _
    rw [ih (by omega),formula (g:=id) (m:=m+n) (Nat.le_refl _) true
      (by omega) (by omega)]
    simp only [residue,ite_true,id_eq]
    congr 1 <;> omega

end UHM.Priority
