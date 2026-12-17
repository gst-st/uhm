import DimensionProduct
import TurnSelection
import ObserverRigidity
set_option autoImplicit false

/-!
An executable consistency witness. Use three independent signed shift
instruments and their summed output. The operation on two programs
returns another program in the original six commands. Its algebra is
tested through the paired response of the apparatus.
-/
namespace OperationalNetwork.TurnModel
open DimensionProduct WordResponse ResponseOrigin
open ResponseOrigin.Control (shift square)
open IntrinsicPorts (run)

def lab := product line (product line line)
abbrev Command := Bool ⊕ (Bool ⊕ Bool)
abbrev Word := List Command
abbrev Vec := Int × Int × Int

def q : Word → Int := channel lab.step lab.read lab.origin

theorem valid : WordResponse.Experiment q := lab.valid

theorem complete : ∀ a : Command, a ∈ lab.labels := lab.complete

def offset (w : List Bool) := run shift w 0

def pos (w : Word) : Vec :=
  (offset (left w),offset (left (right w)),offset (right (right w)))

def plus (x y : Vec) : Vec := (x.1+y.1,x.2.1+y.2.1,x.2.2+y.2.2)

def dot (x y : Vec) := x.1*y.1 + (x.2.1*y.2.1 + x.2.2*y.2.2)

def cross (x y : Vec) : Vec :=
  (x.2.1*y.2.2-x.2.2*y.2.1,x.2.2*y.1-x.1*y.2.2,x.1*y.2.1-x.2.1*y.1)

private theorem translate (w : List Bool) (i j : Int) :
    run shift w (i+j) = i + run shift w j := by
  induction w generalizing j with
  | nil => rfl
  | cons a w ih =>
    have move : shift a (i+j) = i + shift a j := by cases a <;> simp [shift] <;> omega
    rw [run,run,move,ih]

private theorem offset_append (w v : List Bool) :
    offset (w ++ v) = offset w + offset v := by
  rw [offset,follow]
  simpa only [Int.add_zero,offset] using translate v (offset w) 0

theorem pos_append (x y : Word) : pos (x ++ y) = plus (pos x) (pos y) := by
  simp only [pos,plus,leftAppend,rightAppend,offset_append]

theorem reading (w : Word) : q w = dot (pos w) (pos w) := by
  change channel (operate shift (operate shift shift))
    (fun x => square x.1 + (square x.2.1 + square x.2.2)) (0,0,0) w = _
  rw [productChannel shift (operate shift shift) square (fun z => square z.1 + square z.2)
    0 (0,0),combine,productChannel shift shift square square 0 0]
  simp [combine,channel,square,dot,pos,offset]

def signed (i : Int) : List Bool := List.replicate i.natAbs (decide (0 ≤ i))

private theorem offset_copies (b : Bool) (n : Nat) :
    offset (List.replicate n b) = if b then (n : Int) else -(n : Int) := by
  induction n with
  | zero => cases b <;> rfl
  | succ n ih =>
    change offset ([b] ++ List.replicate n b) = _
    rw [offset_append,ih]
    cases b
    · change -1 + -(n : Int) = -((n+1 : Nat) : Int)
      omega
    · change 1 + (n : Int) = ((n+1 : Nat) : Int)
      omega

theorem offset_signed (i : Int) : offset (signed i) = i := by
  rw [signed,offset_copies]
  simp only [decide_eq_true_iff]
  split <;> omega

/-- Execute the signed copies on the respective axis, in axis order. -/
def program (x : Vec) : Word :=
  (signed x.1).map Sum.inl ++
    ((signed x.2.1).map Sum.inl ++ (signed x.2.2).map Sum.inr).map Sum.inr

theorem realize (x : Vec) : pos (program x) = x := by
  simp only [program,pos,leftAppend,rightAppend,(projectLeft _).1,(projectLeft _).2,
    (projectRight _).1,(projectRight _).2,List.append_nil,List.nil_append,offset_signed]

