import InquiryExperienceControl
import PhenomenalAccess
set_option autoImplicit false

/-! A panel compares several probes of the original preparation. A
single execution need only protect the *remaining* readings. -/
namespace OperationalNetwork.Inquiry.ExperienceControl.Access.Panel

variable {S O U A : Type}

structure Trial (O U : Type) where
  first : U
  rest : List U
  recover : O → List U

variable (see : S → O) (probe : U → S → S)

def reading (t : Trial O U) (s : S) := see (run probe (t.first :: t.rest) s)

def after (t : Trial O U) (s : S) :=
  run probe (t.recover (reading see probe t s)) (run probe (t.first :: t.rest) s)

def fresh (ts : List (Trial O U)) (s : S) := ts.map fun t => reading see probe t s

def stream : List (Trial O U) → S → List O
  | [],_ => []
  | t :: ts,s => reading see probe t s :: stream ts (after see probe t s)

def Protects : List (Trial O U) → Prop
  | [] => True
  | t :: ts => (∀ s, fresh see probe ts (after see probe t s) = fresh see probe ts s) ∧ Protects ts

def EveryStart : List (Trial O U) → Prop
  | [] => True
  | t :: ts => (∀ s, stream see probe (t::ts) s = fresh see probe (t::ts) s) ∧ EveryStart ts

theorem initial {ts : List (Trial O U)} (h : EveryStart see probe ts) (x : S) :
    stream see probe ts x = fresh see probe ts x := by
  cases ts with
  | nil => rfl
  | cons => exact h.1 _

/-- Necessity is for a reusable panel, including each suffix started
on arbitrary preparations. No off-path necessity for a single start. -/
theorem criterion (ts : List (Trial O U)) :
    Protects see probe ts ↔ EveryStart see probe ts := by
  induction ts with
  | nil => exact Iff.rfl
  | cons t ts ih =>
    constructor
    · rintro ⟨keep,tail⟩
      have ok := ih.mp tail
      refine ⟨fun s => ?_,ok⟩
      exact congrArg (List.cons _) ((initial see probe ok _).trans (keep s))
    · rintro ⟨h,tail⟩
      refine ⟨fun s => ?_,ih.mpr tail⟩
      have e : reading see probe t s :: stream see probe ts (after see probe t s) =
          reading see probe t s :: fresh see probe ts s := h s
      exact (initial see probe tail _).symm.trans (List.cons.inj e).2

def travel : List U → Plan O U A → Plan O U A
  | [],k => k
  | u :: us,k => .ask (fun _ => u) (fun _ => travel us k)

theorem travel_correct (us : List U) (k : Plan O U A) (s : S) :
    answer see probe (travel us k) s = answer see probe k (run probe us s) := by
  induction us generalizing s with
  | nil => rfl
  | cons u us ih => exact ih (probe u s)


/-- Fuse recovery (possibly empty) with the next nonempty query. -/
def prepend (ws : List U) (t : Trial O U) : U × List U :=
  match ws with
  | [] => (t.first,t.rest)
  | w :: rest => (w,rest ++ t.first :: t.rest)

theorem fused (ws : List U) (t : Trial O U) (x : S) :
    run probe (prepend ws t).2 (probe (prepend ws t).1 x) =
      run probe (t.first :: t.rest) (run probe ws x) := by
  have append (us : List U) (s : S) :
      run probe (us ++ t.first :: t.rest) s =
        run probe (t.first :: t.rest) (run probe us s) := by
    induction us generalizing s with
    | nil => rfl
    | cons u _ ih => exact ih (probe u s)
  cases ws with
  | nil => rfl
  | cons u rest => exact append rest (probe u x)

/-- The first reading belongs to the preceding trial. It chooses
the recovery and enters the accumulated decision. At the last leaf
there is no need to restore anything. -/
def compile : List (Trial O U) → (O → List U) → (O → List O → A) → Plan O U A
  | [],_,k => .decide (fun o => k o [])
  | t :: ts,r,k => .ask (fun o => (prepend (r o) t).1)
      (fun o => travel (prepend (r o) t).2
        (compile ts t.recover (fun y ys => k o (y::ys))))

theorem compiled (ts : List (Trial O U)) (r : O → List U) (k : O → List O → A) (x : S) :
    answer see probe (compile ts r k) x =
      k (see x) (stream see probe ts (run probe (r (see x)) x)) := by
  induction ts generalizing r k x with
  | nil => rfl
  | cons t ts ih =>
    rw [compile,answer,travel_correct,fused,ih]
    rfl

