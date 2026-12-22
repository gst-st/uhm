import PortChart
import CarrierWidth

/-! End-to-end passage from physical port tests to the register bound.
The width and the signs are outputs. All readings used here must be
available on the same sector. -/
set_option autoImplicit false
namespace UHM.SwitchSource
open PortChart ActionPolarity CarrierWidth
variable {P X Y : Type} {o : P} {S : P → P → P}

/-- A sector with visible ports and a local level reading. No binary
address, valency, number of lines or table of coefficients is given. -/
structure Sector (X : Type) (o : P) (S : P → P → P) where
  q : X → P
  level : X → Nat
  separates : ∀ a b, q a = q b → level a = level b → a = b
  mobile : ∀ x y, ∃ g : X → X, g x = y ∧ ∀ a b c,
    q a = q b → q c = q b → level a < level b → level b < level c →
    q (g a) = q (g b) ∧ q (g c) = q (g b) ∧
      ((level (g a) < level (g b) ∧ level (g b) < level (g c)) ∨
       (level (g c) < level (g b) ∧ level (g b) < level (g a)))
  start : Bool → X
  initial : ∀ b, q (start b) = o
  contrast : start false ≠ start true
  step : P → X → X
  idle : ∀ z, step o z = z
  visible : ∀ x z, q (step x z) = S x (q z)
  faithful : ∀ x, Function.Injective (step x)

/-- For each known preparation, one unlabelled pair must suffice to
reproduce the effect of the switch. No side record of the instruction. -/
def Continues (A : Sector X o S) (R : Type) : Prop :=
  ∃ (effect : P → R) (run : X → X → X → X → R),
    Function.Injective effect ∧ (∀ a b u v, run a b u v = run a b v u) ∧
    ∀ x a b, run a b (A.step x a) (A.step x b) = effect x

variable [DecidableEq P] (h : Laws o S) (ports : List P) (all : ∀ x, x ∈ ports)

def measure (A : Sector X o S) : Apparatus X (build h ports).width where
  port z := address h ports all (A.q z)
  level := A.level
  separates a b eq same := A.separates _ _ (by
    have e := congrArg (build h ports).port eq
    simpa only [port_address] using e) same
  mobile := by
    intro x y
    obtain ⟨g,hit,preserve⟩ := A.mobile x y
    refine ⟨g,hit,?_⟩
    rintro a b c ⟨e,f,between⟩
    have pull (u v : P) (eq : address h ports all u = address h ports all v) : u = v := by
      simpa only [port_address] using congrArg (build h ports).port eq
    rcases between with l|r
    · obtain ⟨u,v,m⟩ := preserve a b c (pull _ _ e) (pull _ _ f) l.1 l.2
      exact ⟨congrArg _ u,congrArg _ v,m⟩
    · obtain ⟨u,v,m⟩ := preserve c b a (pull _ _ f) (pull _ _ e) r.1 r.2
      exact ⟨congrArg _ v,congrArg _ u,Or.symm m⟩
  start := A.start
  initial b := by rw [A.initial,address_origin]
  contrast := A.contrast
  step i := A.step ((build h ports).port i)
  idle z := by rw [Chart.origin,A.idle]
  visible i z := by rw [A.visible,address_switch,address_port]
  faithful _ := A.faithful _

theorem recover {R : Type} (A : Sector X o S) (ha : Continues A R) :
    (measure h ports all A).Recover := by
  obtain ⟨effect,run,inj,sym,ok⟩ := ha
  exact (measure h ports all A).fromContinuation
    (effect ∘ (build h ports).port) (inj.comp (build h ports).independent)
    run sym (fun i => ok _)

variable [DecidableEq X] [DecidableEq Y]

/-- The very same physical switches and line reports must both work.
The decoder is given all ordered readings, no limit on retries. -/
theorem selection {R T : Type} (A : Sector X o S) (B : Sector Y o S)
    (ha : Continues A R) (hb : Continues B T)
    (decoder : Signs (build h ports).width → Bool)
    (left : ∀ y, Channel (measure h ports all A).phase y → decoder y = false)
    (right : ∀ y, Channel (measure h ports all B).phase y → decoder y = true) :
    (build h ports).width = 3 :=
  width _ _ (recover h ports all A ha) (recover h ports all B hb) decoder left right

end UHM.SwitchSource
