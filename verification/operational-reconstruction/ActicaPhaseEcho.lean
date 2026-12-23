import ActicaPhaseFrame
set_option autoImplicit false

/-! A second experimental design. One external reference, direct
feedback and reversal of one lead on the diagonal. No comparison of
two different addresses or vertical scan. -/
namespace UHM.PhaseEcho
open ContactAlgebra PhaseWord PhaseFrame PhaseMeter BornChannel
open OperationalNetwork.SevenReadout (G sq)

variable (w : G → Int)

/-- Every row still has an arbitrary offset and slope. -/
def residual (x y : Int) := w ⟨x,y⟩ - w unit * (x*x+y*y)

theorem affine (d : w ⟨0,0⟩ = 0) (p : 0 < w unit) (s : Sweep w) (x y : Int) :
    residual w x y = residual w 0 y + x*(residual w 1 y - residual w 0 y) := by
  let P (k : Int) := residual w k y = residual w 0 y + k*(residual w 1 y - residual w 0 y)
  refine propagate P ⟨by simp [P],by unfold P; rw [Int.one_mul]; omega⟩ ?_ x
  intro k mid
  have e := row w d p s k y
  simp only [P,residual,Int.sub_mul,Int.mul_sub,Int.add_mul,Int.mul_add,Int.one_mul,Int.mul_one]
    at mid ⊢
  constructor <;> intro u <;> omega

def direct (x : Int) : G := ⟨x,0⟩
def twin (x : Int) : G := ⟨x,x⟩
def reverse (x : Int) : G := ⟨-x,x⟩

/-- Both gains here will come from the external reference.
The third and fourth runs are the two directions of the same
reversal with the other coordinate held in memory. -/
def Echo := ∀ x, w (twin x) ≤ 2*w (direct x) ∧ w (direct (x+x)) ≤ 2*w (twin x) ∧
    w (reverse x) ≤ w (twin x) ∧ w (twin x) ≤ w (reverse x)

theorem force (d : w ⟨0,0⟩ = 0) (p : 0 < w unit) (s : Sweep w) (e : Echo w)
    (z : G) : w z = w unit * sq z := by
  have ray (x : Int) : residual w x 0 = 0 := by
    rw [affine w d p s]
    simp [residual,d,← show unit = ⟨1,0⟩ from rfl]
  have axisRead (x : Int) : w (direct x) = w unit * (x*x) := by
    have f := ray x
    simp only [residual,Int.mul_zero,Int.add_zero] at f
    exact Int.eq_of_sub_eq_zero f
  obtain ⟨x,y⟩ := z
  suffices residual w x y = 0 from Int.eq_of_sub_eq_zero this
  by_cases h : y = 0
  · subst y; exact ray x
  obtain ⟨a,b,u,v⟩ := e y
  rw [axisRead] at a b
  have t : residual w y y = 0 := by
    simp only [residual,twin,Int.add_mul,Int.mul_add,Int.two_mul] at a b ⊢
    omega
  have r : residual w (-y) y = 0 := by
    unfold residual
    rw [Int.neg_mul_neg]
    unfold reverse twin at u v
    rw [Int.le_antisymm u v]
    exact t
  rw [affine w d p s] at t r ⊢
  rw [Int.neg_mul] at r
  have k : y*(residual w 1 y - residual w 0 y) = 0 := by omega
  have slope := (Int.mul_eq_zero.mp k).resolve_left h
  rw [slope,Int.mul_zero] at t ⊢
  exact t

/-- Four different nonnegative meters. All pass both external sweeps.
Each fails just one leg of the direct feedback protocol at unit
amplitude, and satisfies the three others at *every* amplitude. -/
def leg (i j : Bool) (x : Int) : Int :=
  if i then
    if j then w (twin x) - w (reverse x) else w (reverse x) - w (twin x)
  else
    if j then w (direct (x+x)) - 2*w (twin x) else w (twin x) - 2*w (direct x)

def control (i j : Bool) :=
  if i then omitRoute j (!j) else diagonal (if j then 2 else 1) (if j then 1 else 2)

