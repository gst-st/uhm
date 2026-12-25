import ActicaAutonomyEncounter
import ActicaAutonomyLine
set_option autoImplicit false

/-! The same list of age pairs is presented to both lines. Each offer
starts a fresh encounter at the common value n. A successful encounter
permits a separate paid copy of the wiring bit. The bit that enters
the next generation is read from the new place. -/
namespace UHM.AutonomyRace
open MathFoundations.Autogeny.Autopoiema
open NecessityBirth
open NecessityTwin (phase)
open AutonomyEncounter (opens Hits)
open AutonomyLine (Heritable count hits)

abbrev Event := Nat × Nat

def copy (c : Bool) (r : Nat) : Option Bool :=
  let src := initial c.toNat
  (device.prodStep src (device.desc src) r).bind fun t => t.2.map phase

def birth (n d : Nat) (e : Event) (c : Bool) : Option Bool :=
  if opens c n e.1 e.2 d then copy c 2 else none

theorem copyIff (c y : Bool) (r : Nat) :
    copy c r = some y ↔ r = 2 ∧ y = c := by
  unfold copy
  rw [Option.bind_eq_some_iff]
  constructor
  · rintro ⟨t,out,child⟩
    obtain ⟨k,_,desc,rfl,rfl⟩ := (production _ _ _ _).mp out
    have eq : c.toNat = k := Option.some.inj desc
    subst k
    exact ⟨rfl,(Option.some.inj child).symm.trans (by cases c <;> rfl)⟩
  rintro ⟨rfl,e⟩
  subst y
  exact ⟨filled c.toNat,(AutonomyEncounter.preparation c c.toNat).2.2.1,by cases c <;> rfl⟩

theorem placement (n d : Nat) (e : Event) (c y : Bool) :
    birth n d e c = some y ↔
      (∃ w : List ReceiverBirth.Cmd, w.length ≤ d ∧ Hits c n e.1 e.2 w) ∧
      AutopoiemaBirthCriterion device srcRegion copyRegion (initial c.toNat) (2 : Nat) ∧
      ∃ t : Slots, device.prodStep (initial c.toNat) (device.desc (initial c.toNat)) (2 : Nat) =
        some t ∧ t.2.map phase = some y ∧
        device.resContent (initial c.toNat) srcRegion + device.extRes (2 : Nat) =
          device.resContent t srcRegion + device.resContent t copyRegion +
          device.stepCost (initial c.toNat) (device.desc (initial c.toNat)) (2 : Nat) := by
  rw [← AutonomyEncounter.optimal,birth]
  constructor
  · split
    · rename_i ok
      intro h
      obtain ⟨t,out,child⟩ := Option.bind_eq_some_iff.mp h
      exact ⟨ok,NecessityBirth.birth _,t,out,child,balance out⟩
    intro h
    contradiction
  rintro ⟨ok,_,t,out,child,_⟩
  rw [ite_eq_left ok]
  exact Option.bind_eq_some_iff.mpr ⟨t,out,child⟩

theorem heritable (n d : Nat) : Heritable (birth n d) := by
  intro e c y h
  unfold birth at h
  split at h
  · exact ((copyIff _ _ _).mp h).2
  contradiction

def population (n d : Nat) (c : Bool) (es : List Event) :=
  count (birth n d) c es

def singles (es : List Event) := es.countP fun e => phase e.1 != phase e.2
def doubles (es : List Event) := es.countP fun e => phase e.1 && phase e.2
def quiet (es : List Event) := es.countP fun e => !(phase e.1 || phase e.2)

private theorem success (n d : Nat) (e : Event) (c : Bool) :
    (birth n d e c).isSome = opens c n e.1 e.2 d := by
  rw [birth,(copyIff c c 2).mpr ⟨rfl,rfl⟩]
  cases opens c n e.1 e.2 d <;> rfl

