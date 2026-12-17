import OperatorModel
import EchoSource
set_option autoImplicit false

/-!
Realize the double-pass tests and the reversible wiring protocol on
four integer channels. A device is an integer feedthrough and a command
word. The link operation samples two ordered compositions at the unit
input and uses signed repetitions of the original words. Neither the
target response nor the target turn is consulted by this construction.
-/
namespace OperationalNetwork.EchoWitness
open TurnModel OperatorModel EchoSource

def bench : Bench D where
  port := 0
  word := addWord
  add := addSignal
  copy x v i := by rw [square,square]
  ceiling := by
    refine ⟨0,fun x => ?_⟩
    have nonneg (a : Int) : 0 ≤ a*a := by
      simpa [Int.pow_succ] using Int.sq_nonneg a
    rw [square,TurnModel.reading,ones,Int.mul_one]
    exact Int.neg_nonpos_of_nonneg (Int.add_nonneg (nonneg _)
      (Int.add_nonneg (nonneg _) (nonneg _)))

theorem reading : bench.q = TurnModel.q := by
  funext x
  rw [Bench.q,square,ones,Int.mul_one,Int.neg_neg]

abbrev R := Int × Word

def run (a : R) (v : Signal) (i : I) := a.1 * v i + D a.2 v i

def back (a : R) : R := (a.1,neg a.2)

def input (x : Word) : R := (0,x)

def emit (a : R) := a.2 ++ a.2

def repeats (n : Int) (x : Word) :=
  if 0 ≤ n then WordResponse.copiesOf x n.toNat
  else neg (WordResponse.copiesOf x (-n).toNat)

private theorem copies (x : Word) (n : Nat) (v : Signal) (i : I) :
    D (WordResponse.copiesOf x n) v i = (n : Int) * D x v i := by
  induction n with
  | zero =>
    have drop := addWord [] [] v i
    rw [List.nil_append] at drop
    rw [WordResponse.copiesOf,Int.natCast_zero,Int.zero_mul]
    omega
  | succ n ih =>
    rw [WordResponse.copiesOf,addWord,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]

theorem repeat_action (n : Int) (x : Word) (v : Signal) (i : I) :
    D (repeats n x) v i = n * D x v i := by
  rw [repeats]
  split
  · rename_i pos
    rw [copies,Int.toNat_of_nonneg pos]
  · rw [negate,copies,Int.toNat_of_nonneg (by omega),Int.neg_mul,Int.neg_neg]

/-- Quaternion multiplication computed using the circuit outputs. -/
def link (a b : R) : R :=
  (a.1*b.1 + D a.2 (D b.2 unit) 0,
   repeats a.1 b.2 ++ repeats b.1 a.2 ++ recover a.2 b.2)

/-- The unit output gives the scalar part because commutators have
zero scalar channel there. Double-pass polarization extends this
reading to arbitrary inputs. Neither order is assumed commutative. -/
theorem split (x y : Word) (v : Signal) (i : I) :
    D x (D y v) i = D (recover x y) v i + D x (D y unit) 0 * v i ∧
    D y (D x v) i = -D (recover x y) v i + D x (D y unit) 0 * v i := by
  have odd := even x y unit 0
  rw [comm,(probe _).1] at odd
  have pulse := bench.polar x y unit 0
  rw [show unit 0 = 1 from rfl,Int.mul_one] at pulse
  have gain : -WordResponse.effect bench.q x y = 2 * D x (D y unit) 0 := by omega
  have sum := bench.polar x y v i
  rw [gain,Int.mul_assoc] at sum
  have diff := even x y v i
  rw [comm] at diff
  constructor <;> omega

theorem vector (a b : R) (v : Signal) (i : I) :
    D (link a b).2 v i = a.1*D b.2 v i + b.1*D a.2 v i + D (recover a.2 b.2) v i := by
  simp only [link,addWord,repeat_action]

theorem wire (a b : R) (v : Signal) : run (link a b) v = run a (run b v) := by
  funext i
  rw [run,vector]
  simp only [link]
  change _ = a.1 * (b.1*v i + D b.2 v i) + D a.2 (fun j => b.1*v j + D b.2 v j) i
  rw [addSignal,scale,(split a.2 b.2 v i).1,Int.add_mul,Int.mul_assoc,Int.mul_add]
  omega

theorem backwards (a : R) (v : Signal) (i : I) :
    run (back a) v i = a.1 * v i - D a.2 v i := by
  simp only [run,back,negate,Int.sub_eq_add_neg]

theorem reverse (a b : R) (v : Signal) :
    run (back (link a b)) v = run (back b) (run (back a) v) := by
  have form : run (back a) v = fun j => a.1*v j + (-1)*D a.2 v j := by
    funext j
    rw [backwards]
    omega
  funext i
  rw [backwards,vector,backwards,form,addSignal,scale,scale,(split a.2 b.2 v i).2]
  simp only [link]
  rw [Int.add_mul,Int.mul_comm a.1 b.1,Int.mul_assoc,Int.mul_add,Int.neg_one_mul,
    Int.mul_neg,Int.neg_one_mul]
  omega

def wiring : Wiring D R where
  run := run
  link := link
  back := back
  input := input
  emit := emit
  wire := wire
  reverse := reverse
  twice a v := by
    funext i
    simp only [run,back,negate,Int.neg_neg]
  forward x v := by
    funext i
    simp [run,input]
  odd x v i := by
    rw [backwards]
    simp [input]
  replay a v i := by
    rw [backwards,run,emit,addWord]
    omega

/-- Emitting the odd part doubles the recovered program. This is
literal equality of command words. -/
theorem turn (x y : Word) : wiring.turn x y = T x y ++ T x y := by
  change emit (link (input x) (input y)) = _
  have none (w : Word) : repeats 0 w = [] := rfl
  simp only [emit,link,input,none,List.nil_append,recover_eq_turn]

theorem replay (x y : Word) (v : Signal) (i : I) :
    D (wiring.turn x y) v i = D x (D y v) i - D y (D x v) i :=
  wiring.comm bench x y v i

theorem compatible : ∃ (B : Bench D) (W : Wiring D R),
    B.q = TurnModel.q ∧ ∀ x y, W.turn x y = T x y ++ T x y :=
  ⟨bench,wiring,reading,turn⟩

#print axioms reading
#print axioms repeat_action
#print axioms split
#print axioms vector
#print axioms wire
#print axioms reverse
#print axioms turn
#print axioms replay
#print axioms compatible

end OperationalNetwork.EchoWitness
