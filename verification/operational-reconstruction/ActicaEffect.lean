import ActicaSelfTrace
import EffectSchedule
import ActionPolarity

/-! Predictive equivalence at an actual certified reproduction step.
The old effects are measured by the observation port and all declared
finite experiments. No separation of the organizational labels is used. -/
set_option autoImplicit false
namespace UHM.ActicaEffect
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Bell
open SelfTrace EffectRetention ActionPolarity

variable {M : AutRealObj} {I B : Type}
variable (C : SelfReproCert M) (test : I → State M → State M)

/-- The distinguished action is production with the description and
resource of the certificate, whose execution is SelfTrace.executes.
Other actions are the declared interventions on this valid sector. -/
def experiments : System (State M) (Option I) Unit M.Obs where
  step
    | none => update C
    | some i => test i
  read _ x := M.obs x.val

def profile (x : State M) (w : List (Option I)) :=
  M.obs (run (experiments C test) w x).val

theorem exactProfile (x y : State M) :
    Equivalent (experiments C test) x y ↔ profile C test x = profile C test y := by
  rw [equivalent_iff_all_words]
  exact ⟨fun h => funext (h ()), fun e _ w => congrFun e w⟩

/-- A full record describes the successor up to every available test.
It need not encode the initial state, program, resource or old response. -/
def Complete (q : State M → B) :=
  ∀ x y, q x = q y → profile C test (update C x) = profile C test (update C y)

/-- Check the full condition by one-step comparisons. J may relate
different hidden states. Conversely the family of all finite experiments
itself supplies a witness. -/
theorem localTest (q : State M → B) :
    Complete C test q ↔ ∃ J : State M → State M → Prop,
      (∀ x y, q x = q y → J (update C x) (update C y)) ∧
      (∀ x y, J x y → M.obs x.val = M.obs y.val) ∧
      (∀ x y, J x y → J (update C x) (update C y)) ∧
      (∀ x y, J x y → ∀ i, J (test i x) (test i y)) := by
  constructor
  · intro h
    refine ⟨Equivalent (experiments C test),
      fun x y same => (exactProfile _ _ _ _).mpr (h x y same), ?_, ?_, ?_⟩
    · exact fun _ _ rel => rel _ (.seed ())
    · exact fun _ _ rel => equivalent_step _ rel none
    · exact fun _ _ rel i => equivalent_step _ rel (some i)
  rintro ⟨J,after,read,next,take⟩ x y same
  have trace (w : List (Option I)) (a b : State M) (r : J a b) :
      J (run (experiments C test) w a) (run (experiments C test) w b) := by
    induction w generalizing a b with
    | nil => exact r
    | cons i w ih =>
      cases i with
      | none => exact ih _ _ (next a b r)
      | some i => exact ih _ _ (take a b r i)
  exact funext fun w => read _ _ (trace w _ _ (after x y same))

variable {C test} {q : State M → B}

theorem Complete.transport (h : Complete C test q) :
    Transfer (update C) (Equivalent (experiments C test)) q := by
  let S := experiments C test
  exact ⟨⟨equivalent_refl S, equivalent_symm S, equivalent_trans S⟩,
    fun _ _ e => equivalent_step S e none,
    fun _ _ e => (exactProfile C test _ _).mpr (h _ _ e)⟩

/-- No present effect was stipulated in Complete. On two independently
witnessed prefixes it now follows, including arbitrarily long later tests. -/
theorem Complete.lossless (h : Complete C test q)
    {x y : State M} {m n : Nat}
    (a : Repeat (update C) q x m) (b : Repeat (update C) q y n)
    (meet : q (orbit (update C) m x) = q (orbit (update C) n y)) :
    profile C test (orbit (update C) m x) = profile C test (orbit (update C) n y) :=
  (exactProfile _ _ _ _).mp (h.transport.retained a b meet)

theorem Complete.reproduce [DecidableEq B] (h : Complete C test q)
    (see : M.Obs → B) (read : ∀ x, q x = see (M.obs x.val))
    (ports : List B) (cover : ∀ b, b ∈ ports)
    (x : State M) (n : Nat) (late : ports.length ≤ n) :
    let z := orbit (update C) n x
    ∃ y, wait (update C) q (q z) ports.length (update C z) = some y ∧
      profile C test y = profile C test z := by
  have vis : Visible (Equivalent (experiments C test)) q := by
    intro u v same
    rw [read,read]
    exact congrArg see (same _ (.seed ()))
  obtain ⟨y,hit,e⟩ := h.transport.bounded vis ports cover x n late
  exact ⟨y,hit,(exactProfile _ _ _ _).mp e⟩

/-- Extra unobservable tags are allowed. The plan reads the messages
from handoff onward. It does not read the hidden state or the old profile. -/
theorem replayFromStream {m : Nat} {code : State M → Fin m}
    (h : Complete C test code) (x : State M) (n : Nat) (late : m ≤ n) :
    let z := orbit (update C) n x
    let t := Schedule.plan (Schedule.stream (update C) code z)
    m ≤ t ∧ t ≤ Schedule.cost m ∧
      profile C test (orbit (update C) t z) = profile C test z := by
  have rep := repeatAt (List.finRange m) List.mem_finRange (update C) code x n
    (by simpa using late)
  obtain ⟨lo,hi,rel⟩ := Schedule.replay h.transport (h.transport.recurrence rep)
  exact ⟨lo,hi,(exactProfile _ _ _ _).mp rel⟩

/-- The actual profile is a sufficient record at all phases. Thus in
the returning sector it loses as much information as any complete one. -/
theorem coarsest (C : SelfReproCert M) (test : I → State M → State M) :
    Complete C test (profile C test) := by
  intro x y eq
  exact (exactProfile C test _ _).mp
    (equivalent_step _ ((exactProfile C test _ _).mpr eq) none)

/-- A common calibration experiment at a fixed port, not a requested
future label. The entire handoff of each prepared pair is unlabelled.
There need be no common age, period, or timing channel. -/
theorem Complete.pair {X : Type} {k : Nat} (h : Complete C test q)
    (A : Apparatus X k) (reference : X) (w : List (Option I)) (meter : M.Obs → BitVec k)
    (send : X → X → X → X → B)
    (swap : ∀ a b u v, send a b u v = send a b v u)
    (available : ∀ i a b, ∃ s n, Repeat (update C) q s n ∧
      let z := orbit (update C) n s
      q z = send a b (A.step i a) (A.step i b) ∧
      meter (profile C test z w) = A.port (A.step i reference)) :
    A.Recover := by
  intro i j a b same
  obtain ⟨x,m,l,tag,cal⟩ := available i a b
  obtain ⟨y,n,r,tag',cal'⟩ := available j a b
  have meet : q (orbit (update C) m x) = q (orbit (update C) n y) := by
    rw [tag,tag']
    rcases same with ord|rev
    · rw [ord.1,ord.2]
    · rw [rev.1,rev.2,swap]
  have e := congrArg meter (congrFun (h.lossless l r meet) w)
  rw [cal,cal',A.visible,A.visible] at e
  exact (BitVec.xor_left_inj _).mp e

end UHM.ActicaEffect
