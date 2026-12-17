import MathFoundations.Autogeny.AutReal2
import InquiryWaiting
set_option autoImplicit false

/-! ActEnv.Step is a preorder. It need not be a one-opportunity edge.
Retain the generating relation and treat a dead end as a final reading. -/
namespace UHM.Waiting
open MathFoundations.Metatheory
open OperationalNetwork.Inquiry.Waiting
open OperationalNetwork.Inquiry.Occurrence (Complete)

variable (E : ActEnv.{0})

def Presents (G : E.State → E.State → Prop) :=
  ∀ x y, Path G x y ↔ E.Step x y

def Convex := ∀ {x y z : E.State}, E.Step x y → E.Step y z →
  E.observe x = E.observe z → E.observe x = E.observe y

def Zone (x : E.State) := E.Step E.initState x ∧ E.observe E.initState = E.observe x

def Exit := ∀ x, Zone E x → ∃ z, E.Step x z ∧ E.observe x ≠ E.observe z

def NoReturn := ∀ x, Zone E x → ∀ y, E.Step x y → E.Step y x →
  E.observe x = E.observe y → x = y

def NoIdle (G : E.State → E.State → Prop) := ∀ x, Zone E x → ¬ G x x

variable {E} {G : E.State → E.State → Prop} {x y : E.State} {n : Nat}

theorem convex_of_separated
    (sep : ∀ i j, E.pres.Entails i j → E.pres.Entails j i → i = j) : Convex E := by
  intro x y z xy yz eq
  apply sep _ _ (E.obs_step xy)
  rw [eq]; exact E.obs_step yz

theorem same_presentation (p : Presents E G) :
    Presents E (fun u v => u = v ∨ G u v) :=
  fun u v => hold_invisible.trans (p u v)

theorem same_preorder_can_wait (p : Presents E G) (n : Nat) :
    Presents E (fun u v => u = v ∨ G u v) ∧
    ¬ Deadline (fun u v => u = v ∨ G u v) E.observe E.initState n := by
  refine ⟨same_presentation p,fun d => ?_⟩
  obtain ⟨_,_,diff⟩ := d (fun _ => E.initState) ⟨rfl,fun _ => .inl (.inl rfl)⟩
  exact diff rfl

theorem lift_silent (p : Presents E G) (conv : Convex E) (xy : E.Step x y)
    (eq : E.observe x = E.observe y) : Path (Silent G E.observe) x y := by
  have walk := (p _ _).mpr xy
  clear xy
  induction walk with
  | nil => exact .nil
  | cons e t ih =>
    have same := conv ((p _ _).mp (.single e)) ((p _ _).mp t) eq
    exact .cons ⟨.inl e,same⟩ (ih (same.symm.trans eq))

theorem expand_chain (p : Presents E G) (conv : Convex E) (h : HasSilentChain E n x) :
    Walk (Silent G E.observe) n x := by
  induction n generalizing x with
  | zero => trivial
  | succ n ih =>
    obtain ⟨y,⟨xy,back,eq⟩,rest⟩ := h
    apply (lift_silent p conv xy eq).extra _ (ih rest)
    rintro rfl
    exact back xy

theorem forward (p : Presents E G) (live : Exit E) (thin : NoReturn E)
    (idle : NoIdle E G) (zone : Zone E x) (e : Silent G E.observe x y) :
    SilentStrictStep E x y ∧ Zone E y := by
  have xy := (p _ _).mp e.1.path
  refine ⟨⟨xy,?_,e.2⟩,E.step_trans zone.1 xy,zone.2.trans e.2⟩
  intro back
  have eq := thin x zone y xy back e.2
  subst y
  rcases e.1 with edge | ⟨dead,_⟩
  · exact idle _ zone edge
  obtain ⟨z,out,diff⟩ := live _ zone
  cases (p _ _).mpr out with
  | nil => exact diff rfl
  | cons first _ => exact dead _ first

theorem compress (p : Presents E G) (live : Exit E) (thin : NoReturn E)
    (idle : NoIdle E G) (zone : Zone E x) (w : Walk (Silent G E.observe) n x) :
    HasSilentChain E n x := by
  induction n generalizing x with
  | zero => trivial
  | succ n ih =>
    obtain ⟨v,e,rest⟩ := w
    obtain ⟨strict,next⟩ := forward p live thin idle zone e
    exact ⟨v,strict,ih next rest⟩

theorem sufficient [DecidableEq E.pres.Obs] (p : Presents E G) (tails : Tails G)
    (live : Exit E) (thin : NoReturn E) (idle : NoIdle E G) (cost : ActCostGrade n E) :
    Deadline G E.observe E.initState (n+1) :=
  (deadline_iff tails).mpr fun w =>
    cost (compress p live thin idle ⟨E.step_refl _,rfl⟩ w)

/-- Minimality of the generating relation is a sufficient convention
for excluding null edges. It says nothing about cycles on distinct states. -/
def Irredundant (E : ActEnv.{0}) (G : E.State → E.State → Prop) :=
  ∀ H, (∀ i j, H i j → G i j) → Presents E H → ∀ i j, G i j → H i j

theorem no_idle_of_irredundant [DecidableEq E.State] (p : Presents E G)
    (minimal : Irredundant E G) : NoIdle E G := by
  let H := fun u v => G u v ∧ u ≠ v
  have gen : Presents E H := by
    intro u v
    rw [← p u v]
    refine ⟨Path.expand (fun _ _ edge => .single edge.1),Path.expand ?_⟩
    intro i j step
    by_cases eq : i = j
    · subst j; exact .nil
    exact .single ⟨step,eq⟩
  exact fun i _ edge => (minimal H (fun _ _ h => h.1) gen i i edge).2 rfl

end UHM.Waiting
