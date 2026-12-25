import ActicaAutonomySelection
import ActicaAutonomyStock
set_option autoImplicit false

/-! A mixed population supplied per parent. Alternation is internal
to the example source. The material for each offer is still external. -/
namespace UHM.AutonomySource
open AutonomyBirth AutonomyLine FreeLaw

variable {E : Type} (birth : E → Nat → Option Nat)
def number (x : Nat) (ps : List Nat) := ps.countP (· == x)

private theorem offspring (law : Heritable birth) (a : E) (x : Nat) (ps : List Nat) :
    number x (ps.filterMap (birth a)) =
      if (birth a x).isSome then number x ps else 0 := by
  unfold number
  induction ps with
  | nil => cases birth a x <;> rfl
  | cons p ps ih =>
    rw [List.countP_cons,List.filterMap_cons]
    cases h : birth a p with
    | none =>
      by_cases eq : p = x
      · subst p
        rw [h] at ih ⊢
        exact ih
      rw [ih,show (p == x) = false from beq_eq_false_iff_ne.mpr eq]
      cases birth a x <;> rfl
    | some y =>
      have same := law a p y h
      subst y
      change List.countP _ (p::ps.filterMap (birth a)) = _
      rw [List.countP_cons,ih]
      by_cases eq : p = x
      · subst p
        rw [h]
        rfl
      rw [show (p == x) = false from beq_eq_false_iff_ne.mpr eq]
      cases birth a x <;> rfl

theorem mixed (law : Heritable birth) (x : Nat) (ps : List Nat) (es : List E) :
    number x (run birth ps es).living = number x ps * 2 ^ hits birth x es := by
  induction es generalizing ps with
  | nil => exact (Nat.mul_one _).symm
  | cons a es ih =>
    change number x (run birth (ps ++ ps.filterMap (birth a)) es).living = _
    rw [ih,show number x (ps ++ ps.filterMap (birth a)) = number x ps +
        number x (ps.filterMap (birth a)) from List.countP_append,offspring birth law]
    unfold hits
    rw [List.countP_cons]
    cases birth a x with
    | none => rfl
    | some y =>
      change (_+_)*_ = _*2^(_+1)
      rw [Nat.pow_succ,← Nat.mul_assoc,Nat.mul_two,Nat.add_mul]
      rfl

/-- The next offer is held by a two-state switch. There is no test of
the parent type here. Both stock plans have the same positive cost. -/
def quick (k h : Nat) : Lot AutonomyStock.G (k+2) :=
  ⟨Nat.succ_ne_zero _,AutonomyStock.fast k,AutonomyStock.fastPaid k,h⟩
def single (k h : Nat) : Lot AutonomyStock.G (k+2) :=
  ⟨Nat.succ_ne_zero _,AutonomyStock.slow k,AutonomyStock.slowPaid k,h⟩

def step (a b : E) (u v : Bool × List Nat) :=
  let e := if u.1 then b else a
  (!u.1, v.2 ++ v.2.filterMap (birth e))

def turns (a b : E) (ps : List Nat) : Nat → Nat × Option (Bool × List Nat)
  | 0 => embed (false,ps)
  | n+1 => let z := turns a b ps n
           (lift (step birth a b)).act z z

def sequence (a b : E) : Nat → List E
  | 0 => []
  | n+1 => a :: b :: sequence a b n

theorem execution (a b : E) : Joint (lift (step birth a b)) ∧
    ∀ n ps, turns birth a b ps (2*n) =
      embed (false,(run birth ps (sequence a b n)).living) := by
  refine ⟨liftJoint _,?_⟩
  have shift (n) (ps) : turns birth a b ps (n+2) =
      turns birth a b (run birth ps [a,b]).living n := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change turns birth a b ps (n+2+1) = _
      exact congrArg (fun z => (lift (step birth a b)).act z z) ih
  intro n
  induction n with
  | zero => exact fun _ => rfl
  | succ n ih =>
    intro ps
    rw [Nat.mul_succ,shift,ih]
    rfl

theorem repeatCount (law : Heritable birth) (a b : E) (x : Nat) (ps : List Nat) (n : Nat) :
    turns birth a b ps (2*n) =
      embed (false,(run birth ps (sequence a b n)).living) ∧
    number x (run birth ps (sequence a b n)).living = number x ps * count birth x [a,b]^n := by
  refine ⟨(execution birth a b).2 n ps,?_⟩
  rw [mixed birth law,growth law]
  have h : hits birth x (sequence a b n) = hits birth x [a,b]*n := by
    induction n with
    | zero => rfl
    | succ m ih =>
      change hits birth x ([a,b] ++ sequence a b m) = _
      unfold hits at ih ⊢
      rw [List.countP_append,ih,Nat.mul_succ,Nat.add_comm]
  rw [h,Nat.pow_mul]

end UHM.AutonomySource
