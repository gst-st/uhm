import ActicaAimTrace
set_option autoImplicit false

namespace UHM.Aim

variable {g : Nat → Nat} {w : Nat → Bool} {a b m : Nat}

private theorem positive_tally (u n : Nat) (h : 0 < tally w u n) :
    ∃ t, u+2 ≤ t ∧ t ≤ u+n+1 ∧ w t = true := by
  induction n with
  | zero => exact False.elim (Nat.lt_irrefl _ h)
  | succ n ih =>
    rw [tally] at h
    split at h
    · exact ⟨u+n+2,by omega,by omega,by assumption⟩
    obtain ⟨t,l,k,yes⟩ := ih h
    exact ⟨t,l,by omega,yes⟩

private theorem two_in_window (u n : Nat) (h : 1 < tally w u n) :
    ∃ x y, u+2 ≤ x ∧ x < y ∧ y ≤ u+n+1 ∧ w x = true ∧ w y = true := by
  induction n with
  | zero => exact False.elim (Nat.not_lt_zero _ h)
  | succ n ih =>
    rw [tally] at h
    split at h
    · obtain ⟨x,l,k,yes⟩ := positive_tally (w:=w) u n (by omega)
      exact ⟨x,u+n+2,l,by omega,by omega,yes,by assumption⟩
    obtain ⟨x,y,l,k,r,one,two⟩ := ih h
    exact ⟨x,y,l,k,by omega,one,two⟩

/-- A crossing requires two distinct thresholds observed in the
same completed recovery. Two disjoint observations need not suffice. -/
theorem opens_two (h : m < total g w m) :
    ∃ k < m, ∃ x y, g k+2 ≤ x ∧ x < y ∧ y ≤ k+1 ∧ w x = true ∧ w y = true := by
  induction m with
  | zero => exact False.elim (Nat.lt_irrefl _ h)
  | succ m ih =>
    rcases Nat.lt_or_ge m (total g w m) with prior|bound
    · obtain ⟨k,l,pair⟩ := ih prior
      exact ⟨k,Nat.lt_succ_of_lt l,pair⟩
    rw [total] at h
    have inc : 1 < tally w (g m) (m-g m) :=
      Nat.lt_of_not_ge fun le => Nat.not_lt_of_ge (Nat.add_le_add bound le) h
    have lo : g m ≤ m := by
      apply Nat.le_of_not_gt
      intro past
      rw [Nat.sub_eq_zero_of_le (Nat.le_of_lt past),tally] at inc
      exact Nat.not_lt_zero _ inc
    obtain ⟨x,y,l,t,r,one,two⟩ := two_in_window _ _ inc
    rw [Nat.add_sub_of_le lo] at r
    exact ⟨m,Nat.lt_succ_self _,x,y,l,t,r,one,two⟩

theorem one_port (unique : ∀ i j, 2 ≤ i → i < j → w i = true → w j = true → False)
    (g : Nat → Nat) (m : Nat) : total g w m ≤ m := by
  apply Nat.le_of_not_gt
  intro h
  obtain ⟨_,_,x,y,l,k,_,hx,hy⟩ := opens_two h
  exact unique x y (by omega) k hx hy

private theorem pair_tally (lo : 2 ≤ a) (lt : a < b)
    (ports : ∀ i, 2 ≤ i → (w i = true ↔ i = a ∨ i = b)) (n : Nat) :
    tally w 0 n = (if a ≤ n+1 then 1 else 0) + (if b ≤ n+1 then 1 else 0) := by
  induction n with
  | zero =>
    rw [tally,ite_eq_right (by omega : ¬ a ≤ 0+1),ite_eq_right (by omega : ¬ b ≤ 0+1)]
  | succ n ih =>
    have advance (t : Nat) :
        (if t ≤ n+1 then 1 else 0) + (if n+2 = t then 1 else 0) =
        (if t ≤ n+2 then 1 else 0) := by
      split <;> split <;> split <;> omega
    have who := ports (n+2) (by omega)
    have delta : (if w (n+2) then 1 else 0) =
        (if n+2 = a then 1 else 0) + (if n+2 = b then 1 else 0) := by
      by_cases x : n+2 = a
      · rw [ite_eq_left (who.mpr (.inl x)),ite_eq_left x,
          ite_eq_right (by omega : n+2 ≠ b)]
      by_cases y : n+2 = b
      · rw [ite_eq_left (who.mpr (.inr y)),ite_eq_left y,ite_eq_right x]
      rw [ite_eq_right (mt who.mp (fun h => h.elim x y)),ite_eq_right x,ite_eq_right y]
    rw [tally,ih,Nat.zero_add,delta,Nat.add_add_add_comm,advance,advance]

