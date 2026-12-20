import ActicaRenewalAccess
import ActicaRenewalModes
set_option autoImplicit false

namespace UHM.Source.Feedback
open UHM.SourceCases

/-- The advance allowance changes with the stage. -/
def variableRule (extra : Nat → Nat) (i j : Nat) :=
  max j (min (i+1) (j+1+extra j))

theorem variableLocal (extra : Nat → Nat) (binary : ∀ i, extra i ≤ 1) :
    Local (variableRule extra) := by
  refine ⟨fun i => ?_,fun i j => ?_,?_,?_⟩
  · unfold variableRule;omega
  · exact Nat.le_max_left _ _
  · intro i j le a
    unfold variableRule
    omega
  intro a i j le
  rcases Nat.eq_or_lt_of_le le with rfl|lt
  · exact Nat.le_refl _
  have := binary i
  unfold variableRule
  omega

def pulse := variableRule (fun j => j%2)

theorem pulseMotion : Motion pulse 2 := by
  refine ⟨variableLocal _ (fun i => by omega),by decide,periodic (by decide) ?_⟩
  intro i j
  simp only [pulse,variableRule]
  constructor <;> intro e <;> omega

theorem pulse_raw : ¬ ∃ b t, Scale pulse b t := by
  rintro ⟨_,_,s⟩
  exact (by decide : pulse 2 1 ≠ pulse 1 0+1) (s.shift 1 0)

theorem pulse_limit : effective pulse 2 = leastRule 0 := by
  have lock : Tracks pulse 0 1 := by
    intro i
    simp only [pulse,variableRule];omega
  funext i j
  unfold leastRule
  split
  · rename_i le
    obtain ⟨safe,_,_⟩ := pulseMotion.greatest (i-j)
    have e := safe 0
    change pulse _ 0 = _ at e
    change max 0 (min (core pulse 2 (i-j)+0+1) 1) = core pulse 2 (i-j)+0+1 at e
    rw [pulseMotion.above le]
    omega
  rename_i lt
  rcases pulseMotion.below (Nat.lt_of_not_ge lt) with ⟨_,e⟩|⟨no,_⟩
  · exact e
  exact False.elim (no lock)

/-- One lost opportunity suffices, at an arbitrarily late stage. -/
def once (k : Nat) := variableRule (fun j => if j = k then 0 else 1)

theorem late_loss (k : Nat) (g : Table) (s : Settles (once k) g) :
    ¬ ∃ b t, Scale g b t := by
  have loc : Local (once k) := variableLocal _ (by intro i;split <;> decide)
  intro scale
  have no := (loc.one_or_all s).mp scale
  have after : Tracks (once k) (1+(k+1)) (0+(k+1)) := by
    intro i
    simp only [once,variableRule]
    split <;> omega
  have e := no _ _ _ after k
  simp only [once,variableRule] at e
  split at e <;> omega

def onceModes (k : Nat) : Modes (once k) (k+2) where
  mode i := ⟨min i (k+1),by omega⟩
  next := by
    intro a b e
    have f := congrArg Fin.val e
    apply Fin.ext
    change min a (k+1) = min b (k+1) at f
    change min (a+1) (k+1) = min (b+1) (k+1)
    omega
  reads := by
    intro i j u v same e
    have f := congrArg Fin.val e
    change min j (k+1) = min v (k+1) at f
    simp only [once,variableRule]
    split <;> split <;> constructor <;> intro h <;> omega

theorem isolated (k : Nat) :
    ∃ g, Settles (once k) g ∧ ¬ ∃ b t, Scale g b t := by
  have loc : Local (once k) := variableLocal _ (by intro i;split <;> decide)
  obtain ⟨g,s,_⟩ := (onceModes k).dichotomy loc
  exact ⟨g,s,late_loss k g s⟩

