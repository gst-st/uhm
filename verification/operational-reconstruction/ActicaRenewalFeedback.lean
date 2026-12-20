import ActicaSourceResponse
set_option autoImplicit false

/-! The response becomes the next command, while the signal renews
itself. No scale, observation map or cap occurs in this recursion.
Recurrence concerns only failures to follow the command's own renewal. -/
namespace UHM.Source.Feedback
variable {m : Table} {B i j d t : Nat}

def play (m : Table) (i j : Nat) : Nat → Nat
  | 0 => i
  | r+1 => m (play m i j r) (j+r)

def Tracks (m : Table) (i j : Nat) := ∀ a, m (i+a) (j+a) = i+a+1

def Recurs (m : Table) (B : Nat) :=
  ∀ i j, Tracks m i j ∨
    ∀ start, ∃ a, start ≤ a ∧ a < start+B ∧ m (i+a) (j+a) ≠ i+a+1

structure Local (m : Table) : Prop where
  sync : Synchronous m
  retain : Forward m
  command : ∀ {u v}, u ≤ v → ∀ x, m u x ≤ m v x
  signal : ∀ u, ∀ {x y}, x ≤ y → m u x ≤ m u y

structure Motion (m : Table) (B : Nat) : Prop extends Local m where
  width : 0 < B
  returns : Recurs m B

/-- A sufficient implementation, stronger than recurrence. Only the
truth of tracking has to cycles. The response magnitude may vary. -/
theorem periodic (pos : 0 < B)
    (period : ∀ x y, m (x+B) (y+B) = x+B+1 ↔ m x y = x+1) : Recurs m B := by
  intro i j
  let good (a : Nat) := m (i+a) (j+a) = i+a+1
  have move (x : Nat) : good (x+B) ↔ good x := by
    unfold good
    rw [← Nat.add_assoc,← Nat.add_assoc]
    exact period _ _
  have cycles (x k : Nat) : good (x+B*k) ↔ good x := by
    induction k with
    | zero => rw [Nat.mul_zero,Nat.add_zero]
    | succ k ih => rw [Nat.mul_succ,← Nat.add_assoc,move,ih]
  have check (s n : Nat) :
      (∀ x, s ≤ x → x < s+n → good x) ∨ ∃ x, s ≤ x ∧ x < s+n ∧ ¬good x := by
    induction n with
    | zero => exact Or.inl fun _ lo hi => False.elim (by omega)
    | succ n ih =>
      rcases ih with all|⟨a,lo,hi,bad⟩
      · by_cases ok : m (i+(s+n)) (j+(s+n)) = i+(s+n)+1
        · left
          intro x lo hi
          by_cases lt : x < s+n
          · exact all x lo lt
          rw [show x=s+n by omega]
          exact ok
        exact Or.inr ⟨s+n,by omega,by omega,ok⟩
      exact Or.inr ⟨a,lo,by omega,bad⟩
  have complete (s : Nat) (ok : ∀ x, s ≤ x → x < s+B → good x) : Tracks m i j := by
    intro x
    have far : s ≤ x+B*s := by
      have := Nat.mul_le_mul_right s (show 1 ≤ B from pos)
      rw [Nat.one_mul] at this
      omega
    let z := x+B*s-s
    have e := Nat.mod_add_div z B
    have eq : s+z%B+B*(z/B) = x+B*s := by unfold z at *;omega
    apply (cycles x s).mp
    rw [← eq,cycles]
    exact ok _ (by omega) (by have := Nat.mod_lt z pos;omega)
  rcases check 0 B with ok|⟨x,_,_,bad⟩
  · exact Or.inl (complete 0 ok)
  right
  intro s
  rcases check s B with ok|w
  · exact False.elim (bad (complete s ok x))
  exact w

abbrev Safe (m : Table) (d : Nat) := Tracks m d 0

