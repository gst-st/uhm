import ActicaYardstickUse
set_option autoImplicit false

/-! Growth can change the organization even when every child is a
perfect copy. Classify recurrence by reusing the one-carrier orbit.
The index is the number of participating carriers, not a time input. -/
namespace UHM.Yardstick
open IndividuationBus OwnGoal

def group (a : Cell) (k : Nat) : Cell := ⟨a.period,k*a.gain⟩

theorem shift (a : Cell) (k z : Nat) :
    pulse (group a k) z = response a z k := by
  simp only [group,pulse,response,hear,Nat.mul_one,Nat.mul_comm k]

theorem combine (a : Cell) (k d z : Nat) :
    pulse (group a (k+d)) z = pulse (group a d) (pulse (group a k) z) := by
  rw [shift,shift,shift]
  simp only [response,hear,Nat.mod_add_mod,Nat.mul_add,Nat.add_assoc]

theorem period (a : Cell) (k d x : Nat) (hx : x < a.period) :
    back (group a (k+d)) x = back (group a k) x ↔ span a ∣ d := by
  have h := (preimage (group a k) x _ hx
    (below (group a k) x (Nat.zero_lt_of_lt hx))).mpr rfl
  rw [eq_comm,← preimage (group a (k+d)) _ _ hx
        (below (group a k) x (Nat.zero_lt_of_lt hx)),writes,combine,
      (writes _ _ _).mp h,shift,returns _ _ _ hx]

def dominates (a : Cell) (x u v : Nat) :=
  ∀ n, budgets a x v n → budgets a x u n

theorem fullOrder (a : Cell) (k d x : Nat) (hx : x < a.period) :
    (∀ u v, u < a.period → v < a.period →
      (dominates (group a (k+d)) x u v ↔ dominates (group a k) x u v)) ↔
      span a ∣ d := by
  let old := group a k
  let fresh := group a (k+d)
  constructor
  · intro eq
    have po := below old x (Nat.zero_lt_of_lt hx)
    have pn := below fresh x (Nat.zero_lt_of_lt hx)
    have oldReady := (preimage old x _ hx po).mpr rfl
    have newReady := (preimage fresh x _ hx pn).mpr rfl
    have top : dominates old x (back old x) (back fresh x) :=
      fun n _ => ⟨0,Nat.zero_le _,oldReady⟩
    have keeps := (eq _ _ po pn).mpr top 0 ⟨0,Nat.zero_le _,newReady⟩
    apply (period a k d x hx).mp
    exact ((preimage fresh x _ hx po).mp ((zero _ _ _).mp keeps)).symm
  intro cycles u v _ _
  have same : pulse fresh = pulse old := by
    funext z
    change pulse (group a (k+d)) z = _
    rw [combine,shift a d]
    exact (returns a _ _ (Nat.mod_lt _ (Nat.zero_lt_of_lt hx))).mpr cycles
  unfold dominates budgets ready
  rw [same]

theorem still (a : Cell) (k x : Nat) (hx : x < a.period) :
    back (group a k) x = x ↔ span a ∣ k := by
  rw [eq_comm,← preimage (group a k) x x hx hx,writes,shift,returns _ _ _ hx]

/-- At every multiple of the single-carrier period the last write
takes no preparation from home. Every other phase is excluded for
every deadline, even with unlimited opportunities to prepare. -/
theorem collapse (a : Cell) (k x z : Nat) (hz : z < a.period)
    (h : span a ∣ k) (n : Nat) :
    budgets (group a k) x z n ↔ z = x := by
  have freeze : pulse (group a k) z = z := (shift _ _ _).trans ((returns _ _ _ hz).mpr h)
  have constant (i : Nat) : iterate (pulse (group a k)) z i = z := by
    induction i with
    | zero => rfl
    | succ i ih => rw [iterate,ih,freeze]
  constructor
  · rintro ⟨i,_,r⟩
    rw [constant,writes,freeze] at r
    exact r
  intro same
  exact ⟨0,Nat.zero_le _,(writes _ _ _).mpr (freeze.trans same)⟩

/-- At one more paid attachment a distinct phase again permits
an immediate reply, even if the previous controller had become
insensitive to every memory transplant. -/
theorem reopen (a : Cell) (k x : Nat) (hx : x < a.period)
    (h : span a ∣ k) (rich : 1 < span a) :
    ∃ z < a.period, (∀ n, ¬ budgets (group a k) x z n) ∧
      budgets (group a (k+1)) x z 0 := by
  let g := group a (k+1)
  have p : back g x < a.period := below g x (Nat.zero_lt_of_lt hx)
  refine ⟨back g x,p,fun n was => ?_,
    ⟨0,Nat.le_refl _,(preimage g x (back g x) hx p).mpr rfl⟩⟩
  have eq : back g x = x := (collapse a k x (back g x) p h n).mp was
  have next : span a ∣ k+1 := (still a (k+1) x hx).mp eq
  exact Nat.not_le_of_gt rich (Nat.le_of_dvd (Nat.succ_pos 0) ((Nat.dvd_add_right h).mp next))

end UHM.Yardstick
