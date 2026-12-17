import InquirySelfMotion
set_option autoImplicit false

/-! Distinctions retained by the autonomous trace, versus distinctions
retained under every command. Both tests concern equality of readings,
so their conclusions are independent of the names of the outputs. -/
namespace OperationalNetwork.Inquiry.Resolution
open Routes SelfMotion
variable {X Y : Type}

def Responds (m : X → X → X) (q : X → Y) :=
  ∀ a x y, q x = q y → q (m a x) = q (m a y)

private theorem keep [DecidableEq X] {q : X → Y} {u v : X}
    (ok : ∀ x y, q x = q y → q (swap u v x) = q (swap u v y))
    {x y : X} (diff : x ≠ y) (eq : q x = q y) : q (swap u v x) = q x := by
  by_cases l : x = u
  · subst x
    rw [swap_left]
    by_cases r : y = v
    · exact r ▸ eq.symm
    have hs := ok u y eq
    rw [swap_left,swap_away diff.symm r] at hs
    exact hs.trans eq.symm
  by_cases r : x = v
  · subst x
    rw [swap_right]
    by_cases k : y = u
    · exact k ▸ eq.symm
    have hs := ok v y eq
    rw [swap_right,swap_away k diff.symm] at hs
    exact hs.trans eq.symm
  rw [swap_away l r]

theorem collapse [DecidableEq X] {m : X → X → X} {q : X → Y}
    (connected : Connected m) (edges : ∀ a, ∃ u v, m a = swap u v)
    (ok : Responds m q) {x y : X} (diff : x ≠ y) (eq : q x = q y)
    (z : X) : q z = q x := by
  have stop (a t : X) (h : q t = q x) : q (m a t) = q x := by
    obtain ⟨u,v,e⟩ := edges a
    have step := ok a
    rw [e] at step ⊢
    by_cases b : t = x
    · subst t
      exact keep step diff eq
    exact (keep step b h).trans h
  obtain ⟨w,rfl⟩ := connected x z
  suffices ∀ t, q t = q x → q (w.foldl (fun b a => m a b) t) = q x from this x rfl
  induction w with
  | nil => exact fun _ h => h
  | cons a w ih => exact fun t h => ih _ (stop a t h)

/-- The time series is complete for its own next reading. -/
def Predicts (q : Nat → Y) := ∀ i j, q i = q j → q (i+1) = q (j+1)

private theorem least [DecidableEq Y] (q : Nat → Y) (n : Nat) (pos : 0 < n)
    (hit : q n = q 0) : ∃ d, 0 < d ∧ d ≤ n ∧ q d = q 0 ∧
      ∀ k, 0 < k → k < d → q k ≠ q 0 := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases earlier : ∃ k, k < n ∧ (0 < k ∧ q k = q 0)
    · obtain ⟨k,lt,h,e⟩ := earlier
      obtain ⟨d,p,l,r,g⟩ := ih k lt h e
      exact ⟨d,p,Nat.le_trans l (Nat.le_of_lt lt),r,g⟩
    exact ⟨n,pos,Nat.le_refl _,hit,fun k p l e => earlier ⟨k,l,p,e⟩⟩

theorem clocks [DecidableEq Y] (q : Nat → Y) (n : Nat) (pos : 0 < n)
    (hit : q n = q 0) (ok : Predicts q) :
    ∃ d, 0 < d ∧ d ∣ n ∧ ∀ i j, q i = q j ↔ i % d = j % d := by
  obtain ⟨d,p,_,e,small⟩ := least q n pos hit
  have slide (i j : Nat) (h : q i = q j) (k : Nat) : q (i+k) = q (j+k) := by
    induction k with
    | zero => exact h
    | succ k ih => exact ok _ _ ih
  have turn (k : Nat) : q (d+k) = q k := by simpa only [Nat.zero_add] using slide d 0 e k
  have repeatD (m k : Nat) : q (d*m+k) = q k := by
    induction m with
    | zero => simp
    | succ m h => rw [Nat.mul_succ,Nat.add_comm _ d,Nat.add_assoc,turn,h]
  have reduce (i : Nat) : q i = q (i%d) := by
    simpa only [Nat.div_add_mod] using repeatD (i/d) (i%d)
  have earlier (i j : Nat) (lt : i < j) (l : j < d) (eq : q i = q j) : False := by
    have h := slide i j eq (d-i)
    rw [show i+(d-i) = d by omega,show j+(d-i) = d+(j-i) by omega,turn,e] at h
    exact small (j-i) (by omega) (by omega) h.symm
  have kernel (i j : Nat) : q i = q j ↔ i % d = j % d := by
    rw [reduce i,reduce j]
    constructor
    · intro h
      rcases Nat.lt_trichotomy (i%d) (j%d) with l|s|g
      · exact False.elim (earlier _ _ l (Nat.mod_lt _ p) h)
      · exact s
      exact False.elim (earlier _ _ g (Nat.mod_lt _ p) h.symm)
    exact congrArg q
  exact ⟨d,p,Nat.dvd_iff_mod_eq_zero.mpr ((kernel n 0).mp hit),kernel⟩

theorem realizes {n d : Nat} (div : d ∣ n) :
    Predicts (fun i => i % d) ∧ ∀ i j, i % n = j % n → i % d = j % d := by
  constructor
  · intro i j h
    change i % d = j % d at h
    change (i+1)%d = (j+1)%d
    rw [← Nat.mod_add_mod i d 1,h,Nat.mod_add_mod]
  intro i j h
  rw [← Nat.mod_mod_of_dvd i div,← Nat.mod_mod_of_dvd j div,h]

theorem visible [DecidableEq Y] (q : Nat → Y) (hit : q 35 = q 0) (ok : Predicts q) :
    ∃ d, (d = 1 ∨ d = 5 ∨ d = 7 ∨ d = 35) ∧ ∀ i j, q i = q j ↔ i % d = j % d := by
  obtain ⟨d,p,h,e⟩ := clocks q 35 (by decide) hit ok
  have divisors : (List.range 36).all (fun k => decide
      (0 < k → k ∣ 35 → k = 1 ∨ k = 5 ∨ k = 7 ∨ k = 35)) = true := by decide
  have le := Nat.le_of_dvd (by decide : 0 < 35) h
  have found := List.all_eq_true.mp divisors d (List.mem_range.mpr (by omega))
  exact ⟨d,of_decide_eq_true found p h,e⟩

end OperationalNetwork.Inquiry.Resolution
