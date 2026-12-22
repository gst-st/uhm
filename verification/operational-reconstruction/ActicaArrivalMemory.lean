import ActicaArrivalScale
set_option autoImplicit false

/-! A response depends on the internal dynamics between sensing and use.
The delay and the sequence of private moves are not available to the reader. -/
namespace UHM.Arrival
open OperationalNetwork.Refinement
variable {X B M : Type}

/-- Any finite number of admissible private transitions, including zero. -/
inductive Wait (step : M → M → Prop) (a : M) : M → Prop
  | now : Wait step a a
  | next {b c} : Wait step a b → step b c → Wait step a c

def Survives (step : M → M → Prop) : Prop :=
  ∃ i j, ∀ r, Wait step i r → Wait step j r → False

def Delayed [DecidableEq X] (T : X → X → Int) (p : B → X) (x y : X)
    (e : Nat) (step : M → M → Prop) : Prop :=
  ∃ (write : (B → Int) → M) (read : M → Bool → Bool),
    ∀ t ∈ [x,y], ∀ w, Band e w (sample T p t) →
      ∀ r, Wait step (write w) r → ∀ q, read r q = late x t q

/-- A pair of disjoint forward sets is stronger than two distinct states.
No observer of the waiting sequence is supplied to the decoder. -/
theorem survivesIff (step : M → M → Prop) [DecidableRel (Wait step)] :
    Survives step ↔ ∃ (i j : M) (test : M → Bool),
      (∀ r, Wait step i r → test r = false) ∧ (∀ r, Wait step j r → test r = true) := by
  constructor
  · rintro ⟨i,j,safe⟩
    exact ⟨i,j,fun r => decide (Wait step j r),fun r h => decide_eq_false (safe r h),
      fun _ h => decide_eq_true h⟩
  rintro ⟨i,j,test,a,b⟩
  exact ⟨i,j,fun r hi hj => Bool.false_ne_true ((a r hi).symm.trans (b r hj))⟩

theorem reset (step : M → M → Prop) (r : M) (erase : ∀ i, Wait step i r) :
    ¬ Survives step := by
  rintro ⟨i,j,h⟩
  exact h r (erase i) (erase j)

/-- Waiting for zero or one unannounced flip is enough to lose the bit,
although every individual move is reversible. -/
theorem hiddenFlip : ¬ Survives (fun a b : Bool => b = !a) := by
  apply reset _ false
  intro i
  cases i with
  | false => exact .now
  | true => exact .next .now rfl

theorem latch : Survives (fun a b : Bool => b = a) := by
  have stable (a b : Bool) (h : Wait (fun i j : Bool => j = i) a b) : b = a := by
    induction h with
    | now => rfl
    | next _ eq ih => exact Eq.trans eq ih
  exact ⟨false,true,fun r h k => Bool.false_ne_true ((stable _ r h).symm.trans (stable _ r k))⟩

variable [DecidableEq X] {T : X → X → Int} {g : TimedNetwork X}

theorem separation (T : X → X → Int) (bs : List B) (p : B → X)
    (full : ∀ b, b ∈ bs) (x y : X) (ne : y ≠ x) (e : Nat)
    (step : M → M → Prop) [DecidableRel (Wait step)] :
    Delayed T p x y e step ↔ e < stopError T bs p x y ∧ Survives step := by
  have front := threshold T bs p full x y ne e (id : Bool → Bool)
    ⟨false,true,Bool.false_ne_true⟩
  constructor
  · rintro ⟨write,read,ok⟩
    constructor
    · apply front.mp
      refine ⟨fun w => read (write w) false,fun r q => if r then !q else q,?_⟩
      intro t ht w hw q
      dsimp only [id]
      rw [ok t ht w hw _ .now false]
      by_cases h : t = x <;> simp [late,h]
    · refine ⟨write (sample T p x),write (sample T p y),?_⟩
      intro r a b
      have i := ok x (by simp) _ ⟨0,fun _ => by constructor <;> omega⟩ r a false
      have j := ok y (by simp) _ ⟨0,fun _ => by constructor <;> omega⟩ r b false
      simpa [late,ne] using i.symm.trans j
  rintro ⟨easy,safe⟩
  obtain ⟨i,j,test,a,b⟩ := (survivesIff step).mp safe
  obtain ⟨write,read,ok⟩ := front.mpr easy
  refine ⟨fun w => if write w then j else i,fun r => read (test r),?_⟩
  intro t ht w hw r path q
  have eq : test r = write w := by
    cases h : write w
    · exact a r (by simpa [h] using path)
    · exact b r (by simpa [h] using path)
  dsimp only
  rw [eq]
  exact ok t ht w hw q

theorem experiment (h : Fits T g) (x y z : X) (ne : y ≠ x) (e : Nat)
    (step : M → M → Prop) [DecidableRel (Wait step)] :
    Delayed T (pair y z) x y e step ↔
    loop T x z + 4 * (e : Int) < circuit T x y z ∧ Survives step := by
  have full : ∀ i : Bool, i ∈ [false,true] := by decide
  have bit : ∃ i j : Bool, id i ≠ id j := ⟨false,true,Bool.false_ne_true⟩
  rw [separation T _ _ full x y ne, ← threshold T _ _ full x y ne e id bit,
      triangleTest h x y z ne, and_iff_left bit]

end UHM.Arrival
