import ActicaAutonomyPeriod
import ActicaAutonomyLine
import ActicaReceiverCarrier
set_option autoImplicit false

/-! A transfer is offered to every living carrier. A second place
can be filled only when the two surfaces actually meet. No access to
a quotient, a clock period, a label test or a fitness function. -/
namespace UHM.AutonomyBirth
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.Autopoiema
open Autonomy ReceiverCarrier NecessityBirth FreeLaw

structure Lot (G : Nat → Prop) (k : Nat) where
  positive : k ≠ 0
  plan : Plan G
  funded : DivisionAccess.execute plan.val (false,k+k,0) = embed (false,k,k)
  window : Nat

variable {G : Nat → Prop} {k : Nat}
def lag (a : Lot G k) := a.plan.val.length

variable {X I Y : Type} [DecidableEq Y]
  (lab : Nat → System X Unit (Bool × I) Y) (o : X) (j : Bool → I)

def slot (G : Nat → Prop) (h : Nat) : RegionSlotSystem (Fin 2) :=
  { carrier G with
    prodStep := fun s p r =>
      if contact (lab (s.1.1.getD 0)) o j r.2.val.length h then create G s p r else none }

def spawn (a : Lot G k) (x : Nat) : Option Nat :=
  ((slot lab o j G a.window).prodStep (initial x,k) (some x) (k,a.plan)).bind fun t => t.1.2

theorem outcome (a : Lot G k) (x : Nat) :
    (slot lab o j G a.window).prodStep (initial x,k) (some x) (k,a.plan) =
    if contact (lab x) o j (lag a) a.window then some (filled x,k) else none := by
  change (if contact (lab x) o j (lag a) a.window then
    create G (initial x,k) (some x) (k,a.plan) else none) = _
  simp only [create,initial,a.funded,ite_true]

theorem born (a : Lot G k) (x : Nat) :
    AutopoiemaBirthCriterion (slot lab o j G a.window) srcRegion copyRegion
      (initial x,k) (k,a.plan) ↔ k ≠ 0 ∧ contact (lab x) o j (lag a) a.window = true := by
  have out := outcome lab o j a x
  constructor
  · intro h
    refine ⟨h.src_valid_init.2,?_⟩
    obtain ⟨t,eq,_⟩ := h.resource_balance
    change (slot lab o j G a.window).prodStep (initial x,k) (some x) (k,a.plan) = some t at eq
    rw [out] at eq
    split at eq
    · assumption
    contradiction
  rintro ⟨pk,ok⟩
  simp only [ok,ite_true] at out
  have live : [x] ≠ [] := by intro e; contradiction
  refine ⟨(birth x).disjoint,⟨live,pk⟩,rfl,fun _ e h => h.1 e,
    ⟨(filled x,k),out,⟨live,pk⟩,⟨live,pk⟩,live,rfl,rfl⟩,⟨(filled x,k),out,?_⟩⟩
  change 1*k+(k+1) = 1*k+1*k+1
  omega

theorem child (a : Lot G k) (x : Nat) :
    spawn lab o j a x = if contact (lab x) o j (lag a) a.window then some x else none := by
  unfold spawn
  rw [outcome]
  split <;> rfl

theorem inherited : AutonomyLine.Heritable (spawn (G:=G) (k:=k) lab o j) := by
  intro a x y eq
  rw [child] at eq
  split at eq
  · exact (Option.some.inj eq).symm
  contradiction

theorem success (a : Lot G k) (x : Nat) :
    (spawn lab o j a x).isSome = contact (lab x) o j (lag a) a.window := by
  rw [child]
  cases contact (lab x) o j (lag a) a.window <;> rfl

theorem certified (a : Lot G k) (x : Nat) :
    (spawn lab o j a x).isSome = true ↔
      AutopoiemaBirthCriterion (slot lab o j G a.window) srcRegion copyRegion
        (initial x,k) (k,a.plan) := by
  rw [success,born]
  exact ⟨fun h => ⟨a.positive,h⟩,And.right⟩

end UHM.AutonomyBirth
