import BellRouting
set_option autoImplicit false

/-! The experiment lists accessible outcomes after each signed pair
of actions. Each outcome inherits the signs of its branch. There
is no externally supplied correlation table or replay calibration. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A B : Type} {q : List A → Int}

/-- The negative port is a continuation that restores every reading
after the positive port, in every preparation and continuation. -/
structure Port (q : List A → Int) where
  up : List A
  down : List A
  undo : Undo q up down

namespace Port

def contrast (x : Port q) := x.up ++ x.up
def power (x : Port q) := sq q x.up
def mix (x y : Port q) := effect q x.up y.up

def events (s : Inventory q) (x y : Port q) : Counts :=
  ⟨q (x.up ++ y.up),q (x.up ++ y.down),q (x.down ++ y.up),q (x.down ++ y.down),
    s.count _,s.count _,s.count _,s.count _⟩

variable (h : Routing q)

def records (h : Routing q) (a b : Bool → Port q) : Box :=
  fun i j => events h.toInventory (a i) (b j)

include h
theorem contrastLaw (x : Port q) : sq q x.contrast = 4*x.power :=
  h.growth _

theorem cancelLaw (x : Port q) : x.power = q x.up + q x.down :=
  h.experiment.diagonal x.undo

theorem shift (x y : Port q) : effect q x.up y.down = -x.mix y ∧
    effect q x.down y.up = -x.mix y ∧ effect q x.down y.down = x.mix y := by
  have b := h.experiment.toPairLaw
  refine ⟨y.undo.last b _,x.undo.first b _,?_⟩
  rw [x.undo.first b,y.undo.last b,Int.neg_neg]
  rfl

theorem totals (x y : Port q) :
    let c := events h.toInventory x y
    c.size = 2*(x.power + y.power) ∧ c.agree = sq q (x.up ++ y.up) ∧
    c.cross = 4*x.mix y ∧ c.left = 2*q x.up + y.power ∧ c.right = 2*q y.up + x.power := by
  obtain ⟨e,f,g⟩ := shift h x y
  have l := cancelLaw h x
  have r := cancelLaw h y
  have t := h.experiment.plus x.up y.up
  change sq q (x.up ++ y.up) = x.power + y.power + 2*x.mix y at t
  simp only [Counts.size,Counts.agree,Counts.cross,Counts.left,Counts.right,events,
    mix,effect] at e f g t ⊢
  exact ⟨by omega,by omega,by omega,by omega,by omega⟩

theorem selfSize (x : Port q) : (events h.toInventory x x).size = 4*x.power := by
  rw [(totals h x x).1]
  omega

theorem matched (x y : Port q) :
    sq q (x.contrast ++ y.contrast) = (events h.toInventory x y).output 1 1 := by
  rw [Counts.together,(totals h x y).2.1,← h.growth]
  have k := h.experiment.symm x.up y.up
  have e := h.experiment
  unfold contrast
  rw [e.plus,e.plus]
  simp only [sq,e.left,e.right]
  omega

variable (a b : Bool → Port q) {D : Int}

structure Uniform (a b : Bool → Port q) (x y : Int) : Prop where
  left : ∀ i, (a i).power = x
  right : ∀ j, (b j).power = y

theorem split (fair : Fair (records h a b) D) :
    Uniform a b (a false).power (b false).power ∧
    D = 2*((a false).power + (b false).power) := by
  have e (i j) : 2*((a i).power + (b j).power) = D :=
    (totals h (a i) (b j)).1.symm.trans (fair.2 i j)
  have := e false false
  exact ⟨⟨fun i => by have := e i false; omega,fun j => by have := e false j; omega⟩,
    (e false false).symm⟩

theorem quiet (fair : Fair (records h a b) D) : NoSignal (records h a b) := by
  obtain ⟨p,_⟩ := split h a b fair
  unfold NoSignal records
  constructor
  · intro i
    rw [(totals h ..).2.2.2.1,(totals h ..).2.2.2.1,p.right true]
  intro j
  rw [(totals h ..).2.2.2.2,(totals h ..).2.2.2.2,p.left true]

def row (a b : Bool → Port q) (i : Bool) : Row A :=
  ⟨q,(a i).contrast,fun j => (b j).contrast⟩

/-- Only the size of one same-setting run is needed. All comparisons
on mixed pairs and all replay words then follow. -/
theorem replayIff (fair : Fair (records h a b) D) (cell : Cell B) :
    (∀ i, Replay cell (row a b i) (records h a b i)) ↔
      (events h.toInventory (a false) (a false)).size = D := by
  rw [selfSize h]
  constructor
  · intro ok
    have e := ((readback cell h.experiment).mp (ok false)) false
    have t := e.1
    rw [Counts.oneLeft,fair.2] at t
    exact (contrastLaw h (a false)).symm.trans t
  intro same i
  apply (readback cell h.experiment).mpr
  intro j
  obtain ⟨p,z⟩ := split h a b fair
  rw [Counts.oneLeft,Counts.oneRight,fair.2]
  change sq q (a i).contrast = D ∧ sq q (b j).contrast = D ∧ _
  rw [contrastLaw h,contrastLaw h,p.left,p.right]
  exact ⟨same,by omega,matched h _ _⟩

#print axioms totals
#print axioms quiet
#print axioms replayIff
end Port
end OperationalNetwork.Bell
