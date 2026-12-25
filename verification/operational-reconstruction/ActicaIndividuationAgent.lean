import ActicaIndividuationRepair
import ActicaIndividuationLocal
set_option autoImplicit false

namespace UHM.IndividuationBus

def valid (p : Pair) (x : Phases) := x.1 < p.1.period ∧ x.2 < p.2.period

/-- Local references may differ. The code is identical on both sides.
Only the sum of the two emissions is transmitted. -/
def regulate (p : Pair) (goal : Phases) :=
  cycle p (request goal.1) (request goal.2)

def horizon (p : Pair) := max p.1.period p.2.period

/-- At packet boundaries the common operation implements independent
local transitions, in either serial order. No address is sent on the bus. -/
theorem split (p : Pair) (sil : Private p) (goal x : Phases) :
    let l := IndividuationLocal.left (correct p.1) goal.1
    let r := IndividuationLocal.right (correct p.2) goal.2
    IndividuationLocal.Autonomous (IndividuationLocal.left (correct p.1))
      (IndividuationLocal.right (correct p.2)) ∧
    regulate p goal x = l (r x) ∧ regulate p goal x = r (l x) :=
  ⟨IndividuationLocal.localPair _ _,sil x _ _,sil x _ _⟩

/-- Product criterion, valid even when the phases are only partly
controllable. The largest required number of requests is bounded by
the larger number of phases minus one. -/
theorem targets (p : Pair) (sil : Private p) (lg : 0 < p.1.gain) (rg : 0 < p.2.gain)
    (x y : Phases) (vx : valid p x) (vy : valid p y) (h : Nat) (time : horizon p ≤ h+1) :
    iterate (regulate p y) x h = y ↔
    x.1 % divisor p.1 = y.1 % divisor p.1 ∧ x.2 % divisor p.2 = y.2 % divisor p.2 := by
  have a := Nat.le_trans (Nat.le_max_left _ _) time
  have b := Nat.le_trans (Nat.le_max_right _ _) time
  rw [← repair _ (Nat.zero_lt_of_lt vx.1) lg _ _ vx.1 vy.1 _ a,
      ← repair _ (Nat.zero_lt_of_lt vx.2) rg _ _ vx.2 vy.2 _ b,
      regulate,independent sil]
  exact ⟨fun e => ⟨congrArg Prod.fst e,congrArg Prod.snd e⟩,
    fun e => Prod.ext e.1 e.2⟩

/-- The same local rule can restore all pairs of valid memories after
arbitrary changes on either side. This is stronger than noninterference. -/
def Full (p : Pair) := Private p ∧ ∀ x y, valid p x → valid p y →
  iterate (regulate p y) x (horizon p - 1) = y

theorem characterized (p : Pair) (lm : 1 < p.1.period) (rm : 1 < p.2.period)
    (lg : 0 < p.1.gain) (rg : 0 < p.2.gain) :
    Full p ↔ Private p ∧ divisor p.1 = 1 ∧ divisor p.2 = 1 := by
  have h : horizon p ≤ horizon p - 1 + 1 := by omega
  constructor
  · rintro ⟨sil,all⟩
    have z : valid p (0,0) := ⟨Nat.zero_lt_of_lt lm,Nat.zero_lt_of_lt rm⟩
    have o : valid p (1,1) := ⟨lm,rm⟩
    have hit := (targets p sil lg rg _ _ o z _ h).mp (all _ _ o z)
    exact ⟨sil,Nat.eq_one_of_dvd_one (Nat.dvd_of_mod_eq_zero
      (hit.1.trans (Nat.zero_mod _))),Nat.eq_one_of_dvd_one
      (Nat.dvd_of_mod_eq_zero (hit.2.trans (Nat.zero_mod _)))⟩
  rintro ⟨sil,a,b⟩
  refine ⟨sil,fun x y vx vy => (targets p sil lg rg x y vx vy _ h).mpr ?_⟩
  rw [a,b]
  simp only [Nat.mod_one,and_self]

theorem tuned (m n : Nat) (pm : 1 < m) (pn : 1 < n) :
    Full (tune m n) ↔ Nat.gcd m n = 1 := by
  have sil := privateTune m n
  rw [residual] at sil ⊢
  rw [characterized _ pm pn (Nat.zero_lt_of_lt pn) (Nat.zero_lt_of_lt pm)]
  exact ⟨fun t => t.2.1,fun h => ⟨sil,h,(Nat.gcd_comm _ _).trans h⟩⟩

/-- An alternative emitter cannot evade a common period factor while
remaining invisible across the channel. -/
theorem unavoidable (p : Pair) (lm : 1 < p.1.period) (rm : 1 < p.2.period)
    (lg : 0 < p.1.gain) (rg : 0 < p.2.gain) (ok : Full p) :
    Nat.gcd p.1.period p.2.period = 1 := by
  obtain ⟨sil,a,_⟩ := (characterized p lm rm lg rg).mp ok
  apply Nat.eq_one_of_dvd_one
  rw [← a]
  exact Nat.dvd_gcd (Nat.gcd_dvd_left _ _)
    (Nat.dvd_trans (Nat.gcd_dvd_right _ _) ((silence p).mp sil).1)

end UHM.IndividuationBus
