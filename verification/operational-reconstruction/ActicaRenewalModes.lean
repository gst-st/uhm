import ActicaLastLoss
set_option autoImplicit false

/-! Finite internal context for the single test "did the response
follow the autonomous command?". Stage values remain unbounded and
response magnitudes need not repeat. A transient is allowed. -/
namespace UHM.Source.Feedback

variable {m : Table} {N p q : Nat}

structure Modes (m : Table) (N : Nat) where
  mode : Nat → Fin N
  next : ∀ a b, mode a = mode b → mode (a+1) = mode (b+1)
  reads : ∀ i j u v, i+v = u+j → mode j = mode v →
    (m i j = i+1 ↔ m u v = u+1)

theorem Modes.loop (d : Modes m N) :
    ∃ a b, a < b ∧ b ≤ N ∧ d.mode a = d.mode b := by
  by_cases hit : ∃ a b : Fin (N+1), a.val < b.val ∧ d.mode a.val = d.mode b.val
  · obtain ⟨a,b,l,e⟩ := hit
    exact ⟨a.val,b.val,l,by omega,e⟩
  exfalso
  apply noInjection N (fun i => (d.mode i).val) (fun i => (d.mode i).isLt)
  intro i j li lj same
  have eq : d.mode i = d.mode j := Fin.ext same
  rcases Nat.lt_trichotomy i j with lt|e|gt
  · exact False.elim (hit ⟨⟨i,Nat.lt_succ_of_le li⟩,⟨j,Nat.lt_succ_of_le lj⟩,lt,eq⟩)
  · exact e
  exact False.elim (hit ⟨⟨j,Nat.lt_succ_of_le lj⟩,⟨i,Nat.lt_succ_of_le li⟩,gt,eq.symm⟩)

def tail (m : Table) (p : Nat) : Table := fun i j => m (i+p) (j+p) - p

theorem Modes.after (d : Modes m N) (h : Local m) (lt : p < q)
    (eq : d.mode p = d.mode q) : Motion (tail m p) (q-p) := by
  have e (a : Nat) : d.mode (a+p) = d.mode (a+q) := by
    induction a with
    | zero => simpa only [Nat.zero_add] using eq
    | succ a ih => rw [Nat.succ_add,Nat.succ_add];exact d.next _ _ ih
  refine ⟨⟨?_,?_,?_,?_⟩,by omega,periodic (by omega) ?_⟩
  · intro i
    rw [tail,h.sync]
    omega
  · intro i j
    unfold tail
    have := h.retain (i+p) (j+p)
    omega
  · intro i j le a
    exact Nat.sub_le_sub_right (h.command (Nat.add_le_add_right le p) (a+p)) p
  · intro a i j le
    exact Nat.sub_le_sub_right (h.signal (a+p) (Nat.add_le_add_right le p)) p
  intro i j
  have test := d.reads (i+p) (j+p) (i+q) (j+q) (by omega) (e j)
  unfold tail
  rw [show i+(q-p)+p=i+q by omega,show j+(q-p)+p=j+q by omega]
  constructor
  · intro a
    have := test.mpr (by omega)
    omega
  intro a
  have := test.mp (by omega)
  omega

def resumed (m : Table) (p i j : Nat) := play m i j (p+1) - p

theorem Local.resume (h : Local m) (i j p t : Nat) :
    play m i j (p+1+t) = play (tail m p) (resumed m p i j) (j+1) t + p := by
  induction t with
  | zero =>
    have a := h.retain (play m i j p) (j+p)
    change play m i j (p+1) = resumed m p i j + p
    unfold resumed
    rw [play]
    omega
  | succ t ih =>
    rw [← Nat.add_assoc,play,ih,play,tail,
      show j+(p+1+t)=j+1+t+p by omega]
    exact (Nat.sub_add_cancel (Nat.le_trans (Nat.le_add_left _ _)
      (h.retain _ _))).symm