theorem paired (x y : Word) : effect q x y = 2 * dot (pos x) (pos y) := by
  rw [effect,reading,reading,reading,pos_append]
  simp only [dot,plus,Int.two_mul,Int.mul_add,Int.mul_comm]
  omega

def ex : Word := [.inl true]
def ey : Word := [.inr (.inl true)]
def ez : Word := [.inr (.inr true)]

/-- Three public probes recover the signed coordinates exactly. -/
def measured (w : Word) : Vec :=
  (effect q w ex / 2, effect q w ey / 2, effect q w ez / 2)

theorem coordinates (w : Word) : measured w = pos w := by
  rw [measured,paired,paired,paired]
  rw [show pos ex = (1,0,0) from rfl,show pos ey = (0,1,0) from rfl,
    show pos ez = (0,0,1) from rfl]
  simp [dot]

def T (x y : Word) := program (cross (measured x) (measured y))

theorem output (x y : Word) : pos (T x y) = cross (pos x) (pos y) := by
  rw [T,realize,coordinates,coordinates]

private theorem lagrange (x y z t : Vec) :
    dot (cross x y) (cross z t) = dot x z * dot y t - dot x t * dot y z := by
  simp only [cross,dot,Int.mul_add,Int.mul_sub,Int.mul_comm,Int.mul_left_comm]
  omega

theorem contraction (x y z t : Word) :
    2 * effect q (T x y) (T z t) =
      effect q x z * effect q y t - effect q x t * effect q y z := by
  simp only [paired,output,lagrange,Int.two_mul,Int.mul_add,Int.add_mul]
  omega

theorem balanced : TurnSelection.Balanced q T := by
  constructor
  · intro x y z w
    simp only [paired,output,pos_append,cross,dot,plus,Int.two_mul,Int.add_mul,Int.sub_mul]
    omega
  · intro x y z
    simp only [paired,output,cross,dot,Int.two_mul,Int.sub_mul]
    simp only [Int.mul_assoc,Int.mul_comm]
    omega
  · intro x y
    simp only [paired,output,cross,dot,Int.two_mul,Int.mul_sub,Int.mul_comm,Int.mul_left_comm]
    omega

theorem jacobi (x y z t : Word) :
    effect q (T x y) (T z t) + effect q (T y z) (T x t) +
    effect q (T z x) (T y t) = 0 := by
  have a := contraction x y z t
  have b := contraction y z x t
  have c := contraction z x y t
  rw [valid.symm y x,valid.symm z x,Int.mul_comm (effect q y t)] at b
  rw [valid.symm z y,Int.mul_comm (effect q y z),Int.mul_comm (effect q z t)] at c
  omega

/-- For an input orthogonal to the axis this determines the output
pairing against the turn of every other input. -/
theorem transverse (a x y : Word) (perp : effect q a y = 0) :
    2 * effect q (T a x) (T a y) = sq q a * effect q x y := by
  rw [contraction,perp,Int.zero_mul,Int.sub_zero,sq]

theorem law : TurnSelection.Law q T := by
  refine ⟨balanced,jacobi,?_,?_,?_⟩
  · intro a x y _ ay xy
    have turn := transverse a x y ay
    rw [xy,Int.mul_zero] at turn
    omega
  · intro x y hx hy xy
    have turn := transverse x y y xy
    have pos := Int.mul_pos hx hy
    unfold sq at *
    omega
  · exact ⟨[.inl true],[.inr (.inl true)],by decide⟩

theorem witness : WordResponse.Experiment q ∧ (∀ a : Command, a ∈ lab.labels) ∧
    TurnSelection.Law q T := ⟨valid,complete,law⟩

/-! Two anisotropic instruments use the same steps and the same turn
program. Their opposite longitudinal signals cancel in the sum. -/

def meter (a b c : Int) : Word → Int :=
  channel lab.step (fun x => a*square x.1 + (b*square x.2.1 + c*square x.2.2)) lab.origin

private def axis (a : Int) := channel shift (fun i => a*square i) 0

private theorem axisReading (a : Int) (w : List Bool) :
    axis a w = a*channel shift square 0 w := by
  simp [axis,channel,square]

