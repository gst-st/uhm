import Std
set_option autoImplicit false

/-! One protected live template and interchangeable copies of that same
template. Each extra copy occupies one reusable blank. Recycling restores
one blank. External supply is recorded at its position in the stream. -/
namespace OperationalNetwork.Inquiry.Reserve

structure State where
  blanks : Nat
  copies : Nat
  deriving DecidableEq

def live (x : State) := x.copies + 1

inductive Event
  | copy
  | recycle
  | supply (n : Nat)
  deriving DecidableEq

def step (x : State) : Event → Option State
  | .copy => if x.blanks = 0 then none else some ⟨x.blanks-1,x.copies+1⟩
  | .recycle => if x.copies = 0 then none else some ⟨x.blanks+1,x.copies-1⟩
  | .supply n => some ⟨x.blanks+n,x.copies⟩

def run (x : State) : List Event → Option State
  | [] => some x
  | e :: es => (step x e).bind fun y => run y es

def Feasible (x : State) (es : List Event) := ∃ y, run x es = some y

def made (es : List Event) := es.count .copy
def freed (es : List Event) := es.count .recycle
def inflow (es : List Event) :=
  (es.map fun e => match e with
    | .supply n => n
    | _ => 0).sum

theorem made_append (es fs : List Event) : made (es ++ fs) = made es + made fs :=
  List.count_append

theorem freed_append (es fs : List Event) : freed (es ++ fs) = freed es + freed fs :=
  List.count_append

theorem inflow_append (es fs : List Event) : inflow (es ++ fs) = inflow es + inflow fs := by
  simp only [inflow,List.map_append,List.sum_append]

theorem run_append (x : State) (es fs : List Event) :
    run x (es ++ fs) = (run x es).bind fun y => run y fs := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih =>
    rw [List.cons_append,run,run]
    cases step x e with
    | none => rfl
    | some y => exact ih y

theorem singleton (x : State) (e : Event) : run x [e] = step x e := by
  rw [run]
  cases step x e <;> rfl

theorem step_iff (x y : State) (e : Event) :
    step x e = some y ↔
      y.blanks + made [e] = x.blanks + freed [e] + inflow [e] ∧
      y.copies + freed [e] = x.copies + made [e] := by
  cases x
  cases y
  cases e <;> simp [step,made,freed,inflow] <;> constructor <;> intro h <;>
    repeat' first | constructor | omega

variable {x y : State} {es : List Event}

theorem balance (ok : run x es = some y) :
    y.blanks + made es = x.blanks + freed es + inflow es ∧
    y.copies + freed es = x.copies + made es := by
  induction es generalizing x with
  | nil =>
    have eq := Option.some.inj ok
    subst y
    exact ⟨rfl,rfl⟩
  | cons e es ih =>
    rw [run] at ok
    cases h : step x e with
    | none => rw [h] at ok; cases ok
    | some z =>
      rw [h,Option.bind_some] at ok
      have a := ih ok
      have b := (step_iff x z e).mp h
      rw [show e :: es = [e] ++ es from rfl,made_append,freed_append,inflow_append]
      constructor <;> omega

theorem conservation (ok : run x es = some y) :
    y.blanks + live y = x.blanks + live x + inflow es := by
  have := balance ok
  unfold live
  omega

theorem closed_bound (ok : run x es = some y) (closed : inflow es = 0) :
    1 ≤ live y ∧ live y ≤ x.blanks + live x := by
  have := conservation ok
  exact ⟨Nat.succ_pos _,by omega⟩

/-- The closed bound is attainable from every initial state. -/
theorem fill (b c : Nat) :
    inflow (List.replicate b .copy) = 0 ∧
    run ⟨b,c⟩ (List.replicate b .copy) = some ⟨0,c+b⟩ := by
  induction b generalizing c with
  | zero => exact ⟨rfl,rfl⟩
  | succ b ih =>
    rw [List.replicate_succ]
    have h := ih (c+1)
    constructor
    · rw [show Event.copy :: List.replicate b .copy = [.copy] ++ List.replicate b .copy
        from rfl,inflow_append,h.1]
      rfl
    change run ⟨b,c+1⟩ (List.replicate b .copy) = _
    rw [h.2,show c+1+b = c+(b+1) by omega]