/-- The transient affects the input to the limiting experiment. It is
executed, never erased or used to restart both inputs from scratch. -/
def result (m : Table) (p B i j : Nat) :=
  effective (tail m p) B (resumed m p i j) (j+1) - 1

theorem Modes.settled (d : Modes m N) (h : Local m) (lt : p < q)
    (eq : d.mode p = d.mode q) : Settles m (result m p (q-p)) := by
  have body := d.after h lt eq
  intro i j
  let a := resumed m p i j
  let wait := (q-p)*(a-(j+1)+1)
  refine ⟨p+1+wait,fun t late => ?_⟩
  have e := h.resume i j p (t-(p+1)+1)
  rw [body.stable _ _ _ (by change wait ≤ _;omega),
    show p+1+(t-(p+1)+1)=t+1 by omega] at e
  have bound := body.fw (resumed m p i j) (j+1)
  unfold result
  omega

theorem Modes.dichotomy (d : Modes m N) (h : Local m) :
    ∃ g, Settles m g ∧ ((∃ b t, Scale g b t) ↔ NoLastLoss m) ∧
      (NoLastLoss m ↔ ∀ b, 1 < b → Scale g b b) := by
  obtain ⟨p,q,lt,_,eq⟩ := d.loop
  have s := d.settled h lt eq
  exact ⟨_,s,h.one_or_all s,h.criterion s⟩

/-- Reversible phase dynamics eliminates the transient. -/
theorem Modes.reversible (d : Modes m N) (h : Local m)
    (back : ∀ i j, d.mode (i+1) = d.mode (j+1) → d.mode i = d.mode j) :
    ∃ B, B ≤ N ∧ Motion m B := by
  obtain ⟨p,q,lt,le,eq⟩ := d.loop
  have strip (a b : Nat) (same : d.mode a = d.mode (b+a)) : d.mode 0 = d.mode b := by
    induction a with
    | zero => exact same
    | succ a ih => exact ih (back _ _ same)
  have yes := strip p (q-p) (by rw [Nat.sub_add_cancel (Nat.le_of_lt lt)];exact eq)
  have a := d.after h (show 0 < q-p by omega) yes
  have e : tail m 0 = m := by funext i j;unfold tail;rfl
  rw [e,Nat.sub_zero] at a
  exact ⟨_,by omega,a⟩

/-- Under finite context the qualitative obstruction is also enough
to obtain a uniform execution time. No reversibility assumption. -/
theorem Modes.bounded (d : Modes m N) (h : Local m) :
    NoLastLoss m ↔ ∃ B, B ≤ N ∧ Motion m B := by
  constructor
  · intro no
    obtain ⟨p,q,lt,le,eq⟩ := d.loop
    have a := d.after h lt eq
    have exactTail (i j : Nat) :
        tail m p i j = i+1 ↔ m (i+p) (j+p) = i+p+1 := by
      unfold tail
      constructor <;> intro e <;> omega
    refine ⟨q,le,h,by omega,fun i j => ?_⟩
    rcases a.returns i j with locked|fail
    · left
      apply no i j p
      intro x
      rw [show i+p+x=i+x+p by omega,show j+p+x=j+x+p by omega]
      exact (exactTail _ _).mp (locked x)
    right
    intro s
    obtain ⟨x,l,u,e⟩ := fail s
    refine ⟨x+p,by omega,by omega,fun yes => e ((exactTail _ _).mpr ?_)⟩
    rwa [Nat.add_assoc,Nat.add_assoc j]
  rintro ⟨B,_,a⟩ i j s locked
  rcases a.returns i j with ok|fail
  · exact ok
  obtain ⟨x,l,_,e⟩ := fail s
  have contra := locked (x-s)
  rw [Nat.add_assoc,Nat.add_assoc j,Nat.add_sub_cancel' l] at contra
  exact False.elim (e contra)

end UHM.Source.Feedback
