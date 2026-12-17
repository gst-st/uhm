import ActicaWaitingTrial
set_option autoImplicit false

/-! Observe a transition, not just its final state. The bit is part of
the external record. No admissible command can depend on that bit. -/
namespace UHM.ActionRecord
open MathFoundations.Metatheory
open OperationalNetwork.Inquiry.Waiting
open OperationalNetwork.Inquiry.Occurrence (Complete)
open UHM.Waiting

variable {X A : Type} (run : X → A → X → Prop) (mark : X → A → X → Bool)

def step (u v : X × Bool) : Prop :=
  ∃ a, run u.1 a v.1 ∧ v.2 = (u.2 || mark u.1 a v.1)

theorem project (u : X × Bool) (y : X) :
    (∃ b, step run mark u (y,b)) ↔ ∃ a, run u.1 a y := by
  constructor
  · rintro ⟨_,a,ok,_⟩
    exact ⟨a,ok⟩
  rintro ⟨a,ok⟩
  exact ⟨u.2 || mark u.1 a y,a,ok,rfl⟩

def seen (s : Nat → X) (cmd : Nat → A) : Nat → Bool
  | 0 => false
  | i+1 => seen s cmd i || mark (s i) (cmd i) (s (i+1))

theorem lift (s : Nat → X) (cmd : Nat → A) (ok : ∀ i, run (s i) (cmd i) (s (i+1))) :
    Complete (step run mark) (s 0,false) (fun i => (s i,seen mark s cmd i)) :=
  ⟨rfl,fun i => .inl ⟨cmd i,ok i,rfl⟩⟩

theorem persistent {u v : X × Bool} (p : Path (step run mark) u v) :
    u.2 = true → v.2 = true := by
  induction p with
  | nil => exact id
  | cons e _ ih =>
    obtain ⟨_,_,eq⟩ := e
    intro yes
    apply ih
    rw [eq,yes]; rfl

abbrev log (s : X) : ActEnv.{0} where
  State := X × Bool
  initState := (s,false)
  Step := Path (step run mark)
  step_refl _ := .nil
  step_trans := Path.cat
  pres := {
    Obs := Bool
    initObs := false
    Entails := fun i j => i = true → j = true
    entails_refl _ h := h
    entails_trans p q h := q (p h) }
  observe := Prod.snd
  obs_init := rfl
  obs_step p := persistent run mark p

theorem convex (s : X) : Convex (log run mark s) := by
  apply convex_of_separated
  intro i j
  change (i = true → j = true) → (j = true → i = true) → i = j
  cases i <;> cases j <;> simp

def First (f : Nat → X × Bool) (i : Nat) :=
  (∀ j, j ≤ i → (f j).2 = false) ∧ (f (i+1)).2 = true ∧
  ∃ a, run (f i).1 a (f (i+1)).1 ∧ mark (f i).1 a (f (i+1)).1 = true

theorem locate {s : X} {f : Nat → X × Bool} (h : Complete (step run mark) (s,false) f)
    (n : Nat) : (∀ j, j ≤ n → (f j).2 = false) ∨ ∃ i, i < n ∧ First run mark f i := by
  induction n with
  | zero => exact .inl (fun j le => by rw [Nat.eq_zero_of_le_zero le,h.1])
  | succ n ih =>
    rcases ih with quiet|⟨i,lt,hit⟩
    · cases eq : (f (n+1)).2 with
      | false =>
        left
        intro j le
        rcases Nat.lt_or_eq_of_le le with lt|rfl
        · exact quiet _ (Nat.le_of_lt_succ lt)
        exact eq
      | true =>
        refine .inr ⟨n,Nat.lt_succ_self _,quiet,eq,?_⟩
        rcases h.2 n with ⟨a,ok,flag⟩|⟨_,same⟩
        · rw [eq,quiet n (Nat.le_refl _),Bool.false_or] at flag
          exact ⟨a,ok,flag.symm⟩
        rw [same,quiet n (Nat.le_refl _)] at eq
        exact Bool.noConfusion eq
    exact .inr ⟨i,Nat.lt_succ_of_lt lt,hit⟩

def By (s : X) (n : Nat) :=
  ∀ f, Complete (step run mark) (s,false) f → ∃ i, i < n ∧ First run mark f i

theorem by_iff (s : X) (n : Nat) :
    By run mark s n ↔ Deadline (step run mark) Prod.snd (s,false) n := by
  constructor
  · intro hit f h
    obtain ⟨i,lt,_,yes,_⟩ := hit f h
    exact ⟨i+1,lt,by simp [yes]⟩
  intro d f h
  obtain ⟨j,le,ne⟩ := d f h
  exact (locate run mark h n).resolve_left (fun quiet => ne (quiet j le))

theorem test (s : X) (n : Nat) (tails : Tails (step run mark)) :
    let E := log run mark s
    By run mark s (n+1) ↔ ActCostGrade n E ∧ Exit E ∧ NoReturn E ∧ NoIdle E (step run mark) := by
  rw [by_iff]
  exact sharp (fun _ _ => Iff.rfl) tails (convex run mark s)

theorem from_eventual (s : X) (n : Nat) (tails : Tails (step run mark))
    (cost : ActCostGrade n (log run mark s)) :
    (∀ f, Complete (step run mark) (s,false) f → ∃ i, First run mark f i) ↔
      By run mark s (n+1) := by
  constructor
  · intro eventual
    apply (by_iff _ _ _ _).mpr
    apply (horizon (fun _ _ => Iff.rfl) tails (convex run mark s) cost).mp
    intro f h
    obtain ⟨i,_,yes,_⟩ := eventual f h
    exact ⟨i+1,by change (f (i+1)).2 ≠ false; rw [yes]; decide⟩
  intro bound f h
  obtain ⟨i,_,hit⟩ := bound f h
  exact ⟨i,hit⟩

section Example
open WaitingTrial

def issue (b : Nat) (i : Nat) (p : Option Nat) (j : Nat) : Prop :=
  (machine b).prod i p (1 : Nat) = some j

def isSelf (i : Nat) (p : Option Nat) (_ : Nat) : Bool := decide (p = some i)

theorem indistinguishable (b : Nat) :
    let G := step (issue b) isSelf
    Complete G (0,false) (fun i => (i,decide (0 < i))) ∧
    Complete G (0,false) (fun i => (i,false)) ∧
    ¬ Eventually G Prod.snd (0,false) := by
  have other : Complete (step (issue b) isSelf) (0,false) (fun i => (i,false)) := by
    refine ⟨rfl,fun i => .inl ⟨some (i+1),?_,?_⟩⟩
    · change some (applyTo (some (i+1)) i) = some (i+1)
      exact congrArg some (ite_eq_left (Nat.le_succ i))
    · change false = (false || decide (some (i+1) = some i))
      have ne : some (i+1) ≠ some i := fun eq => Nat.succ_ne_self _ (Option.some.inj eq)
      rw [decide_eq_false ne]; rfl
  refine ⟨⟨rfl,fun i => .inl ⟨some i,?_,?_⟩⟩,other,?_⟩
  · change some (applyTo (some i) i) = some (i+1)
    exact congrArg some (ite_eq_left (Nat.le_refl i))
  · change decide (0 < i+1) = (decide (0 < i) || decide (some i = some i))
    rw [decide_eq_true (Nat.succ_pos i),decide_eq_true (Eq.refl (some i)),Bool.or_true]
  intro hit
  obtain ⟨i,diff⟩ := hit _ other
  exact diff rfl

end Example
end UHM.ActionRecord
