import ActicaCountermodels

/-!
Realization of an arbitrary local transition table in the 13-condition
Actica signature, with exact observations in the full Autogeny closure.
Only the labels (0, some a) are designated local controls. The global
experiment still runs every object, including all vertical activations.
-/
set_option autoImplicit false
namespace UHM.ActicaRealization

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open UHM.ActicaCountermodels

variable {X : Type} (step : X → X → X)

/-- The formal idle label is fresh, even if the local table has no identity. -/
def table : Table (Option X) where
  idle := none
  apply a s := match a with
    | none => s
    | some i => s.map (step i)
  rest _ := rfl

theorem realized :
    SatAll13Act (source (table step)) ∧ SatA4 (source (table step)) ∧
    (∀ a : X, (source (table step)).IsA ((source (table step)).ρ (0,some a))) ∧
    (∀ (a x : X) (n : Nat),
      ((source (table step)).eval ((source (table step)).ρ (0,some a))).obj (n,some x) =
        (n,some (step a x))) := by
  refine ⟨allThirteen _,articulation _,?_,fun _ _ _ => rfl⟩
  intro a h
  have bad : some a = none := congrArg Prod.snd h
  contradiction

/-- Invariance of the experimental sector, including commands that
are not local exchanges. The second coordinate forgets only the idle. -/
theorem sector (a : Nat × Option X) (n : Nat) (x : X) :
    (source (table step)).act a (n,some x) =
      (n+a.1,some (match a.2 with | none => x | some i => step i x)) := by
  rcases a with ⟨m,_|i⟩ <;> rfl

variable [DecidableEq X]

/-- The local sensor answers precisely the command-fixed-point question. -/
def localSystem : System X X X Bool where
  step := step
  read a x := decide (step a x = x)

theorem fullRun (w : List (Nat × Option X)) (n : Nat) (x : X) :
    run (full (table step)) w (n,some x) =
      (n + (w.map Prod.fst).sum,some (run (localSystem step) (w.filterMap Prod.snd) x)) := by
  induction w generalizing n x with
  | nil => rfl
  | cons a w ih =>
    rw [run]
    change run _ w ((source (table step)).act a (n,some x)) = _
    rw [sector,ih]
    rcases a with ⟨m,_|i⟩ <;>
      simp only [List.map_cons,List.sum_cons,List.filterMap_cons, Nat.add_assoc] <;> rfl

theorem localRead (a x : X) (n : Nat) :
    (full (table step)).read (0,some a) (n,some x) =
      (localSystem step).read a x := by
  apply Bool.eq_iff_iff.mpr
  rw [show (full (table step)).read (0,some a) (n,some x) =
      decide ((n,some (step a x)) = (n,some x)) from rfl]
  change _ ↔ decide (step a x = x) = true
  rw [decide_eq_true_iff,decide_eq_true_iff,Prod.mk.injEq, Option.some.injEq]
  exact ⟨And.right,fun h => ⟨rfl,h⟩⟩

/-- Even a probe indexed by an arbitrary object cannot recover a new
distinction. A nonzero shift cannot be a fixed point. -/
theorem fullRead (a : Nat × Option X) (n : Nat) (x : X) :
    (full (table step)).read a (n,some x) =
      (decide (a.1 = 0) && match a.2 with
        | none => true
        | some i => (localSystem step).read i x) := by
  rcases a with ⟨_ | m, _ | i⟩
  · exact decide_eq_true rfl
  · exact (localRead step i x n).trans (Bool.true_and _).symm
  · exact decide_eq_false (fun h => Nat.ne_of_gt (Nat.lt_add_of_pos_right
      (Nat.succ_pos m)) (show n+(m+1) = n from congrArg Prod.fst h))
  · exact decide_eq_false (fun h => Nat.ne_of_gt (Nat.lt_add_of_pos_right
      (Nat.succ_pos m)) (show n+(m+1) = n from congrArg Prod.fst h))

/-- Observation equivalence inside the invariant sector agrees exactly
with that of the local system, even if the initial refusal tests fail
to separate and arbitrary continuations are required. -/
theorem closure (x y : X) (n m : Nat) :
    Equivalent (full (table step)) (n,some x) (m,some y) ↔
      Equivalent (localSystem step) x y := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  constructor
  · intro h a w
    let label := fun i : X => ((0 : Nat),some i)
    have erase : (w.map label).filterMap Prod.snd = w := by
      induction w with
      | nil => rfl
      | cons i w ih =>
        rw [List.map_cons,List.filterMap_cons,ih]
    have e := h (0,some a) (w.map label)
    rw [fullRun,fullRun,localRead,localRead,erase] at e
    exact e
  · intro h a w
    rw [fullRun,fullRun,fullRead,fullRead]
    rcases a with ⟨_,_|i⟩
    · rfl
    · exact congrArg (fun b => decide (_ = 0) && b) (h i _)

/-- A visible separating test for each distinct pair is sufficient.
The depth and intervening controls are never assumed observable. -/
theorem separated (sep : ∀ x y, x ≠ y → ∃ a, ¬ (step a x = x ↔ step a y = y))
    (x y : X) (n m : Nat) :
    Equivalent (full (table step)) (n,some x) (m,some y) ↔ x = y := by
  rw [closure]
  constructor
  · intro h
    by_cases e : x = y
    · exact e
    obtain ⟨a,ha⟩ := sep x y e
    have b := (Bool.eq_iff_iff.mp (h _ (.seed a)))
    change decide (step a x = x) = true ↔ decide (step a y = y) = true at b
    rw [decide_eq_true_iff,decide_eq_true_iff] at b
    exact False.elim (ha b)
  · rintro rfl
    exact equivalent_refl _ _

/-- The idle address is not an additional accessible preparation of the
local sector. In the ambient source its class merges with a real class
exactly if that preparation refuses *every* local command. -/
theorem outsideClass (x : X) (n m : Nat) :
    Equivalent (full (table step)) (n,none) (m,some x) ↔ ∀ a, step a x = x := by
  rw [fullClosureExact,equivalent_iff_all_words]
  constructor
  · intro h a
    have e := h (some a) []
    change decide ((none : Option X) = none) = decide (some (step a x) = some x) at e
    exact Option.some.inj (of_decide_eq_true (e.symm.trans (decide_eq_true rfl)))
  · intro refuse
    have fixed (a : Option X) :
        (table step).apply a none = none ∧ (table step).apply a (some x) = some x := by
      cases a with
      | none => exact ⟨rfl,rfl⟩
      | some i => exact ⟨rfl,congrArg some (refuse i)⟩
    intro o w
    change (machine (table step)).read o (run _ w none) =
      (machine (table step)).read o (run _ w (some x))
    induction w with
    | nil => exact (decide_eq_true (fixed o).1).trans (decide_eq_true (fixed o).2).symm
    | cons a w ih =>
      change (machine (table step)).read o (run _ w ((table step).apply a none)) =
        (machine (table step)).read o (run _ w ((table step).apply a (some x)))
      rw [(fixed a).1,(fixed a).2]
      exact ih

open Lean Elab Command in
run_cmd
  for decl in [``realized, ``sector, ``fullRun, ``localRead, ``fullRead, ``closure, ``separated,
      ``outsideClass] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms realized
#print axioms fullRun
#print axioms fullRead
#print axioms closure
#print axioms separated
#print axioms outsideClass

end UHM.ActicaRealization