def blankDebt (es : List Event) := made es - (freed es + inflow es)
def copyDebt (es : List Event) := freed es - made es
def Enough (x : State) (es : List Event) :=
  blankDebt es ≤ x.blanks ∧ copyDebt es ≤ x.copies

/-- The candidate state given by the totals. It describes an execution
only when each prefix can be paid for at its own time. -/
def after (x : State) (es : List Event) : State :=
  ⟨x.blanks + freed es + inflow es - made es, x.copies + made es - freed es⟩

theorem after_eq (ok : run x es = some y) : after x es = y := by
  have h := balance ok
  cases y
  simp only [after,State.mk.injEq] at h ⊢
  constructor <;> omega

theorem necessary (ok : run x es = some y) : Enough x es := by
  have := balance ok
  unfold Enough blankDebt copyDebt
  constructor <;> omega

private theorem extend (ok : run x es = some y) {e : Event} (h : Enough x (es ++ [e])) :
    step y e = some (after x (es ++ [e])) := by
  have := balance ok
  rw [step_iff]
  simp only [Enough,blankDebt,copyDebt,after,made_append,freed_append,inflow_append] at h ⊢
  constructor <;> omega

theorem feasible_prefix (x : State) (es : List Event) :
    Feasible x es ↔ ∀ i ≤ es.length, Enough x (es.take i) := by
  constructor
  · rintro ⟨y,ok⟩ i _
    rw [← List.take_append_drop i es,run_append] at ok
    cases h : run x (es.take i) with
    | none => rw [h] at ok; cases ok
    | some z => exact necessary h
  intro h
  have reach (i : Nat) (hi : i ≤ es.length) : Feasible x (es.take i) := by
    induction i with
    | zero => exact ⟨x,rfl⟩
    | succ i ih =>
      obtain ⟨y,ok⟩ := ih (Nat.le_of_succ_le hi)
      have last := h _ hi
      rw [List.take_succ_eq_append_getElem hi] at last ⊢
      refine ⟨after x (es.take i ++ [es[i]]),?_⟩
      rw [run_append,ok,Option.bind_some,singleton]
      exact extend ok last
  simpa only [List.take_length] using reach es.length (Nat.le_refl _)

/-- Maximum over all prefixes including the empty one. -/
def peak (d : List Event → Nat) (es : List Event) : Nat → Nat
  | 0 => d []
  | i+1 => max (peak d es i) (d (es.take (i+1)))

theorem peak_le (d : List Event → Nat) (es : List Event) (n k : Nat) :
    peak d es n ≤ k ↔ ∀ i ≤ n, d (es.take i) ≤ k := by
  induction n with
  | zero => simp [peak]
  | succ n ih =>
    rw [peak,Nat.max_le,ih]
    constructor
    · rintro ⟨before,last⟩ i hi
      rcases Nat.eq_or_lt_of_le hi with rfl|lt
      · exact last
      exact before _ (Nat.le_of_lt_succ lt)
    intro h
    exact ⟨fun i hi => h i (Nat.le_succ_of_le hi),h _ (Nat.le_refl _)⟩

def needBlanks (es : List Event) := peak blankDebt es es.length
def needCopies (es : List Event) := peak copyDebt es es.length

theorem feasible_iff (x : State) (es : List Event) :
    Feasible x es ↔ needBlanks es ≤ x.blanks ∧ needCopies es ≤ x.copies := by
  rw [feasible_prefix,needBlanks,needCopies,peak_le,peak_le]
  exact ⟨fun h => ⟨fun i hi => (h i hi).1,fun i hi => (h i hi).2⟩,
    fun h i hi => ⟨h.1 i hi,h.2 i hi⟩⟩