theorem separate (i j : Bool) :
    Lines (control i j) ∧ (∀ z, sq z ≤ 2*control i j z) ∧
    (∀ u v, (∀ x, leg (control i j) u v x ≤ 0) ↔ (u,v) ≠ (i,j)) ∧
    0 < leg (control i j) i j 1 := by
  constructor
  · cases i
    · simpa [form,control,diagonal,Lines] using
        forms (if j then 2 else 1) (if j then 1 else 2) 0
    · exact (sharp j (!j)).1
  refine ⟨?_,?_,?_⟩
  · intro z
    cases i
    · have a := Int.sq_nonneg z.re
      have b := Int.sq_nonneg z.im
      rw [Int.pow_succ,Int.pow_one] at a b
      cases j <;> simp only [control,sq,diagonal,Bool.false_eq_true,↓reduceIte,
        Int.one_mul,Int.two_mul] <;> omega
    · exact (sharp j (!j)).2.1 z
  · intro u v
    constructor
    · intro h e
      have bad : ∀ a b, 0 < leg (control a b) a b 1 := by decide
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
      exact Int.not_le_of_gt (bad _ _) (h 1)
    · intro ne x
      have a := Int.sq_nonneg x
      rw [Int.pow_succ,Int.pow_one] at a
      cases i <;> cases j <;> cases u <;> cases v <;>
        first | exact (ne rfl).elim | (
          simp only [leg,control,omitRoute,form,diagonal,direct,twin,reverse,
            Bool.not_true,Bool.not_false,Bool.false_eq_true,↓reduceIte,
            Int.add_mul,Int.mul_add,Int.neg_mul,Int.mul_neg,Int.two_mul,
            Int.one_mul,Int.mul_zero] <;> omega)
  · revert i j; decide

variable {X : Type} (C : Contact X) (p : X) (r : X × X → Int)
local notation "W" => reading C p r

def flip (q : X × X) := (C.f C.z q.1,q.2)

def Cycle (x : Int) (m n : Int) : Prop :=
  let a := send C p (direct x)
  let b := C.mix a
  let c := flip C b
  Passive (m*r a) (n*r b) ∧ Passive (m*r b) (n*r (C.mix b)) ∧
    Passive (r b) (r c) ∧ Passive (r c) (r (flip C c))

def Protocol : Prop := W ⟨0,0⟩ = 0 ∧ 0 < W unit ∧ ∃ m n : Int, 0 < n ∧
  Buffered (m*(W unit + W ⟨0,0⟩)) (n*load C r (send C p unit) (send C p ⟨0,0⟩)) ∧
  (∀ z, Buffered (m*(W z + W unit)) (n*load C r (send C p z) (send C p unit))) ∧
  ∀ x, Cycle C p r x m n

theorem cycle {m n : Int} (hn : 0 < n) (g : m = n+n) :
    (∀ x, Cycle C p r x m n) ↔ Echo W := by
  have co (i o : Int) : Passive (m*i) (n*o) ↔ o ≤ 2*i := by
    rw [budget,g,Int.add_mul,← Int.mul_add,Int.two_mul]
    exact ⟨fun h => Int.le_of_mul_le_mul_left h hn,
      fun h => Int.mul_le_mul_of_nonneg_left h (Int.le_of_lt hn)⟩
  have first (x : Int) : C.mix (send C p (direct x)) = send C p (twin x) := by
    simp only [Contact.mix,send,direct,twin,zero,C.feedH,C.feedF]
  have second (x : Int) : C.mix (send C p (twin x)) = send C p (direct (x+x)) := by
    simp only [Contact.mix,send,direct,twin,high,C.dark,zero]
  have rev (x : Int) : flip C (send C p (twin x)) = send C p (reverse x) :=
    Prod.ext (opposite _ _ _) rfl
  have back (x : Int) : flip C (send C p (reverse x)) = send C p (twin x) := by
    rw [← rev]
    exact Prod.ext (C.involution _) rfl
  simp only [Cycle,first,second,rev,back,co,budget,Echo,reading]

theorem complete : Protocol C p r ↔ Calibrated C p r := by
  rw [exactTest]
  constructor
  · rintro ⟨d,h,m,n,hn,ref,runs,loops⟩
    simp only [externalLoad] at ref runs
    change Buffered _ (n*(W unit + W unit)) at ref
    exact ⟨_,h,force W d h ⟨m,n,hn,ref,runs⟩
      ((cycle C p r hn (gain W d h ref)).mp loops)⟩
  · rintro ⟨c,h,v⟩
    obtain ⟨d,t,_,m,n,hn,ref,runs⟩ := (characterization W).mpr ⟨c,h,v⟩
    refine ⟨d,t,m,n,hn,?_,?_,(cycle C p r hn (gain W d t ref)).mpr ?_⟩
    · rw [externalLoad]; exact ref
    · intro z; rw [externalLoad]; exact runs z
    · intro x
      simp only [v,sq,twin,direct,reverse,Int.neg_mul_neg,Int.mul_zero,Int.add_zero,
        Int.add_mul,Int.mul_add,Int.two_mul]
      refine ⟨?_,?_,?_,?_⟩ <;> omega

end UHM.PhaseEcho