private theorem axisValid (a : Int) (pos : 0 < a) : WordResponse.Experiment (axis a) := by
  have base := ResponseOrigin.Control.valid
  refine ⟨⟨by rw [axisReading,base.zero,Int.mul_zero],?_⟩,?_,?_⟩
  · intro i j w
    have eq := congrArg (a * ·) (base.ends i j w)
    simp only [effect,axisReading,Int.mul_add,Int.mul_sub] at eq ⊢
    exact eq
  · obtain ⟨m,floor⟩ := base.bounded
    refine ⟨a*m,fun w => ?_⟩
    rw [axisReading]
    exact (Int.mul_le_mul_left pos).mpr (floor w)
  · intro i
    obtain ⟨u,erase⟩ := base.cancel i
    refine ⟨u,?_,fun j => ?_,fun j => ?_⟩
    · rw [axisReading,erase.1,Int.mul_zero]
    · rw [axisReading,erase.2.1,axisReading]
    · rw [axisReading,erase.2.2,axisReading]

private theorem splitMeter (a b c : Int) :
    meter a b c = combine (axis a) (combine (axis b) (axis c)) := by
  change channel (operate shift (operate shift shift))
    (fun x => a*square x.1 + (b*square x.2.1 + c*square x.2.2)) (0,0,0) = _
  rw [productChannel shift (operate shift shift) (fun t => a*square t)
      (fun z => b*square z.1 + c*square z.2) 0 (0,0),
    productChannel shift shift (fun t => b*square t) (fun t => c*square t) 0 0]
  rfl

theorem meterValid {a b c : Int} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    WordResponse.Experiment (meter a b c) := by
  rw [splitMeter]
  exact combineExperiment (axisValid a ha) (combineExperiment (axisValid b hb) (axisValid c hc))

private theorem meterReading (a b c : Int) (x : Word) :
    meter a b c x = a*square (pos x).1 + (b*square (pos x).2.1 + c*square (pos x).2.2) := by
  rw [splitMeter]
  simp [combine,axis,channel,pos,offset,square]

private theorem meterPair (a b c : Int) (x y : Word) :
    effect (meter a b c) x y = 2 * (a*((pos x).1*(pos y).1) +
      (b*((pos x).2.1*(pos y).2.1) + c*((pos x).2.2*(pos y).2.2))) := by
  rw [effect,meterReading,meterReading,meterReading,pos_append]
  simp only [plus,square,Int.two_mul,Int.mul_add,Int.mul_comm]
  omega

theorem meterClasses {a b c : Int} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (x y : Word) :
    (∀ u, meter a b c (x ++ u) = meter a b c (y ++ u)) ↔
      ∀ u, q (x ++ u) = q (y ++ u) := by
  constructor
  · intro agree
    have row := ((meterValid ha hb hc).sameRows x y).mpr agree
    have fstEq := row ex
    have second := row ey
    have third := row ez
    simp only [meterPair,show pos ex = (1,0,0) from rfl,show pos ey = (0,1,0) from rfl,
      show pos ez = (0,0,1) from rfl,Int.mul_one,Int.mul_zero,Int.add_zero,Int.zero_add] at fstEq second third
    have eq : pos x = pos y := by
      exact Prod.ext (Int.eq_of_mul_eq_mul_left (Int.ne_of_gt ha) (by omega))
        (Prod.ext (Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hb) (by omega))
          (Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hc) (by omega)))
    intro u
    rw [reading,reading,pos_append,pos_append,eq]
  · intro agree u
    have row := (valid.sameRows x y).mpr agree
    have eq : pos x = pos y := by
      rw [← coordinates,← coordinates,measured,measured,row,row,row]
    rw [meterReading,meterReading,pos_append,pos_append,eq]

private theorem uniformPair (a : Int) (x y : Word) :
    effect (meter a a a) x y = a * effect q x y := by
  rw [meterPair,paired,dot,Int.mul_left_comm a 2,Int.mul_add a,Int.mul_add a]

