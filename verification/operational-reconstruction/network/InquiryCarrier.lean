import InquiryCollision
import InquiryReserve
set_option autoImplicit false

/-! From scatterings to reusable oriented pairs. Every schedule is
fixed before the unknown input is supplied. An exchange of the last
two positions is passive routing, not an additional nonlinear gate. -/
namespace OperationalNetwork.Inquiry.Carrier
open Collision

inductive Step where | pulse | reversePair
  deriving DecidableEq, Repr

def one (g : Raw → Raw) : Step → Raw → Raw
  | .pulse, r => g r
  | .reversePair, (x,y,z) => (x,z,y)

def play (g : Raw → Raw) (ss : List Step) (r : Raw) := ss.foldl (fun t s => one g s t) r

def load (x y : Bool) : Raw := (x,y,!y)
def returnPath : List Step := List.replicate 5 .pulse
def route (flag : Bool) : List Step := if flag then [.reversePair] else []

variable (f : Law)

theorem cancel (r : Raw) : play (run f) returnPath (run f r) = r :=
  restore f r

theorem keeps (ss : List Step) : Function.Injective (play (run f) ss) := by
  induction ss with
  | nil => exact fun _ _ eq => eq
  | cons s ss ih =>
    intro a b h
    have e : one (run f) s a = one (run f) s b := ih h
    cases s with
    | pulse =>
      have k := congrArg (play (run f) returnPath) e
      exact (cancel f a).symm.trans (k.trans (cancel f b))
    | reversePair =>
      exact congrArg (one (run f) .reversePair) e

/-- Physical preparation by routing, then (only for a nonconstant
relation) a fixed return path. Neither operation reads the input. -/
def prepare (h : Bool → Bool) :=
  route (h false) ++ if h false = h true then [] else returnPath

theorem clean (ok : Copies f) (h : Bool → Bool) (x : Bool) :
    play (run f) (prepare h) (load x (h x)) = load x false := by
  have e : play (run f) returnPath (load x x) = load x false := by
    have u : run f (load x false) = load x x := ok x
    rw [← u,cancel]
  unfold prepare
  cases x <;> cases hx : h false <;> cases hy : h true <;>
    first | rfl | exact e

/-- Same auxiliary state must be returned. Unknown independent old
data cannot be disposed of by a permutation. A partial preparation
table is permitted, including rows that are never encountered. -/
theorem blank (ok : Copies f) (support : Bool → Bool → Bool) :
    (∃ ss, ∀ x y, support x y = true → play (run f) ss (load x y) = load x false) ↔
    ∀ x y z, support x y = true → support x z = true → y = z := by
  constructor
  · rintro ⟨ss,e⟩ x y z u v
    have eq := keeps f ss ((e x y u).trans (e x z v).symm)
    exact congrArg (fun r : Raw => r.2.1) eq
  intro unique
  let h := fun x => support x true
  refine ⟨prepare h,fun x y hy => ?_⟩
  have e : y = h x := by
    cases k : support x true
    · cases y with
      | false => exact k.symm
      | true => rw [k] at hy; contradiction
    · exact (unique x y true hy k).trans k.symm
  rw [e,clean f ok]

abbrev Cell := Bool × Bool
abbrev Block := List Cell

def rail (xs : List Bool) : Block := xs.map fun x => (x,!x)
def stock (n : Nat) : Block := List.replicate n (false,true)

/-- One raw three-port interaction at each address. No partial
word is emitted if the two address ranges disagree. -/
def scan (op : Raw → Raw) : Block → Block → Option (Block × Block)
  | [],[] => some ([],[])
  | (x,a)::xs,t::ts => do
    let (us,vs) ← scan op xs ts
    let (u,v) := op (x,t)
    return ((u,a)::us,v::vs)
  | _,_ => none

def issue (g : Raw → Raw) := scan g
def recycle (g : Raw → Raw) := scan (play g returnPath)

theorem transmit (ok : Copies f) (xs : List Bool) :
    issue (run f) (rail xs) (stock xs.length) = some (rail xs,rail xs) := by
  unfold issue
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [rail,stock] at *
    rw [List.length_cons,List.replicate_succ,List.map_cons,scan,ih]
    simp [ok x]

theorem reclaim (ok : Copies f) (xs : List Bool) :
    recycle (run f) (rail xs) (rail xs) = some (rail xs,stock xs.length) := by
  unfold recycle
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    have inv : play (run f) returnPath (x,x,!x) = (x,false,true) := by
      rw [← ok x,cancel]
    simp only [rail,stock] at *
    rw [List.length_cons,List.replicate_succ,List.map_cons,scan,ih]
    simp [inv]

#print axioms blank
#print axioms transmit
#print axioms reclaim
end OperationalNetwork.Inquiry.Carrier
