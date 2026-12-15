import ComparisonAccess
set_option autoImplicit false

/-! Separate a finite source using only one question. All observers see
the same PRESET commands. They do not read one another's measurements.
An attempted refusal stutters. It emits no special flag. -/
namespace UHM.PrivateObservation
open UHM.EndogenousActions UHM.UniversalProbe UHM.FreeLayer
open MathFoundations.Autogeny.ActionObservation

variable {X : Type} {m : X → X → X} (f : X → Bool)

/-- Include the reading before any attempt and after every command. -/
def trace (m : X → X → X) (f : X → Bool) : List X → X → List Bool
  | [], x => [f x]
  | u :: w, x => f x :: trace m f w (m u x)

def cycleWords (xs : List X) : List (X × X) :=
  xs.flatMap fun a => xs.map fun b => (a,b)

def program (w : List (X × X)) :=
  w.flatMap fun (a,b) => [a,b,b,a]

def schedule (c : Census X) := program (cycleWords c.states)

theorem length (c : Census X) : (schedule c).length = 4 * (c.states.length * c.states.length) := by
  have cycles (w : List (X × X)) : (program w).length = 4 * w.length := by
    induction w with
    | nil => rfl
    | cons t w ih =>
      rw [program,List.flatMap_cons,List.length_append,← program,ih,List.length_cons]
      change 4 + _ = 4 * (w.length + 1)
      omega
  have pairs (xs : List X) :
      (xs.flatMap fun a => c.states.map fun b => (a,b)).length = xs.length * c.states.length := by
    induction xs with
    | nil => simp
    | cons x w ih => simp only [List.flatMap_cons,List.length_append,List.length_map,ih,
        List.length_cons,Nat.succ_mul,Nat.add_comm]
  rw [schedule,cycles,cycleWords,pairs]

theorem first {w : List X} {x y : X} (eq : trace m f w x = trace m f w y) :
    f x = f y := by
  cases w <;> exact (List.cons.inj eq).1

variable [DecidableEq X] (c : Census X) (law : Laws m)
include c law

theorem restore (w : List (X × X)) (x : X) :
    run (observe m f) (program w) x = x := by
  induction w with
  | nil => rfl
  | cons t w ih =>
    change run (observe m f) (program w) (m t.1 (m t.2 (m t.2 (m t.1 x)))) = x
    rw [reflect c law,reflect c law,ih]

theorem recoverTwo (w : List (X × X)) {x y a b : X}
    (eq : trace m f (program w) x = trace m f (program w) y) (hit : (a,b) ∈ w) :
    f (m a x) = f (m a y) ∧ f (m b (m a x)) = f (m b (m a y)) := by
  induction w with
  | nil => contradiction
  | cons t w ih =>
    simp only [program,List.flatMap_cons,List.cons_append,List.nil_append,trace,
      List.cons.injEq,reflect c law] at eq
    rcases List.mem_cons.mp hit with rfl|later
    · exact ⟨eq.2.1,eq.2.2.1⟩
    exact ih eq.2.2.2.2 later

/-- Equality of one transcript is exactly the Autogeny equivalence of
this single sensor, including the case of a constant question. -/
theorem exactTrace (x y : X) :
    trace m f (schedule c) x = trace m f (schedule c) y ↔ Equivalent (observe m f) x y := by
  constructor
  · intro same
    by_cases diff : x = y
    · exact diff ▸ equivalent_refl _ _
    have probe (a b : X) := recoverTwo f c law (cycleWords c.states) same
      (a := a) (b := b) (List.mem_flatMap.mpr
        ⟨a,c.all _,List.mem_map.mpr ⟨b,c.all _,rfl⟩⟩)
    obtain ⟨d,h,live⟩ := derive c law
    have constant (i j : X) : f i = f j := by
      by_cases ne : f i = f j
      · exact ne
      obtain ⟨w,short,apart⟩ := two c d h live f ⟨i,j,ne⟩ diff
      apply False.elim
      apply apart
      cases w with
      | nil => exact first f same
      | cons a rest =>
        cases rest with
        | nil => exact (probe a a).1
        | cons b t =>
          cases t with
          | nil => exact (probe a b).2
          | cons => simp at short
    exact (equivalent_iff_all_words _ _ _).mpr fun _ _ => constant _ _
  intro eq
  suffices ∀ (w : List X) (a b : X), Equivalent (observe m f) a b →
      trace m f w a = trace m f w b from this _ _ _ eq
  intro w
  induction w with
  | nil =>
    intro i j same
    exact congrArg (fun r => [r]) (same _ (.seed ()))
  | cons u w ih =>
    intro i j same
    have h0 : f i = f j := same _ (.seed ())
    rw [trace,trace,h0,ih (m u i) (m u j) (equivalent_step _ same u)]

def identify (c : Census X) (m : X → X → X) (f : X → Bool) (samples : List Bool) :=
  match c.states.filter (fun x => decide (trace m f (schedule c) x = samples)) with
  | [x] => some x
  | _ => none

theorem decodes (varies : ∃ a b, f a ≠ f b) (x : X) :
    identify c m f (trace m f (schedule c) x) = some x := by
  obtain ⟨d,h,live⟩ := derive c law
  let ok := fun y => decide (trace m f (schedule c) y = trace m f (schedule c) x)
  have hit : x ∈ c.states.filter ok := List.mem_filter.mpr ⟨c.all x,decide_eq_true rfl⟩
  have one (y) (hy : y ∈ c.states.filter ok) : y = x :=
    (quotient c d h live f varies).mp ((exactTrace f c law y x).mp
      (of_decide_eq_true (List.mem_filter.mp hy).2))
  have once := c.once.filter ok
  unfold identify
  cases e : c.states.filter ok with
  | nil => rw [e] at hit; contradiction
  | cons a t =>
    rw [e] at one once
    have head := one a List.mem_cons_self
    cases t with
    | nil => exact congrArg some head
    | cons b w =>
      have same := head.trans (one b (by simp)).symm
      exact False.elim ((List.nodup_cons.mp once).1 (by simp [same]))

/-- A private continuation uses only the one sensor's transcript, the
static transition law, and future command names. -/
def forecast (c : Census X) (m : X → X → X) (f : X → Bool)
    (samples : List Bool) (w : List X) :=
  (identify c m f samples).map fun x => trace m f w x

theorem predicts (varies : ∃ a b, f a ≠ f b) (x : X) (w : List X) :
    forecast c m f (trace m f (schedule c) x) w =
      some (trace m f w (run (observe m f) (schedule c) x)) := by
  rw [forecast,decodes f c law varies,schedule,restore f c law]
  rfl

open Lean Elab Command in
run_cmd
  for decl in [``length, ``first, ``restore, ``recoverTwo, ``exactTrace, ``decodes, ``predicts] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms length
#print axioms first
#print axioms restore
#print axioms recoverTwo
#print axioms exactTrace
#print axioms decodes
#print axioms predicts
end UHM.PrivateObservation