theorem longitudinal (a b c : Int) :
    effect (meter a b c) (T (ex ++ ey) ez) (ex ++ ey) = 2*(a-b) ∧
    effect (meter a b c) (T (ey ++ ez) ex) (ey ++ ez) = 2*(b-c) := by
  simp only [meterPair,output,pos_append,show pos ex = (1,0,0) from rfl,
    show pos ey = (0,1,0) from rfl,show pos ez = (0,0,1) from rfl,plus,cross]
  simp [Int.sub_eq_add_neg]

/-- Two longitudinal checks suffice to force equal axis weights in
this family. The general necessity of a shared geometry is separate. -/
theorem normal_iff (a b c : Int) :
    (∀ x y, effect (meter a b c) (T x y) x = 0) ↔ a = b ∧ b = c := by
  constructor
  · intro zero
    obtain ⟨u,v⟩ := longitudinal a b c
    rw [zero] at u v
    constructor <;> omega
  · rintro ⟨rfl,rfl⟩ x y
    rw [uniformPair,balanced.normal,Int.mul_zero]

theorem geometry_iff {a b c : Int} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    SameGeometry q (meter a b c) ↔ a = b ∧ b = c := by
  constructor
  · rintro ⟨p,t,_,live,g⟩
    apply (normal_iff a b c).mp
    intro x y
    have eq := g (T x y) x
    have scale := g.squares valid (meterValid ha hb hc)
    rw [separation,separation,balanced.normal,Int.mul_zero,Int.sub_zero,
      Int.mul_add,scale,scale,Int.mul_sub,Int.mul_add t] at eq
    have zero : t * (2 * effect (meter a b c) (T x y) x) = t * 0 := by
      rw [Int.mul_zero]
      omega
    have := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt live) zero
    omega
  · rintro ⟨rfl,rfl⟩
    refine ⟨a,1,ha,by decide,fun x y => ?_⟩
    rw [Int.one_mul,separation,separation,sq,sq,sq,sq,uniformPair,uniformPair,
      uniformPair,Int.mul_sub,Int.mul_add,Int.mul_left_comm a 2]

def r := meter 1 2 1
def s := meter 2 1 2

/-- Two valid channels over identical commands preserve every future
class. Their sum hides both failures of the normality test. -/
theorem cancellation :
    WordResponse.Experiment r ∧ WordResponse.Experiment s ∧
    (∀ x y, (∀ u, r (x ++ u) = r (y ++ u)) ↔ ∀ u, q (x ++ u) = q (y ++ u)) ∧
    (∀ x y, (∀ u, s (x ++ u) = s (y ++ u)) ↔ ∀ u, q (x ++ u) = q (y ++ u)) ∧
    ¬ SameGeometry q r ∧ ¬ SameGeometry q s ∧
    effect r (T (ex ++ ey) ez) (ex ++ ey) = -2 ∧
    effect s (T (ex ++ ey) ez) (ex ++ ey) = 2 ∧
    ∀ w, r w + s w = 3*q w := by
  have one : (0 : Int) < 1 := by decide
  have two : (0 : Int) < 2 := by decide
  refine ⟨meterValid one two one,meterValid two one two,
    meterClasses one two one,meterClasses two one two,
    fun g => (by decide : ¬ ((1 : Int) = 2 ∧ 2 = (1 : Int))) ((geometry_iff one two one).mp g),
    fun g => (by decide : ¬ ((2 : Int) = 1 ∧ 1 = (2 : Int))) ((geometry_iff two one two).mp g),
    (longitudinal 1 2 1).1,(longitudinal 2 1 2).1,?_⟩
  intro w
  rw [r,s,meterReading,meterReading,reading,dot,square,square,square]
  omega

#print axioms valid
#print axioms complete
#print axioms pos_append
#print axioms reading
#print axioms offset_signed
#print axioms realize
#print axioms paired
#print axioms coordinates
#print axioms output
#print axioms contraction
#print axioms balanced
#print axioms jacobi
#print axioms transverse
#print axioms law
#print axioms witness
#print axioms meterValid
#print axioms meterClasses
#print axioms longitudinal
#print axioms normal_iff
#print axioms geometry_iff
#print axioms cancellation

end OperationalNetwork.TurnModel
