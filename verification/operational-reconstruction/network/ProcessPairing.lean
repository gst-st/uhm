import OperationalProcess
import DistinctionDynamics

/-!
A primitive colour and an arbitrary channel are different kinds of objects.
Run the table on the visible alphabet of the relational laboratory. At the
omission of an active colour the physical permutation fixes that port. This
convention makes the device reversible there, but the idle response at an
omission is never evidence for closing a visible path.
-/
set_option autoImplicit false

namespace OperationalNetwork.Process

/-- A numbering of precisely the observable ports. The extra symbol in the
    pairing table has no laboratory preparation. -/
structure Chart {X : Type} (P : Pairing X) (n : Nat) where
  port : Fin n → X
  visible : ∀ x, port x ≠ P.hole
  faithful : ∀ {x y}, port x = port y → x = y
  index : ∀ z : X, z ≠ P.hole → Fin n
  covers : ∀ z h, port (index z h) = z

namespace Chart
variable {X : Type} {P : Pairing X} {n : Nat} (D : Chart P n)
variable [DecidableEq X]

def step (a : X) (x : Fin n) : Fin n :=
  if h : D.port x = a then x else D.index (P.move a (D.port x)) (fun e => h (P.miss.mp e))

theorem omitted (a : X) (x : Fin n) (h : D.port x = a) : D.step a x = x := by
  simp [step, h]

theorem active (a : X) (x : Fin n) (h : D.port x ≠ a) :
    D.port (D.step a x) = P.move a (D.port x) := by
  simp only [step, dite_eq_right h, D.covers]

theorem idle (x : Fin n) : D.step P.hole x = x :=
  D.faithful ((D.active _ x (D.visible x)).trans (P.idle _))

theorem undo (a : X) (x : Fin n) : D.step a (D.step a x) = x := by
  by_cases h : D.port x = a
  · rw [D.omitted _ _ h, D.omitted _ _ h]
  have k : D.port (D.step a x) ≠ a := by
    rw [D.active _ _ h]
    intro e
    exact D.visible x ((P.undo _ _).symm.trans ((congrArg (P.move a) e).trans (P.self _)))
  apply D.faithful
  rw [D.active _ _ k, D.active _ _ h, P.undo]

/-- Use the ordinary cell-to-cell laboratory process and the same detector
    for a primitive colour, a composite or any other instrument. -/
def device (a : X) : (relLab n).Proc .cell .cell := fun x y => D.step a x = y

def primitive (a : X) : Channel (relLab n) .cell .cell :=
  Quotient.mk _ (D.device a)

theorem reversible (a : X) :
    compose (D.primitive a) (D.primitive a) = D.primitive P.hole := by
  have e : (relLab n).after (D.device a) (D.device a) = D.device P.hole := by
    apply funext (α := Fin n)
    intro x
    apply funext (α := Fin n)
    intro z
    apply propext
    change (∃ y : Fin n, D.step a x = y ∧ D.step a y = z) ↔ D.step P.hole x = z
    rw [D.idle]
    constructor
    · rintro ⟨_, rfl, h⟩
      rwa [D.undo] at h
    · rintro rfl
      exact ⟨_, rfl, D.undo _ _⟩
  exact congrArg (fun p => (Quotient.mk _ p : Channel (relLab n) .cell .cell)) e

omit [DecidableEq X] in
theorem associative (p q r : Channel (relLab n) .cell .cell) :
    compose (compose p q) r = compose p (compose q r) := by
  induction p using Quotient.inductionOn with
  | _ u =>
    induction q using Quotient.inductionOn with
    | _ v =>
      induction r using Quotient.inductionOn with
      | _ w =>
        exact congrArg (fun f => (Quotient.mk _ f : Channel (relLab n) .cell .cell))
          (associativeWiring u v w)

def input (x : Fin n) : State (relLab n) .cell := Quotient.mk _ (prepare x)

theorem applyOne (a : X) (x : Fin n) :
    compose (input x) (D.primitive a) = input (D.step a x) := by
  apply Quotient.sound
  apply (supportComplete _ _).mpr
  intro z
  change (∃ y : Fin n, x = y ∧ D.step a y = z) ↔ D.step a x = z
  exact ⟨fun ⟨_, e, f⟩ => (congrArg (D.step a) e).trans f, fun h => ⟨x, rfl, h⟩⟩

theorem applyTwo (a b : X) (x : Fin n) :
    compose (input x) (compose (D.primitive a) (D.primitive b)) =
      input (D.step b (D.step a x)) := by
  rw [← D.applyOne b, ← D.applyOne a]
  exact congrArg (fun f => (Quotient.mk _ f : State (relLab n) .cell))
    (associativeWiring (prepare x) (D.device a) (D.device b)).symm

def path (a b : X) (x : Fin n) : Prop :=
  D.port x ≠ a ∧ D.port (D.step a x) ≠ b

/-- A candidate colour must apply on every genuine path. Its output must
    agree under every completed experiment on the resulting preparation. -/
def closes (a b c : X) : Prop :=
  ∀ x, D.path a b x → D.port x ≠ c ∧
    compose (input x) (compose (D.primitive a) (D.primitive b)) =
      compose (input x) (D.primitive c)