/-- A specified readout of the separate experiments can now be
implemented on one copy with the same terminal decision. -/
theorem realize (ts : List (Trial O U)) (ok : Protects see probe ts) (k : List O → A) (x : S) :
    answer see probe (compile ts (fun _ => []) (fun _ => k)) x =
      k (fresh see probe ts x) := by
  rw [compiled,run,initial see probe ((criterion see probe ts).mp ok)]

/-- A complete finite panel and representatives suffice to reproduce
every adaptive terminal decision on this particular system. -/
theorem universal (ts : List (Trial O U)) (ok : Protects see probe ts)
    (rep : List O → S)
    (covers : ∀ x, fresh see probe ts (rep (fresh see probe ts x)) = fresh see probe ts x)
    (complete : ∀ x y, fresh see probe ts x = fresh see probe ts y → Blind see probe x y)
    (test : Plan O U A) :
    ∃ k : List O → A, ∀ x, answer see probe (compile ts (fun _ => []) (fun _ => k)) x =
      answer see probe test x := by
  refine ⟨fun ys => answer see probe test (rep ys),fun x => ?_⟩
  rw [realize see probe ts ok]
  exact adaptive see probe (complete _ _ (covers x)) test

/-- Completeness is necessary as soon as we ask to match the
observation-valued decisions, including returning the last reading. -/
theorem complete_iff (ts : List (Trial O U)) (ok : Protects see probe ts)
    (rep : List O → S)
    (covers : ∀ x, fresh see probe ts (rep (fresh see probe ts x)) = fresh see probe ts x) :
    (∀ x y, fresh see probe ts x = fresh see probe ts y → Blind see probe x y) ↔
      ∀ test : Plan O U O, ∃ k : List O → O, ∀ x,
        answer see probe (compile ts (fun _ => []) (fun _ => k)) x = answer see probe test x := by
  refine ⟨fun h => universal see probe ts ok rep covers h,?_⟩
  intro all x y same
  apply (blind_iff see probe x y).mpr
  intro test
  obtain ⟨k,e⟩ := all test
  rw [← e x,← e y,realize see probe ts ok,realize see probe ts ok,same]

/-- Without a chosen representative, every adaptive terminal
decision still descends to the actual quotient of panel profiles.
This is distinct from having code on arbitrary input lists. -/
theorem quotient_iff (ts : List (Trial O U)) :
    (∀ x y, fresh see probe ts x = fresh see probe ts y → Blind see probe x y) ↔
    ∀ test : Plan O U O,
      ∃ k : Quot (fun x y => fresh see probe ts x = fresh see probe ts y) → O,
        ∀ s, k (Quot.mk _ s) = answer see probe test s := by
  let same := fun x y => fresh see probe ts x = fresh see probe ts y
  constructor
  · intro h test
    exact (PhenomenalAccess.descendsExactly same (answer see probe test)).mpr
      (fun x y e => adaptive see probe (h x y e) test)
  intro all x y eq
  apply (blind_iff see probe x y).mpr
  intro test
  exact (PhenomenalAccess.descendsExactly same (answer see probe test)).mp (all test) x y eq

/-- Local criterion for a deterministic reduction. Use an explicit
catalogue of reachable records here to construct actual functions
on the record alphabet, without invoking a choice axiom. -/
theorem reduction {Q : Type} (c : PhenomenalAccess.Catalogue S Q) :
    (∃ b : Q → O, ∃ T : U → Q → Q,
      (∀ x, b (c.name x) = see x) ∧
      (∀ u x, T u (c.name x) = c.name (probe u x))) ↔
    (∀ x y, c.name x = c.name y →
      see x = see y ∧ ∀ u, c.name (probe u x) = c.name (probe u y)) := by
  constructor
  · rintro ⟨b,T,output,step⟩ x y e
    exact ⟨(output x).symm.trans ((congrArg b e).trans (output y)),
      fun u => (step u x).symm.trans ((congrArg (T u) e).trans (step u y))⟩
  intro stable
  exact ⟨fun q => see (c.exampleOf q),fun u q => c.name (probe u (c.exampleOf q)),
    fun x => (stable _ _ (c.realizes (c.name x))).1,
    fun u x => (stable _ _ (c.realizes (c.name x))).2 u⟩

