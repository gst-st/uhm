import OperatorModel
import EchoSource
set_option autoImplicit false

/-!
Restrict the three-axis signed shift system to its first two command
pairs. Neither the signal space nor the action of an available command
changes. Failure of commutator closure can be measured on one signal.
-/
namespace OperationalNetwork.OperatorPlane
open DimensionProduct
open ResponseOrigin (channel)
open ResponseOrigin.Control (shift square)
open TurnModel (offset signed)

abbrev Command := Bool ⊕ Bool
abbrev Word := List Command

def lab := product line line
def q : Word → Int := channel lab.step lab.read lab.origin

theorem valid : WordResponse.Experiment q := lab.valid

theorem dimensions : Dimension q 2 ∧ Dimension TurnModel.q 3 :=
  ⟨lab.dimension,TurnModel.lab.dimension⟩

theorem exactUndo : ∀ a : Command, ∃ b, ∀ x, lab.step b (lab.step a x) = x := lab.undo

def includeAxis : Command → TurnModel.Command
  | .inl b => .inl b
  | .inr b => .inr (.inl b)

def embed (w : Word) : TurnModel.Word := w.map includeAxis

def ex : Word := [.inl true]
def ey : Word := [.inr true]

def x (w : Word) := offset (left w)
def y (w : Word) := offset (right w)

theorem position (w : Word) : TurnModel.pos (embed w) = (x w,y w,0) := by
  have split : left (embed w) = left w ∧ right (embed w) = (right w).map Sum.inl := by
    induction w with
    | nil => exact ⟨rfl,rfl⟩
    | cons a w ih =>
      cases a with
      | inl b => exact ⟨congrArg (b :: ·) ih.1,ih.2⟩
      | inr b => exact ⟨ih.1,congrArg (Sum.inl b :: ·) ih.2⟩
  rw [TurnModel.pos,split.1,split.2,(projectLeft _).1,(projectLeft _).2]
  rfl

theorem reading (w : Word) : q w = x w * x w + y w * y w := by
  change channel (operate shift shift) (fun z => square z.1 + square z.2) (0,0) w = _
  rw [productChannel shift shift square square 0 0]
  simp [combine,channel,x,y,offset,square]

theorem sameReading (w : Word) : TurnModel.q (embed w) = q w := by
  rw [TurnModel.reading,position,TurnModel.dot,reading]
  simp only [Int.mul_zero,Int.add_zero]

def program (i j : Int) : Word := (signed i).map Sum.inl ++ (signed j).map Sum.inr

theorem realize (i j : Int) : x (program i j) = i ∧ y (program i j) = j := by
  simp only [x,y,program,leftAppend,rightAppend,(projectLeft _).1,(projectLeft _).2,
    (projectRight _).1,(projectRight _).2,List.append_nil,List.nil_append,
    TurnModel.offset_signed,and_self]

def inverse (w : Word) := program (-x w) (-y w)

theorem embedAppend (u v : Word) : embed (u ++ v) = embed u ++ embed v := List.map_append

theorem cancel (w : Word) : WordResponse.Undo q w (inverse w) := by
  intro l r
  rw [← sameReading,← sameReading,TurnModel.reading,TurnModel.reading]
  simp only [embedAppend,TurnModel.pos_append,position,TurnModel.plus,inverse,(realize _ _).1,
    (realize _ _).2,Int.add_right_neg,Int.add_zero]

def det (u v : Word) := x u * y v - y u * x v

theorem transverse (u v : Word) :
    TurnModel.pos (TurnModel.T (embed u) (embed v)) = (0,0,det u v) := by
  simp only [TurnModel.output,position,TurnModel.cross,det,Int.mul_zero,Int.zero_mul,Int.sub_self]

theorem availableIff (v : TurnModel.Word) :
    (∃ w, TurnModel.pos (embed w) = TurnModel.pos v) ↔ (TurnModel.pos v).2.2 = 0 := by
  constructor
  · rintro ⟨w,e⟩
    rw [← e,position]
  intro zero
  refine ⟨program (TurnModel.pos v).1 (TurnModel.pos v).2.1,?_⟩
  rw [position,(realize _ _).1,(realize _ _).2,← zero]

open OperatorModel (I Signal unit)

/-- Exactly the ambient operator on an embedded program. -/
def D (w : Word) : Signal → Signal := OperatorModel.D (embed w)

