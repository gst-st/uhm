import ActicaPolarity
import ActicaSelectionTest
import ActicaExperiment
import ActicaBasis
set_option autoImplicit false

/-! Test the sector by actual evaluations. Endpoints are compared by
all future substitutions into both slots of the source action. -/
namespace UHM.ActicaContextTrial
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork OperationalNetwork.Actica
open UHM.ActicaSelection UHM.ActicaPolarity UHM.EndogenousActions UHM.InformationLaws

variable {A O : Type} {S : Actica13Sig} {r : O → S.C.Obj → Bool} (B : Sector S r A)
local notation "R" => Equivalent (contexts S r)

/-- Pass the actual output of each evaluation to the next command. -/
def play (w : List A) (z : S.C.Obj) :=
  w.foldl (fun y t => (S.eval (S.ρ (B.rep t))).obj y) z

def Linked (a : A) (u v : S.C.Obj) :=
  R (S.act (B.rep a) u) v ∨ R (S.act (B.rep a) v) u

/-- After applying the same command at both ends, the label of the
edge is preserved. Its direction may change. -/
def Carries := ∀ a b x y, Linked B a (B.rep x) (B.rep y) →
  Linked B a (play B [b] (B.rep x)) (play B [b] (B.rep y))

/-- Compare a returning command after its first step with the start
and with the endpoint of the repeated reference command. -/
def Returns (a x : A) := ∀ t,
  R (play B [t,t] (B.rep x)) (B.rep x) →
    R (play B [t] (B.rep x)) (B.rep x) ∨
      R (play B [t] (B.rep x)) (play B [a,a] (B.rep x))

private theorem compare {u v : S.C.Obj} {x y : A}
    (hu : R u (B.rep x)) (hv : R v (B.rep y)) : R u v ↔ x = y := by
  constructor
  · intro h
    exact B.distinct x y (equivalent_trans _ (equivalent_symm _ hu) (equivalent_trans _ h hv))
  rintro rfl
  exact equivalent_trans _ hu (equivalent_symm _ hv)

variable [DecidableEq A] (sat : SatAll13Act S) (c : Census A) (faith : Reflects B)
  (chains : Chains B) (e : A)
  (silent : ∀ x, Equivalent (contexts S r) (S.act (B.rep e) (B.rep x)) (B.rep x))

theorem evaluation (w : List A) (x : A) :
    R (play B w (B.rep x)) (B.rep ((arena B sat c faith chains e silent).execute w x)) := by
  let G := arena B sat c faith chains e silent
  suffices h : ∀ z y, R z (B.rep y) → R (play B w z) (B.rep (G.execute w y)) from
    h _ _ (equivalent_refl _ _)
  have evalEq : SatA4 S := sat.2.2.2.2.1
  induction w with
  | nil => exact fun _ _ h => h
  | cons t w ih =>
    intro z y h
    change R (play B w ((S.eval (S.ρ (B.rep t))).obj z)) (B.rep (G.execute w (G.mul t y)))
    rw [← evalEq]
    exact ih _ _ (representative B (equivalent_refl _ _) h)

theorem transportIff : Carries B ↔ Actica.Transport (arena B sat c faith chains e silent) := by
  let G := arena B sat c faith chains e silent
  have edge (a : A) {u v : S.C.Obj} {x y : A} (hu : R u (B.rep x)) (hv : R v (B.rep y)) :
      Linked B a u v ↔ Adjacent G a x y :=
    or_congr (compare B (representative B (equivalent_refl _ _) hu) hv)
      (compare B (representative B (equivalent_refl _ _) hv) hu)
  have base (x : A) := equivalent_refl (contexts S r) (B.rep x)
  have moved (b x : A) := evaluation B sat c faith chains e silent [b] x
  constructor
  · intro test a b x y h
    exact (edge a (moved b x) (moved b y)).mp (test a b x y ((edge a (base x) (base y)).mpr h))
  intro law a b x y h
  exact (edge a (moved b x) (moved b y)).mpr (law a b x y ((edge a (base x) (base y)).mp h))

/-- Any single starting preparation gives the same return test. -/
theorem returnIff (a x : A) :
    Returns B a x ↔ OnlySquare (arena B sat c faith chains e silent) a := by
  let G := arena B sat c faith chains e silent
  have start : R (B.rep x) (B.rep (G.mul G.e x)) := by
    rw [G.left]
    exact equivalent_refl _ _
  have once (t : A) : R (play B [t] (B.rep x)) (B.rep (G.mul t x)) :=
    evaluation B sat c faith chains e silent [t] x
  have twice (t : A) : R (play B [t,t] (B.rep x)) (B.rep (G.mul (G.mul t t) x)) := by
    rw [G.assoc]
    exact evaluation B sat c faith chains e silent [t,t] x
  have same (s t : A) : G.mul s x = G.mul t x ↔ s = t :=
    ⟨G.sameRight,fun h => by rw [h]⟩
  apply forall_congr'
  intro t
  rw [compare B (twice t) start,compare B (once t) start,compare B (once t) (twice a),
    same,same,same]

