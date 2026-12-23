import ActicaAccumulationPair
set_option autoImplicit false

/-! A learned operation is a program with one common input stride.
A fresh anchor is required in each context. No context identifier or
external table enters the program. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X} {p q r d : X × X}
  {ps qs w : Path X} {H : X → X}

def twice (L : X → X → X) (d : X × X) (t : X) := effect L d (effect L d t)

def policy (L : X → X → X) (r : X × X) (w : Path X) := play L w ∘ twice L r

def Fits (L : X → X → X) (d r : X × X) (w : Path X) (H : X → X) :=
  ∀ t n, H (Nat.repeat (twice L d) n t) = Nat.repeat (policy L r w) n (H t)

def Knows (L : X → X → X) (d r : X × X) (ps : Path X) (H : X → X) :=
  ∃ w, Legal ps w ∧ Fits L d r w H

theorem retention (extension : Simulates L ps qs) (known : Knows L d r ps H) :
    Knows L d r qs H := by
  obtain ⟨w,ok,fit⟩ := known
  obtain ⟨v,m,same⟩ := extension w ok
  refine ⟨v,m,?_⟩
  unfold Fits policy
  rw [same]
  exact fit

theorem old {F : X → X} (h : Sends F (effect L d) (effect L r)) (ps : Path X) :
    Knows L d r ps F := by
  refine ⟨[],by simp [Legal],fun t n => ?_⟩
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.repeat,Nat.repeat,twice,h _,h _,ih]
    rfl

variable [DecidableEq X] {a b : X}
variable (e : Encounter L a b) (g : OrbitSupport.Chain L a b)
  (span : e.frame.Spans a) (u : Preserves L L H)
include e g span u

/-- A residual from a single transition identifies the entire
action of every successful program, even across different anchors. -/
theorem identifies (r s : X × X) (x : X) (j : Nat) (w : Path X) :
    let p := residual L r s (H x) (H (effect L (a,b) x)) j
    Fits L (a,b) r w H ↔ play L w = effect L p := by
  let p := residual L r s (H x) (H (effect L (a,b) x)) j
  have valid : Fits L (a,b) r [p] H := by
    have bound := (revision e g span u r s x j).2.1
    have eq : effect L (x,effect L (a,b) x) = twice L (a,b) :=
      funext (doubling e g.faithful span _ _)
    rw [eq] at bound
    exact bound
  constructor
  · intro fit
    have eq : play L w (twice L r (H x)) = play L [p] (twice L r (H x)) :=
      (fit x 1).symm.trans (valid x 1)
    exact (oneWitness (flat e g.faithful span) (visits e g.faithful span _) w [p]).mp eq
  intro eq
  change play L w = effect L p at eq
  unfold Fits policy
  rw [eq]
  exact valid

/-- A known program may be checked on a *different* matched
episode. The commitment precedes disclosure of its target. -/
theorem verify (r : X × X) (w : Path X) (x : X) :
    policy L r w (H x) = H (twice L (a,b) x) ↔ Fits L (a,b) r w H := by
  let p := residual L r r (H x) (H (effect L (a,b) x)) 0
  have valid : Fits L (a,b) r [p] H := (identifies e g span u r r x 0 [p]).mpr rfl
  refine ⟨fun hit => (identifies e g span u r r x 0 w).mpr ?_,fun f => (f x 1).symm⟩
  exact (oneWitness (flat e g.faithful span)
    (visits e g.faithful span (twice L r (H x))) w [p]).mp (hit.trans (valid x 1))

theorem gain (r s : X × X) (ps : Path X) (x : X) (j : Nat) :
    let p := residual L r s (H x) (H (effect L (a,b) x)) j
    Knows L (a,b) r (p::ps) H ∧
    (Knows L (a,b) r ps H ↔
      ∀ t z, Accessible L t (p::ps) z ↔ Accessible L t ps z) := by
  let p := residual L r s (H x) (H (effect L (a,b) x)) j
  refine ⟨⟨[p],by simp [Legal,p],(identifies e g span u r s x j [p]).mpr rfl⟩,?_⟩
  have v := visits e g.faithful span x
  have h := flat e g.faithful span
  rw [unchanged h v,synthesizes h v]
  exact ⟨fun ⟨w,m,f⟩ => ⟨w,m,(identifies e g span u r s x j w).mp f⟩,
    fun ⟨w,m,f⟩ => ⟨w,m,(identifies e g span u r s x j w).mpr f⟩⟩

end UHM.Accumulation
