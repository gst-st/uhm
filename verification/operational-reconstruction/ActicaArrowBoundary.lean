import ActicaArrowRelay
set_option autoImplicit false

/-! A source can supply a sign by comparing endpoint masses from its
own recurrence experiment. Other sources need not share its delay,
oscillator, or microscopic alphabet. -/
namespace UHM.ArrowBoundary
open ArrowAssembly ArrowRelay OrientationBias CorrelationAge

variable {V X : Type} {R : V → X → X → Prop} {root : V}

/-- The two ports are named in the local convention, with no clock
conversion between sites. Only a strict difference is evidence. -/
def Lead (d : Bool → Nat) (b : Bool) := d (!b) < d b

def ends (D : Motion X) (xs : List X) (u : X → Nat) (K : X → Bool) (k : Nat)
    (chart : Bool) (b : Bool) :=
  if b = chart then mass xs u (K ∘ Nat.repeat D.back k)
  else mass xs u (K ∘ Nat.repeat D.step k)

theorem origin (D : Motion X) (xs : List X) (flow : OrientationBias.Closed xs D.step)
    (W : X → Nat) (K : X → Bool) (fixed : ∀ x, W (D.step x) = W x)
    (symm : ∀ x, W (D.turn x) = W x) (even : ∀ x, K (D.turn x) = K x)
    (k : Nat) (chart b : Bool) :
    Lead (ends D xs (aged D (restrict W K) k) K k chart) b ↔
      b = chart ∧ 0 < mass xs W (fun x => K x && !K (Nat.repeat D.step (k+k) x)) := by
  have h := attained D W K fixed symm even k (xs := xs)
  dsimp only at h
  rw [markLoss D W K flow fixed symm even k] at h
  cases b <;> cases chart <;> simp [Lead,ends,h]

/-- No directional evidence in a symmetric unconditioned ensemble. -/
theorem silent (D : Motion X) (xs : List X) (mirror : OrientationBias.Closed xs D.turn)
    (W : X → Nat) (K : X → Bool) (symm : ∀ x, W (D.turn x) = W x)
    (even : ∀ x, K (D.turn x) = K x) (k : Nat) (chart b : Bool) :
    ¬ Lead (ends D xs W K k chart) b := by
  have h := eventBound mirror D.invol W (K ∘ Nat.repeat D.back k)
  have rev : (K ∘ Nat.repeat D.back k) ∘ D.turn = K ∘ Nat.repeat D.step k := by
    funext x
    simp only [Function.comp_def,← (flipIterate D k x).1,even]
  rw [rev,(surplusZero mirror D.invol W).mpr (fun x _ => symm x)] at h
  unfold gap at h
  cases b <;> cases chart <;> simp [Lead,ends] <;> omega

def Local (d : V → Bool → Nat) (i : V) := Lead (d i)
def Admitted (R : V → X → X → Prop) (d : V → Bool → Nat) (p : V → Bool) :=
  Valid R p ∧ Accepts (Local d) p

/-- A single nonzero comparison fixes every reachable sign if
admissible. A conflict elsewhere is not resolved by selecting a root. -/
theorem forced {d : V → Bool → Nat} {p q : V → Bool} {b : Bool}
    (paths : Reached R root) (signal : Lead (d root) b)
    (hp : Admitted R d p) (hq : Admitted R d q) : p = q :=
  pinned R paths hp.1 hq.1 ((hp.2 _ _ signal).trans (hq.2 _ _ signal).symm)

/-- Construct and test the only possible solution using arbitrary
paths from the source with an informative measurement. -/
theorem solve {d : V → Bool → Nat} {b : Bool} (signal : Lead (d root) b)
    (route : V → Bool) (paths : ∀ i, ArrowTransport.Walk (overlap R) root i (route i)) :
    (∃ p, Admitted R d p) ↔ Admitted R d (fun i => b ^^ route i) := by
  constructor
  · rintro ⟨q,h⟩
    have eq : (fun i => b ^^ route i) = q := by
      funext i
      rw [← (relative R h.1).walk (paths i),h.2 root b signal,
        ← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
    rw [eq]; exact h
  exact fun h => ⟨_,h⟩

theorem ties {d : V → Bool → Nat} {p : V → Bool} (h : Valid R p)
    (equal : ∀ i, d i false = d i true) (v : V) :
    Admitted R d p ∧ Admitted R d (ArrowAssembly.flip p) ∧ p ≠ ArrowAssembly.flip p ∧
    ∀ A, Run (overlap R) (Local d) A → ∀ i b, ¬ A i b := by
  have no (i b) : ¬ Local d i b := by cases b <;> simp [Local,Lead,equal i]
  refine ⟨⟨h,fun i b k => False.elim (no i b k)⟩,
    ⟨opposite _ h,fun i b k => False.elim (no i b k)⟩,?_,?_⟩
  · intro eq
    have e := congrFun eq v
    unfold ArrowAssembly.flip at e
    cases h0 : p v <;> rw [h0] at e <;> contradiction
  intro A legal i b claim
  obtain ⟨j,a,_,pin,_⟩ := sound legal claim
  exact no j a pin

/-- Composition from one measured boundary through finite legal
deliveries and an actual execution of the two-port cells. -/
theorem network {d : V → Bool → Nat} {p : V → Bool} {b : Bool} [DecidableEq X]
    [DecidableRel (link R p)] (events : List X) (nd : events.Nodup)
    (covers : ∀ x, x ∈ events) (sites : List V) (full : ∀ i, i ∈ sites)
    (paths : Reached R root) (signal : Lead (d root) b) (ok : Admitted R d p) :
    (∀ q, Admitted R d q → p = q) ∧
    (∃ w, MeetingPlan.Plays (link R p) w) ∧
    ∃ A, Run (overlap R) (Local d) A ∧ ArrowRelay.Closed (overlap R) A ∧
      ∀ i a, A i a ↔ p i = a := by
  have pin : Local d root (p root) := by rw [ok.2 root b signal]; exact signal
  exact ⟨fun _ h => forced paths signal ok h,
    (MeetingPlan.plays_iff _ events nd covers).mpr ok.1,
    assemble ok.1 ok.2 root pin paths sites full⟩

end UHM.ArrowBoundary
