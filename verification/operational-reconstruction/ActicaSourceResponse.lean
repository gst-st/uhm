import ActicaSourceInstrument
set_option autoImplicit false

/-! For forward sources the response at a single separation determines
all shorter experiments. Finite observers can distinguish exactly the
part of this profile that lies strictly below their first merger. -/
namespace UHM.Source

variable {m g : Table} {L k n b : Nat} {X R Y : Type}

def ramp (L : Nat) : Table := fun i j => max j (min (i+1) (j+L))

theorem ramp_forward (L : Nat) : Forward (ramp L) :=
  fun _ _ => Nat.le_max_left _ _

theorem ramp_sync (p : 0 < L) : Synchronous (ramp L) := by
  intro i
  unfold ramp
  omega

theorem ramp_run (p : 0 < L) (i j n : Nat) :
    run (ramp L) i j n = max j (min (i+n) (j+n*L)) := by
  induction n with
  | zero => rw [run,Nat.zero_mul];omega
  | succ n ih =>
    rw [run,ih,(ramp_sync p).orbit,Nat.succ_mul]
    unfold ramp
    omega

theorem ramp_scale (p : 0 < L) (wide : 1 < b) : Scale (ramp L) b b := by
  have pos : 0 < b := by omega
  refine ⟨wide,fun i j s => ?_⟩
  have mono {a c : Nat} (le : a ≤ c) : observe b s a ≤ observe b s c :=
    Nat.div_le_div_right (by omega)
  have lo (a c : Nat) : observe b s (min a c) = min (observe b s a) (observe b s c) := by
    rcases Nat.le_total a c with h|h
    · rw [Nat.min_eq_left h,Nat.min_eq_left (mono h)]
    rw [Nat.min_eq_right h,Nat.min_eq_right (mono h)]
  have hi (a c : Nat) : observe b s (max a c) = max (observe b s a) (observe b s c) := by
    rcases Nat.le_total a c with h|h
    · rw [Nat.max_eq_right h,Nat.max_eq_right (mono h)]
    rw [Nat.max_eq_left h,Nat.max_eq_left (mono h)]
  rw [ramp_run p,hi,lo,ramp]
  unfold observe
  rw [show i+b+s=i+s+b by omega,show j+b*L+s=j+s+b*L by omega,
    Nat.add_div_right _ pos,Nat.add_mul_div_left _ _ pos]

theorem ramp_candidate (p : 0 < L) : Candidate 0 (ramp L) := by
  refine ⟨ramp_sync p 0,⟨2,2,ramp_scale p (by decide)⟩,0,1,?_⟩
  unfold ramp
  omega

theorem Candidate.bounds (h : Candidate 0 m) (x : Nat) : 0 < m x 0 ∧ m x 0 ≤ x+1 := by
  obtain ⟨_,_,s⟩ := h.tested
  have edge := s.box x 0
  rw [Nat.max_eq_left (Nat.zero_le _),h.rate] at edge
  exact edge

theorem Candidate.profile (h : Candidate 0 m) {a c : Nat} (le : a ≤ c) :
    m a 0 = min (a+1) (m c 0) := by
  obtain ⟨_,_,s⟩ := h.tested
  have rate := h.rate
  have := h.bounds a
  have := s.left le 0
  by_cases done : m a 0 < a+1
  · have ray := (s.command (by omega)).ray (n := a) (by unfold lag;omega) c le
    unfold lag at ray
    omega
  omega

theorem Candidate.form (h : Candidate 0 m) (fw : Forward m) (i j : Nat) :
    m i j = if i < j then j else m (i-j) 0+j := by
  by_cases lt : i < j
  · rw [h.stall fw lt,ite_eq_left lt]
  obtain ⟨_,_,s⟩ := h.tested
  have eq := s.translate (i-j) 0 j
  rw [Nat.sub_add_cancel (by omega),Nat.zero_add] at eq
  rw [ite_eq_right lt,eq]

theorem Candidate.local_rule (h : Candidate 0 m) (fw : Forward m) (i j : Nat)
    (le : i-j ≤ k) : m i j = ramp (m k 0) i j := by
  have := h.bounds k
  rw [h.form fw,h.profile le,ramp]
  split <;> omega

theorem Candidate.saturated (h : Candidate 0 m) (fw : Forward m) (stop : m k 0 < k+1) :
    m = ramp (m k 0) := by
  funext i j
  rcases Nat.le_total (i-j) k with le|le
  · exact h.local_rule fw i j le
  have := h.profile le
  rw [h.form fw,ramp]
  split <;> omega