/-- Behavioral equality is the largest relation respecting both
the current reading and each update. This is about outputs, not safety. -/
theorem largest :
    (∀ x y, Blind see probe x y →
      see x = see y ∧ ∀ u, Blind see probe (probe u x) (probe u y)) ∧
    ∀ R : S → S → Prop,
      (∀ x y, R x y → see x = see y ∧ ∀ u, R (probe u x) (probe u y)) →
      ∀ x y, R x y → Blind see probe x y := by
  refine ⟨fun _ _ h => ⟨h [],fun u us => h (u :: us)⟩,?_⟩
  intro R stable x y h us
  induction us generalizing x y with
  | nil => exact (stable x y h).1
  | cons u us ih => exact ih _ _ ((stable x y h).2 u)

namespace Example

/-- The initial register is blank. A left query reports the first
bit and clears it. It may also destroy the unread second bit.
A right query reports the second bit and erases both. -/
abbrev Bits := Bool × Bool × Option Bool
def display (s : Bits) := s.2.2
def readBit (destructive query : Bool) (s : Bits) : Bits :=
  if query then (false,false,some s.2.1)
  else (false,if destructive then false else s.2.1,some s.1)
def left : Trial (Option Bool) Bool := ⟨false,[],fun _ => []⟩
def right : Trial (Option Bool) Bool := ⟨true,[],fun _ => []⟩

theorem order_matters :
    Protects display (readBit false) [left,right] ∧
    ¬ Protects display (readBit false) [right,left] ∧
    ¬ Protects display (readBit true) [left,right] ∧
    (∀ x : Bits, fresh display (readBit true) [left,right] x =
      fresh display (readBit false) [left,right] x) ∧
    (∀ x : Bits, stream display (readBit false) [left,right] x = [some x.1,some x.2.1]) ∧
    after display (readBit false) left (true,false,none) ≠ (true,false,none) := by
  refine ⟨⟨fun _ => rfl,fun _ => rfl,trivial⟩,?_,?_,fun _ => rfl,fun _ => rfl,by decide⟩
  · intro h
    have e := h.1 (true,false,none)
    exact (by decide : [some false] ≠ [some true]) e
  · intro h
    have e := h.1 (false,true,none)
    exact (by decide : [some false] ≠ [some true]) e

/-- All possible terminal decisions, without any bound on the depth of
the adaptive tree or the size of its answer alphabet. -/
def Solves (destructive : Bool) (goal : Bool → Bool → A) :=
  ∃ k : Plan (Option Bool) Bool A, ∀ a b : Bool,
    answer display (readBit destructive) k (a,b,none) = goal a b

theorem unrestricted (goal : Bool → Bool → A) : Solves false goal := by
  refine ⟨.ask (fun _ => false) (fun _ =>
    .ask (fun _ => true) (fun l => .decide (fun r =>
      goal (l.getD false) (r.getD false)))),?_⟩
  intro a b
  rfl

theorem destructive_iff (goal : Bool → Bool → A) :
    Solves true goal ↔
      (∃ f : Bool → A, ∀ a b, f a = goal a b) ∨
      (∃ f : Bool → A, ∀ a b, f b = goal a b) := by
  constructor
  · rintro ⟨k,ok⟩
    cases k with
    | decide f => exact .inl ⟨fun _ => f none,ok⟩
    | ask u next =>
      let out := fun v => answer display (readBit true) (next none) (false,false,some v)
      cases h : u none with
      | false =>
        refine .inl ⟨out,fun a b => ?_⟩
        have e := ok a b
        simp only [answer,display,h] at e
        exact e
      | true =>
        refine .inr ⟨out,fun a b => ?_⟩
        have e := ok a b
        simp only [answer,display,h] at e
        exact e
  rintro (⟨f,h⟩|⟨f,h⟩)
  · exact ⟨.ask (fun _ => false) (fun _ => .decide (fun v => f (v.getD false))),h⟩
  · exact ⟨.ask (fun _ => true) (fun _ => .decide (fun v => f (v.getD false))),h⟩

/-- No adaptive strategy on a single destructive copy computes parity. -/
theorem impossible : ¬ Solves true (fun a b => a ^^ b) := by
  intro h
  rcases (destructive_iff _).mp h with ⟨f,e⟩|⟨f,e⟩
  · exact Bool.false_ne_true ((e false false).symm.trans (e false true))
  exact Bool.false_ne_true ((e false false).symm.trans (e true false))

end Example
end OperationalNetwork.Inquiry.ExperienceControl.Access.Panel