theorem closes_iff (a b c : X) : D.closes a b c ↔ P.Closes a b c := by
  have endpoint (x) (h : D.path a b x) :
      D.port (D.step b (D.step a x)) = P.move b (P.move a (D.port x)) := by
    rw [D.active b _ h.2, D.active a _ h.1]
  constructor
  · intro h z hz hy hw
    let x := D.index z hz
    have hx : D.port x = z := D.covers z hz
    have ha : D.port x ≠ a := by
      rw [hx]
      exact fun e => hy (P.miss.mpr e)
    have hb : D.port (D.step a x) ≠ b := by
      rw [D.active a _ ha, hx]
      exact fun e => hw (P.miss.mpr e)
    have pathOk : D.path a b x := ⟨ha,hb⟩
    obtain ⟨hc,eq⟩ := h x pathOk
    rw [D.applyTwo, D.applyOne] at eq
    have out := congrArg D.port (distinctPreparations.mp eq)
    rwa [endpoint x pathOk, D.active c _ hc, hx] at out
  · intro h x ok
    have eq := h (D.port x) (D.visible x) (fun e => ok.1 (P.miss.mp e))
      (by rw [← endpoint x ok]; exact D.visible _)
    have hc : D.port x ≠ c := fun e => D.visible _ ((endpoint x ok).trans
      (eq.trans (P.miss.mpr e)))
    refine ⟨hc, ?_⟩
    rw [D.applyTwo, D.applyOne]
    apply congrArg input
    apply D.faithful
    rw [endpoint x ok, D.active c _ hc, eq]

theorem visible_iff : (∀ a b, ∃ c, D.closes a b c) ↔ P.VisibleLaw := by
  simp only [Pairing.VisibleLaw, D.closes_iff]

/-- The closed experiment fixes the prepared input, the tested device
    and a single-symbol output filter. -/
def probe (x z : Fin n) : Test (relLab n) .cell .cell :=
  .before (prepare x) (.thenDo (detect z) .closed)

omit [DecidableEq X] in
theorem readProbe (x z : Fin n) (m : Channel (relLab n) .cell .cell) :
    outcome (probe x z) m =
    outcome (.thenDo (L := relLab n) (detect z) .closed) (compose (input x) m) := by
  induction m using Quotient.inductionOn with
  | _ p => rfl

theorem recordSplit (a b c : X) (x : Fin n)
    (ne : D.step b (D.step a x) ≠ D.step c x) :
    ∃ z, outcome (probe x z) (compose (D.primitive a) (D.primitive b)) ∧
      ¬ outcome (probe x z) (D.primitive c) := by
  let z := D.step b (D.step a x)
  refine ⟨z, ?_⟩
  rw [readProbe, readProbe, D.applyTwo, D.applyOne]
  exact ⟨(exactSymbol _ _).mpr rfl, fun h => ne ((exactSymbol _ _).mp h).symm⟩

theorem channelSplit (a b c : X) (x : Fin n)
    (ne : D.step b (D.step a x) ≠ D.step c x) :
    compose (D.primitive a) (D.primitive b) ≠ D.primitive c := by
  obtain ⟨t,yes,no⟩ := D.recordSplit _ _ _ x ne
  intro h
  rw [h] at yes
  exact no yes

/-- Residues 0..6 are the physical symbols. Symbol 7 denotes the hole. -/
def circular : Chart Pairing.schedule 7 where
  port := Fin.castSucc
  visible := by decide
  faithful := by decide
  index i h := ⟨i.val, by change i ≠ 7 at h; omega⟩
  covers := by intro z _; exact Fin.ext rfl

/-- Exactly the same lab can instead use the nonzero binary words. -/
def binary : Chart Pairing.binary 7 where
  port := Fin.succ
  visible := by decide
  faithful := by decide
  index i _ := ⟨i.val-1, by omega⟩
  covers := by intro z h; change z ≠ 0 at h; apply Fin.ext; simp; omega

theorem circularRejects : ¬ (∀ a b, ∃ c, circular.closes a b c) :=
  fun h => Pairing.scheduleFails (circular.visible_iff.mp h)

theorem binaryAccepts : ∀ a b, ∃ c, binary.closes a b c :=
  binary.visible_iff.mpr Pairing.binaryLaw

/-- Two visible paths suffice. Their closing colours are 2 and 4.
    For candidates 1 and 2 use 3→4→5. For all others use 1→6→3.
    Both the composite and the proposed primitive are tested strictly
    away from their omissions. The test is independent of the idle
    convention at an omitted input. -/
theorem circularRecords (c : Fin 8) :
    ∃ x z : Fin 7, circular.path 0 1 x ∧ circular.port x ≠ c ∧
      outcome (probe x z) (compose (circular.primitive 0) (circular.primitive 1)) ∧
      ¬ outcome (probe x z) (circular.primitive c) := by
  have split : ∀ d : Fin 8, let x : Fin 7 := if d = 1 ∨ d = 2 then 3 else 1
      circular.path 0 1 x ∧ circular.port x ≠ d ∧
      circular.step 1 (circular.step 0 x) ≠ circular.step d x := by
    unfold path
    decide
  obtain ⟨ok,active,ne⟩ := split c
  obtain ⟨z,yes,no⟩ := circular.recordSplit _ _ _ _ ne
  exact ⟨_, z, ok, active, yes, no⟩

/-- Even for the binary table it would be wrong to require *total*
    primitive channels to be closed under composition. Their behaviour
    at the omitted inputs is not part of the visible path law. -/
theorem binaryTotalFails (c : Fin 8) :
    compose (binary.primitive 1) (binary.primitive 2) ≠ binary.primitive c := by
  have split : ∀ d : Fin 8, ∃ x : Fin 7,
      binary.step 2 (binary.step 1 x) ≠ binary.step d x := by decide
  obtain ⟨x, ne⟩ := split c
  exact binary.channelSplit _ _ _ x ne

end Chart
end OperationalNetwork.Process
