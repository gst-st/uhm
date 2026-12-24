import ActicaDelayScale
import ActicaResetBoundary
set_option autoImplicit false

/-! A fixed program repeated on the full register supplies the tick.
All capacity tests use programs built from the same local instruction.
Nothing requires that instructions using different references commute. -/
namespace UHM.SharedClock
open ResetBoundary ResetCircuit ResetBound DelayPair ContactObservation PhaseFrame PhaseWord
open BornChannel PhaseEcho
variable {X I : Type} [DecidableEq I] (z : X) (D : X → X → X)

variable {b : Nat}

theorem cost {B : Bank X I b} (loc : Local D) (hb : 1 < b) {a c : Int} (s : Service B z D a c) : c ≤ a := by
  obtain ⟨t⟩ := test B z D hb s
  exact weak hb (supply z D loc t)

variable [DecidableEq (I → X)] (gs : List (Gate X I)) (o : I → X)
local notation "T" => run z D gs
local notation "A" => lab T o

theorem tick (loc : Local D) : OneContact.Source.Tested A :=
  (DelayPair.criterion T o).mpr (fun _ _ e => trace z D loc gs e)

section
variable {Y : Type} (C : ContactAlgebra.Contact Y) (P : Y) (r : Y × Y → Int)
local notation "W" => reading C P r

/-- External loads admit a reverse resource trial. The mixer itself
is not required to be surjective. Internal passes are tested one way. -/
def Checks (paid : Int → Int → Prop) := W ⟨0,0⟩ = 0 ∧ 0 < W unit ∧ ∃ m n : Int, 0 < n ∧
  (∀ u v, (u = unit ∧ v = ⟨0,0⟩) ∨ v = unit →
    let a := m*(W u + W v)
    let c := n*load C r (send C P u) (send C P v)
    paid a c ∧ paid c a) ∧
  ∀ x, let a := send C P (direct x)
       let q := ContactAlgebra.Contact.mix C a
       let t := flip C q
       paid (m*r a) (n*r q) ∧ paid (m*r q) (n*r (ContactAlgebra.Contact.mix C q)) ∧
       paid (r q) (r t) ∧ paid (r t) (r (flip C t))

theorem protocol {paid : Int → Int → Prop} (le : ∀ {a c}, paid a c → c ≤ a)
    (h : Checks C P r paid) :
    Protocol C P r := by
  obtain ⟨d,p,m,n,pos,out,inside⟩ := h
  have both {a c : Int} (h : paid a c ∧ paid c a) : Buffered a c :=
    (noLeak _ _).mpr (Int.le_antisymm (le h.2) (le h.1))
  have leg {a c : Int} (h : paid a c) : PhaseMeter.Passive a c :=
    (PhaseMeter.budget a c).mpr (le h)
  refine ⟨d,p,m,n,pos,both (out _ _ (.inl ⟨rfl,rfl⟩)),
    fun u => both (out u _ (.inr rfl)),fun x => ?_⟩
  obtain ⟨a,c,u,v⟩ := inside x
  exact ⟨leg a,leg c,leg u,leg v⟩
end

abbrev Carrier := Signal (OneContact.Source.lab (lab (run z D gs) o))
variable (loc : Local D) (r : Carrier z D gs o × Carrier z D gs o → Int)

def contactOf := OneContact.Source.contact (lab (run z D gs) o) (tick z D gs o loc)
def seed := start (run z D gs) o
def meter := reading (contactOf z D gs o loc) (seed z D gs o) r

def Calibrate (B : Bank X I b) :=
  Checks (contactOf z D gs o loc) (seed z D gs o) r (Service B z D)

variable {B : Bank X I b}

theorem echo (hb : 1 < b) (h : Calibrate z D gs o loc r B) :
    Protocol (contactOf z D gs o loc) (seed z D gs o) r :=
  protocol _ _ _ (paid := Service B z D) (fun q => cost z D loc hb q) h

theorem noReturn (hb : 1 < b) (h : Calibrate z D gs o loc r B) :
    Function.Injective (atTick T o) :=
  DelayPair.free (run z D gs) o ⟨tick z D gs o loc,r,
    (complete (contactOf z D gs o loc) (seed z D gs o) r).mp (echo z D gs o loc r hb h)⟩

theorem law (hb : 1 < b) (h : Calibrate z D gs o loc r B) :
    Tests (meter z D gs o loc r) :=
  tests _ _ _ ((complete (contactOf z D gs o loc) (seed z D gs o) r).mp (echo z D gs o loc r hb h))

end UHM.SharedClock
