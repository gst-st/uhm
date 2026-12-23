import ActicaExperimentOrigin
set_option autoImplicit false

/-! The same adjacent renewal four times. The ends choose the change of
direction. No comparison, detector, spare carrier or conditional update. -/
namespace UHM.SelfExperiment
open ContactTransport
abbrev Three (X : Type) := X × X × X
variable {X : Type} (L : X → X → X)

def left (p : Three X) : Three X :=
  let q := renew L (p.1,p.2.1)
  (q.1,q.2,p.2.2)

def right (p : Three X) : Three X := (p.1,renew L p.2)

def sweep (p : Three X) := left L (right L (right L (left L p)))
def whole (p : Three X) (t : X) := L p.2.2 (L p.2.1 (L p.1 t))

def Gain (p : Three X) :=
  Quiet L p.2.1 p.1 ∧ ¬ Quiet L (sweep L p).2.1 (sweep L p).1

def Trigger (r x z : X) := Quiet L x r ∧ ¬ Quiet L x (L z r)

theorem shape (r x z : X) :
    let s := L z (L x r)
    sweep L (r,x,z) = (s,L s x,L s z) := rfl

variable {L} (law : Law L)
include law

theorem conserved (p : Three X) :
    whole L (left L p) = whole L p ∧ whole L (right L p) = whole L p :=
  ⟨funext fun t => congrArg (L p.2.2) (law.moves _ _ t),funext fun _ => law.moves _ _ _⟩

theorem invariant (p : Three X) (n : Nat) :
    whole L (Nat.repeat (sweep L) n p) = whole L p := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.repeat,sweep,(conserved law _).1,(conserved law _).2,
      (conserved law _).2,(conserved law _).1,ih]

theorem living (x s : X) : Quiet L (L s x) s ↔ Quiet L x s := by
  have e := shift law s x s
  rw [symmetric law (L s x) (L s s)] at e
  rw [symmetric law (L s x) s]
  unfold Quiet at e ⊢
  rw [show L (L s s) = L s from law.stable s] at e
  exact e

theorem sameAction {a b : X} (e : L a = L b) (z : X) : L (L z a) = L (L z b) := by
  funext t
  obtain ⟨u,rfl⟩ := law.onto z t
  rw [law.moves,law.moves z b,e]

/-- In the actual double passage, the former receiver is the writer.
The same pulse is now effective even if the old actor is replayed. -/
theorem criterion (r x z : X) : Gain L (r,x,z) ↔ Trigger L r x z := by
  change (Quiet L x r ∧ ¬ Quiet L (L (L z (L x r)) x) (L z (L x r))) ↔ _
  rw [living law]
  unfold Trigger
  apply and_congr_right
  intro e
  have f := sameAction law e z
  unfold Quiet
  rw [sameAction law f x,f]

theorem exchange (r x z : X) :
    let q := sweep L (r,x,z)
    Gain L (r,x,z) ↔ Quiet L x r ∧ L q.2.1 ≠ L x ∧
      L (left L q).2.1 ≠ L q.1 := by
  let s := L z (L x r)
  have eq : Quiet L (L s x) s ↔ Quiet L s x :=
    (living law x s).trans (symmetric law x s)
  change (Quiet L x r ∧ ¬Quiet L (L s x) s) ↔
    Quiet L x r ∧ ¬Quiet L s x ∧ ¬Quiet L (L s x) s
  exact ⟨fun h => ⟨h.1,fun e => h.2 (eq.mpr e),h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩

/-- No single step can escape the obstruction in any network. When
it fails, three positions and a fixed sweep already suffice. -/
theorem complete [DecidableEq X] :
    (∀ p : Three X, ¬ Gain L p) ↔ Rigid L := by
  rw [← rigid law]
  constructor
  · intro none x r z e
    funext t
    by_cases hit : L (L x (L z r)) t = L (L z r) t
    · exact hit
    exact False.elim (none (r,x,z) ((criterion law r x z).mpr
      ⟨e,fun same => hit (congrFun same t)⟩))
  rintro stop ⟨r,x,z⟩ h
  obtain ⟨e,bad⟩ := (criterion law r x z).mp h
  exact bad (stop x r z e)

/-- Diversification needs an existing interaction with each member.
The two inputs may be separate carriers of the same action. -/
theorem prior {r x z : X} (new : Gain L (r,x,z)) :
    ¬ Quiet L z r ∧ ¬ Quiet L z x := by
  obtain ⟨before,active⟩ := (criterion law _ _ _).mp new
  constructor
  · intro eq
    apply active
    unfold Quiet
    rw [sameAction law eq x,show L (L z r) = L r from eq]
    exact before
  intro eq
  have e := (shift law z x r).mpr before
  unfold Quiet at e
  rw [show L (L z x) = L x from eq] at e
  exact active e

/-- Intervene on the rewritten actor only. The next receiver's
operation changes exactly when a second silent pair can be activated. -/
theorem intervention (s x : X) :
    L (L (L s x) s) ≠ L (L x s) ↔ Gain L (s,s,x) := by
  rw [criterion law]
  have eq := sameAction law (show L (L s s) = L s from law.stable s) (L s x)
  rw [law.moves] at eq
  rw [← eq]
  exact ⟨fun diff => ⟨law.stable s,diff⟩,fun h => h.2⟩

end UHM.SelfExperiment