theorem paired (u v : Word) :
    WordResponse.effect q u v = 2 * (x u * x v + y u * y v) := by
  have e := TurnModel.paired (embed u) (embed v)
  rw [WordResponse.effect,← embedAppend,sameReading,sameReading,sameReading,position,position,
    TurnModel.dot,Int.mul_zero,Int.add_zero] at e
  exact e

/-- Equality of operators is exactly future indistinguishability. -/
theorem faithful (u v : Word) :
    D u = D v ↔ ∀ z, q (u ++ z) = q (v ++ z) := by
  constructor
  · intro eq z
    rw [← sameReading,← sameReading,embedAppend,embedAppend]
    exact (OperatorModel.faithful _ _).mp eq (embed z)
  intro eq
  have all := (valid.sameRows u v).mpr eq
  have px := all ex
  have py := all ey
  simp only [paired,show x ex = 1 from rfl,show y ex = 0 from rfl,show x ey = 0 from rfl,
    show y ey = 1 from rfl,Int.mul_one,Int.mul_zero,Int.add_zero,Int.zero_add] at px py
  apply OperatorModel.depends
  rw [position,position,show x u = x v by omega,show y u = y v by omega]

theorem addWord (u v : Word) (s : Signal) (i : I) :
    D (u ++ v) s i = D u s i + D v s i := by
  rw [D,embed,List.map_append,OperatorModel.addWord]
  rfl

theorem addSignal (w : Word) (s t : Signal) (i : I) :
    D w (fun j => s j + t j) i = D w s i + D w t i :=
  OperatorModel.addSignal _ _ _ _

theorem scale (w : Word) (c : Int) (s : Signal) (i : I) :
    D w (fun j => c * s j) i = c * D w s i := OperatorModel.scale _ _ _ _

def times (c : Int) (w : Word) := program (c * x w) (c * y w)

