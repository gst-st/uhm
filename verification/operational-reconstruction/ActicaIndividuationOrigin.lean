import ActicaNecessityBirth
import ActicaIndividuationTree
import ActicaIndividuationBus
set_option autoImplicit false

/-! Only one nonempty region before the step. Roles are computed from
the two local occupancy records. No sender index is passed to the rule.
The copy retains the description exactly. Its first history is shorter. -/
namespace UHM.IndividuationOrigin
open NecessityBirth IndividuationBus FreeLaw
open MathFoundations.Autogeny.Autopoiema
variable (act : Nat → Nat → Nat)

def remember (old now : Option Nat) : Option Nat := now.map fun x =>
  match old with
  | none => x
  | some y => act y x

def record (s t : Slots) : Slots := (remember act s.1 t.1,remember act s.2 t.2)

def exchange (s : Slots) : Option Pair := do
  let x ← s.1
  let y ← s.2
  return tune (act x y) (act y x)

/-- Invariance of the rule under simultaneous relabeling of the traces.
The input to the rule need not itself be invariant. -/
theorem swap (s t : Slots) :
    exchange act (record act s.swap t.swap) =
      (exchange act (record act s t)).map Prod.swap := by
  change exchange act (record act s t).swap = _
  rcases record act s t with ⟨_|x,_|y⟩ <;> try rfl
  change some (tune (act y x) (act x y)) = some (tune (act x y) (act y x)).swap
  rw [residual,residual]
  rfl

/-- A deterministic symmetric interaction cannot split a diagonal input. -/
theorem diagonal {X Y : Type} (F : X × X → Y × Y)
    (symm : ∀ p, F p.swap = (F p).swap) (x : X) :
    (F (x,x)).1 = (F (x,x)).2 := congrArg Prod.fst (symm (x,x))

def mature (s : Slots) (r : Nat) : Option Pair :=
  (device.prodStep s (device.desc s) r).bind fun t => exchange act (record act s t)

def first (x : Nat) := act (act x x) x
def second (x : Nat) := act x (act x x)

theorem traces (x : Nat) :
    record act (initial x) (filled x) = (some (act x x),some x) ∧
    record act (filled x) (filled x) = filled (act x x) := ⟨rfl,rfl⟩

/-- Inputs other than a single valid source and its exact payment
cannot produce a pair. No description or branch is supplied externally. -/
theorem origin (s : Slots) (r : Nat) (p : Pair) :
    mature act s r = some p ↔
      AutopoiemaBirthCriterion device srcRegion copyRegion s r ∧
      ∃ x, s = initial x ∧ p = tune (first act x) (second act x) := by
  constructor
  · intro h
    obtain ⟨t,k,eq⟩ := Option.bind_eq_some_iff.mp h
    obtain ⟨x,rfl,_,rfl,rfl⟩ := (production _ _ _ _).mp k
    exact ⟨birth x,x,rfl,(Option.some.inj eq).symm⟩
  rintro ⟨b,x,rfl,rfl⟩
  have r := ((birthIff _ _).mp b).2
  have out : device.prodStep (initial x) (device.desc (initial x)) (2 : Nat) =
      some (filled x) := (production _ _ _ _).mpr ⟨x,rfl,rfl,rfl,rfl⟩
  rw [r,mature,out]
  rfl

theorem created (x : Nat) :
    mature act (initial x) 2 = some (tune (first act x) (second act x)) :=
  (origin act _ _ _).mpr ⟨birth _,x,rfl,rfl⟩

/-- Distinction in the measured periods occurs exactly at the first
possible equal-mass associator. These are logical leaves, with sharing. -/
theorem variety (x : Nat) (p : Pair) (h : mature act (initial x) 2 = some p) :
    p.1.period ≠ p.2.period ↔ IndividuationTree.Variety act x id 3 := by
  rw [created] at h
  cases Option.some.inj h
  exact (IndividuationTree.three act x id).symm

/-- Re-seed either surviving description into the same single-region
preparation with fresh material. Its reproductive law is unchanged. -/
theorem repeatable (x : Nat) :
    ∃ t : Slots, device.prodStep (initial x) (device.desc (initial x)) (2 : Nat) = some t ∧
    ∀ y : Nat, t.1 = some y ∨ t.2 = some y →
      y = x ∧ mature act (initial y) 2 = mature act (initial x) 2 := by
  refine ⟨filled x,(production _ _ _ _).mpr ⟨x,rfl,rfl,rfl,rfl⟩,?_⟩
  intro y k
  have same : some x = some y := k.elim (fun e => e) (fun e => e)
  cases Option.some.inj same
  exact ⟨rfl,rfl⟩

end UHM.IndividuationOrigin