/-- Under a full reset a fixed threshold t ≥ 2 contributes once
per completed recovery from level t−1 onwards. -/
theorem pair_sum (lo : 2 ≤ a) (lt : a < b)
    (ports : ∀ i, 2 ≤ i → (w i = true ↔ i = a ∨ i = b)) (n : Nat) :
    total (fun _ => 0) w n = (n+1-a)+(n+1-b) := by
  induction n with
  | zero => rw [total]; omega
  | succ n ih =>
    rw [total,ih,Nat.sub_zero,pair_tally lo lt ports]
    split <;> split <;> omega

theorem sharp_pair (lo : 2 ≤ a) (lt : a < b)
    (ports : ∀ i, 2 ≤ i → (w i = true ↔ i = a ∨ i = b)) (n : Nat) :
    First (fun _ => 0) w n ↔ n = a+b-1 := by
  have cut (i : Nat) : i < total (fun _ => 0) w i ↔ a+b-1 ≤ i := by
    rw [pair_sum lo lt ports]
    constructor <;> intro h <;> omega
  constructor
  · intro h
    apply Nat.le_antisymm _ ((cut n).mp h.1)
    exact Nat.le_of_not_gt (fun k =>
      Nat.not_lt_of_ge (h.2 _ k) ((cut _).mpr (Nat.le_refl _)))
  rintro rfl
  exact ⟨(cut _).mpr (Nat.le_refl _),fun i k =>
    Nat.le_of_not_gt (fun hit => Nat.not_le_of_gt k ((cut i).mp hit))⟩

private theorem sub_total {v : Nat → Bool} (le : ∀ t, v t = true → w t = true)
    (g : Nat → Nat) (m : Nat) : total g v m ≤ total g w m := by
  have tally_le (u n : Nat) : tally v u n ≤ tally w u n := by
    induction n with
    | zero => exact Nat.le_refl 0
    | succ n ih =>
      rw [tally,tally]
      apply Nat.add_le_add ih
      split
      · rename_i h
        rw [ite_eq_left (le _ h)]
        exact Nat.le_refl _
      exact Nat.zero_le _
  induction m with
  | zero => exact Nat.le_refl 0
  | succ m ih =>
    rw [total,total]
    exact Nat.add_le_add ih (tally_le _ _)

private theorem first_below (h : m < total g w m) : ∃ n ≤ m, First g w n := by
  suffices p : (∃ n ≤ m, First g w n) ∨ (∀ k ≤ m, total g w k ≤ k) from
    p.resolve_right (fun k => Nat.not_lt_of_ge (k _ (Nat.le_refl _)) h)
  clear h
  induction m with
  | zero =>
    right
    intro k le
    rw [Nat.eq_zero_of_le_zero le]
    exact Nat.le_refl 0
  | succ m ih =>
    rcases ih with ⟨n,l,found⟩|bound
    · exact .inl ⟨n,by omega,found⟩
    rcases Nat.lt_or_ge (m+1) (total g w (m+1)) with yes|no
    · exact .inl ⟨_,Nat.le_refl _,yes,fun k l => bound k (Nat.le_of_lt_succ l)⟩
    right
    intro k le
    rcases Nat.lt_or_eq_of_le le with l|rfl
    · exact bound k (Nat.le_of_lt_succ l)
    exact no

/-- Additional ports can advance the first crossing. No two-port
assumption is needed for the upper bound. -/
theorem by_pair (lo : 2 ≤ a) (lt : a < b) (ha : w a = true) (hb : w b = true) :
    ∃ n ≤ a+b-1, First (fun _ => 0) w n := by
  let v (i : Nat) := decide (i = a ∨ i = b)
  have ports (i : Nat) : v i = true ↔ i = a ∨ i = b := decide_eq_true_iff
  have le (i : Nat) (mem : v i = true) : w i = true := by
    rcases (ports i).mp mem with rfl|rfl
    · exact ha
    exact hb
  have sharp := (sharp_pair lo lt (w:=v) (fun i _ => ports i) _).mpr rfl
  exact first_below (Nat.lt_of_lt_of_le sharp.1 (sub_total le _ _))

theorem crossing_iff (w : Nat → Bool) :
    (∃ n, First (fun _ => 0) w n) ↔
    ∃ a b : Nat, 2 ≤ a ∧ a < b ∧ w a = true ∧ w b = true := by
  constructor
  · rintro ⟨_,h⟩
    obtain ⟨_,_,a,b,l,k,_,ha,hb⟩ := opens_two h.1
    exact ⟨a,b,l,k,ha,hb⟩
  rintro ⟨a,b,l,k,ha,hb⟩
  obtain ⟨n,_,h⟩ := by_pair l k ha hb
  exact ⟨n,h⟩

end UHM.Aim