theorem Motion.down (h : Motion m B) {e : Nat} (le : e ≤ d) (fixed : Safe m d) :
    Safe m e := by
  rcases h.returns e 0 with done|fail
  · exact done
  obtain ⟨a,lo,_,bad⟩ := fail d
  obtain eq := fixed (a+e-d)
  rw [Nat.zero_add,show d+(a+e-d)=e+a by omega] at eq
  have l := h.signal (e+a) (show a+e-d ≤ a by omega)
  have u := h.signal (e+a) (show a ≤ e+a by omega)
  rw [h.sync _] at u
  rw [Nat.zero_add] at bad
  exact False.elim (bad (by omega))

def gap (m : Table) (d j t : Nat) := play m (j+d) j t - (j+t)

theorem Motion.position (h : Motion m B) (d j t : Nat) :
    play m (j+d) j t = gap m d j t + (j+t) := by
  have above : j+t ≤ play m (j+d) j t := by
    induction t with
    | zero => rw [play];omega
    | succ t ih =>
      have := h.command ih (j+t)
      rw [h.sync _] at this
      rw [play]
      omega
  exact (Nat.sub_add_cancel above).symm

theorem Motion.step (h : Motion m B) (d j t : Nat) :
    m (gap m d j t + (j+t)) (j+t) = gap m d j (t+1)+(j+t)+1 := by
  have e := h.position d j (t+1)
  rw [play,h.position] at e
  exact e

theorem Motion.falls (h : Motion m B) (d j : Nat) {u v : Nat} (le : u ≤ v) :
    gap m d j v ≤ gap m d j u := by
  induction le with
  | refl => exact Nat.le_refl _
  | @step v _ ih =>
    have a := h.signal (gap m d j v + (j+v)) (show j+v ≤ gap m d j v+(j+v) by omega)
    rw [h.step,h.sync _] at a
    change gap m d j (v+1) ≤ _
    omega

theorem Motion.protects (h : Motion m B) {e : Nat} (safe : Safe m e) (le : e ≤ d)
    (j t : Nat) : e ≤ gap m d j t := by
  induction t with
  | zero => unfold gap;rw [play];omega
  | succ t ih =>
    have a := h.command (Nat.add_le_add_right ih (j+t)) (j+t)
    have f := safe (j+t)
    rw [Nat.zero_add] at f
    rw [h.step,f] at a
    omega

theorem start (m : Table) (d j : Nat) : gap m d j 0 = d := by
  unfold gap
  rw [play]
  omega

