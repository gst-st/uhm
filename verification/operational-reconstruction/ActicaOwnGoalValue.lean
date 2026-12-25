import ActicaIndividuationBus
import ActicaValueSign
set_option autoImplicit false

/-! Compare the windows available after moving once or holding still.
The same readiness test is used for every horizon. Control decisions
observe the current state, with no input for the eventual deadline. -/
namespace UHM.OwnGoal
open IndividuationBus InternalValue

variable {X : Type} (f : X → X) (ready : X → Prop)

def window (z : X) (n : Nat) := ∃ k ≤ n, ready (iterate f z k)

theorem later (z : X) (n : Nat) : iterate f z (n+1) = iterate f (f z) n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

theorem zero (z : X) : window f ready z 0 ↔ ready z := by
  constructor
  · rintro ⟨k,h,ok⟩
    rw [Nat.eq_zero_of_le_zero h] at ok
    exact ok
  exact fun ok => ⟨0,Nat.le_refl _,ok⟩

theorem next (z : X) (n : Nat) :
    window f ready z (n+1) ↔ ready z ∨ window f ready (f z) n := by
  constructor
  · rintro ⟨_|k,le,ok⟩
    · exact .inl ok
    exact .inr ⟨k,Nat.le_of_succ_le_succ le,(later f z k) ▸ ok⟩
  rintro (ok|⟨k,le,ok⟩)
  · exact ⟨0,Nat.zero_le _,ok⟩
  exact ⟨k+1,Nat.succ_le_succ le,(later f z k).symm ▸ ok⟩

private theorem extend (z : X) (n : Nat) :
    window f ready z n → window f ready z (n+1) :=
  fun ⟨k,le,ok⟩ => ⟨k,Nat.le_succ_of_le le,ok⟩

theorem retreat (z : X) :
    More (window f ready z) (window f ready (f z)) ↔ ready z ∧ ¬ ready (f z) := by
  constructor
  · rintro ⟨_,n,yes,no⟩
    exact ⟨((next f ready z n).mp (extend f ready z n yes)).resolve_right no,
      fun h => no ⟨0,Nat.zero_le _,h⟩⟩
  rintro ⟨ok,bad⟩
  exact ⟨fun _ _ => ⟨0,Nat.zero_le _,ok⟩,0,(zero f ready z).mpr ok,
    fun h => bad ((zero f ready _).mp h)⟩

/-- Only finite prefixes are searched. Eventual readiness need not
be decidable. -/
private theorem boundary [DecidablePred ready] (z : X) (bad : ¬ ready z) (n : Nat)
    (yes : window f ready z n) :
    ∃ k, window f ready (f z) k ∧ ¬ window f ready z k := by
  induction n with
  | zero => exact False.elim (bad ((zero f ready _).mp yes))
  | succ n ih =>
    have dec : Decidable (window f ready z n) := by unfold window; infer_instance
    cases dec with
    | isTrue h => exact ih h
    | isFalse h => exact ⟨n,((next f ready _ _).mp yes).resolve_left bad,h⟩

theorem advance [DecidablePred ready] (z : X) :
    More (window f ready (f z)) (window f ready z) ↔
      ¬ ready z ∧ ∃ n, window f ready z n := by
  constructor
  · rintro ⟨_,n,yes,no⟩
    exact ⟨fun h => no ⟨0,Nat.zero_le _,h⟩,n+1,(next f ready _ _).mpr (.inr yes)⟩
  rintro ⟨bad,n,yes⟩
  exact ⟨fun k h => ((next f ready z k).mp (extend f ready z k h)).resolve_left bad,
    boundary f ready z bad n yes⟩

theorem neutral [DecidablePred ready] (z : X) :
    (∀ n, window f ready (f z) n ↔ window f ready z n) ↔
      (ready z ∧ ready (f z)) ∨ ¬ ∃ n, window f ready z n := by
  constructor
  · intro eq
    by_cases ok : ready z
    · exact .inl ⟨ok,(zero f ready _).mp ((eq 0).mpr ((zero f ready _).mpr ok))⟩
    right
    intro yes
    obtain ⟨n,p,q⟩ := ((advance f ready z).mpr ⟨ok,yes⟩).2
    exact q ((eq n).mp p)
  rintro (⟨ok,also⟩|never) n
  · exact iff_of_true ⟨0,Nat.zero_le _,also⟩ ⟨0,Nat.zero_le _,ok⟩
  exact iff_of_false (fun h => never ⟨n+1,(next f ready _ _).mpr (.inr h)⟩)
    (fun h => never ⟨n,h⟩)

/-- At the exact deadline the policy must be ready precisely when
some earlier or current point of the free orbit was ready. -/
def Realizes (g : X → X) := ∀ z n, ready (iterate g z n) ↔ window f ready z n