/-- Every finite comparison has a common finite realization. There is
no need to decide whether an infinite profile ever saturates. -/
theorem Candidate.all_widths (h : Candidate 0 m) (fw : Forward m)
    (wide : 1 < b) : Scale m b b := by
  obtain ⟨_,_,s⟩ := h.tested
  have sync : Synchronous m := fun i => by rw [s.diagonal,h.rate]
  refine ⟨wide,fun i j r => ?_⟩
  let K := i+b+observe b r i
  have p := (h.bounds K).1
  have path (a : Nat) (le : a ≤ b) : run m i j a = run (ramp (m K 0)) i j a := by
    induction a with
    | zero => rfl
    | succ a ih =>
      rw [run,run,sync.orbit,(ramp_sync p).orbit,ih (by omega)]
      exact h.local_rule fw _ _ (by unfold K;omega)
  rw [path b (Nat.le_refl _),(ramp_scale p wide).same]
  exact (h.local_rule fw _ _ (by unfold K;omega)).symm

def SameReport (read : Nat → Y) (m g : Table) :=
  ∀ i j, read (m i j) = read (g i j)

def Identifies (read : Nat → Y) (m : Table) :=
  ∀ g, Candidate 0 g → Forward g → SameReport read m g → m = g

theorem Candidate.truncate (h : Candidate 0 m) (fw : Forward m) (k i j : Nat) :
    min (m i j) k = min (ramp (min (m k 0) k) i j) k := by
  rw [h.form fw,ramp]
  rcases Nat.le_total (i-j) k with le|le
  · have := h.profile le
    split <;> omega
  have := h.profile le
  split <;> omega

/-- A single largest visible separation determines the observable
multiplication table, including in the case of a constant instrument. -/
theorem one_trial {read : Nat → Y}
    (cut : ∀ i j, read i = read j ↔ min i k = min j k)
    (h : Candidate 0 m) (fw : Forward m) (u : Candidate 0 g) (fg : Forward g) :
    SameReport read m g ↔ read (m k 0) = read (g k 0) := by
  refine ⟨fun eq => eq k 0,fun edge i j => (cut _ _).mpr ?_⟩
  rw [h.truncate fw k i j,u.truncate fg k i j,(cut _ _).mp edge]

theorem identifiable {read : Nat → Y}
    (cut : ∀ i j, read i = read j ↔ min i k = min j k)
    (h : Candidate 0 m) (fw : Forward m) :
    Identifies read m ↔ m k 0 < k := by
  constructor
  · intro unique
    by_cases visible : m k 0 < k
    · exact visible
    have alt (L : Nat) (p : 0 < L) (large : k ≤ L) : m = ramp L := by
      have u := ramp_candidate p
      have f := ramp_forward L
      apply unique _ u f
      apply (one_trial cut h fw u f).mpr
      apply (cut _ _).mpr
      unfold ramp
      omega
    have e := congrArg (fun z : Table => z (k+1) 0)
      ((alt (k+1) (by omega) (by omega)).symm.trans (alt (k+2) (by omega) (by omega)))
    change ramp (k+1) (k+1) 0 = ramp (k+2) (k+1) 0 at e
    unfold ramp at e
    omega
  intro below g u f eq
  have := (cut _ _).mp (eq k 0)
  have same : m k 0 = g k 0 := by omega
  exact (h.saturated fw (k := k) (by omega)).trans
    ((congrArg ramp same).trans (u.saturated f (k := k) (by omega)).symm)

theorem joint_iff [DecidableEq X] {port : Nat → X} {ok : Nat → R → Prop}
    (h : Candidate 0 m) (fw : Forward m) (base : Nat → R) (works : ∀ i, ok i (base i)) :
    (∃ d : Instrument m port ok n, Identifies (d.read ∘ port) m) ↔
    ∃ k, k ≤ n ∧ Visible port k ∧ Serves ok k ∧ m k 0 < k := by
  constructor
  · rintro ⟨d,id⟩
    obtain ⟨k,le,v,w,cut⟩ := d.necessary h fw
    exact ⟨k,le,v,w,(identifiable cut h fw).mp id⟩
  rintro ⟨k,le,v,⟨r,w⟩,below⟩
  let d := build h fw base works le v r w
  have cut (i j : Nat) : (d.read ∘ port) i = (d.read ∘ port) j ↔ min i k = min j k := by
    rw [← Fin.val_inj]
    exact (show decode port (port i) k = decode port (port j) k ↔ _ from
      by rw [decode_reads v,decode_reads v])
  exact ⟨d,(identifiable cut h fw).mpr below⟩