theorem minimum (es : List Event) : Feasible ⟨needBlanks es,needCopies es⟩ es :=
  (feasible_iff _ _).mpr ⟨Nat.le_refl _,Nat.le_refl _⟩

/-! A single coherent execution of an arbitrary infinite event stream. -/

def trace (f : Nat → Event) : Nat → List Event
  | 0 => []
  | n+1 => trace f n ++ [f n]

def Follows (x : State) (f : Nat → Event) (s : Nat → State) :=
  s 0 = x ∧ ∀ n, step (s n) (f n) = some (s (n+1))

def Sustains (x : State) (f : Nat → Event) := ∃ s, Follows x f s

variable {f : Nat → Event} {s : Nat → State}

theorem Follows.replay (h : Follows x f s) (n : Nat) :
    run x (trace f n) = some (s n) := by
  induction n with
  | zero => rw [h.1]; rfl
  | succ n ih =>
    rw [trace,run_append,ih,Option.bind_some,singleton]
    exact h.2 n

theorem Follows.bound (h : Follows x f s) (n : Nat) :
    live (s n) ≤ x.blanks + live x + inflow (trace f n) := by
  rw [← conservation (h.replay n)]
  exact Nat.le_add_left _ _

theorem execute (h : ∀ i, Enough x (trace f i)) :
    Follows x f (fun i => after x (trace f i)) := by
  have valid (i : Nat) : run x (trace f i) = some (after x (trace f i)) := by
    induction i with
    | zero => rfl
    | succ i ih =>
      rw [trace,run_append,ih,Option.bind_some,singleton]
      exact extend ih (h (i+1))
  exact ⟨rfl,fun i => extend (valid i) (h (i+1))⟩

theorem sustains_iff (x : State) (f : Nat → Event) :
    Sustains x f ↔ ∀ i, Enough x (trace f i) :=
  ⟨fun ⟨_,h⟩ i => necessary (h.replay i),fun h => ⟨_,execute h⟩⟩

/-- Fix the initial number of extra live copies. A finite blank stock
exists exactly when one bound works for all blank deficits and no prefix
tries to recycle more copies than are then available. -/
theorem finite_stock (c : Nat) (f : Nat → Event) :
    (∃ b, Sustains ⟨b,c⟩ f) ↔
      (∀ i, copyDebt (trace f i) ≤ c) ∧ ∃ b, ∀ i, blankDebt (trace f i) ≤ b := by
  constructor
  · rintro ⟨b,ok⟩
    have h := (sustains_iff _ _).mp ok
    exact ⟨fun i => (h i).2,b,fun i => (h i).1⟩
  rintro ⟨copies,b,blanks⟩
  exact ⟨b,(sustains_iff _ _).mpr fun i => ⟨blanks i,copies i⟩⟩

/-! Repeating a finite block. The first traversal tests ordering. Both
stocks must then be nondecreasing at the boundaries between blocks. -/

def cycles (es : List Event) : Nat → List Event
  | 0 => []
  | n+1 => es ++ cycles es n

def Repeatable (x : State) (es : List Event) := ∀ n, Feasible x (cycles es n)

private theorem cycle_totals (es : List Event) (n : Nat) :
    made (cycles es n) = n * made es ∧ freed (cycles es n) = n * freed es ∧
    inflow (cycles es n) = n * inflow es := by
  induction n with
  | zero => simp only [cycles,Nat.zero_mul]; exact ⟨rfl,rfl,rfl⟩
  | succ n ih =>
    rw [cycles,made_append,freed_append,inflow_append,ih.1,ih.2.1,ih.2.2,
      Nat.succ_mul,Nat.succ_mul,Nat.succ_mul]
    exact ⟨Nat.add_comm _ _,Nat.add_comm _ _,Nat.add_comm _ _⟩