theorem continuation (g : X → X) :
    Realizes f ready g ↔ ∀ z n, window f ready (g z) n ↔ window f ready z (n+1) := by
  constructor
  · intro h z n
    rw [← h,← h,later]
  intro h z n
  induction n generalizing z with
  | zero => exact (zero f ready z).symm
  | succ n ih => rw [later,ih,h]

def pursue [DecidablePred ready] (z : X) := if ready z then z else f z

theorem attain [DecidablePred ready] (z : X) (n : Nat) :
    ready (iterate (pursue f ready) z n) ↔ window f ready z n := by
  suffices Realizes f ready (pursue f ready) from this z n
  apply (continuation f ready _).mpr
  intro x k
  rw [next,pursue]
  split
  · rename_i ok
    exact iff_of_true ⟨0,Nat.zero_le _,ok⟩ (.inl ok)
  rename_i bad
  exact ⟨Or.inr,fun h => h.resolve_left bad⟩

/-- At a strict comparison even a transition specified without
exposing its action bit must agree with the preferred successor. -/
theorem forced (g : X → X) (legal : ∀ z, g z = z ∨ g z = f z)
    (ok : Realizes f ready g) (z : X) :
    (More (window f ready (f z)) (window f ready z) → g z = f z) ∧
    (More (window f ready z) (window f ready (f z)) → g z = z) := by
  have h := (continuation f ready g).mp ok z
  rcases legal z with e|e <;> rw [e] at h
  · refine ⟨?_,fun _ => e⟩
    rintro ⟨_,k,yes,no⟩
    exact False.elim (no ((h k).mpr ((next f ready _ _).mpr (.inr yes))))
  refine ⟨fun _ => e,?_⟩
  rintro ⟨_,k,yes,no⟩
  exact False.elim (no ((h k).mpr (extend f ready _ _ yes)))

theorem uniqueStrict [DecidablePred ready] (g : X → X) (legal : ∀ z, g z = z ∨ g z = f z)
    (ok : Realizes f ready g) (z : X)
    (sign : More (window f ready (f z)) (window f ready z) ∨
      More (window f ready z) (window f ready (f z))) :
    g z = pursue f ready z := by
  obtain ⟨go,stay⟩ := forced f ready g legal ok z
  rcases sign with a|b
  · rw [go a,pursue,ite_eq_right ((advance f ready z).mp a).1]
  rw [stay b,pursue,ite_eq_left ((retreat f ready z).mp b).1]

/-- True selects the free move. False holds the state. -/
def choose (go : X → Bool) (z : X) := if go z then f z else z

theorem optimal [DecidablePred ready] (go : X → Bool) :
    Realizes f ready (choose f go) ↔ ∀ z,
      (More (window f ready (f z)) (window f ready z) → go z = true) ∧
      (More (window f ready z) (window f ready (f z)) → go z = false) := by
  rw [continuation]
  constructor
  · intro h z
    constructor
    · rintro ⟨_,k,yes,no⟩
      have w := (h z k).mpr ((next f ready _ _).mpr (.inr yes))
      unfold choose at w
      split at w
      · assumption
      exact False.elim (no w)
    rintro ⟨_,k,yes,no⟩
    have w := (h z k).mpr (extend f ready _ _ yes)
    unfold choose at w
    split at w
    · exact False.elim (no w)
    exact Bool.eq_false_iff.mpr (by assumption)
  intro h z n
  unfold choose
  split
  · rename_i step
    rw [next]
    refine ⟨Or.inr,?_⟩
    rintro (ok|w)
    · by_cases also : ready (f z)
      · exact ⟨0,Nat.zero_le _,also⟩
      exact False.elim (Bool.false_ne_true
        (((h z).2 ((retreat f ready _).mpr ⟨ok,also⟩)).symm.trans step))
    exact w
  rename_i hold
  refine ⟨extend f ready z n,fun w => ?_⟩
  by_cases ok : ready z
  · exact ⟨0,Nat.zero_le _,ok⟩
  exact False.elim (hold ((h z).1 ((advance f ready _).mpr ⟨ok,n+1,w⟩)))

theorem tied [DecidablePred ready] (z : X) :
    (¬ More (window f ready (f z)) (window f ready z) ∧
      ¬ More (window f ready z) (window f ready (f z))) ↔
    ∀ n, window f ready (f z) n ↔ window f ready z n := by
  constructor
  · rintro ⟨a,b⟩
    apply (neutral f ready z).mpr
    by_cases ok : ready z
    · by_cases also : ready (f z)
      · exact .inl ⟨ok,also⟩
      exact False.elim (b ((retreat f ready z).mpr ⟨ok,also⟩))
    exact .inr (fun h => a ((advance f ready z).mpr ⟨ok,h⟩))
  intro same
  constructor <;> rintro ⟨_,n,yes,no⟩
  · exact no ((same n).mp yes)
  exact no ((same n).mpr yes)

