import AdmissionBoundary
set_option autoImplicit false

/-! Controls use only the original seven-position table. Neither a
larger table nor the identity of a fourth generator is supplied. -/
namespace UHM.AdmissionChecks
open UHM.EndogenousExamples UHM.ActionFormula UHM.ActionTuples
open UHM.AdmissionThreshold UHM.AdmissionBoundary
open UHM.EndogenousActions (Census)

def pair {X : Type} (c : Census X) (independent : Bool) : Formula X (Slots 2) :=
  let u : Expr X (Slots 2) := .unknown none
  let v : Expr X (Slots 2) := .unknown (some none)
  let tests := Formula.both (movesAll u c.states) (movesAll v c.states)
  let distinct := Formula.both tests (.neg (.eq u v))
  if independent then .both distinct (movesAll (.act u v) c.states) else distinct

def anchored {X : Type} (c : Census X) (x y : X) : Formula X (Slots 1) :=
  .both (fresh c) (.eq (.act (.unknown none) (.known x)) (.known y))

def report {X : Type} [DecidableEq X] (c : Census X) (m : X → X → X) (x y : X) :=
  (need c m (movesAll (.unknown none : Expr X (Slots 1)) [x]),
   need c m (fresh c),need c m (pair c false),need c m (pair c true),need c m (anchored c x y))

theorem three : report (census 2) step 0 1 =
    (some 0,some 1,some 1,some 2,none) := by decide +kernel

theorem seven : report (census 3) step 0 1 =
    (some 0,some 1,some 1,some 2,none) := by decide +kernel

open Lean Elab Command in
run_cmd
  for decl in [``three, ``seven] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms three
#print axioms seven
end UHM.AdmissionChecks
