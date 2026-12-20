import SourceOrigin
set_option autoImplicit false

/-! Here a probe need only report an ordered stage. The spacing and
phase of the readings are not inputs to the protocol. -/
namespace UHM.Source

def Synchronous (m : Table) := ∀ i, m i i = i+1

structure Survey (m : Table) (t : Nat) (q : Nat → Nat) : Prop where
  wide : 1 < t
  start : q 0 = 0
  ordered : ∀ x y, x ≤ y → q x ≤ q y
  reuse : ∀ i j s, q (run m i j t+s) = m (q (i+s)) (q (j+s))

variable {m : Table} {q : Nat → Nat} {t : Nat}

theorem Synchronous.orbit (h : Synchronous m) (i n : Nat) : address m i n = i+n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [address,h _,ih,Nat.add_assoc]

theorem Survey.cycle (h : Survey m t q) (sync : Synchronous m) (x : Nat) :
    q (x+t) = q x+1 := by
  have e := h.reuse x x 0
  rw [self,sync.orbit,Nat.add_zero,Nat.add_zero,sync _] at e
  exact e

private theorem firstPulse (q : Nat → Nat) (n : Nat) (hit : q n ≠ 0) :
    ∃ k, k ≤ n ∧ q k ≠ 0 ∧ ∀ j, j < k → q j = 0 := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    have earlier (x : Nat) : (∀ j, j < x → q j = 0) ∨ ∃ j, j < x ∧ q j ≠ 0 := by
      induction x with
      | zero => exact .inl (fun _ lt => False.elim (Nat.not_lt_zero _ lt))
      | succ x prev =>
        rcases prev with all|⟨j,lt,no⟩
        · by_cases e : q x = 0
          · left;intro j le
            by_cases eq : j=x
            · rw [eq,e]
            exact all _ (by omega)
          exact .inr ⟨x,by omega,e⟩
        exact .inr ⟨j,by omega,no⟩
    rcases earlier n with none|⟨j,lt,no⟩
    · exact ⟨n,Nat.le_refl _,hit,none⟩
    obtain ⟨k,l,e,f⟩ := ih j lt no
    exact ⟨k,by omega,e,f⟩

theorem Survey.phase (h : Survey m t q) (sync : Synchronous m) :
    ∃ r, r < t ∧ q = observe t r := by
  have pos : 0 < t := by have := h.wide;omega
  have endEq := h.cycle sync 0
  rw [Nat.zero_add,h.start] at endEq
  obtain ⟨k,le,no,before⟩ := firstPulse q t (by omega)
  have kp : 0 < k := Nat.pos_of_ne_zero (fun e => no (e ▸ h.start))
  refine ⟨t-k,by omega,?_⟩
  funext i
  induction i using Nat.strongRecOn with
  | ind i ih =>
    by_cases less : i < t
    · unfold observe
      by_cases past : i < k
      · rw [before i past,Nat.div_eq_of_lt (by omega)]
      have hi := h.ordered i t (by omega)
      have lo := h.ordered k i (by omega)
      rw [show q i=1 by omega]
      exact (Nat.div_eq_of_lt_le (by rw [Nat.one_mul];omega)
        (by rw [Nat.succ_mul,Nat.one_mul];omega)).symm
    have e := h.cycle sync (i-t)
    rw [Nat.sub_add_cancel (by omega),ih (i-t) (by omega)] at e
    rw [e]
    unfold observe
    rw [show i+(t-k)=(i-t+(t-k))+t by omega,Nat.add_div_right _ pos]

theorem Survey.scale (h : Survey m t q) (sync : Synchronous m) : Scale m t t := by
  have pos : 0 < t := by have := h.wide;omega
  obtain ⟨r,lt,out⟩ := h.phase sync
  have aligned (i : Nat) : q (t*i) = i := by
    rw [out]
    unfold observe
    rw [Nat.mul_add_div pos,Nat.div_eq_of_lt lt,Nat.add_zero]
  have move (x y : Nat) : m (q x+1) (q y+1) = m (q x) (q y)+1 := by
    rw [←h.cycle sync,←h.cycle sync,←h.reuse,h.cycle sync]
    have := h.reuse x y 0
    simp only [Nat.add_zero] at this
    rw [this]
  have shift (x y : Nat) : m (x+1) (y+1) = m x y+1 := by
    have := move (t*x) (t*y)
    rwa [aligned,aligned] at this
  have raise (x s : Nat) : q (x+(s+t-r)) = observe t s x+1 := by
    rw [out]
    unfold observe
    rw [show x+(s+t-r)+r=x+s+t by omega,Nat.add_div_right _ pos]
  refine ⟨h.wide,fun i j s => ?_⟩
  have a := h.reuse i j (s+t-r)
  rw [raise,raise,raise,shift] at a
  exact Nat.succ.inj a

theorem survey_iff (sync : Synchronous m) :
    Survey m t q ↔ Scale m t t ∧ ∃ r, r < t ∧ q = observe t r := by
  constructor
  · exact fun h => ⟨h.scale sync,h.phase sync⟩
  rintro ⟨h,r,lt,rfl⟩
  refine ⟨h.wide,by unfold observe;rw [Nat.zero_add,Nat.div_eq_of_lt lt],
    fun _ _ le => Nat.div_le_div_right (Nat.add_le_add_right le _),?_⟩
  intro i j s
  have := h.same i j (s+r)
  simpa only [observe,Nat.add_assoc] using this

/-- Collect one complete period of phase readings. -/
def total (q : Nat → Nat) (i : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => total q i n + q (i+n)

theorem window (q : Nat → Nat) (i n : Nat) :
    total q (i+1) n + q i = total q i n + q (i+n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [total,total,show i+1+n=i+(n+1) by omega]
    omega

theorem Survey.mass (a : Survey m t q) (sync : Synchronous m) (i : Nat) :
    total q i t = total q 0 t + i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    have eq := window q i t
    rw [a.cycle sync,ih] at eq
    omega

/-- Reading all phases at a *single* state is stronger than moving
the instrument along a trace. Construct a decoder, without choice. -/
theorem Survey.access (a : Survey m t q) (sync : Synchronous m)
    {X : Type} (port : Nat → X) :
    (∃ sample : X → Nat → Nat, ∀ i s, s < t → sample (port i) s = q (i+s)) ↔
    ∃ stage : X → Nat, ∀ i, stage (port i) = i := by
  constructor
  · rintro ⟨sample,ok⟩
    refine ⟨fun x => total (sample x) 0 t - total q 0 t,fun i => ?_⟩
    have sum (n : Nat) (le : n ≤ t) : total (sample (port i)) 0 n = total q i n := by
      induction n with
      | zero => rfl
      | succ n ih => rw [total,total,Nat.zero_add,ok i n le,ih (by omega)]
    change total (sample (port i)) 0 t - total q 0 t = i
    rw [sum t (Nat.le_refl _),a.mass sync]
    omega
  rintro ⟨stage,read⟩
  exact ⟨fun x s => q (stage x+s),fun i s _ => congrArg (fun j => q (j+s)) (read i)⟩

end UHM.Source
