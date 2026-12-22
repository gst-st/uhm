import ContactTransport
set_option autoImplicit false

/-! The response orbit of two involutions. The integer coordinates are
proof tools. There is no assumption of a clock, finite carrier or cyclic
layout of the material states. -/
namespace UHM.ContactTransport
variable {X : Type}

structure Mirror (X : Type) where
  A : X → X
  B : X → X
  left : ∀ x, A (A x) = x
  right : ∀ x, B (B x) = x

namespace Mirror
variable (p : Mirror X)

def step (x : X) := p.B (p.A x)
def back (x : X) := p.A (p.B x)

theorem fwd (x : X) : p.step (p.back x) = x := by simp only [step,back,p.left,p.right]
theorem rev (x : X) : p.back (p.step x) = x := by simp only [step,back,p.left,p.right]

def shift : Int → X → X
  | .ofNat n => Nat.repeat p.step n
  | .negSucc n => Nat.repeat p.back (n+1)

theorem zero (x : X) : p.shift 0 x = x := rfl

theorem up (i : Int) (x : X) : p.shift (i+1) x = p.step (p.shift i x) := by
  cases i with
  | ofNat n => rfl
  | negSucc n =>
    cases n <;> exact (p.fwd _).symm

theorem down (i : Int) (x : X) : p.shift (i-1) x = p.back (p.shift i x) := by
  have e := p.up (i-1) x
  rw [Int.sub_add_cancel] at e
  exact (p.rev _).symm.trans (congrArg p.back e.symm)

private theorem both (Q : Int → Prop) (start : Q 0)
    (plus : ∀ i, Q i → Q (i+1)) (minus : ∀ i, Q i → Q (i-1)) : ∀ i, Q i := by
  intro i
  cases i with
  | ofNat n =>
    induction n with
    | zero => exact start
    | succ n ih => exact plus _ ih
  | negSucc n =>
    induction n with
    | zero => exact minus 0 start
    | succ n ih => exact minus _ ih

theorem add (i j : Int) (x : X) : p.shift (i+j) x = p.shift i (p.shift j x) := by
  induction i using both with
  | start => rw [Int.zero_add,p.zero]
  | plus i ih => rw [show i+1+j=i+j+1 by omega,p.up,p.up,ih]
  | minus i ih => rw [show i-1+j=i+j-1 by omega,p.down,p.down,ih]

theorem reflect (i : Int) (x : X) : p.A (p.shift i x) = p.shift (-i) (p.A x) := by
  induction i using both with
  | start => rfl
  | plus i ih =>
    rw [p.up,show -(i+1) = -i-1 by omega,p.down,← ih]
    rfl
  | minus i ih =>
    rw [p.down,show -(i-1) = -i+1 by omega,p.up,← ih]
    simp only [back,step,p.left]

def row (i : Int) (x : X) := p.shift i (p.A x)

theorem seedA : p.row 0 = p.A := rfl
theorem seedB : p.row 1 = p.B := by
  funext x
  change p.B (p.A (p.A x)) = _
  rw [p.left]

theorem product (i j : Int) (x : X) : p.row i (p.row j x) = p.shift (i-j) x := by
  rw [row,row,p.reflect,p.left,← p.add,Int.sub_eq_add_neg]

theorem square (i : Int) (x : X) : p.row i (p.row i x) = x := by
  rw [p.product,Int.sub_self,p.zero]

theorem conjugate (i j : Int) (x : X) :
    p.row i (p.row j (p.row i x)) = p.row (2*i-j) x := by
  rw [p.product,row,row,← p.add,show i-j+i=2*i-j by omega]

def Period (i : Int) := ∀ x, p.shift i x = x

theorem coincidence (i j : Int) : p.row i = p.row j ↔ p.Period (i-j) := by
  constructor
  · intro e x
    rw [← p.product,e,p.square]
  · intro h
    funext x
    have e := h (p.row j x)
    rw [← p.product,p.square] at e
    exact e

theorem sub {i j : Int} (u : p.Period i) (v : p.Period j) : p.Period (i-j) := by
  intro x
  have e := p.add (i-j) j x
  rw [Int.sub_add_cancel,u x,v x] at e
  exact e.symm

theorem neg {i : Int} (u : p.Period i) : p.Period (-i) := by
  have z : p.Period 0 := p.zero
  simpa using p.sub z u

theorem scale {i : Int} (u : p.Period i) (k : Int) : p.Period (k*i) := by
  induction k using both with
  | start => rw [Int.zero_mul]; exact p.zero
  | plus k ih =>
    rw [Int.add_mul,Int.one_mul,show k*i+i=k*i- -i by omega]
    exact p.sub ih (p.neg u)
  | minus k ih =>
    rw [Int.sub_mul,Int.one_mul]
    exact p.sub ih u

theorem unique {i j : Int} (u : p.Period (2*i-1)) (v : p.Period (2*j-1)) :
    p.row i = p.row j := by
  have d : p.Period (2*(i-j)) := by
    rw [show 2*(i-j)=2*i-1-(2*j-1) by omega]
    exact p.sub u v
  have e := p.sub (p.scale d i) (p.scale u (i-j))
  rw [← Int.mul_assoc,Int.mul_comm i 2,Int.mul_comm (i-j) (2*i-1),Int.sub_mul,
    Int.one_mul,show 2*i*(i-j) - (2*i*(i-j) - (i-j)) = i-j by omega] at e
  exact (p.coincidence _ _).mpr e

theorem odd (i : Int) (u : p.Period (2*i-1)) :
    ∃ n : Nat, ∀ x, Nat.repeat p.step (2*n+1) x = x := by
  by_cases hi : 0 < i
  · refine ⟨(i-1).toNat,?_⟩
    rw [show 2*i-1 = ↑(2*(i-1).toNat+1 : Nat) by omega] at u
    exact u
  · have v := p.neg u
    rw [show -(2*i-1) = ↑(2*(-i).toNat+1 : Nat) by omega] at v
    exact ⟨(-i).toNat,v⟩

end Mirror
end UHM.ContactTransport