private theorem drift {a b c : Nat} (h : ∀ n, n*a ≤ c + n*b) : a ≤ b := by
  apply Nat.le_of_not_gt
  intro lt
  have bad := Nat.mul_le_mul_left (c+1) (show b+1 ≤ a from lt)
  rw [Nat.mul_succ] at bad
  have := h (c+1)
  omega

theorem repeatable_iff (x : State) (es : List Event) :
    Repeatable x es ↔ Feasible x es ∧ made es ≤ freed es + inflow es ∧ freed es ≤ made es := by
  constructor
  · intro h
    have bounds (n : Nat) :
        n * made es ≤ x.blanks + n * (freed es + inflow es) ∧
        n * freed es ≤ x.copies + n * made es := by
      obtain ⟨y,ok⟩ := h n
      have a := balance ok
      obtain ⟨u,v,w⟩ := cycle_totals es n
      rw [u,v,w] at a
      rw [Nat.mul_add]
      constructor <;> omega
    exact ⟨by simpa only [cycles,List.append_nil] using h 1,
      drift (fun i => (bounds i).1),drift (fun i => (bounds i).2)⟩
  rintro ⟨first,blanks,copies⟩ n
  induction n generalizing x with
  | zero => exact ⟨x,rfl⟩
  | succ n ih =>
    have enough := (feasible_iff _ _).mp first
    obtain ⟨y,ok⟩ := first
    have a := balance ok
    have more : Feasible y es := (feasible_iff _ _).mpr ⟨by omega,by omega⟩
    obtain ⟨z,again⟩ := ih y more
    refine ⟨z,?_⟩
    rw [cycles,run_append,ok,Option.bind_some]
    exact again

theorem closed_cycle (x : State) (es : List Event) (closed : inflow es = 0) :
    Repeatable x es ↔ run x es = some x := by
  rw [repeatable_iff]
  constructor
  · rintro ⟨⟨y,ok⟩,a,b⟩
    have h := balance ok
    have same : y = x := by
      cases x
      cases y
      simp only [State.mk.injEq] at h ⊢
      constructor <;> omega
    rw [ok,same]
  intro ok
  have := balance ok
  exact ⟨⟨x,ok⟩,by omega,by omega⟩

namespace Examples

/-- Both blocks balance and each creates two copies per traversal.
Only the alternating order can run on one free blank. -/
theorem order :
    Repeatable ⟨1,0⟩ [.copy,.recycle,.copy,.recycle] ∧
    ¬ Feasible ⟨1,0⟩ [.copy,.copy,.recycle,.recycle] := by
  rw [closed_cycle _ _ rfl,feasible_iff]
  decide

theorem late_supply :
    Repeatable ⟨0,0⟩ [.supply 1,.copy] ∧
    ¬ Feasible ⟨0,0⟩ [.copy,.supply 1] := by
  rw [repeatable_iff,feasible_iff,feasible_iff]
  decide

theorem last_template :
    ¬ Feasible ⟨1,0⟩ [.recycle,.copy] ∧
    Repeatable ⟨0,1⟩ [.recycle,.copy] := by
  rw [feasible_iff,closed_cycle _ _ rfl]
  decide

end Examples

#print axioms made_append
#print axioms freed_append
#print axioms inflow_append
#print axioms run_append
#print axioms singleton
#print axioms step_iff
#print axioms balance
#print axioms conservation
#print axioms closed_bound
#print axioms fill
#print axioms after_eq
#print axioms necessary
#print axioms extend
#print axioms feasible_prefix
#print axioms peak_le
#print axioms feasible_iff
#print axioms minimum
#print axioms Follows.replay
#print axioms Follows.bound
#print axioms execute
#print axioms sustains_iff
#print axioms finite_stock
#print axioms cycle_totals
#print axioms drift
#print axioms repeatable_iff
#print axioms closed_cycle
#print axioms Examples.order
#print axioms Examples.late_supply
#print axioms Examples.last_template
end OperationalNetwork.Inquiry.Reserve