/-- Actual production and A-4, with arbitrary required resource profile. -/
theorem sourceMotion (a : Nat → Nat) : Motion (leastRule 0) 1 := by
  have a4 : MathFoundations.Metatheory.DualActica13.SatA4 system := fun _ _ => rfl
  refine ⟨localDynamics (link a) ordered a4 retains ?_,by decide,periodic (by decide) ?_⟩
  · intro i u j e
    rw [closed,closed,ordered]
    rw [ordered] at e
    unfold leastRule
    split <;> split <;> omega
  intro i j
  unfold leastRule
  split <;> split <;> constructor <;> intro h <;> omega

theorem sound (a : Nat → Nat) : Sound (certificate a) (SourceCases.start a) := by
  intro i r v live
  change (if r = need a (trace a i).val then
    some (system.act (trace a i).val (trace a i).val) else none).isSome = true at live
  rw [fee] at live
  apply (accepts _ _ _).mpr
  split at live
  · assumption
  contradiction

theorem gate_fixed : effective (leastRule 0) 1 = leastRule 0 := by
  have step (i j t : Nat) : play (leastRule 0) i j (t+1) = leastRule 0 i j+t := by
    induction t with
    | zero => rfl
    | succ t ih =>
      rw [play,ih]
      unfold leastRule
      split <;> split <;> omega
  funext i j
  unfold effective
  rw [step,Nat.add_sub_cancel]

theorem sourceLag : Tracks (leastRule 0) 0 1 := by
  intro i
  unfold leastRule
  split <;> omega

theorem growth (a : Nat → Nat) (n A : Nat) (wide : n ≤ A) :
    (∃ w : Wiring (machine a) n,
      LawInterval.Congruent (dyn (leastRule 0)) (kernel (wired (certificate a) (SourceCases.start a) w).view) ∧
      Expands (population (leastRule 0) A (wired (certificate a) (SourceCases.start a) w))) ↔
    2 ≤ n ∧ ∀ i, n ≤ i → a i = a n := by
  have win := available (sourceMotion a) sourceLag (sound a) wide
  rw [gate_fixed] at win
  rw [win,← diagnose a n]
  exact ((link a).selection ordered (survey 2 0 (by decide) (by decide)) miss retains
    (cross a) n).symm

/-- The bench gets certified calibration inputs. The pulse source is the
raw cell port. Each lineage still needs its own successful supply. -/
theorem measured_growth (a : Nat → Nat) (n A T : Nat)
    (wide : n ≤ A) (late : A+1 ≤ T) :
    (∃ (w : Wiring (machine a) n) (tick : Fin (n+1) → Fin (n+1)) (total : Nat → Nat),
      let d := wired (certificate a) (SourceCases.start a) w
      LawInterval.Congruent (dyn (leastRule 0)) (kernel d.view) ∧
      (∀ i, tick (d.view i) = d.view (i+1)) ∧
      (∀ t, countOnBench (certificate a) (SourceCases.start a) w FirstSource.depth tick T A t =
        some (total t)) ∧ Expands total) ↔
    2 ≤ n ∧ ∀ i, n ≤ i → a i = a n := by
  have h := sourceMotion a
  have wire (i : Nat) :
      FirstSource.depth (sensor (certificate a) (SourceCases.start a) i) = i := by
    rw [reading]
    rfl
  have ready : 1*(A+1) ≤ T := by rwa [Nat.one_mul]
  rw [← growth a n A wide]
  constructor
  · rintro ⟨w,tick,total,comp,ok,eq,win⟩
    refine ⟨w,comp,?_⟩
    have e : total = population (leastRule 0) A (wired (certificate a) (SourceCases.start a) w) := by
      funext t
      have count := measured_population h (cross a) w FirstSource.depth wire tick ok T A t ready
      rw [gate_fixed] at count
      exact Option.some.inj ((eq t).symm.trans count)
    exact e ▸ win
  rintro ⟨w,comp,win⟩
  obtain ⟨tick,ok⟩ := ticker h sourceLag
    (d := wired (certificate a) (SourceCases.start a) w) (by rw [gate_fixed];exact comp)
  refine ⟨w,tick,_,comp,ok,?_,win⟩
  intro t
  have count := measured_population h (cross a) w FirstSource.depth wire tick ok T A t ready
  rwa [gate_fixed] at count

end UHM.Source.Feedback