theorem probeIff (a x : A) :
    Actica.probe (arena B sat c faith chains e silent) a = true ↔ Carries B ∧ Returns B a x :=
  (Actica.probeIff _ a).trans (and_congr (transportIff B sat c faith chains e silent).symm
    (returnIff B sat c faith chains e silent a x).symm)

/-- The eight-command experiment reflects and preserves equality of
outcomes in the source, including every later observation. -/
theorem chartWords {a b : A} (C : Chart (arena B sat c faith chains e silent) a b)
    (w v : List EchoGroup.A) (x : A) :
    R (play B (w.map C.map) (B.rep x)) (play B (v.map C.map) (B.rep x)) ↔
      Witness.execute Witness.G w Witness.G.e = Witness.execute Witness.G v Witness.G.e :=
  (compare B (evaluation B sat c faith chains e silent _ _)
    (evaluation B sat c faith chains e silent _ _)).trans (C.outcomes w v x)

#print axioms evaluation
#print axioms transportIff
#print axioms returnIff
#print axioms probeIff
#print axioms chartWords

/-- Label the output of two actual executions by the single command
that reaches it on this same preparation. No mixed products are read. -/
def Matched (x : A) (label : A → A) :=
  ∀ t, R (play B [t,t] (B.rep x)) (play B [label t] (B.rep x))

include sat c faith chains e silent in
theorem matchedIff (x : A) (label : A → A) :
    Matched B x label ↔ label = fun t => B.op t t := by
  let G := arena B sat c faith chains e silent
  have step (t : A) : R (play B [t,t] (B.rep x)) (B.rep (G.mul (G.mul t t) x)) := by
    rw [G.assoc]
    exact evaluation B sat c faith chains e silent _ _
  have iffAt (t : A) :
      R (play B [t,t] (B.rep x)) (play B [label t] (B.rep x)) ↔ G.mul t t = label t := by
    rw [compare B (step t) (evaluation B sat c faith chains e silent [label t] x)]
    exact ⟨G.sameRight,fun h => congrArg (fun a => G.mul a x) h⟩
  exact ⟨fun h => funext fun t => ((iffAt t).mp (h t)).symm,
    fun h t => (iffAt t).mpr (congrFun h t).symm⟩

theorem matchedInventory (x : A) (label : A → A) (ok : Matched B x label) :
    let G := arena B sat c faith chains e silent
    inventoryFrom c.states e label = true ↔
      (∃ a b, ¬ R (play B [b,a] (B.rep x)) (play B [a,b] (B.rep x))) ∧ Essential G := by
  let G := arena B sat c faith chains e silent
  have pair (a b : A) : R (play B [b,a] (B.rep x)) (B.rep (G.mul (G.mul a b) x)) := by
    rw [G.assoc]
    exact evaluation B sat c faith chains e silent [b,a] x
  rw [(matchedIff B sat c faith chains e silent x label).mp ok]
  change inventory G = true ↔ _
  rw [resolution]
  apply and_congr_left'
  apply exists_congr
  intro a
  apply exists_congr
  intro b
  rw [compare B (pair a b) (pair b a)]
  exact not_congr ⟨fun h => congrArg (fun t => G.mul t x) h,G.sameRight⟩

include sat faith chains silent in
theorem measuredRate (x : A) (label : A → A) (ok : Matched B x label) :
    (Carries B ∧ ∃ a b, B.op a b ≠ B.op b a) ↔
      (∀ i j, label i ≠ e → label j ≠ e → label i = label j) ∧
      4 * (c.states.countP fun t => decide (label t = e)) ≤ c.states.length := by
  rw [(matchedIff B sat c faith chains e silent x label).mp ok]
  rw [transportIff B sat c faith chains e silent]
  exact optimalIff (G := arena B sat c faith chains e silent) c.once

include sat faith chains silent in
theorem measuredPeak (x : A) (label : A → A) (ok : Matched B x label) :
    (Carries B ∧ ∃ a b, B.op a b ≠ B.op b a) ↔
      ∃ j, j ≠ e ∧ 4 * (c.states.countP fun t => decide (label t = j)) =
        3 * c.states.length := by
  rw [(matchedIff B sat c faith chains e silent x label).mp ok]
  rw [transportIff B sat c faith chains e silent]
  exact peakIff (G := arena B sat c faith chains e silent) c.once

#print axioms measuredPeak
#print axioms matchedIff
#print axioms matchedInventory
#print axioms measuredRate
end UHM.ActicaContextTrial
