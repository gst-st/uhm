import TurnModel
set_option autoImplicit false

/-!
Left action of pure integral quaternions on four integer channels.
The command alphabet, instrument and ordered programs are those of
TurnModel. Only the signed displacements of a word enter the action.
-/
namespace OperationalNetwork.OperatorModel
open TurnModel

abbrev I := Fin 4
abbrev Signal := I → Int

def components (a b c d : Int) (i : I) : Int :=
  if i = 0 then a else if i = 1 then b else if i = 2 then c else d

def unit : Signal := components 1 0 0 0

/-- Scalar channel first, followed by the three imaginary channels. -/
def left (p : Vec) (v : Signal) : Signal :=
  components
    (-(p.1*v 1 + p.2.1*v 2 + p.2.2*v 3))
    (p.1*v 0 + p.2.1*v 3 - p.2.2*v 2)
    (p.2.1*v 0 + p.2.2*v 1 - p.1*v 3)
    (p.2.2*v 0 + p.1*v 2 - p.2.1*v 1)

def D (x : Word) := left (pos x)

private theorem four : ∀ i : I, i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by decide

theorem addWord (x y : Word) (v : Signal) (i : I) :
    D (x ++ y) v i = D x v i + D y v i := by
  rcases four i with rfl|rfl|rfl|rfl <;>
    simp +decide [D,pos_append,plus,left,components,Int.add_mul] <;> omega

theorem addSignal (x : Word) (v w : Signal) (i : I) :
    D x (fun j => v j + w j) i = D x v i + D x w i := by
  rcases four i with rfl|rfl|rfl|rfl <;>
    simp +decide [D,left,components,Int.mul_add] <;> omega

theorem scale (x : Word) (c : Int) (v : Signal) (i : I) :
    D x (fun j => c * v j) i = c * D x v i := by
  rcases four i with rfl|rfl|rfl|rfl <;>
    simp +decide [D,left,components,Int.mul_add,Int.mul_sub,Int.mul_neg,Int.mul_left_comm]

theorem probe (x : Word) :
    D x unit 0 = 0 ∧ D x unit 1 = (pos x).1 ∧ D x unit 2 = (pos x).2.1 ∧
    D x unit 3 = (pos x).2.2 := by
  simp +decide [D,left,components,unit]

/-- Decompose a product of two left actions into its imaginary and
scalar parts by checking it on arbitrary channel values. -/
private theorem mulLeft (p t : Vec) (v : Signal) (i : I) :
    left p (left t v) i = left (cross p t) v i - dot p t * v i := by
  rcases four i with rfl|rfl|rfl|rfl
  all_goals
    simp +decide [left,components,cross,dot,Int.mul_add,Int.mul_sub,Int.add_mul,
      Int.sub_mul,Int.mul_neg]
    simp only [Int.mul_assoc,Int.mul_left_comm]
    omega

theorem square (x : Word) (v : Signal) (i : I) :
    D x (D x v) i = -(q x) * v i := by
  unfold D
  rw [mulLeft,reading,Int.neg_mul]
  simp [left,cross,components,Int.mul_comm]

/-- The scalar channel of two identical applications reads the
original instrument with a reversed sign. -/
theorem response (x : Word) : q x = -D x (D x unit) 0 := by
  rw [square,show unit 0 = 1 from rfl,Int.mul_one,Int.neg_neg]

theorem last (w : Word) : D w unit 3 = (pos w).2.2 := (probe w).2.2.2

theorem depends (x y : Word) (h : pos x = pos y) : D x = D y := congrArg left h

theorem product (x y : Word) (v : Signal) (i : I) :
    D x (D y v) i = D (T x y) v i - dot (pos x) (pos y) * v i := by
  unfold D
  rw [mulLeft,output]

theorem pair_response (x y : Word) :
    WordResponse.effect q x y = -2 * D x (D y unit) 0 := by
  rw [product,(probe _).1,show unit 0 = 1 from rfl,Int.mul_one,paired]
  omega

private def opposite (p : Vec) : Vec := (-p.1,-p.2.1,-p.2.2)

def neg (x : Word) := program (opposite (pos x))