def play : List Bool → X → X
  | [], z => z
  | false::w, z => play w z
  | true::w, z => play w (f z)

/-- Even a word selected in advance for one specific deadline cannot
achieve an endpoint missed by the same stationary rule. -/
theorem schedules [DecidablePred ready] (z : X) (n : Nat) :
    ready (iterate (pursue f ready) z n) ↔
      ∃ w : List Bool, w.length = n ∧ ready (play f w z) := by
  rw [attain f ready z n]
  induction n generalizing z with
  | zero =>
    rw [zero]
    refine ⟨fun ok => ⟨[],rfl,ok⟩,?_⟩
    rintro ⟨w,len,h⟩
    rw [List.length_eq_zero_iff.mp len] at h
    exact h
  | succ n ih =>
    constructor
    · intro yes
      rcases (next f ready z n).mp yes with ok|w
      · obtain ⟨v,len,h⟩ := (ih z).mp ⟨0,Nat.zero_le _,ok⟩
        exact ⟨false::v,congrArg Nat.succ len,h⟩
      obtain ⟨v,len,h⟩ := (ih _).mp w
      exact ⟨true::v,congrArg Nat.succ len,h⟩
    rintro ⟨_|⟨b,w⟩,len,h⟩
    · contradiction
    have size : w.length = n := Nat.succ.inj len
    cases b with
    | false => exact extend f ready z n ((ih z).mpr ⟨w,size,h⟩)
    | true => exact (next f ready z n).mpr (.inr ((ih _).mpr ⟨w,size,h⟩))

variable {Y : Type} (observe : X → Y)

/-- A reading at which some represented state would lose readiness
by moving. Testing this predicate may require additional information. -/
def Veto (y : Y) := ∃ z, observe z = y ∧ ready z ∧ ¬ ready (f z)

def Compatible := ∀ z, ¬ ready z → (∃ n, window f ready z n) → ¬ Veto f ready observe (observe z)

/-- On an arbitrary observation space the two strict signs must admit
a decidable separator. No decidability of eventual success is used. -/
theorem separator [DecidablePred ready] :
    (∃ go : Y → Bool, Realizes f ready (choose f (go ∘ observe))) ↔
    ∃ stop : Y → Prop, Nonempty (DecidablePred stop) ∧
      (∀ y, Veto f ready observe y → stop y) ∧
      ∀ z, ¬ ready z → (∃ n, window f ready z n) → ¬ stop (observe z) := by
  constructor
  · rintro ⟨go,ok⟩
    have policy := (optimal f ready _).mp ok
    refine ⟨fun y => go y = false,⟨fun _ => inferInstance⟩,?_,?_⟩
    · rintro _ ⟨z,rfl,now,lost⟩
      exact (policy z).2 ((retreat f ready z).mpr ⟨now,lost⟩)
    intro z bad yes no
    exact Bool.false_ne_true (no.symm.trans ((policy z).1 ((advance f ready z).mpr ⟨bad,yes⟩)))
  rintro ⟨stop,⟨dec⟩,must,free⟩
  refine ⟨fun y => if stop y then false else true,(optimal _ _ _).mpr ?_⟩
  intro z
  constructor
  · intro h
    obtain ⟨bad,yes⟩ := (advance f ready z).mp h
    exact ite_eq_right (free z bad yes)
  intro h
  exact ite_eq_left (must _ ⟨z,rfl,(retreat f ready z).mp h⟩)

theorem compressed [DecidablePred ready] [DecidablePred (Veto f ready observe)] :
    (∃ go : Y → Bool, Realizes f ready (choose f (go ∘ observe))) ↔
      Compatible f ready observe := by
  rw [separator]
  constructor
  · rintro ⟨_,_,must,free⟩ z bad yes no
    exact free z bad yes (must _ no)
  exact fun h => ⟨_,⟨inferInstance⟩,fun _ v => v,h⟩

/-- Only the states that can lose readiness in one move need to be
covered. The sample can contain other states and duplicate readings. -/
theorem finiteVeto [DecidablePred ready] [DecidableEq Y] (xs : List X)
    (cover : ∀ z, ready z → ¬ ready (f z) → z ∈ xs) :
    (∃ go : Y → Bool, Realizes f ready (choose f (go ∘ observe))) ↔
      Compatible f ready observe := by
  let mark := fun y => xs.any fun z => decide (observe z = y ∧ ready z ∧ ¬ ready (f z))
  have test (y : Y) : mark y = true ↔ Veto f ready observe y := by
    simp only [mark,List.any_eq_true,decide_eq_true_eq,Veto]
    exact ⟨fun ⟨z,_,h⟩ => ⟨z,h⟩,fun ⟨z,h⟩ => ⟨z,cover z h.2.1 h.2.2,h⟩⟩
  letI : DecidablePred (Veto f ready observe) := fun y => decidable_of_iff _ (test y)
  exact compressed f ready observe

end UHM.OwnGoal