private theorem partition (es : List Event) (f g h : Event → Bool)
    (law : ∀ e, (if f e then 1 else 0 : Nat) =
      (if g e then 1 else 0) + (if h e then 1 else 0)) :
    es.countP f = es.countP g + es.countP h := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    rw [List.countP_cons,List.countP_cons,List.countP_cons,ih,law,Nat.add_add_add_comm]

theorem shortHits (n : Nat) (es : List Event) :
    hits (birth n 1) false es = quiet es + singles es ∧
    hits (birth n 1) true es = quiet es + doubles es := by
  unfold hits quiet singles doubles
  constructor <;> apply partition <;> intro e <;>
    rw [success,AutonomyEncounter.one] <;>
    cases phase e.1 <;> cases phase e.2 <;> rfl

theorem longHits (n d : Nat) (es : List Event) :
    hits (birth n (d+2)) false es = hits (birth n (d+2)) true es + singles es := by
  unfold hits singles
  apply partition
  intro e
  rw [success,success,AutonomyEncounter.two,AutonomyEncounter.two]
  cases phase e.1 <;> cases phase e.2 <;> rfl

/-- For one command, the two kinds of nontrivial requests favor
opposite wirings. Requests with two even ages multiply both lines equally. -/
theorem one (n : Nat) (es : List Event) :
    (population n 1 true es < population n 1 false es ↔ doubles es < singles es) ∧
    (population n 1 false es = population n 1 true es ↔ singles es = doubles es) ∧
    (population n 1 false es < population n 1 true es ↔ singles es < doubles es) := by
  obtain ⟨left,right⟩ := shortHits n es
  unfold population
  rw [AutonomyLine.compare (heritable n 1),AutonomyLine.compare (heritable n 1),
    left,right,Nat.add_lt_add_iff_left,Nat.add_lt_add_iff_left]
  refine ⟨Iff.rfl,?_,Iff.rfl⟩
  rw [AutonomyLine.ties (heritable n 1),left,right,Nat.add_left_cancel_iff]

/-- With at least two commands every parity disagreement gives
the independently addressed line one further doubling. -/
theorem two (n d : Nat) (es : List Event) :
    population n (d+2) false es = population n (d+2) true es * 2 ^ singles es ∧
    population n (d+2) true es ≤ population n (d+2) false es ∧
    (population n (d+2) true es < population n (d+2) false es ↔
      ∃ e ∈ es, phase e.1 ≠ phase e.2) := by
  unfold population
  refine ⟨?_,?_,?_⟩
  · rw [AutonomyLine.growth (heritable n _),AutonomyLine.growth (heritable n _),
      longHits,Nat.pow_add]
  · rw [AutonomyLine.growth (heritable n _),AutonomyLine.growth (heritable n _),longHits]
    exact Nat.pow_le_pow_right (by decide) (Nat.le_add_right _ _)
  rw [AutonomyLine.compare (heritable n _),longHits,Nat.lt_add_right_iff_pos,
    singles,List.countP_pos_iff]
  simp only [bne_iff_ne]

open AutonomyLine (Prevails history)

/-- A lead at a single prefix need not persist. For sustained growth
by every fixed factor the excess must eventually exceed each bound. -/
theorem selectionOne (n : Nat) (stream : Nat → Event) :
    Prevails (birth n 1) false true stream ↔
      ∀ k : Nat, ∃ N : Nat, ∀ m ≥ N,
        doubles (history stream m) + k < singles (history stream m) := by
  rw [AutonomyLine.selection (heritable n 1)]
  simp only [fun es => (shortHits n es).1,fun es => (shortHits n es).2,
    Nat.add_assoc,Nat.add_lt_add_iff_left]

theorem selectionTwo (n d : Nat) (stream : Nat → Event) :
    Prevails (birth n (d+2)) false true stream ↔
      ∀ k : Nat, ∃ N : Nat, ∀ m ≥ N, k < singles (history stream m) := by
  rw [AutonomyLine.selection (heritable n _)]
  simp only [longHits,Nat.add_lt_add_iff_left]

end UHM.AutonomyRace
