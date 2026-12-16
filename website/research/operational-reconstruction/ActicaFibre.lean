import ActicaRealization

/-! Realize a table with unrelated command and state types. The left
summand executes the given table on the right summand. A right label
resets that summand to one preparation. Its fixed-point flag tests for
that preparation using the same evaluation as every other control.
The reconstruction concerns the designated commands. The full ambient
alphabet also includes the resets, the idle and vertical activations. -/
set_option autoImplicit false
namespace UHM.ActicaFibre

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation

abbrev Obj (A Y : Type) := Nat × Option (Sum A Y)

variable {A Y : Type} (step : A → Y → Y)

def control : Sum A Y → Sum A Y → Sum A Y
  | _, .inl a => .inl a
  | .inl a, .inr y => .inr (step a y)
  | .inr z, .inr _ => .inr z

abbrev S := ActicaCountermodels.source (ActicaRealization.table (control step))

def command (a : A) : Obj A Y := (0,some (.inl a))

def point (n : Nat) (y : Y) : Obj A Y := (n,some (.inr y))

theorem command_injective : Function.Injective (command (A := A) (Y := Y)) :=
  fun _ _ h => Sum.inl.inj (Option.some.inj (congrArg Prod.snd h))

theorem fresh (a : A) (n : Nat) (y : Y) : command a ≠ point n y := by
  intro h
  have bad : (Sum.inl a : Sum A Y) = .inr y := Option.some.inj (congrArg Prod.snd h)
  contradiction

theorem realized : SatAll13Act (S step) :=
  (ActicaRealization.realized (control step)).1

theorem active (a : A) : (S step).IsA ((S step).ρ (command a)) :=
  (ActicaRealization.realized (control step)).2.2.1 (.inl a)

theorem resetActive (z : Y) : (S step).IsA ((S step).ρ (point 0 z)) :=
  (ActicaRealization.realized (control step)).2.2.1 (.inr z)

theorem eval (a : A) (n : Nat) (y : Y) :
    ((S step).eval ((S step).ρ (command a))).obj (point n y) = point n (step a y) :=
  (ActicaRealization.realized (control step)).2.2.2 (.inl a) (.inr y) n

theorem reset (z : Y) (n : Nat) (y : Y) :
    ((S step).eval ((S step).ρ (point 0 z))).obj (point n y) = point n z :=
  (ActicaRealization.realized (control step)).2.2.2 (.inr z) (.inr y) n

theorem evalWords (w : List A) (n : Nat) (y : Y) :
    w.foldl (fun s a => ((S step).eval ((S step).ρ (command a))).obj s) (point n y) =
      point n (w.foldl (fun s a => step a s) y) := by
  induction w generalizing y with
  | nil => rfl
  | cons a w ih => rw [List.foldl_cons,eval,ih,List.foldl_cons]

variable [DecidableEq Y]

/-! The fixed-point predicate is decidable even when equality of commands
is not. Every local control fixes the left summand. Only the right
summand requires a comparison. -/
private def fixedLabel (a x : Option (Sum A Y)) :
    Decidable ((ActicaRealization.table (control step)).apply a x = x) := by
  rcases a with _|a
  · exact isTrue rfl
  rcases x with _|x
  · exact isTrue rfl
  cases x with
  | inl b => cases a <;> exact isTrue rfl
  | inr y =>
    have compare (z : Y) : Decidable (some (Sum.inr (α := A) z) = some (.inr y)) :=
      decidable_of_iff (z = y)
        ⟨fun e => congrArg (fun t => some (Sum.inr (α := A) t)) e,
         fun e => Sum.inr.inj (Option.some.inj e)⟩
    cases a with
    | inl c => exact compare (step c y)
    | inr z => exact compare z

