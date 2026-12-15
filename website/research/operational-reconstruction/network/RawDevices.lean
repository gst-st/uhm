import EchoTurn
set_option autoImplicit false

/-! The generators of a program are oriented trials of raw devices.
The reverse order is carried by the wiring and can be compared with the
forward order. A signed circuit is compiled into actual trials. -/
namespace OperationalNetwork.EchoSource
variable {A I : Type}

structure Menu (A I : Type) where
  run : A → (I → Int) → I → Int
  back : A → A
  link : A → A → A
  twice : ∀ a, back (back a) = a
  reverse : ∀ a b, back (link a b) = link (back b) (back a)
  wire : ∀ a b v, run (link a b) v = run a (run b v)
  add : ∀ a (v w : I → Int) i, run a (fun j => v j + w j) i = run a v i + run a w i

namespace Menu
variable (M : Menu A I)

def drive : Drive A I
  | [],_ => fun _ => 0
  | a::w,v => fun i => M.run a v i - M.run (M.back a) v i + drive w v i

theorem append (x y : List A) (v : I → Int) (i : I) :
    M.drive (x ++ y) v i = M.drive x v i + M.drive y v i := by
  induction x with
  | nil => exact (Int.zero_add _).symm
  | cons a x ih => simp only [List.cons_append,drive,ih,Int.add_assoc]

theorem linear (x : List A) (v w : I → Int) (i : I) :
    M.drive x (fun j => v j + w j) i = M.drive x v i + M.drive x w i := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    simp only [drive,M.add,ih]
    omega

/-- Syntax of finite differences, with no primitive product of differences. -/
inductive Circuit (A : Type) where
  | zero
  | atom (a : A)
  | diff (a b : Circuit A)

open Circuit

def eval : Circuit A → (I → Int) → I → Int
  | zero,_ => fun _ => 0
  | atom a,v => M.run a v
  | diff a b,v => fun i => eval a v i - eval b v i

def rev : Circuit A → Circuit A
  | zero => zero
  | atom a => atom (M.back a)
  | diff a b => diff (rev a) (rev b)

def first (a : A) : Circuit A → Circuit A
  | zero => zero
  | atom b => atom (M.link a b)
  | diff b c => diff (first a b) (first a c)

def series : Circuit A → Circuit A → Circuit A
  | zero,_ => zero
  | atom a,b => M.first a b
  | diff a b,c => diff (series a c) (series b c)

def input : List A → Circuit A
  | [] => zero
  | a::w => diff (atom a) (diff (atom (M.back a)) (input w))

def output : Circuit A → List A
  | zero => []
  | atom a => [a]
  | diff a b => output a ++ (output b).map M.back

theorem roll (a : Circuit A) : M.rev (M.rev a) = a := by
  induction a with
  | zero => rfl
  | atom a => rw [rev,rev,M.twice]
  | diff a b i j => rw [rev,rev,i,j]

private theorem nilSignal (a : A) : M.run a (fun _ => 0) = fun _ => 0 := by
  funext j
  have e := M.add a (fun _ => 0) (fun _ => 0) j
  simp only [Int.add_zero] at e
  omega

private theorem subtract (a : A) (u v : I → Int) (i : I) :
    M.run a (fun j => u j - v j) i = M.run a u i - M.run a v i := by
  have e := M.add a (fun j => u j - v j) v i
  rw [show (fun j => u j - v j + v j) = u from funext fun j => Int.sub_add_cancel _ _] at e
  omega

theorem lead (a : A) (b : Circuit A) (v : I → Int) :
    M.eval (M.first a b) v = M.run a (M.eval b v) := by
  induction b with
  | zero => exact (M.nilSignal _).symm
  | atom b => exact M.wire a b v
  | diff b c i j =>
    rw [first,eval,i,j,eval]
    exact funext fun k => (M.subtract _ _ _ k).symm

theorem leadBack (a : A) (b : Circuit A) (v : I → Int) :
    M.eval (M.rev (M.first a b)) v = M.eval (M.rev b) (M.run (M.back a) v) := by
  induction b with
  | zero => rfl
  | atom b => rw [first,rev,M.reverse,eval,M.wire,rev,eval]
  | diff b c i j => rw [first,rev,eval,i,j,rev,eval]

theorem compose (a b : Circuit A) (v : I → Int) :
    M.eval (M.series a b) v = M.eval a (M.eval b v) := by
  induction a with
  | zero => rfl
  | atom a => exact M.lead a b v
  | diff a c i j => rw [series,eval,i,j,eval]

theorem evalSub (b : Circuit A) (u v : I → Int) (i : I) :
    M.eval b (fun j => u j - v j) i = M.eval b u i - M.eval b v i := by
  induction b with
  | zero => rfl
  | atom a => exact M.subtract a u v i
  | diff b c h k =>
    simp only [eval,h,k]
    omega

theorem composeBack (a b : Circuit A) (v : I → Int) :
    M.eval (M.rev (M.series a b)) v = M.eval (M.rev b) (M.eval (M.rev a) v) := by
  induction a with
  | zero =>
    have e (i : I) := M.evalSub (M.rev b) v v i
    funext i
    simp only [Int.sub_self] at e
    exact (e i).symm
  | atom a => exact M.leadBack a b v
  | diff a c i j =>
    rw [series,rev,eval,i,j,rev,eval]
    exact funext fun k => (M.evalSub _ _ _ k).symm

theorem represent (x : List A) (v : I → Int) : M.eval (M.input x) v = M.drive x v := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    funext i
    simp only [input,eval,drive,ih]
    omega

theorem invert (x : List A) (v : I → Int) (i : I) :
    M.eval (M.rev (M.input x)) v i = -M.drive x v i := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    simp only [input,rev,eval,M.twice,drive,ih]
    omega

theorem flipped (x : List A) (v : I → Int) (i : I) :
    M.drive (x.map M.back) v i = -M.drive x v i := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    simp only [List.map_cons,drive,M.twice,ih]
    omega

theorem compiled (a : Circuit A) (v : I → Int) (i : I) :
    M.drive (M.output a) v i = M.eval a v i - M.eval (M.rev a) v i := by
  induction a with
  | zero => rfl
  | atom a => simp only [output,drive,eval,rev,Int.add_zero]
  | diff a b h k =>
    simp only [output,M.append,M.flipped,h,k,rev,eval]
    omega

def wiring : Wiring M.drive (Circuit A) where
  run := M.eval
  link := M.series
  back := M.rev
  input := M.input
  emit := M.output
  wire := M.compose
  reverse := M.composeBack
  twice a _ := by rw [M.roll]
  forward := M.represent
  odd := M.invert
  replay := M.compiled

#print axioms compiled
#print axioms composeBack
end Menu
end OperationalNetwork.EchoSource
