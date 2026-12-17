import TripleRadix
import TripleBlindRing

/-! Soundness of a radix certificate for homogeneous positive expressions.
No expansion or coefficient collection is trusted. The semantic expansion is
a list with multiplicity; the executable checker evaluates the original
circuit at two inputs. -/
set_option autoImplicit false
namespace UHM.Triples.Poly
open Lean.Grind Semiring
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast Semiring.npow

inductive Axis where | a | b | c | d | e | f | g
open Axis
abbrev Vec (R : Type) := Axis → R

def vec {R : Type} (x y z w u v t : R) : Vec R
  | a => x | b => y | c => z | d => w | e => u | f => v | g => t

abbrev M := Vec Nat
def index (k m : M) : Nat :=
  k a*m a+k b*m b+k c*m c+k d*m d+k e*m e+k f*m f+k g*m g

def degree (m : M) : Nat := m a+m b+m c+m d+m e+m f+m g
def plus (m n : M) : M := fun i => m i + n i
def basis : Axis → M
  | a => vec 1 0 0 0 0 0 0 | b => vec 0 1 0 0 0 0 0
  | c => vec 0 0 1 0 0 0 0 | d => vec 0 0 0 1 0 0 0
  | e => vec 0 0 0 0 1 0 0 | f => vec 0 0 0 0 0 1 0
  | g => vec 0 0 0 0 0 0 1

inductive P where
  | scalar (n : Nat)
  | var (i : Axis)
  | sum (p q : P)
  | prod (p q : P)

instance : Add P := ⟨P.sum⟩
instance : Mul P := ⟨P.prod⟩
instance (n : Nat) : OfNat P n := ⟨P.scalar n⟩

def P.expand : P → List M
  | .scalar n => List.replicate n (fun _ => 0)
  | .var i => [basis i]
  | .sum p q => p.expand ++ q.expand
  | .prod p q => p.expand.flatMap fun m => q.expand.map (plus m)

def P.grade : P → Nat
  | .scalar _ => 0
  | .var _ => 1
  | .sum p _ => p.grade
  | .prod p q => p.grade + q.grade

def P.hom : P → Bool
  | .scalar _ | .var _ => true
  | .sum p q => p.hom && q.hom && p.grade == q.grade
  | .prod p q => p.hom && q.hom

theorem homogeneous (p : P) (h : p.hom = true) (m : M) (hm : m ∈ p.expand) :
    degree m = p.grade := by
  induction p generalizing m with
  | scalar n =>
    rw [P.expand,List.mem_replicate] at hm
    rw [hm.2]; rfl
  | var i =>
    simp only [P.expand,List.mem_singleton] at hm
    subst m; cases i <;> rfl
  | sum p q hp hq =>
    simp only [P.hom,Bool.and_eq_true,beq_iff_eq] at h
    rw [P.expand,List.mem_append] at hm
    rcases hm with l|r
    · exact hp h.1.1 m l
    · exact (hq h.1.2 m r).trans h.2.symm
  | prod p q hp hq =>
    simp only [P.hom,Bool.and_eq_true] at h
    rw [P.expand,List.mem_flatMap] at hm
    obtain ⟨x,hx,hy⟩ := hm
    obtain ⟨y,hy0,rfl⟩ := List.mem_map.mp hy
    rw [P.grade,← hp h.1 _ hx, ← hq h.2 _ hy0]
    unfold degree plus; omega

variable {R : Type} [CommSemiring R]

def P.eval (v : Vec R) : P → R
  | .scalar n => (n : R)
  | .var i => v i
  | .sum p q => p.eval v + q.eval v
  | .prod p q => p.eval v * q.eval v

def mon (v : Vec R) (m : M) :=
  v a ^ m a * v b ^ m b * v c ^ m c * v d ^ m d * v e ^ m e * v f ^ m f * v g ^ m g

def accum (f : M → R) : List M → R
  | [] => 0
  | x::xs => f x + accum f xs

theorem join (v : Vec R) (x y : M) :
    mon v (plus x y) = mon v x * mon v y := by
  simp only [mon, plus, Semiring.pow_add]
  letI : Std.Associative ((· * ·) : R → R → R) := ⟨Semiring.mul_assoc⟩
  letI : Std.Commutative ((· * ·) : R → R → R) := ⟨CommSemiring.mul_comm⟩
  ac_rfl

private theorem append (f : M → R) (xs ys : List M) :
    accum f (xs ++ ys) = accum f xs + accum f ys := by
  induction xs with
  | nil => exact (AddCommMonoid.zero_add _).symm
  | cons x xs ih => rw [List.cons_append,accum,ih,accum,add_assoc]

private theorem times (v : Vec R) (x : M) (ys : List M) :
    accum (mon v) (ys.map (plus x)) = mon v x * accum (mon v) ys := by
  induction ys with
  | nil => exact (mul_zero _).symm
  | cons y ys ih => rw [List.map_cons,accum,join,ih,accum,left_distrib]

private theorem distribute (v : Vec R) (xs ys : List M) :
    accum (mon v) (xs.flatMap fun x => ys.map (plus x)) =
      accum (mon v) xs * accum (mon v) ys := by
  induction xs with
  | nil => exact (zero_mul _).symm
  | cons x xs ih => rw [List.flatMap_cons,append,times,ih,accum,right_distrib]

theorem eval_expand (v : Vec R) (p : P) :
    p.eval v = accum (mon v) p.expand := by
  induction p with
  | scalar n =>
    simp only [P.eval,P.expand]
    induction n with
    | zero => exact Semiring.natCast_zero
    | succ n ih =>
      rw [List.replicate_succ,accum,Semiring.natCast_succ,ih,add_comm]
      simp only [mon, Semiring.pow_zero, one_mul]
  | var i =>
    cases i <;> simp only [P.eval,P.expand,accum,basis,mon,vec,Semiring.pow_zero,
      Semiring.pow_one,one_mul,mul_one,add_zero]
  | sum p q ih jh => rw [P.eval,ih,jh,P.expand,append]
  | prod p q ih jh => rw [P.eval,ih,jh,P.expand,distribute]

def encode (k : M) : Vec Nat := fun i => Radix.B ^ k i
theorem packed (k : M) (p : P) :
    p.eval (encode k) = Radix.pack (p.expand.map (index k)) := by
  rw [eval_expand]
  induction p.expand with
  | nil => rfl
  | cons m xs ih =>
    rw [accum,List.map_cons,Radix.pack,ih]
    simp only [mon,index,encode,Nat.pow_add,Nat.pow_mul]

theorem count (p : P) : p.eval (fun _ => (1 : Nat)) = p.expand.length := by
  rw [eval_expand]
  induction p.expand with
  | nil => rfl
  | cons m xs ih =>
    rw [accum,ih,List.length_cons]
    simp only [mon,Nat.one_pow,Nat.one_mul,Nat.add_comm]

end UHM.Triples.Poly
