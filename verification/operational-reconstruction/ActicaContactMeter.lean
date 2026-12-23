import ActicaContactBalance
import ActicaGeometrySelection
set_option autoImplicit false

/-! Two identical components, fixed local updates and a fixed meter.
No branch label or mixed coefficient is passed to the experiment. -/
namespace UHM.ContactMeter
open MathFoundations.Autogeny ActionObservation ActionReflection ActionDynamics
open OperationalNetwork Bell WordResponse ResponseChoice ContactBalance

structure Cell where
  links : Int
  common : Int
  localSum : Int

def initial (s : Plan) : Cell × Cell := (⟨s.left,0,0⟩,⟨s.right,0,0⟩)
def turn (z : Command) : Command := ((z.1.2,z.1.1),(z.2.1,-z.2.2))

theorem involution (z : Command) : turn (turn z) = z := by
  simp [turn]

variable (m k : Int)

def advance (z : Command) (x _ : Cell) : Cell :=
  let a := z.2.1 + z.2.2
  ⟨x.links,x.common + (m*z.1.1 + k*a),x.localSum + a⟩

def load (x : Cell) := square x.common + x.links * square x.localSum
def meter (_ : Unit) (x y : Cell) := load x + load y
def device := pair turn (advance m k) meter
def raw (t : Plan) (w : List Command) :=
  (device m k).read () (run (device m k) w (initial t))

theorem add (a b : Command) (x : Cell × Cell) :
    (device m k).step b ((device m k).step a x) = (device m k).step (plus a b) x := by
  simp only [device,pair,advance,turn,plus,Plane.add,Prod.mk.injEq,Cell.mk.injEq,
    Int.mul_add,Int.neg_add,Int.mul_neg]
  repeat' apply And.intro
  all_goals first | trivial | omega

theorem integrate (w : List Command) (x : Cell × Cell) :
    run (device m k) w x = (device m k).step (pos w) x := by
  induction w generalizing x with
  | nil =>
    rcases x with ⟨⟨_,_,_⟩,⟨_,_,_⟩⟩
    simp [device,pair,advance,turn,pos,run]
  | cons a w ih => rw [run,ih,add,pos]

/-- Resolve the raw cost into the two diagonal coefficients, the cross
calibration and the only term affected by the distribution of links. -/
theorem expand (t : Plan) (w : List Command) :
    raw m k t w =
      m*m*(square (pos w).1.1 + square (pos w).1.2) +
      (2*k*k + (t.left+t.right))*(square (pos w).2.1 + square (pos w).2.2) +
      2*(m*k)*((pos w).1.1*((pos w).2.1 + (pos w).2.2) +
                (pos w).1.2*((pos w).2.1 - (pos w).2.2)) +
      2*(t.left-t.right)*((pos w).2.1*(pos w).2.2) := by
  rw [raw,integrate]
  simp only [device,pair,initial,meter,load,advance,turn,square,Int.zero_add,
    Int.two_mul,Int.mul_sub,Int.sub_mul,Int.mul_add,Int.add_mul,Int.mul_neg,
    Int.neg_neg,Int.mul_comm,Int.mul_assoc,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

def cross : List Command := [((0,0),(1,0)),((0,0),(0,1))]

theorem difference (s t : Plan) (total : s.left + s.right = t.left + t.right)
    (w : List Command) :
    raw m k s w - raw m k t w =
      2*((s.left-s.right)-(t.left-t.right))*((pos w).2.1*(pos w).2.2) := by
  rw [expand,expand,total,Int.mul_sub 2 (s.left-s.right),Int.sub_mul]
  omega

theorem visible (s t : Plan) (total : s.left + s.right = t.left + t.right) :
    Equivalent (device m k) (initial s) (initial t) ↔ s.left = t.left := by
  constructor
  · intro h
    have r : raw m k s cross = raw m k t cross :=
      (equivalent_iff_all_words _ _ _).mp h () cross
    have e := difference m k s t total cross
    rw [r,show (pos cross).2.1*(pos cross).2.2 = 1 by decide,Int.mul_one] at e
    omega
  · intro e
    have d : s.right = t.right := by omega
    rw [show initial s = initial t by simp [initial,e,d]]
    exact equivalent_refl _ _

theorem symmetry (s : Plan) :
    Invariant (device m k) (initial s) turn ↔ s.left = s.right := by
  rw [device,paired turn involution _ _ (by intro _ x y; exact Int.add_comm _ _)]
  exact (visible m k (flip s) s (Int.add_comm _ _)).trans eq_comm

/-- A single right pulse alone is blind. The same pulse following the
other right input distinguishes a preparation from its reflected twin. -/
theorem split (s : Plan) :
    raw m k s cross - raw m k (flip s) cross = 4*(s.left-s.right) := by
  rw [difference m k s (flip s) (Int.add_comm _ _),
    show (pos cross).2.1*(pos cross).2.2 = 1 by decide,Int.mul_one]
  simp only [ContactBalance.flip]
  omega

end UHM.ContactMeter
