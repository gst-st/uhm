import InquiryCarrier
set_option autoImplicit false

/-! The shop carries the actual arrays. There is no assignment from a
source word to the child list. Only scan can deliver or reclaim a block. -/
namespace OperationalNetwork.Inquiry.Carrier
open Collision
open Reserve (State Event)

structure Shop where
  parent : Block
  free : List Block
  occupied : List Block
  deriving DecidableEq

def fill (xs : List Bool) (s : State) : Shop :=
  ⟨rail xs,List.replicate s.blanks (stock xs.length),List.replicate s.copies (rail xs)⟩

def tick (g : Raw → Raw) (q : Shop) : Event → Option Shop
  | .copy => do
    let v::vs := q.free | none
    let (p,u) ← issue g q.parent v
    return ⟨p,vs,u::q.occupied⟩
  | .recycle => do
    let u::us := q.occupied | none
    let (p,v) ← recycle g q.parent u
    return ⟨p,v::q.free,us⟩
  | .supply n =>
    some { q with free := q.free ++ List.replicate n (stock q.parent.length) }

def operate (g : Raw → Raw) (q : Shop) : List Event → Option Shop
  | [] => some q
  | e::es => (tick g q e).bind fun r => operate g r es

variable {f : Law} (ok : Copies f) (xs : List Bool)
include ok

theorem follows (s : State) (e : Event) :
    tick (run f) (fill xs s) e = (Reserve.step s e).map (fill xs) := by
  rcases s with ⟨n,m⟩
  cases e with
  | copy =>
    cases n with
    | zero => rfl
    | succ n =>
      simp only [tick,fill,List.replicate_succ,issue,Reserve.step]
      rw [show scan (run f) (rail xs) (stock xs.length) = _ from transmit f ok xs]
      simp [fill,List.replicate_succ]
  | recycle =>
    cases m with
    | zero => rfl
    | succ m =>
      simp only [tick,fill,List.replicate_succ,Reserve.step]
      rw [reclaim f ok xs]
      simp [fill,List.replicate_succ]
  | supply n => simp [tick,fill,Reserve.step,rail]

theorem correspondence (s : State) (es : List Event) :
    operate (run f) (fill xs s) es = (Reserve.run s es).map (fill xs) := by
  induction es generalizing s with
  | nil => rfl
  | cons e es ih =>
    rw [operate,follows ok,Reserve.run]
    cases Reserve.step s e with
    | none => rfl
    | some y => exact ih y

theorem budget (s : State) (es : List Event) :
    (∃ q, operate (run f) (fill xs s) es = some q) ↔
      Reserve.needBlanks es ≤ s.blanks ∧ Reserve.needCopies es ≤ s.copies := by
  rw [correspondence ok,← Reserve.feasible_iff,Reserve.Feasible]
  cases Reserve.run s es <;> simp

theorem cycle (s : State) (es : List Event) (closed : Reserve.inflow es = 0) :
    (∀ n, ∃ q, operate (run f) (fill xs s) (Reserve.cycles es n) = some q) ↔
    operate (run f) (fill xs s) es = some (fill xs s) := by
  have recover (u : State) :
      ((fill xs u).free.length,(fill xs u).occupied.length) = (u.blanks,u.copies) := by
    simp [fill]
  have inj : Function.Injective (fill xs) := by
    intro u v h
    have a := recover u
    rw [h,recover] at a
    cases u; cases v; exact (State.mk.injEq ..).mpr (Prod.mk.inj a.symm)
  simp only [budget ok,← Reserve.feasible_iff]
  change Reserve.Repeatable s es ↔ _
  rw [Reserve.closed_cycle _ _ closed,
    correspondence ok]
  cases Reserve.run s es with
  | none => simp
  | some y => exact ⟨fun h => congrArg (fun v => some (fill xs v)) (Option.some.inj h),
      fun h => congrArg some (inj (Option.some.inj h))⟩

#print axioms correspondence
#print axioms cycle
end OperationalNetwork.Inquiry.Carrier
