import ActicaValueBlind
set_option autoImplicit false

namespace UHM.InternalValue

/-- The last zero run reuses the preceding block, preceded by one
new state. This is a finite-horizon control, not a proposed policy. -/
def wrap (N : Nat) (x : Fin (tri N+1)) : Fin (tri N+1) :=
  if h : x.val < tri N then ⟨x.val+1,Nat.succ_lt_succ h⟩
  else ⟨tri (N-1),Nat.lt_succ_of_le (mono (Nat.sub_le _ _))⟩

def index (N t : Nat) := Nat.repeat (wrap N) t ⟨0,Nat.zero_lt_succ _⟩

theorem linear (N t : Nat) (le : t ≤ tri N) : (index N t).val = t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    have e := ih (Nat.le_of_succ_le le)
    change (wrap N (index N t)).val = _
    rw [wrap,dite_eq_left (show (index N t).val < tri N by omega)]
    exact congrArg Nat.succ e

theorem reuse (n r : Nat) :
    index (n+1) (tri (n+1)+1+r) = index (n+1) (tri n+r) := by
  suffices start : index (n+1) (tri (n+1)+1) = index (n+1) (tri n) from
    propagate _ _ start r
  have e := linear (n+1) _ (Nat.le_refl _)
  change wrap (n+1) (index (n+1) (tri (n+1))) = _
  apply Fin.ext
  rw [wrap,dite_eq_right (show ¬ (index (n+1) (tri (n+1))).val < tri (n+1) by omega),
    linear _ _ (mono (Nat.le_succ n))]
  rfl

def emit (N : Nat) (x : Fin (tri N+1)) :=
  decide (x.val ∈ (List.range (N+1)).map (fun i => tri i+i))

theorem mark {N i r : Nat} (le : i ≤ N) (hi : r ≤ i)
    (small : tri i+r ≤ tri N) :
    emit N (index N (tri i+r)) = true ↔ r = i := by
  rw [emit,decide_eq_true_iff,linear _ _ small,List.mem_map]
  constructor
  · rintro ⟨j,_,eq⟩
    change tri j+j = tri i+r at eq
    rcases Nat.lt_trichotomy j i with l|e|g
    · have h := mono (show j+1 ≤ i from l)
      rw [plus] at h
      omega
    · subst j
      omega
    have h := mono (show i+1 ≤ j from g)
    rw [plus] at h
    omega
  rintro rfl
  exact ⟨_,List.mem_range.mpr (Nat.lt_succ_of_le le),rfl⟩

theorem upper (N : Nat) :
    BlindTrial (stream (wrap N) (emit N) ⟨0,Nat.zero_lt_succ _⟩) N := by
  apply (transcript _ _).mpr
  intro i le r hi
  change emit N (index N (tri i+r)) = true ↔ _
  rcases Nat.eq_or_lt_of_le le with e|lt
  · subst i
    cases r with
    | zero => exact mark (Nat.le_refl _) hi (Nat.le_refl _)
    | succ r =>
      cases N with
      | zero => exact False.elim (Nat.not_succ_le_zero _ hi)
      | succ n =>
        rw [show tri (n+1)+(r+1) = tri (n+1)+1+r by omega,reuse,
          mark (Nat.le_succ n) (Nat.le_of_succ_le_succ hi) (by rw [plus]; omega)]
        exact ⟨congrArg Nat.succ,Nat.succ.inj⟩
  have bound := mono (show i+1 ≤ N from lt)
  rw [plus] at bound
  exact mark le hi (by omega)

theorem no_finite_clock {M : Nat} (f : Fin M → Fin M) (a : Fin M → Bool) (x : Fin M) :
    ¬ Productive erased (fun t _ _ => stream f a x t) := by
  intro h
  have bound : ∀ n, n ≤ tri n := by
    intro n
    cases n with
    | zero => exact Nat.zero_le _
    | succ n => rw [plus]; omega
  have cap := lower (N := M) (next := f) (out := a) (x := x) (h _)
  exact Nat.not_succ_le_self _ (Nat.le_trans (Nat.succ_le_succ (bound M)) cap)

end UHM.InternalValue