private def fixed (a x : Obj A Y) : Decidable ((S step).act a x = x) := by
  letI := fixedLabel step a.2 x.2
  exact decidable_of_iff (x.1 + a.1 = x.1 ∧
      (ActicaRealization.table (control step)).apply a.2 x.2 = x.2)
    ⟨fun h => Prod.ext h.1 h.2, fun e => ⟨congrArg Prod.fst e,congrArg Prod.snd e⟩⟩

def full : System (Obj A Y) (Obj A Y) (Obj A Y) Bool where
  step := (S step).act
  read a x := @decide _ (fixed step a x)

theorem refusal (a x : Obj A Y) :
    (full step).read a x = true ↔ ((S step).eval ((S step).ρ a)).obj x = x :=
  @decide_eq_true_iff _ (fixed step a x)

theorem full_eq [DecidableEq A] :
    full step = ActicaCountermodels.full (ActicaRealization.table (control step)) := by
  apply congrArg (System.mk (S step).act)
  funext a x
  exact congrArg (@decide ((S step).act a x = x)) (Subsingleton.elim _ _)

theorem words (w : List A) (n : Nat) (y : Y) :
    run (full step) (w.map command) (point n y) =
      point n (w.foldl (fun s a => step a s) y) := by
  induction w generalizing y with
  | nil => rfl
  | cons a w ih => exact ih (step a y)

theorem probe (n : Nat) (z y : Y) :
    (full step).read (point 0 z) (point n y) = true ↔ z = y := by
  rw [refusal,reset]
  exact ⟨fun e => Sum.inr.inj (Option.some.inj (congrArg Prod.snd e)),
    fun e => congrArg (point n) e⟩

private theorem read_iff (a x : Obj A Y) :
    (full step).read a x = true ↔ a.1 = 0 ∧
      (ActicaRealization.table (control step)).apply a.2 x.2 = x.2 := by
  rw [refusal]
  constructor
  · intro e
    exact ⟨Nat.add_left_cancel ((congrArg Prod.fst e).trans (Nat.add_zero x.1).symm),
      congrArg Prod.snd e⟩
  rintro ⟨zero,same⟩
  exact Prod.ext (show x.1 + a.1 = x.1 by rw [zero,Nat.add_zero]) same

/-- All ambient controls preserve agreement of the second coordinates,
and depth alone cannot change a single fixed-point answer. -/
theorem sameLabel (x y : Obj A Y) (h : x.2 = y.2) : Equivalent (full step) x y := by
  intro f hf
  induction hf generalizing x y with
  | seed a =>
    apply Bool.eq_iff_iff.mpr
    rw [read_iff,read_iff,h]
  | pullback a _ _ ih =>
    exact ih _ _ (congrArg ((ActicaRealization.table (control step)).apply a.2) h)

theorem equivalent (n m : Nat) (y z : Y) :
    Equivalent (full step) (point n y) (point m z) ↔ y = z := by
  constructor
  · intro h
    have e := h _ (.seed (point 0 y))
    exact (probe step m y z).mp (e.symm.trans ((probe step n y y).mpr rfl))
  rintro rfl
  exact sameLabel step _ _ rfl

theorem wordsEquivalent (u v : List A) (n m : Nat) (y z : Y) :
    Equivalent (full step)
      (run (full step) (u.map command) (point n y))
      (run (full step) (v.map command) (point m z)) ↔
      u.foldl (fun s a => step a s) y = v.foldl (fun s a => step a s) z := by
  rw [words,words,equivalent]

open Lean Elab Command in
run_cmd
  for decl in [``command_injective, ``fresh, ``realized, ``active, ``resetActive,
      ``eval, ``reset, ``evalWords, ``refusal, ``full_eq, ``words, ``probe, ``sameLabel,
      ``equivalent, ``wordsEquivalent] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms realized
#print axioms eval
#print axioms evalWords
#print axioms refusal
#print axioms full_eq
#print axioms words
#print axioms equivalent
#print axioms wordsEquivalent

end UHM.ActicaFibre
