import ActicaRenewalTape
set_option autoImplicit false

/-! Count the first traversal of a preloaded ring. The product assumption
is imposed once on the initial cells, never on a cell after contact. -/
namespace UHM.RenewalLaw
open PairRenewal RenewalTape

variable (P : Pool)

/-- Weighted enumeration of complete input tapes, with multiplicities.
The four factors are the initial table for one pair, in lexicographic order. -/
def tapes : Nat → (List Pair → Nat) → Nat
  | 0,f => f []
  | n+1,f =>
    P.a * tapes n (fun l => f ((false,false)::l)) +
    P.c * tapes n (fun l => f ((false,true)::l)) +
    P.c * tapes n (fun l => f ((true,false)::l)) +
    P.b * tapes n (fun l => f ((true,true)::l))

def read (n : Nat) (x : Bool) (f : Bool → Nat) :=
  tapes P n (fun l => f (pass x l).1)

def eval (s : Counts) (f : Bool → Nat) := s.1 * f false + s.2 * f true

private theorem expand (n : Nat) (x : Bool) (f : Bool → Nat) :
    read P (n+1) x f =
      P.a * read P n false f + P.c * read P n x f +
      P.c * read P n x f + P.b * read P n true f := by
  cases x <;> rfl

theorem push (n : Nat) (s : Counts) (f : Bool → Nat) :
    eval s (fun x => read P n x f) = eval (Nat.repeat (advance P) n s) f := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    conv => rhs; rw [Nat.add_comm,CorrelationAge.join]
    change _ = eval (Nat.repeat (advance P) n (advance P s)) f
    rw [← ih]
    simp only [eval,expand,advance,Nat.add_mul,Nat.mul_add]
    ac_rfl

theorem experiment (s : Counts) (n : Nat) (tail : List Pair) (f : Bool → Nat) :
    eval s (fun x => tapes P n (fun l => f (Nat.repeat tick n (x,l ++ tail)).1)) =
      eval (Nat.repeat (advance P) n s) f := by
  have fixed (k : Nat) (g h : List Pair → Nat)
      (agree : ∀ l : List Pair, l.length = k → g l = h l) :
      tapes P k g = tapes P k h := by
    induction k generalizing g h with
    | zero => exact agree [] rfl
    | succ k ih =>
      have part (u : Pair) : tapes P k (fun l => g (u::l)) = tapes P k (fun l => h (u::l)) :=
        ih _ _ (fun l hl => agree _ (by simp [hl]))
      rw [tapes,tapes,part,part,part,part]
  rw [← push]
  apply congrArg (eval s)
  funext x
  apply fixed
  intro l length
  rw [← length,sweep]

def total (s : Counts) := s.1 + s.2

theorem normalization (s : Counts) (n : Nat) :
    total (Nat.repeat (advance P) n s) = total s * P.total ^ n := by
  induction n with
  | zero => simp [Nat.repeat]
  | succ n ih =>
    have step (t : Counts) : total (advance P t) = total t * P.total := by
      simp only [total,advance,Pool.total,Nat.mul_add,Nat.add_mul]
      ac_rfl
    change total (advance P _) = _
    rw [step,ih,Nat.pow_succ,Nat.mul_assoc]

/-- Exact finite-size relaxation. Dividing by the total count and a+b
gives the residual factor (2c / (a+2c+b))^n whenever both are positive. -/
theorem residual (s : Counts) (n : Nat) :
    let y := Nat.repeat (advance P) n s
    y.2 * P.a + (P.c+P.c)^n * (s.1 * P.b) =
    y.1 * P.b + (P.c+P.c)^n * (s.2 * P.a) := by
  induction n with
  | zero => simp [Nat.repeat,Nat.add_comm]
  | succ n ih =>
    let x := Nat.repeat (advance P) n s
    let q := P.c+P.c
    have h := congrArg (fun z => total x * P.a * P.b + q*z) ih
    change (advance P x).2 * P.a + q^(n+1) * _ = (advance P x).1 * P.b + q^(n+1) * _
    rw [Nat.pow_succ]
    change total x * P.a * P.b + q * (x.2 * P.a + q^n * (s.1 * P.b)) =
      total x * P.a * P.b + q * (x.1 * P.b + q^n * (s.2 * P.a)) at h
    simp only [advance,total,q,Nat.add_mul,Nat.mul_add] at h ⊢
    exact Eq.trans (by ac_rfl) (h.trans (by ac_rfl))

/-- The recurrent contact cannot continually exploit fresh-pair
statistics on one finite tape. Even a single pair suffices to expose
the difference between a second independent draw and reuse. -/
theorem reuse (x : Bool) (h : Pair) : tick (tick (x,[h])) = (x,[h]) := by
  change ((gate (gate (x,h))).1,[(gate (gate (x,h))).2]) = _
  rw [PairRenewal.undo]

end UHM.RenewalLaw
