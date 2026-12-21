import ActicaPhaseCriterion
set_option autoImplicit false

/-! A single return of an autonomous action. Compare the readings that
recognize the first k orbit points. For every nonempty proper prefix the
observed period is the true return time, even for the negative control. -/
namespace UHM.PhaseOrigin
open BondTree PhaseRequests PhaseCriterion ControlNetwork
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open InquirySource SelfTrace

variable {X O : Type} {F : X → X} {x : X} {n : Nat}

def Returns (F : X → X) (x : X) (n : Nat) :=
  0 < n ∧ Nat.repeat F n x = x ∧ ∀ j, 0 < j → j < n → Nat.repeat F j x ≠ x

def Least (n : Nat) (s : Nat → Bool) :=
  0 < n ∧ Period n s ∧ ∀ j, 0 < j → j < n → ¬ Period j s

def read (F : X → X) (x : X) (b : X → Bool) (t : Nat) := b (Nat.repeat F t x)

theorem compose (F : X → X) (x : X) (i j : Nat) :
    Nat.repeat F (i+j) x = Nat.repeat F j (Nat.repeat F i x) := by
  induction j with
  | zero => rfl
  | succ j ih => exact congrArg F ih

theorem period (h : Returns F x n) (b : X → Bool) : Period n (read F x b) := by
  intro t
  unfold read
  rw [Nat.add_comm t n,compose,h.2.1]

theorem separate (h : Returns F x n) {i j : Nat} (lt : i < j) (endj : j < n) :
    Nat.repeat F i x ≠ Nat.repeat F j x := by
  intro eq
  apply h.2.2 (i+(n-j)) (by omega) (by omega)
  rw [compose,eq,← compose,Nat.add_sub_of_le (Nat.le_of_lt endj),h.2.1]

variable [DecidableEq X]

def window (F : X → X) (x : X) (k : Nat) (y : X) :=
  (List.range k).any fun j => decide (Nat.repeat F j x = y)

theorem reads (h : Returns F x n) {k t : Nat} (ht : t < n) :
    read F x (window F x k) t = decide (t < k) := by
  apply Bool.eq_iff_iff.mpr
  simp only [read,window,List.any_eq_true,List.mem_range,decide_eq_true_eq]
  constructor
  · rintro ⟨j,b,p⟩
    by_cases a : t < k
    · exact a
    exact False.elim (separate h (by omega : j < t) ht p)
  exact fun a => ⟨t,a,rfl⟩

theorem minimal (h : Returns F x n) {k : Nat} (lo : 0 < k) (hi : k < n) :
    Least n (read F x (window F x k)) := by
  refine ⟨h.1,period h _,?_⟩
  intro d pos small p
  let i := k-d
  have a : i < k := by unfold i; omega
  have b : i+d < n := by unfold i; omega
  have c : ¬ i+d < k := by unfold i; omega
  have bad := p i
  rw [reads h b,reads h (Nat.lt_trans a hi),decide_eq_true a,decide_eq_false c] at bad
  contradiction

theorem total (h : Returns F x n) {k : Nat} (hk : k ≤ n) :
    weight n (read F x (window F x k)) = k := by
  rw [weight,asSum]
  let g (i : Nat) := (read F x (window F x k) (0+i)).toNat
  have aux (m : Nat) (le : m ≤ n) : ((List.range m).map g).sum = min m k := by
    induction m with
    | zero => simp
    | succ m ih =>
      have d : g m = (decide (m < k)).toNat := by
        unfold g; rw [Nat.zero_add,reads h le]
      rw [List.range_succ,List.map_append,List.sum_append,ih (by omega)]
      simp only [List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,Nat.add_zero,d]
      by_cases lt : m < k
      · rw [decide_eq_true lt,Bool.toNat_true]; omega
      rw [decide_eq_false lt,Bool.toNat_false]; omega
  exact (aux n (Nat.le_refl _)).trans (Nat.min_eq_right hk)

/-- Both readouts below have exactly the same least period. Only the
second gives selective compatibility at equal request size. -/
theorem threshold (h : Returns F x n) :
    (∃ b, Least n (read F x b) ∧ Unequal (sites n) (allowed (read F x b))) ↔ 4 ≤ n := by
  constructor
  · rintro ⟨b,_,mix⟩
    obtain ⟨p,q⟩ := (criterion h.1 (period h b)).mp mix
    omega
  intro big
  refine ⟨window F x 2,minimal h (by decide) (by omega),?_⟩
  rw [criterion h.1 (period h _),total h (by omega)]
  exact ⟨Nat.le_refl _,big⟩

theorem blind (h : Returns F x n) (two : 2 ≤ n) :
    Least n (read F x (window F x 1)) ∧
      ¬ Unequal (sites n) (allowed (read F x (window F x 1))) := by
  refine ⟨minimal h (by decide) (by omega),?_⟩
  rw [criterion h.1 (period h _),total h (by omega)]
  exact fun h => (by decide : ¬ 2 ≤ (1:Nat)) h.1

/-- No reinitialization, branching law or additional source clock.
The actic and certified histories agree pointwise, hence every requested
offset is evaluated on the very same production history. -/
theorem coupled (F : X → X) (x : X) (label : X → O) (inv : ∀ y, label (F y) = label y)
    (b : X → Bool) (h : Returns F x n) :
    let R := Rooted.rooted F x
    let z : State (Rooted.realization F label) := ⟨x,trivial⟩
    let run := fun t => (Nat.repeat (update (Rooted.certificate F label inv)) t z).val
    SatAll13Act R ∧ SatA5_inj R ∧
      (∀ t, Nat.repeat (fun v => R.act v v) t (Loom.loc x) = Loom.loc (run t)) ∧
      (∀ q : Samples n, allowed (read F x b) q = true ↔
        ∃ t, ∀ i, q i = true → b (run (t+i.val)) = true) := by
  intro R z run
  obtain ⟨sat,inj,_⟩ := Rooted.axioms F x
  have e : run = fun t => Nat.repeat F t x := funext fun t => (Rooted.same F x label inv t).1
  refine ⟨sat,inj,fun t => (Rooted.same F x label inv t).2,fun q => ?_⟩
  rw [complete h.1 (period h b),e]
  rfl

end UHM.PhaseOrigin
