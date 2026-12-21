import ActicaControlStock
import ActicaContactHosts
set_option autoImplicit false

/-! A disjoint birth in the actual Autopoiema interface. Each region has
two positions. One mark encodes its position. An empty receiver has no
meaning. The same program and one consumable external mark are used for
both meanings. Only the supply of eligible hosts changes between tests. -/
namespace UHM.ControlBirth
open MathFoundations.Autogeny.Autopoiema
open BondTree ControlOrder ControlStock ContactSupply

abbrev Slot := Bool × Bool
abbrev Bits := Field Slot

def region (p : Bool) : DecRegion Slot where
  mem i := i.1 = p
  dec _ := inferInstance

def mask (r : DecRegion Slot) (i : Slot) := @decide _ (r.dec i)

def content (s : Bits) (r : DecRegion Slot) :=
  mass ContactIndependence.square (mask r) s

def meaning (s : Bits) (r : DecRegion Slot) :=
  (mask r (false,true) && s (false,true)) || (mask r (true,true) && s (true,true))

/-- Only the parent's true position and the receiver's false position
require access to the shared stock. -/
def demand (s : Bits) (i : Bool) := if i then s (true,false) else s (false,true)
def allowed (n : Nat) (s : Bits) := decide (count (demand s) ≤ n)

theorem assignment {P : Type} [DecidableEq P] (a b : List P) (ha : a ≠ []) (hb : b ≠ [])
    (s : Bits) :
    ContactHosts.Possible a b (demand s) 0 ↔ allowed (seats a b) s = true := by
  rw [ContactHosts.capacity a b ha hb,allowed,decide_eq_true_eq]
  rw [Nat.le_zero, Nat.sub_eq_zero_iff_le]

def transfer : Edge Slot := ((true,true),(true,false))

def initial (b : Bool) : Bits := SingleContact.atom (false,b)

def produce (n : Nat) (s : Bits) (r : Bool) : Option Bits :=
  if r && content s (region true) == 0 && allowed n s then
    let bank := exchange (donor (true,true)) (ControlStock.load s)
    some (act (allowed n) transfer (visible bank))
  else none

def device (n : Nat) : RegionSlotSystem Slot where
  State := Bits
  Prog := Unit
  Res := Bool
  Org := Bool
  isBlankOn s r := content s r = 0
  localValid s r := content s r = 1
  localSem := meaning
  resContent := content
  extRes r := r.toNat
  prodStep s _ r := produce n s r
  desc _ := ()
  stepCost _ _ _ := 0

def Birth (n : Nat) (b : Bool) :=
  AutopoiemaBirthCriterion (device n) (region false) (region true) (initial b) true

private theorem live {n : Nat} (pos : 1 ≤ n) (b : Bool) :
    ∃ y, produce n (initial b) true = some y ∧ content y (region false) = 1 ∧
      content y (region true) = 1 ∧ meaning y (region false) = b ∧
      meaning y (region true) = (b && decide (n = 1)) := by
  let z := visible (exchange (donor (true,true)) (ControlStock.load (initial b)))
  have first : produce n (initial b) true = some (act (allowed n) transfer z) := by
    have a : allowed n (initial b) = true := by
      unfold allowed; rw [decide_eq_true_eq]
      cases b
      · exact Nat.zero_le _
      exact pos
    have empty : content (initial b) (region true) = 0 := by cases b <;> rfl
    unfold produce
    rw [empty,a]
    rfl
  have p : allowed n z = true := by
    rw [allowed,decide_eq_true_eq]
    cases b
    · exact Nat.zero_le _
    exact pos
  refine ⟨_,first,?_⟩
  cases b with
  | false =>
    have q : allowed n (exchange transfer z) = true := decide_eq_true pos
    rw [act,admitted p q,Bool.false_and]
    exact ⟨rfl,rfl,rfl,rfl⟩
  | true =>
    have countTwo : count (demand (exchange transfer z)) = 2 := rfl
    by_cases t : n = 1
    · have q : allowed n (exchange transfer z) = false := by rw [allowed,countTwo,t]; rfl
      rw [act,refused q,decide_eq_true t]
      exact ⟨rfl,rfl,rfl,rfl⟩
    have q : allowed n (exchange transfer z) = true := by
      rw [allowed,countTwo,decide_eq_true_eq]
      exact (Nat.lt_or_eq_of_le pos).resolve_right (Ne.symm t)
    rw [act,admitted p q,decide_eq_false t]
    exact ⟨rfl,rfl,rfl,rfl⟩

theorem outcome {n : Nat} (pos : 1 ≤ n) (b : Bool) :
    Birth n b ↔ (b = false ∨ n = 1) := by
  obtain ⟨y,run,p,q,s,t⟩ := live pos b
  have start : meaning (initial b) (region false) = b := by cases b <;> rfl
  constructor
  · intro h
    obtain ⟨z,u,_,_,_,e,_⟩ := h.born
    change produce n (initial b) true = some z at u
    change meaning z (region true) = meaning (initial b) (region false) at e
    rw [Option.some.inj (u.symm.trans run),t,start] at e
    cases b with
    | false => exact .inl rfl
    | true => exact .inr (of_decide_eq_true e)
  intro h
  have good : meaning y (region true) = b := by
    rw [t]
    rcases h with rfl|rfl
    · rfl
    simp
  have src : content (initial b) (region false) = 1 := by cases b <;> rfl
  refine ⟨?_,src,?_,?_,⟨y,run,p,q,?_,good.trans start.symm,s.trans start.symm⟩,⟨y,run,?_⟩⟩
  · intro i bad
    exact Bool.noConfusion (bad.1.symm.trans bad.2)
  · change content (initial b) (region true) = 0
    cases b <;> rfl
  · intro z zero one
    exact Nat.zero_ne_one (zero.symm.trans one)
  · intro zero
    exact Nat.zero_ne_one (zero.symm.trans q)
  change content (initial b) (region false) + 1 =
    content y (region false) + content y (region true) + 0
  rw [src,p,q]

theorem both {P : Type} [DecidableEq P] (a b : List P) (ha : a ≠ []) (hb : b ≠ []) :
    (∀ bit, Birth (seats a b) bit) ↔ ∃ r, (∀ i ∈ a, i = r) ∧ (∀ j ∈ b, j = r) := by
  have pos : 1 ≤ seats a b := by unfold seats; split <;> decide
  rw [← shared a b ha hb]
  constructor
  · intro h
    exact ((outcome pos true).mp (h true)).resolve_left (by decide)
  exact fun h bit => (outcome pos bit).mpr (.inr h)

end UHM.ControlBirth
