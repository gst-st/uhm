import ActicaSwitchSource
set_option autoImplicit false

namespace UHM.Switch
open OperationalNetwork.WordResponse
variable {A : Type} {q : List A → Int} {s t : A → List A}

open OperationalNetwork.Bell.Plane MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13 ActicaCountermodels ActicaBell

def mirror (x : V) : List V := [(x.1,-x.2)]
def swap (x : V) : List V := [(x.2,x.1)]

theorem leftTest : SwitchTest reading mirror := by
  constructor <;> intro a b <;>
    simp only [response,position,mirror,add,Int.add_zero,dot,Int.neg_mul,Int.mul_neg,Int.neg_neg]

theorem rightTest : SwitchTest reading swap := by
  constructor <;> intro a b <;>
    simp only [response,position,swap,add,Int.add_zero,dot,Int.add_comm]

theorem positions (x : List V) :
    position (wire mirror x) = ((position x).1,-(position x).2) ∧
    position (wire swap x) = ((position x).2,(position x).1) := by
  induction x with
  | nil => simp [position,wire]
  | cons a v ih =>
    rw [show wire mirror (a::v) = (a.1,-a.2)::wire mirror v from rfl,
      show wire swap (a::v) = (a.2,a.1)::wire swap v from rfl,
      position,position,position,ih.1,ih.2]
    simp [add,Int.neg_add]

theorem test : Independent reading mirror swap := by
  intro x _
  rw [experiment.plus,response,(positions x).1,(positions x).2]
  simp only [dot,Int.mul_neg,Int.mul_comm]
  omega

theorem active : sq reading [(1,0)] = 8 := by decide

/-- A different readout on precisely the same transitions and letters. -/
def thin := bench board id (fun x => 4 * (x.1 * x.1)) (0,0)
def line (w : List V) := 4 * ((position w).1 * (position w).1)

theorem thinEq : thin.read = line := by
  funext w
  have same (s : Nat × V) : run thin.system w s = run counter.system w s := by
    induction w generalizing s with
    | nil => rfl
    | cons a w ih => exact ih _
  change 4 * ((run thin.system w counter.startAt).2.1 *
    (run thin.system w counter.startAt).2.1) - 0 = _
  rw [same,travel]
  change 4 * (((position w).1+0) * ((position w).1+0)) - 0 = _
  simp [line]

theorem linePair (x y : List V) :
    effect line x y = 8 * ((position x).1 * (position y).1) := by
  unfold effect line
  rw [sum]
  simp only [add,Int.mul_add,Int.mul_comm]
  omega

theorem thinLaw : Laws thin := by
  apply fromFloor
  · rw [thinEq]
    refine ⟨⟨rfl,?_⟩,⟨0,fun w => ?_⟩,?_⟩
    · intro a b w
      rw [linePair]
      simp only [line,position,sum,add,Int.add_zero,Int.mul_add,Int.mul_comm]
      omega
    · have := Int.sq_nonneg (position w).1
      simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at this
      unfold line
      omega
    intro a
    have erase (w) : position (a :: (-a.1,-a.2) :: w) = position w := by
      simp only [position,add,← Int.add_assoc,Int.add_right_neg,Int.zero_add]
    refine ⟨[(-a.1,-a.2)],?_,?_,?_⟩
    · rw [line,erase]; rfl
    · intro i; simp only [line]
      rw [position,erase]; rfl
    intro i; simp only [line,List.cons_append,List.nil_append]
    rw [erase]
  rw [thinEq]
  refine ⟨[],fun w => ?_⟩
  rw [List.nil_append]
  change 0 ≤ line w
  have := Int.sq_nonneg (position w).1
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at this
  unfold line
  omega

theorem noPair (a b : V → List V) (l : SwitchTest line a) (r : SwitchTest line b)
    (m : Independent line a b) : False := by
  let x : V := (1,0)
  have f := l.cost x x
  have g := r.cost x x
  have k := short ((show Experiment line from thinEq ▸ derive thin thinLaw)) m [x] (by simp)
  rw [one,one,linePair] at k
  rw [linePair,linePair] at f g
  have nz : (position [x]).1 * (position [x]).1 = 1 := by rfl
  have z : (position (a x)).1 * (position (b x)).1 = 0 := by omega
  rcases Int.mul_eq_zero.mp z with p|p
  · rw [p,Int.zero_mul] at f; omega
  rw [p,Int.zero_mul] at g; omega

theorem sameDynamics :
    SatAll13Act (source board) ∧ SatA5_inj (source board) ∧
    counter.system.step = thin.system.step ∧ counter.startAt = thin.startAt ∧
    Laws counter ∧ Laws thin ∧
    SwitchTest counter.read mirror ∧ SwitchTest counter.read swap ∧
    Independent counter.read mirror swap ∧
    sq counter.read [(1,0)] = 8 ∧ sq thin.read [(1,0)] = 8 ∧
    ¬ ∃ a b, SwitchTest thin.read a ∧ SwitchTest thin.read b ∧ Independent thin.read a b := by
  refine ⟨allThirteen _,injective _,rfl,rfl,(sharpSource 0).2.2.1,thinLaw,?_⟩
  rw [readingEq,thinEq]
  refine ⟨leftTest,rightTest,test,active,by decide,?_⟩
  rintro ⟨a,b,l,r,k⟩
  exact noPair a b l r k

end UHM.Switch
