import ActicaReturnSource
import ActicaReturnRepair
set_option autoImplicit false

/-! Two independent selection experiments. One asks about recovery
after a lost phase. The other compares inherited lines per common pulse.
Neither decision rule reads the period, the graph or the state count. -/
namespace UHM.ActicaReturnGate
open MathFoundations.Autogeny.Autopoiema OperationalNetwork.Actica.Autonomy
open ContactTransport ContactScale OrbitImage ActicaReturnControls
open ActicaReturnSource ActicaReturnRepair ActicaReturnLineage

variable {X : Type} {L : X → X → X} {a b : X} {p B m n : Nat}

/-- The handoff signals a change, with no count, timing or subsequent
readout. The receiver may prepare any one finite sequence of actors. -/
def Blind (L : X → X → X) (a b : X) :=
  ∃ w : List X, ∀ i, L (run (L a) i b) ≠ L b →
    L (play L w (run (L a) i b)) = L b

/-- Without even the change signal, a correct common word cannot
serve both a returned and a disturbed input. -/
theorem noSignal (law : Law L) (changed : L (L a b) ≠ L b) :
    ¬ ∃ w : List X, ∀ i, L (play L w (run (L a) i b)) = L b := by
  rintro ⟨w,h⟩
  exact changed (cancelWord law w ((h 1).trans (h 0).symm))

private theorem advance (law : Law L) {x y : X} (u : L x = L y) :
    L (L a x) = L (L a y) := by
  funext z
  obtain ⟨v,rfl⟩ := law.onto a z
  rw [law.moves,law.moves,u]

/-- A successful single handoff works for interruptions after arbitrarily
many pulses. Even a very long blind word cannot merge two changed phases. -/
theorem blindIff [DecidableEq X] (law : Law L) (changed : L (L a b) ≠ L b) :
    Blind L a b ↔ L (L a (L a b)) = L b := by
  constructor
  · rintro ⟨w,h⟩
    have result (bad : L (L a (L a b)) ≠ L b) : False := by
      have eq := cancelWord law w ((h 2 bad).trans (h 1 changed).symm)
      exact changed (cancelWord law [a] (x := L a b) (y := b) eq)
    -- Equality of functions need not be decidable. Prove it pointwise
    -- using the available separation of probe readings.
    funext x
    exact Decidable.byContradiction (fun bad => result (fun e => bad (congrFun e x)))
  · intro back
    have alt (i : Nat) : L (run (L a) i b) = L b ∨ L (run (L a) i b) = L (L a b) := by
      induction i with
      | zero => exact .inl rfl
      | succ i ih =>
        rw [append]
        rcases ih with h|h
        · exact .inr (advance law h)
        · exact .inl ((advance law h).trans back)
    exact ⟨[a],fun i h => (advance law ((alt i).resolve_left h)).trans back⟩

variable [DecidableEq X] {xs : List X}

/-- Possible challengers have a full panel, generative pair, transport
and a genuine order effect. This is a comparison class, not a claim that
all these sources arise or coexist. No connectivity or period test. -/
def Resistant (xs : List X) (L : X → X → X) (a b : X) (B m n : Nat) :=
  ∀ (Y : Type) [DecidableEq Y] (ys : List Y) (M : Y → Y → Y) (u v : Y),
    (∀ y, y ∈ ys) → Active M → OrderEffect M → Origin M u v →
    Nonempty (SelfReproCert (ActicaOrbit.record M)) →
    ¬ Fades n m (slots ys M u v B) (slots xs L a b B)

omit [DecidableEq X] in
theorem minimum (law : Law L) (order : OrderEffect L) (origin : Origin L a b)
    (first : First L a b p) : 2 ≤ p := by
  have pos := first.1
  have one : p ≠ 1 := by
    rintro rfl
    exact ActicaContactScale.firstChange law origin order first.2.1
  omega

theorem resistance (full : ∀ x, x ∈ xs) (law : Law L) (order : OrderEffect L)
    (origin : Origin L a b) (first : First L a b p)
    (hm : 0 < m) (hn : 0 < n) (many : 1 < B) :
    Resistant xs L a b B m n ↔ p = 2 := by
  have pos : 0 < B := by omega
  have actual := cycle full law first pos
  constructor
  · intro h
    have challenge : ∃ u v : Limits.Three, Control Limits.reflect u v ∧ First Limits.reflect u v 2 :=
      ⟨.red,.blue,two (by decide)⟩
    obtain ⟨u,v,ok,short⟩ := challenge
    let ys := [Limits.Three.red,Limits.Three.blue,Limits.Three.amber]
    have cover : ∀ t, t ∈ ys := by intro t; cases t <;> simp [ys]
    have no := h _ ys _ u v cover ok.active ok.order ok.origin ok.recordCert
    have bound : ¬ 2 < p := fun lt =>
      no ((equal_yield hn hm many (cycle cover ok.law short pos) actual).mpr lt)
    exact Nat.le_antisymm (Nat.le_of_not_gt bound) (minimum law order origin first)
  · rintro rfl Y dec ys M u v cover active clash birth certificate
    have other := lawOfReturn ys cover ((ActicaOrbit.transition ys cover active clash).mp certificate)
    obtain ⟨q,hit⟩ := existsFirst cover other u v
    exact fun fades => Nat.not_lt_of_le (minimum other clash birth hit)
      ((equal_yield hn hm many (cycle cover other hit pos) actual).mp fades)

/-- No period on either side of the experimental equivalence. -/
theorem mechanisms (full : ∀ x, x ∈ xs) (law : Law L) (order : OrderEffect L)
    (origin : Origin L a b) (hm : 0 < m) (hn : 0 < n) (many : 1 < B) :
    Blind L a b ↔ Resistant xs L a b B m n := by
  obtain ⟨p,first⟩ := existsFirst full law a b
  rw [resistance full law order origin first hm hn many,blindIff law
    (ActicaContactScale.firstChange law origin order)]
  have low := minimum law order origin first
  constructor
  · intro h
    exact Nat.le_antisymm (Nat.le_of_not_gt (fun lt => first.2.2 2 (by decide) lt h)) low
  · rintro rfl
    exact first.2.1

theorem geometry (full : ∀ x, x ∈ xs) (ne : a ≠ b) (mov : Active L)
    (order : OrderEffect L) (c : Nonempty (SelfReproCert (ActicaOrbit.record L)))
    (hm : 0 < m) (hn : 0 < n) (many : 1 < B) :
    Ring L a b ↔ Origin L a b ∧ Align L ∧ Resistant xs L a b B m n := by
  have law := lawOfReturn xs full ((ActicaOrbit.transition xs full mov order).mp c)
  rw [ActicaContactScale.earliest xs full ne mov order c]
  constructor
  · rintro ⟨o,s,d,e⟩
    exact ⟨o,s,(mechanisms full law order o hm hn many).mp ((blindIff law d).mpr e)⟩
  · rintro ⟨o,s,pass⟩
    have d := ActicaContactScale.firstChange law o order
    exact ⟨o,s,d,(blindIff law d).mp ((mechanisms full law order o hm hn many).mpr pass)⟩

end UHM.ActicaReturnGate
