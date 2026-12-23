import ActicaExperimentReturn
set_option autoImplicit false

/-! An order of collisions is permitted to be entirely oblivious to the
carrier states. Realizing every finite block arbitrarily late suffices.
The proof finds the relevant times. The source does not read them. -/
namespace UHM.SelfExperiment.Order
open ContactTransport OperationalNetwork.Actica.Autonomy
variable {X : Type} (L : X → X → X)

def touch (p : Three X) (e : Bool) := if e then right L p else left L p
def play (p : Three X) (w : List Bool) := w.foldl (touch L) p

def Starts (tape : Nat → Bool) (w : List Bool) :=
  ∀ i, ∀ hi : i < w.length, tape i = w[i]

def Rich (tape : Nat → Bool) :=
  ∀ w : List Bool, ∀ t : Nat, ∃ u : List Bool, t ≤ u.length ∧ Starts tape (u ++ w)

def pass := [false,true,true,false]

theorem join (p : Three X) (u v : List Bool) :
    play L p (u ++ v) = play L (play L p u) v := List.foldl_append

theorem passes (p : Three X) (n : Nat) :
    play L p ((List.replicate n pass).flatten) = Nat.repeat (sweep L) n p := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ',List.flatten_append,List.flatten_cons,List.flatten_nil,
      List.append_nil,join,ih,Nat.repeat]
    rfl

variable {L} {tape : Nat → Bool}

theorem shorten {u v : List Bool} (h : Starts tape (u ++ v)) : Starts tape u := by
  intro i lt
  rw [h i (by simp;omega),List.getElem_append_left lt]

theorem cancel (law : Law L) (w : List Bool) :
    Function.Injective (fun p => play L p w) := by
  induction w with
  | nil => exact fun _ _ e => e
  | cons bit w ih =>
    rintro ⟨r,x,z⟩ ⟨a,b,c⟩ eq
    have e := @ih (touch L (r,x,z) bit) (touch L (a,b,c) bit) eq
    cases bit
    · change (x,L x r,z) = (b,L b a,c) at e
      obtain ⟨rfl,aux⟩ := Prod.mk.inj e
      obtain ⟨hit,rfl⟩ := Prod.mk.inj aux
      rw [law.cancel _ hit]
    · change (r,z,L z x) = (a,c,L c b) at e
      obtain ⟨rfl,aux⟩ := Prod.mk.inj e
      obtain ⟨rfl,hit⟩ := Prod.mk.inj aux
      rw [law.cancel _ hit]

theorem returnWord (law : Law L) (xs : List (Three X)) (full : ∀ p, p ∈ xs)
    (p : Three X) (w : List Bool) : ∃ v, play L (play L p w) v = p := by
  obtain ⟨n,eq⟩ := EncounterRecurrence.periodic xs full (cancel law w) p
  have words (k : Nat) (q : Three X) :
      play L q ((List.replicate k w).flatten) = run (fun z => play L z w) k q := by
    induction k generalizing q with
    | zero => rfl
    | succ k ih => rw [List.replicate_succ,List.flatten_cons,join,ih,run]
  exact ⟨_,(words n _).trans eq⟩

/-- Extend a block by a return from its actual occurrence and the desired
experiment. Every failed attempt removes at least one possible starting
state for failure, without requiring a stationary distribution. -/
theorem recover [DecidableEq X] (law : Law L) (xs : List (Three X)) (full : ∀ p, p ∈ xs)
    (many : Rich tape) (p : Three X) (w : List Bool) (t : Nat) :
    ∃ u : List Bool, t ≤ u.length ∧ Starts tape (u ++ w) ∧ play L p u = p := by
  have descend (n : Nat) (rest : List (Three X)) (len : rest.length ≤ n)
      (b : List Bool) (ready : ∀ y, y ∉ rest →
        ∃ a d, b = a ++ w ++ d ∧ play L y a = p) :
      ∃ u : List Bool, t ≤ u.length ∧ Starts tape (u ++ w) ∧ play L p u = p := by
    induction n generalizing rest b
    all_goals
      obtain ⟨u,late,seen⟩ := many b t
      let y := play L p u
      by_cases outside : y ∉ rest
      · obtain ⟨a,d,rfl,hit⟩ := ready y outside
        refine ⟨u++a,by simp;omega,?_,(join _ _ _ _).trans hit⟩
        apply shorten (v := d)
        simpa only [List.append_assoc] using seen
      have inside : y ∈ rest := by
        by_cases h : y ∈ rest
        · exact h
        exact False.elim (outside h)
    · exact False.elim ((Nat.not_lt_of_ge len) (List.length_pos_of_mem inside))
    rename_i n ih
    obtain ⟨v,hit⟩ := returnWord law xs full p (u++b)
    rw [join] at hit
    let remaining := rest.filter (· != y)
    have less : remaining.length < rest.length :=
      List.length_filter_lt_length_iff_exists.mpr ⟨y,inside,by simp⟩
    refine ih remaining (by omega) (b++v++w) ?_
    intro z miss
    by_cases same : z = y
    · subst z
      exact ⟨b++v,[],by simp,(join _ _ _ _).trans hit⟩
    have out : z ∉ rest := fun e => miss (List.mem_filter.mpr ⟨e,by simpa using same⟩)
    obtain ⟨a,d,rfl,eq⟩ := ready z out
    exact ⟨a,d++v++w,by simp [List.append_assoc],eq⟩
  exact descend xs.length xs (Nat.le_refl _) [] (fun y no => False.elim (no (full y)))

end UHM.SelfExperiment.Order