private theorem oppositeLeft (p : Vec) (v : Signal) (i : I) :
    left (opposite p) v i = -left p v i := by
  rcases four i with rfl|rfl|rfl|rfl <;>
    simp +decide [left,opposite,components,Int.neg_mul] <;> omega

theorem negate (x : Word) (v : Signal) (i : I) :
    D (neg x) v i = -D x v i := by
  rw [D,neg,realize,oppositeLeft]
  rfl

private theorem skew (p t : Vec) : cross t p = opposite (cross p t) := by
  simp [cross,opposite,Int.mul_comm,Int.neg_sub]

private theorem raw (x y : Word) (v : Signal) (i : I) :
    D x (D y v) i - D y (D x v) i =
    left (cross (pos x) (pos y)) v i + left (cross (pos x) (pos y)) v i := by
  have eq : dot (pos y) (pos x) = dot (pos x) (pos y) := by simp [dot,Int.mul_comm]
  unfold D
  rw [mulLeft,mulLeft,eq,skew (pos x) (pos y),oppositeLeft]
  omega

theorem commutator (x y : Word) (v : Signal) (i : I) :
    D (T x y ++ T x y) v i = D x (D y v) i - D y (D x v) i := by
  rw [addWord,raw,D,output]

/-! Recover the commutator from one common input. The program uses
the observed outputs of the two compositions and the shift alphabet.
It does not call the turn program. -/

def comm (x y : Word) (v : Signal) : Signal :=
  fun i => D x (D y v) i - D y (D x v) i

def sample (f : Signal → Signal) : Vec := (f unit 1,f unit 2,f unit 3)

theorem sample_word (x : Word) : sample (D x) = pos x := by
  obtain ⟨_,a,b,c⟩ := probe x
  rw [sample,a,b,c]

theorem faithful (x y : Word) :
    D x = D y ↔ ∀ z, q (x ++ z) = q (y ++ z) := by
  constructor
  · intro eq z
    have same : pos x = pos y := by rw [← sample_word,eq,sample_word]
    rw [reading,reading,pos_append,pos_append,same]
  · intro eq
    have row := (valid.sameRows x y).mpr eq
    apply depends
    rw [← coordinates,← coordinates,measured,measured,row,row,row]

def bracket (x y : Word) := program (sample (comm x y))

theorem sample_comm (x y : Word) :
    sample (comm x y) = plus (cross (pos x) (pos y)) (cross (pos x) (pos y)) := by
  simp +decide [sample,comm,raw,left,unit,components,plus]

/-- A single test determines an executable program that realizes the
commutator on *every* input. -/
theorem closed (x y : Word) (v : Signal) (i : I) :
    D (bracket x y) v i = D x (D y v) i - D y (D x v) i := by
  let p := cross (pos x) (pos y)
  have same : pos (bracket x y) = pos (program p ++ program p) := by
    rw [bracket,realize,sample_comm,pos_append,realize]
  rw [depends _ _ same,addWord,raw,D,realize]

def half (p : Vec) : Vec := (p.1/2,p.2.1/2,p.2.2/2)

def recover (x y : Word) := program (half (sample (comm x y)))

/-- Integrality is verified before interpreting the half commutator. -/
theorem even (x y : Word) (v : Signal) (i : I) :
    comm x y v i = 2 * D (recover x y) v i := by
  have cancel (p : Vec) : half (plus p p) = p := by
    simp [half,plus,← Int.two_mul]
  rw [recover,sample_comm,cancel,D,realize,comm,raw,Int.two_mul]

/-- The reconstruction recovers the same spelling, including the
empty program when the two axes are parallel. -/
theorem recover_eq_turn (x y : Word) : recover x y = T x y := by
  rw [recover,sample_comm,T,coordinates,coordinates]
  simp [plus,half,← Int.two_mul]

#print axioms addWord
#print axioms addSignal
#print axioms scale
#print axioms probe
#print axioms square
#print axioms response
#print axioms last
#print axioms depends
#print axioms product
#print axioms pair_response
#print axioms negate
#print axioms commutator
#print axioms sample_word
#print axioms faithful
#print axioms sample_comm
#print axioms closed
#print axioms even
#print axioms recover_eq_turn

end OperationalNetwork.OperatorModel
