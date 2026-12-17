import BellPlane
set_option autoImplicit false

/-! A sequence of exact, no-signalling integer tables. Its squared
CHSH values approach 8 from below at a certified rate. No floats,
continuum axioms, real square roots or quantum postulates. -/
namespace OperationalNetwork.Bell.Plane
open WordResponse

structure Triangle where
  u : Int
  v : Int
  t : Int
  base : 0 ≤ v
  gap : u = v+1
  pos : 0 < t
  law : u*u + v*v = t*t

namespace Triangle
private theorem stepLaw (u v t : Int) (h : u*u+v*v=t*t) :
    (u+(u+v)+2*t)*(u+(u+v)+2*t) + (v+(u+v)+2*t)*(v+(u+v)+2*t) =
    (2*(u+v)+3*t)*(2*(u+v)+3*t) := by
  simp only [Int.mul_add,Int.add_mul,Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

def next (x : Triangle) : Triangle :=
  let s := x.u+x.v
  have := x.base
  have := x.gap
  have := x.pos
  ⟨x.u+s+2*x.t,x.v+s+2*x.t,2*s+3*x.t,by unfold s;omega,by omega,by unfold s;omega,
    stepLaw _ _ _ x.law⟩

def series : Nat → Triangle
  | 0 => ⟨1,0,1,by decide,rfl,by decide,rfl⟩
  | n+1 => (series n).next

theorem growth (n : Nat) : 4*(n : Int) < (series n).t := by
  induction n with
  | zero => decide
  | succ n ih =>
    have := (series n).gap
    have := (series n).base
    simp only [series,next,Int.natCast_succ]
    omega

variable (x : Triangle)
def a : Bool → V
  | false => (x.t,0)
  | true => (0,x.t)
def b : Bool → V
  | false => (x.u,x.v)
  | true => (x.u,-x.v)

def table := grid x.a x.b
def D := 8*(x.t*x.t)

theorem admissible : Fair x.table x.D ∧ NoSignal x.table ∧
    ∀ p, Check reading p (fun i => [x.a i]) (fun j => [x.b j]) x.table := by
  have left (i) : energy (x.a i) = x.t*x.t := by cases i <;> simp [a,energy]
  have right (i) : energy (x.b i) = x.t*x.t := by
    cases i <;> simp only [b,energy,Int.neg_mul_neg] <;> exact x.law
  obtain ⟨f,g,k⟩ := valid (Int.mul_pos x.pos x.pos) left right
  exact ⟨f,g,fun _ => (checked experiment.toPairLaw).mpr k⟩

theorem value : score x.table = 16*x.t*(x.u+x.v) := by
  simp only [score,table,grid,(totals ..).2.2.2,a,b,dot,Int.zero_mul,Int.add_zero,Int.zero_add,
    Int.mul_neg,Int.mul_add]
  generalize x.t = t
  generalize x.u = u
  generalize x.v = v
  simp only [Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

private theorem delta (u v t : Int) (g : u=v+1) (l : u*u+v*v=t*t) :
    8*(8*(t*t))*(8*(t*t)) - 16*t*(u+v)*(16*t*(u+v)) = 256*(t*t) := by
  have e : 2*(t*t)-(u+v)*(u+v) = 1 := by
    rw [← l,g]
    simp only [Int.add_mul,Int.mul_add,Int.one_mul,Int.mul_one]
    omega
  have m := congrArg (fun i => t*t*i) e
  simp only [Int.mul_sub,Int.mul_add,Int.add_mul,Int.mul_one,Int.mul_assoc,Int.mul_comm,
    Int.mul_left_comm] at m ⊢
  simp only [← Int.mul_assoc] at m ⊢
  omega

theorem deficit : 8*x.D*x.D - score x.table * score x.table = 256*(x.t*x.t) := by
  rw [x.value]
  exact delta _ _ _ x.gap x.law

theorem sharp (n : Nat) :
    let z := series n
    (n : Int) * (8*z.D*z.D - score z.table * score z.table) < z.D*z.D := by
  intro z
  rw [z.deficit]
  have h : 4*(n : Int) < z.t := growth n
  have k := Int.mul_le_mul_of_nonneg_left (show 1 ≤ z.t from z.pos) (Int.le_of_lt z.pos)
  rw [Int.mul_one] at k
  have p := Int.mul_lt_mul_of_pos_right (Int.lt_of_lt_of_le h k) (Int.mul_pos z.pos z.pos)
  unfold D
  generalize z.t = t at *
  simp only [Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] at p ⊢
  simp only [← Int.mul_assoc] at p ⊢
  omega

end Triangle
#print axioms Triangle.admissible
#print axioms Triangle.value
#print axioms Triangle.deficit
#print axioms Triangle.sharp
end OperationalNetwork.Bell.Plane