theorem ramp_boundary (p : 0 < L) :
    Identifies (fun i => min i k) (ramp L) ↔ L < k := by
  rw [identifiable (k := k) (fun _ _ => Iff.rfl) (ramp_candidate p) (ramp_forward L)]
  unfold ramp
  constructor <;> intro h <;> omega

def openRule : Table := fun i j => max j (i+1)

theorem open_case (h : Candidate 0 m) (fw : Forward m) :
    (∀ a, ¬ m a 0 < a+1) ↔ m = openRule := by
  constructor
  · intro full
    funext i j
    have := full (i-j)
    have := h.bounds (i-j)
    rw [h.form fw,openRule]
    split <;> omega
  rintro rfl a
  unfold openRule
  omega

theorem open_scale (wide : 1 < b) : Scale openRule b b := by
  have sync : Synchronous openRule := by intro i;unfold openRule;omega
  have steps (i j a : Nat) : run openRule i j (a+1) = max j (i+(a+1)) := by
    induction a with
    | zero => rfl
    | succ a ih => rw [run,ih,sync.orbit,openRule];omega
  have pos : 0 < b := by omega
  refine ⟨wide,fun i j s => ?_⟩
  have rt : run openRule i j b = max j (i+b) := by
    have := steps i j (b-1)
    rwa [Nat.sub_add_cancel (by omega : 1 ≤ b)] at this
  rw [rt,openRule,← show observe b s (i+b) = observe b s i+1 from by
    unfold observe;rw [show i+b+s=i+s+b by omega,Nat.add_div_right _ pos]]
  have mono {u v : Nat} (h : u ≤ v) : observe b s u ≤ observe b s v :=
    Nat.div_le_div_right (Nat.add_le_add_right h s)
  rcases Nat.le_total j (i+b) with le|le
  · rw [Nat.max_eq_right le,Nat.max_eq_right (mono le)]
  rw [Nat.max_eq_left le,Nat.max_eq_left (mono le)]

theorem open_blind (k : Nat) :
    Candidate 0 openRule ∧ Forward openRule ∧ ¬ Identifies (fun i => min i k) openRule := by
  have a : Candidate 0 openRule := ⟨rfl,⟨2,2,open_scale (by decide)⟩,0,1,by decide⟩
  have b : Forward openRule := fun _ _ => Nat.le_max_left _ _
  refine ⟨a,b,?_⟩
  rw [identifiable (k := k) (fun _ _ => Iff.rfl) a b]
  unfold openRule
  omega

/-- Removing the first slowdown leaves even a command-blind source. -/
theorem no_slowdown (wide : 1 < b) :
    Scale (fun _ j => j+1) b b ∧ ¬ Brake (fun _ j => j+1) := by
  have rt (i j n : Nat) : run (fun _ j => j+1) i j n = j+n := by
    induction n with
    | zero => rfl
    | succ n ih => rw [run,ih,Nat.add_assoc]
  refine ⟨⟨wide,fun i j s => ?_⟩,?_⟩
  · rw [rt]
    unfold observe
    rw [show j+b+s=j+s+b by omega,Nat.add_div_right _ (by omega : 0 < b)]
  rintro ⟨_,j,bad⟩
  exact Nat.lt_irrefl (j+1) bad

/-- Without retention, the command can overwrite the whole signal.
Parity is then a congruence with separated equal reports. -/
theorem rollback :
    let a : Table := fun i _ => i+1
    let r := fun i : Nat => i%2
    Candidate 0 a ∧ ¬ Forward a ∧ LawInterval.Congruent (dyn a) (kernel r) ∧
      r 0 = r 2 ∧ r 0 ≠ r 1 := by
  let a : Table := fun i _ => i+1
  have sync : Synchronous a := fun _ => rfl
  have scale : Scale a 2 2 := by
    refine ⟨by decide,fun i j s => ?_⟩
    change observe 2 s (address a i 1+1) = observe 2 s i+1
    rw [sync.orbit]
    unfold observe
    omega
  have more {i j : Nat} (e : i%2=j%2) : (i+1)%2=(j+1)%2 := by omega
  refine ⟨⟨rfl,⟨2,2,scale⟩,0,1,by decide⟩,fun h => ?_,?_,rfl,by decide⟩
  · exact (by decide : ¬ 2 ≤ 1) (h 0 2)
  exact ⟨⟨fun _ => rfl,fun e => Eq.symm e,fun e f => Eq.trans e f⟩,
    fun _ _ _ _ e _ => more e,fun _ _ e => more e⟩

end UHM.Source
