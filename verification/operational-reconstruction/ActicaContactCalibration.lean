import ActicaContactMeter
set_option autoImplicit false

/-! Calibrate without a joint right-hand pulse. Quantization is a
testable condition on every raw word, never rounding or rejection. -/
namespace UHM.ContactMeter
open MathFoundations.Autogeny.ActionDynamics
open OperationalNetwork WordResponse Bell ResponseChoice ContactBalance RouteGrid

def leftPulse : List Command := [((1,0),(0,0))]
def rightPulse : List Command := [((0,0),(1,0))]

def Measured (m k c : Int) (t : Plan) :=
  sq (raw m k t) leftPulse = 12*c ∧ sq (raw m k t) rightPulse = 12*c ∧
    sq (raw m k t) (leftPulse ++ rightPulse) = 40*c

structure Fit (m k c mass : Int) : Prop where
  left : m*m = 6*c
  right : 2*k*k + mass = 6*c
  joint : m*k = 4*c

def Whole (m k c : Int) (t : Plan) := ∀ w, c ∣ raw m k t w

variable {m k c n : Int} {t : Plan}

theorem calibration : Measured m k c t ↔ Fit m k c (t.left+t.right) := by
  simp only [Measured,sq,effect,expand,leftPulse,rightPulse,List.cons_append,List.nil_append,
    pos,plus,Plane.add,square,Int.add_zero,Int.zero_add,Int.sub_zero,
    Int.mul_zero,Int.zero_mul,Int.mul_one]
  constructor
  · rintro ⟨a,b,d⟩
    constructor <;> omega
  · rintro ⟨a,b,d⟩
    exact ⟨by omega,by omega,by omega⟩

theorem reserve (p : Fit m k c n) (pos : 0 < c) : 3*n = 2*c := by
  have e : (m*m)*(k*k) = (m*k)*(m*k) := by
    simp only [Int.mul_comm,Int.mul_left_comm]
  rw [p.left,p.joint] at e
  have h : 6*(k*k) = 16*c := by
    apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos)
    rw [Int.mul_left_comm,← Int.mul_assoc,e,Int.mul_assoc 4 c (4*c),
      Int.mul_left_comm 4 c (4*c),← Int.mul_assoc 4 4 c]
    rfl
  have f := p.right
  rw [Int.mul_assoc] at f
  omega

theorem formula (p : Fit m k c (t.left+t.right)) (w : List Command) :
    raw m k t w = c*q 6 4 0 w + 2*(t.left-t.right)*((pos w).2.1*(pos w).2.2) := by
  rw [expand,p.left,p.right,p.joint]
  simp only [q,cost,energy,Int.zero_mul,Int.add_zero,Int.mul_add,
    Int.mul_comm,Int.mul_assoc,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

theorem wholeIff (p : Fit m k c (t.left+t.right)) :
    Whole m k c t ↔ c ∣ 2*(t.left-t.right) := by
  constructor
  · intro ok
    obtain ⟨l,e⟩ := ok cross
    rw [formula p,show (pos cross).2.1*(pos cross).2.2 = 1 by decide,Int.mul_one] at e
    exact ⟨l-q 6 4 0 cross,by rw [Int.mul_sub c];omega⟩
  · rintro ⟨h,e⟩ w
    rw [formula p,e,Int.mul_assoc,← Int.mul_add]
    exact ⟨_,rfl⟩

theorem realize (p : Fit m k c (t.left+t.right)) {h}
    (e : 2*(t.left-t.right) = c*h) (w : List Command) :
    raw m k t w = c*q 6 4 h w := by
  rw [formula p,e,Int.mul_assoc,← Int.mul_add]
  simp only [q,cost,energy,Int.zero_mul,Int.add_zero,Int.mul_assoc]

theorem unitBound (p : Fit m k c (t.left+t.right)) (pos : 0 < c)
    (l : 0 ≤ t.left) (r : 0 ≤ t.right) {h}
    (e : 2*(t.left-t.right) = c*h) : -1 ≤ h ∧ h ≤ 1 := by
  have total := reserve p pos
  have a : -2 < h := Int.lt_of_mul_lt_mul_left (by omega) (Int.le_of_lt pos)
  have b : h < 2 := Int.lt_of_mul_lt_mul_left (by omega) (Int.le_of_lt pos)
  exact ⟨by omega,by omega⟩

/-- The raw experiment, including the comparison channel, factors
through the same integer meter for every word in a completed preparation. -/
theorem bridge (p : Fit m k c (t.left+t.right)) (pos : 0 < c)
    (l : 0 ≤ t.left) (r : 0 ≤ t.right) (all : Whole m k c t) :
    ∃ h, 2*(t.left-t.right) = c*h ∧
    (∀ w, raw m k t w = c*q 6 4 h w) ∧
    (GeometrySymmetry.counter h).Valid ∧
    (GeometrySymmetry.Observable (GeometrySymmetry.counter h) ↔ t.left = t.right) ∧
    sq (raw m k t) cross = c*(24+2*h) := by
  obtain ⟨h,e⟩ := (wholeIff p).mp all
  obtain ⟨a,b⟩ := unitBound p pos l r e
  obtain ⟨_,v,_,sym⟩ := GeometrySymmetry.models h a b
  refine ⟨h,e,realize p e,v,sym.trans ?_,?_⟩
  · constructor
    · intro z
      rw [z,Int.mul_zero] at e
      omega
    · intro z
      have u : c*h = c*0 := by rw [Int.mul_zero];omega
      exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos) u
  · have g : sq (q 6 4 h) cross = 24+2*h := by
      obtain ⟨pair,o⟩ := GeometryWords.witness h a b
      have d := (distances _ pair.left).1
      rw [o] at d
      exact d
    rw [← g,sq,sq,effect,effect,realize p e,realize p e,Int.mul_sub,Int.mul_sub]

end UHM.ContactMeter