theorem Motion.drop (h : Motion m B) (d j t : Nat) (bad : ¬ Safe m (gap m d j t)) :
    gap m d j (t+B) < gap m d j t := by
  rcases h.returns (gap m d j t) 0 with done|fail
  · exact False.elim (bad done)
  obtain ⟨a,lo,hi,neq⟩ := fail (j+t)
  rw [Nat.zero_add] at neq
  by_cases lt : gap m d j (t+B) < gap m d j t
  · exact lt
  have const (r : Nat) (u : t ≤ r) (v : r ≤ t+B) : gap m d j r = gap m d j t :=
    Nat.le_antisymm (h.falls d j u) (Nat.le_trans (Nat.le_of_not_gt lt) (h.falls d j v))
  have e := h.step d j (a-j)
  rw [const (a-j) (by omega) (by omega),const (a-j+1) (by omega) (by omega),
    Nat.add_sub_cancel' (show j ≤ a by omega)] at e
  exact False.elim (neq e)

theorem Motion.settles (h : Motion m B) (d j t : Nat) (late : B*d ≤ t) :
    Safe m (gap m d j t) := by
  rcases h.returns (gap m d j t) 0 with done|fail
  · exact done
  have bad : ¬ Safe m (gap m d j t) := by
    obtain ⟨a,_,_,neq⟩ := fail 0
    exact fun f => neq (f a)
  have charge (r : Nat) (le : B*r ≤ t) : gap m d j (B*r) + r ≤ d := by
    induction r with
    | zero => rw [Nat.mul_zero,start];exact Nat.le_refl _
    | succ r ih =>
      rw [Nat.mul_succ] at le ⊢
      have b := ih (by omega)
      have := h.drop d j (B*r) (fun ok => bad (h.down (h.falls d j (by omega)) ok))
      omega
  have a := charge d late
  have b := h.falls d j late
  rw [show gap m d j t = 0 by omega]
  intro x
  rw [Nat.zero_add,h.sync _]

/-- Compute using one actual experiment, with no search over laws. -/
def core (m : Table) (B d : Nat) : Nat := gap m d 0 (B*d)

theorem Motion.greatest (h : Motion m B) (d : Nat) :
    Safe m (core m B d) ∧ core m B d ≤ d ∧ ∀ e, Safe m e → e ≤ d → e ≤ core m B d := by
  unfold core
  refine ⟨h.settles _ _ _ (Nat.le_refl _),?_,fun _ f le => h.protects f le _ _⟩
  exact Nat.le_trans (h.falls _ _ (Nat.zero_le _)) (Nat.le_of_eq (start _ _ _))

theorem Motion.basin (h : Motion m B) (d j t : Nat) (late : B*d ≤ t) :
    play m (j+d) j t = core m B d + (j+t) := by
  obtain ⟨s,l,best⟩ := h.greatest d
  have u := h.falls d j (Nat.zero_le t)
  rw [start] at u
  have eq := Nat.le_antisymm (best _ (h.settles _ _ _ late) u) (h.protects s l j t)
  rw [h.position,eq]

theorem Motion.cut (h : Motion m B) {d K : Nat} (le : d ≤ K) :
    core m B d = min d (core m B K) := by
  obtain ⟨a,b,u⟩ := h.greatest d
  obtain ⟨c,_,v⟩ := h.greatest K
  exact Nat.le_antisymm (Nat.le_min.mpr ⟨b,v _ a (Nat.le_trans b le)⟩)
    (u _ (h.down (Nat.min_le_right _ _) c) (Nat.min_le_left _ _))

/-- Below the diagonal only the lag of one can survive the first contact. -/
theorem Motion.lower (h : Motion m B) (lt : i < j) (t : Nat) :
    play m i j (t+1) = j+t ∨ play m i j (t+1) = j+t+1 := by
  have u (s : Nat) : play m i j s ≤ j+s := by
    induction s with
    | zero => rw [play];omega
    | succ s ih =>
      have := h.command ih (j+s)
      rw [h.sync _] at this
      rw [play];omega
  have := u t
  have a := h.retain (play m i j t) (j+t)
  have b := h.command this (j+t)
  rw [h.sync _] at b
  rw [play]
  by_cases e : m (play m i j t) (j+t) = j+t
  · exact Or.inl e
  exact Or.inr (by omega)

theorem Motion.stop (h : Motion m B) (lag : Tracks m 0 1) (lt : i < j) (t : Nat) :
    play m i j (t+1) = j+t := by
  have contact (a b : Nat) (l : a < b) : m a b = b := by
    have e := lag (b-1)
    rw [Nat.zero_add,show 1+(b-1)=b by omega,show b-1+1=b by omega] at e
    exact Nat.le_antisymm (Nat.le_trans (h.command (show a ≤ b-1 by omega) b)
      (Nat.le_of_eq e)) (h.retain _ _)
  induction t with
  | zero => exact contact _ _ lt
  | succ t ih => rw [play,ih,contact _ _ (by omega)]

theorem Motion.catchUp (h : Motion m B) (lost : ¬ Tracks m 0 1) (lt : i < j)
    (late : B ≤ t) : play m i j (t+1) = j+t+1 := by
  rcases h.returns 0 1 with ok|fail
  · exact False.elim (lost ok)
  obtain ⟨a,l,u,neq⟩ := fail j
  rw [Nat.zero_add, Nat.add_comm 1] at neq
  have join : play m i j (a-j+1+1) = j+(a-j+1+1) := by
    -- The first missed lock joins the diagonal permanently.
    rw [play]
    rcases h.lower lt (a-j) with wait|done
    · have k : j+(a-j)=a := by omega
      rw [wait,k,show j+(a-j+1)=a+1 by omega]
      have x := h.retain a (a+1)
      have y := h.command (Nat.le_succ a) (a+1)
      rw [h.sync _] at y
      omega
    rw [done,←Nat.add_assoc,h.sync _];omega
  have stay (z : Nat) (ge : a-j+1+1 ≤ z) : play m i j z = j+z := by
    induction ge with
    | refl => exact join
    | @step z _ ih =>
      change play m i j (z+1) = _
      rw [play,ih,h.sync _];omega
  exact stay _ (by omega)

/-- Undo elapsed common renewals after the first action, using a
bound on the waiting time for a loss, independent of the responses. -/
def effective (m : Table) (B i j : Nat) :=
  play m i j (B*(i-j+1)+1) - B*(i-j+1)

theorem Motion.above (h : Motion m B) (le : j ≤ i) :
    effective m B i j = j + 1 + core m B (i-j) := by
  have e := h.basin (i-j) j (B*(i-j+1)+1) (by rw [Nat.mul_succ];omega)
  rw [Nat.add_sub_cancel' le] at e
  unfold effective
  omega

theorem Motion.below (h : Motion m B) (lt : i < j) :
    (Tracks m 0 1 ∧ effective m B i j = j) ∨
    (¬ Tracks m 0 1 ∧ effective m B i j = j+1) := by
  unfold effective
  rw [Nat.sub_eq_zero_of_le (Nat.le_of_lt lt),Nat.mul_one]
  rcases h.returns 0 1 with ok|fail
  · exact Or.inl ⟨ok,by rw [h.stop ok lt];omega⟩
  have no : ¬ Tracks m 0 1 := by
    obtain ⟨a,_,_,neq⟩ := fail 0
    exact fun f => neq (f a)
  exact Or.inr ⟨no,by rw [h.catchUp no lt (Nat.le_refl _)];omega⟩

theorem Motion.stable (h : Motion m B) (i j n : Nat) (late : B*(i-j+1) ≤ n) :
    play m i j (n+1) = effective m B i j + n := by
  by_cases lt : i < j
  · rcases h.below lt with ⟨yes,e⟩|⟨no,e⟩
    · rw [h.stop yes lt,e]
    have l : B ≤ n := by rw [Nat.sub_eq_zero_of_le (Nat.le_of_lt lt),Nat.mul_one] at late;exact late
    rw [h.catchUp no lt l,e];omega
  have le : j ≤ i := by omega
  have e := h.basin (i-j) j (n+1) (by rw [Nat.mul_succ] at late;omega)
  rw [Nat.add_sub_cancel' le] at e
  rw [h.above le];omega

theorem Motion.independent (h : Motion m B) {D : Nat} (g : Motion m D) :
    effective m B = effective m D := by
  funext i j
  let r := B*(i-j+1)+D*(i-j+1)
  exact Nat.add_right_cancel ((h.stable i j r (by unfold r;omega)).symm.trans
    (g.stable i j r (by unfold r;omega)))

theorem Motion.unit (h : Motion m B) : Synchronous (effective m B) := by
  intro i
  have z := (h.greatest 0).2
  rw [h.above (Nat.le_refl i),Nat.sub_self]
  omega

theorem Motion.fw (h : Motion m B) : Forward (effective m B) := by
  intro i j
  rcases Nat.lt_or_ge i j with lt|le
  · rcases h.below lt with ⟨_,e⟩|⟨_,e⟩ <;> omega
  rw [h.above le]
  omega

theorem Motion.brake (h : Motion m B) :
    Brake (effective m B) ↔ Tracks m 0 1 := by
  constructor
  · rintro ⟨i,j,bad⟩
    rw [h.unit j] at bad
    rcases Nat.lt_or_ge i j with lt|le
    · rcases h.below lt with ⟨yes,_⟩|⟨_,e⟩
      · exact yes
      exact False.elim (Nat.ne_of_lt bad e)
    rw [h.above le] at bad
    exact False.elim (Nat.not_lt_of_ge (Nat.le_add_right _ _) bad)
  intro yes
  rcases h.below (show 0 < 1 from by decide) with ⟨_,e⟩|⟨no,_⟩
  · exact ⟨0,1,by rw [h.unit _,e];decide⟩
  exact False.elim (no yes)

theorem Motion.localRamp (h : Motion m B) (i j K : Nat) (bound : i-j ≤ K)
    (cond : j ≤ i ∨ Tracks m 0 1) :
    effective m B i j = ramp (core m B K+1) i j := by
  rcases Nat.lt_or_ge i j with lt|le
  · have yes := cond.resolve_left (Nat.not_le_of_gt lt)
    rcases h.below lt with ⟨_,e⟩|⟨no,_⟩
    · unfold ramp;omega
    exact False.elim (no yes)
  rw [h.above le,h.cut bound,ramp]
  omega

/-- No commutation is postulated, even at one coarse width. -/
theorem Motion.scale (h : Motion m B) {b : Nat} (wide : 1 < b) :
    Scale (effective m B) b b := by
  refine ⟨wide,fun i j s => ?_⟩
  have main (cond : j ≤ i ∨ Tracks m 0 1) :
      observe b s (run (effective m B) i j b) =
        effective m B (observe b s i) (observe b s j) := by
    let K := i+b+observe b s i
    let L := core m B K+1
    have p : 0 < L := Nat.zero_lt_succ _
    have path (t : Nat) (le : t ≤ b) :
        run (effective m B) i j t = run (ramp L) i j t := by
      induction t with
      | zero => rfl
      | succ t ih =>
        rw [run,run,h.unit.orbit,(ramp_sync p).orbit,ih (by omega)]
        apply h.localRamp _ _ _ (by unfold K;omega)
        exact cond.imp_left (fun l => by rw [ramp_run p];omega)
    rw [path b (Nat.le_refl _),(ramp_scale p wide).same]
    exact (h.localRamp (observe b s i) (observe b s j) K (by unfold K;omega)
      (cond.imp_left (fun le => Nat.div_le_div_right (Nat.add_le_add_right le s)))).symm
  rcases Nat.lt_or_ge i j with lt|le
  · rcases h.below lt with ⟨ok,_⟩|⟨no,_⟩
    · exact main (Or.inr ok)
    have glide (x y : Nat) (l : x ≤ y) : effective m B x y = y+1 := by
      rcases Nat.eq_or_lt_of_le l with rfl|st
      · exact h.unit x
      rcases h.below st with ⟨ok,_⟩|⟨_,e⟩
      · exact False.elim (no ok)
      exact e
    have path (n) : run (effective m B) i j n = j+n := by
      induction n with
      | zero => rfl
      | succ n ih => rw [run,h.unit.orbit,ih,glide _ _ (by omega)];omega
    have l : observe b s i ≤ observe b s j :=
      Nat.div_le_div_right (Nat.add_le_add_right (Nat.le_of_lt lt) s)
    rw [path,glide _ _ l]
    unfold observe
    rw [show j+b+s=j+s+b by omega,Nat.add_div_right _ (by omega : 0 < b)]
  exact main (Or.inl le)

theorem Motion.candidate (h : Motion m B) (lag : Tracks m 0 1) :
    Candidate 0 (effective m B) :=
  ⟨h.unit 0,⟨2,2,h.scale (by decide)⟩,h.brake.mpr lag⟩

end UHM.Source.Feedback