theorem scaleWord (c : Int) (w : Word) (s : Signal) (i : I) :
    D (times c w) s i = c * D w s i := by
  simp only [D,OperatorModel.D,position,times,(realize _ _).1,(realize _ _).2,
    OperatorModel.left,OperatorModel.components,Int.zero_mul,Int.add_zero,Int.zero_add,
    Int.sub_zero]
  (repeat' split) <;> simp only [Int.mul_add,Int.mul_sub,Int.mul_neg,Int.mul_assoc]

theorem negate (w : Word) (s : Signal) (i : I) : D (inverse w) s i = -D w s i := by
  simpa only [times,inverse,Int.neg_mul,Int.one_mul] using scaleWord (-1) w s i

theorem squareLaw (w : Word) (s : Signal) (i : I) : D w (D w s) i = -q w * s i := by
  rw [D,OperatorModel.square,sameReading]

theorem zero (s : Signal) (i : I) : D [] s i = 0 := by
  have e : D [] s i = D [] s i + D [] s i := addWord [] [] s i
  omega

def comm (u v : Word) (s : Signal) (i : I) := D u (D v s) i - D v (D u s) i

/-- The ambient system implements the commutator by a genuine program. -/
def ambient (u v : Word) : TurnModel.Word :=
  let t := TurnModel.T (embed u) (embed v)
  t ++ t

theorem ambientAction (u v : Word) (s : Signal) (i : I) :
    OperatorModel.D (ambient u v) s i = comm u v s i :=
  OperatorModel.commutator _ _ _ _

theorem ambientPosition (u v : Word) :
    TurnModel.pos (ambient u v) = (0,0,2 * det u v) := by
  unfold ambient
  simp only [TurnModel.pos_append,transverse,TurnModel.plus,Int.two_mul,Int.add_zero]

theorem lastZero (w : Word) : D w unit 3 = 0 := by
  rw [D,OperatorModel.last,position]

theorem probe (u v : Word) : comm u v unit 3 = 2 * det u v := by
  rw [← ambientAction,OperatorModel.last,ambientPosition]

/-- The two integer factors allow independent unit conversions on
both sides. When the determinant is nonzero a single fixed input
and output channel reject every proposed program. -/
theorem closureIff (u v : Word) (m n : Int) (live : m ≠ 0) :
    (∃ w, ∀ s i, m * comm u v s i = n * D w s i) ↔ det u v = 0 := by
  constructor
  · rintro ⟨w,rep⟩
    have e := rep unit 3
    rw [probe,lastZero,Int.mul_zero] at e
    have eq := Int.eq_of_mul_eq_mul_left live (e.trans (Int.mul_zero m).symm)
    omega
  intro flat
  have same : TurnModel.pos (ambient u v) = TurnModel.pos (embed []) := by
    rw [ambientPosition,flat,Int.mul_zero]
    rfl
  refine ⟨[],fun s i => ?_⟩
  rw [← ambientAction,OperatorModel.depends _ _ same]
  change m * D [] s i = n * D [] s i
  rw [zero,Int.mul_zero,Int.mul_zero]

theorem obstruction (w : Word) (m n : Int) (live : m ≠ 0) :
    m * comm ex ey unit 3 ≠ n * D w unit 3 := by
  rw [probe,show det ex ey = 1 from rfl,lastZero,Int.mul_zero,Int.mul_one,Int.mul_comm]
  omega

/-- Same generators on the common alphabet, same probe, different
availability of an action along the third axis. -/
theorem comparison :
    Dimension q 2 ∧ Dimension TurnModel.q 3 ∧
    (∀ w, TurnModel.q (embed w) = q w) ∧
    (∀ w s i, D w (D w s) i = -q w * s i) ∧
    (∀ s i, OperatorModel.D (TurnModel.ez ++ TurnModel.ez) s i = comm ex ey s i) ∧
    ∀ m n : Int, m ≠ 0 → ¬ ∃ w, ∀ s i, m * comm ex ey s i = n * D w s i := by
  refine ⟨dimensions.1,dimensions.2,sameReading,squareLaw,?_,?_⟩
  · intro s i
    rw [← ambientAction]
    have e : TurnModel.pos (TurnModel.ez ++ TurnModel.ez) = TurnModel.pos (ambient ex ey) := by
      rw [ambientPosition]
      rfl
    rw [OperatorModel.depends _ _ e]
  rintro m n live ⟨w,rep⟩
  exact obstruction w m n live (rep unit 3)

open EchoSource (Drive Bench Wiring ones)

/-- Every port yields the same double-pass experiment. -/
def bench (port : I) : Bench D where
  port := port
  word := addWord
  add := addSignal
  copy := fun w s i => by rw [squareLaw,squareLaw]
  ceiling := by
    obtain ⟨lo,lower⟩ := valid.bounded
    refine ⟨-lo,fun w => ?_⟩
    rw [squareLaw,ones,Int.mul_one]
    exact Int.neg_le_neg (lower w)

theorem benchReading (b : Bench D) : b.q = q := by
  funext w
  rw [EchoSource.Bench.q,squareLaw,ones,Int.mul_one,Int.neg_neg]

/-- The circuit type, its composition, reversal, and the emitted
program can all vary. None can replay the odd part on this alphabet. -/
theorem noWiring (R : Type) : ¬ Nonempty (Wiring D R) := by
  rintro ⟨w⟩
  have e := w.comm (bench 0) ex ey unit 3
  change D (w.turn ex ey) unit 3 = comm ex ey unit 3 at e
  rw [lastZero,probe,show det ex ey = 1 from rfl] at e
  contradiction

/-- Even allowing another drive calibrated only on individual
commands cannot help. Its addition law fixes all longer programs. -/
theorem noExtension (R : Type) (G : Drive Command I) (b : Bench G)
    (same : ∀ a s i, G [a] s i = D [a] s i) : ¬ Nonempty (Wiring G R) := by
  have eq : G = D := by
    funext w s i
    induction w with
    | nil =>
      have e : G [] s i = G [] s i + G [] s i := b.word [] [] s i
      rw [zero]
      omega
    | cons a w ih =>
      change G ([a] ++ w) s i = D ([a] ++ w) s i
      rw [b.word,addWord,same,ih]
  rw [eq]
  exact noWiring R

#print axioms benchReading
#print axioms noWiring
#print axioms noExtension
#print axioms valid
#print axioms dimensions
#print axioms faithful
#print axioms exactUndo
#print axioms cancel
#print axioms addWord
#print axioms addSignal
#print axioms scale
#print axioms scaleWord
#print axioms negate
#print axioms squareLaw
#print axioms closureIff
#print axioms obstruction
#print axioms comparison
end OperationalNetwork.OperatorPlane
