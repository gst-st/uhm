import ActicaTail
set_option autoImplicit false

/-! Passive selection along one actual trajectory. The finite graph describes
observable control modes. An edge name can include the reply, so parallel
edges are distinct even when both endpoints coincide. Labels must be valid
for every concrete occurrence of that edge. Records carried alongside the
control need neither be bounded nor repeat. -/
namespace OperationalNetwork.Inquiry.Passive

structure Graph (M E : Type) where
  modes : List M
  full : ∀ x, x ∈ modes
  out : M → List E
  next : M → E → M
  safe : M → E → Bool
  progress : M → E → Bool

variable {M E : Type} {G : Graph M E}

structure Run (G : Graph M E) where
  mode : Nat → M
  edge : Nat → E
  enabled : ∀ n, edge n ∈ G.out (mode n)
  step : ∀ n, G.next (mode n) (edge n) = mode (n+1)

def Often (P : Nat → Prop) := ∀ t, ∃ n ≥ t, P n

def Recurs (r : Run G) (x : M) := Often fun n => r.mode n = x

/-- Each edge out of a recurrent mode must itself occur arbitrarily late. -/
def Fair (r : Run G) :=
  ∀ x, Recurs r x → ∀ e ∈ G.out x, Often fun n => (r.mode n,r.edge n) = (x,e)

/-- Evidence for each individual mode. A finite graph alone does not
provide this split constructively for an arbitrary infinite stream. -/
def Classified (r : Run G) :=
  ∀ x, Recurs r x ∨ ∃ t, ∀ n ≥ t, r.mode n ≠ x

def Settled (r : Run G) (k : Nat) := ∀ n ≥ k, Recurs r (r.mode n)

def Advances (r : Run G) := Often fun n => G.progress (r.mode n) (r.edge n) = true

def Sustained (r : Run G) :=
  (∀ n, G.safe (r.mode n) (r.edge n) = true) ∧ Advances r

inductive Reach (G : Graph M E) (x : M) : M → Prop
  | refl : Reach G x x
  | step {y : M} (path : Reach G x y) {e : E} (ok : e ∈ G.out y) :
      Reach G x (G.next y e)

/-- From any member the reachable modes are exactly the class. This gives
both strong connectivity and closure under every enabled transition. -/
def Bottom (G : Graph M E) (start : M) (C : M → Prop) :=
  (∃ x, Reach G start x ∧ C x) ∧ ∀ x, C x → ∀ y, Reach G x y ↔ C y

def Productive (G : Graph M E) (C : M → Prop) :=
  ∃ x, C x ∧ ∃ e ∈ G.out x, G.progress x e = true

def Preserves (G : Graph M E) (C : M → Prop) :=
  ∀ x, C x → ∀ e ∈ G.out x, G.safe x e = true

variable {r : Run G} {k : Nat}

theorem settle (split : Classified r) : ∃ k, Settled r k := by
  have bound (xs : List M) : ∃ k, ∀ n ≥ k, r.mode n ∈ xs → Recurs r (r.mode n) := by
    induction xs with
    | nil => exact ⟨0,fun _ _ h => False.elim (List.not_mem_nil h)⟩
    | cons x xs ih =>
      obtain ⟨k,tail⟩ := ih
      rcases split x with live|⟨t,gone⟩
      · refine ⟨k,fun n late mem => ?_⟩
        rcases List.mem_cons.mp mem with eq|rest
        · exact eq.symm ▸ live
        exact tail n late rest
      refine ⟨max k t,fun n late mem => ?_⟩
      exact tail n (by omega) ((List.mem_cons.mp mem).resolve_left (gone n (by omega)))
  obtain ⟨k,h⟩ := bound G.modes
  exact ⟨k,fun n late => h n late (G.full _)⟩

theorem segment (r : Run G) (i j : Nat) (le : i ≤ j) : Reach G (r.mode i) (r.mode j) := by
  induction le with
  | refl => exact .refl
  | @step j _ ih =>
    rw [← r.step j]
    exact .step ih (r.enabled j)

theorem bottom (fair : Fair r) (tail : Settled r k) :
    Bottom G (r.mode 0) (Recurs r) := by
  refine ⟨⟨_,segment r 0 k (Nat.zero_le _),tail k (Nat.le_refl _)⟩,?_⟩
  intro x hx y
  constructor
  · intro path
    induction path with
    | refl => exact hx
    | @step y _ e ok ih =>
      intro t
      obtain ⟨n,late,eq⟩ := fair y ih e ok t
      obtain ⟨a,b⟩ := Prod.mk.inj eq
      exact ⟨n+1,Nat.le_succ_of_le late,by dsimp; rw [← r.step n,a,b]⟩
  intro hy
  obtain ⟨i,_,rfl⟩ := hx 0
  obtain ⟨j,le,rfl⟩ := hy i
  exact segment r i j le

theorem progressIff (fair : Fair r) (tail : Settled r k) :
    Advances r ↔ Productive G (Recurs r) := by
  constructor
  · intro h
    obtain ⟨n,late,good⟩ := h k
    exact ⟨_,tail n late,_,r.enabled n,good⟩
  rintro ⟨x,hx,e,ok,good⟩ t
  obtain ⟨n,late,eq⟩ := fair x hx e ok t
  obtain ⟨a,b⟩ := Prod.mk.inj eq
  exact ⟨n,late,by dsimp; rwa [a,b]⟩

/-- A safe recurrent class cannot undo loss on the way into it. -/
theorem criterion (fair : Fair r) (tail : Settled r k) :
    Sustained r ↔ (∀ n < k, G.safe (r.mode n) (r.edge n) = true) ∧
      Preserves G (Recurs r) ∧ Productive G (Recurs r) := by
  rw [Sustained,progressIff fair tail]
  constructor
  · rintro ⟨safe,good⟩
    refine ⟨fun n _ => safe n,?_,good⟩
    intro x hx e ok
    obtain ⟨n,_,eq⟩ := fair x hx e ok 0
    obtain ⟨a,b⟩ := Prod.mk.inj eq
    exact a ▸ b ▸ safe n
  rintro ⟨before,inside,good⟩
  refine ⟨fun n => ?_,good⟩
  rcases Nat.lt_or_ge n k with early|late
  · exact before n early
  exact inside _ (tail n late) _ (r.enabled n)

theorem selection (split : Classified r) (fair : Fair r) :
    (∃ k, Settled r k) ∧ Bottom G (r.mode 0) (Recurs r) ∧
      (Advances r ↔ Productive G (Recurs r)) := by
  obtain ⟨k,h⟩ := settle split
  exact ⟨⟨k,h⟩,bottom fair h,progressIff fair h⟩

/-! Finite certificates. A window can contain more than one cycle.
The initial segment of length k is checked separately. -/

def window (r : Run G) (k p : Nat) :=
  (List.range p).map fun j => (r.mode (k+j),r.edge (k+j))

structure Covers (r : Run G) (k p : Nat) : Prop where
  hits : ∀ n ≥ k, (r.mode n,r.edge n) ∈ window r k p
  returns : ∀ a ∈ window r k p, Often fun n => (r.mode n,r.edge n) = a

variable {p : Nat}

theorem cycle {d : Nat} (pos : 0 < d) (le : d ≤ p)
    (again : ∀ n ≥ k, (r.mode (n+d),r.edge (n+d)) = (r.mode n,r.edge n)) :
    Covers r k p := by
  constructor
  · intro n late
    induction n using Nat.strongRecOn with
    | ind n ih =>
      by_cases large : k+d ≤ n
      · have eq := again (n-d) (by omega)
        rw [Nat.sub_add_cancel (by omega : d ≤ n)] at eq
        rw [eq]
        exact ih _ (by omega) (by omega)
      exact List.mem_map.mpr ⟨n-k,List.mem_range.mpr (by omega),by rw [Nat.add_sub_of_le late]⟩
  intro a mem t
  obtain ⟨j,_,rfl⟩ := List.mem_map.mp mem
  induction t with
  | zero => exact ⟨k+j,Nat.zero_le _,rfl⟩
  | succ t ih =>
    obtain ⟨n,late,eq⟩ := ih
    by_cases h : k ≤ n
    · exact ⟨n+d,by omega,(again n h).trans eq⟩
    exact ⟨k+j,by omega,rfl⟩

/-- A finite autonomous driver can have hidden phases. Equality of phases
fixes the emitted pair and the next phase, but need not fix the record. -/
def Drives {S : Type} (s : Nat → S) (r : Run G) :=
  ∀ i j, s i = s j → (r.mode i,r.edge i) = (r.mode j,r.edge j) ∧ s (i+1) = s (j+1)

theorem finiteWindow {S : Type} (states : List S) (full : ∀ x, x ∈ states)
    {s : Nat → S} (drive : Drives s r) :
    Covers r (states.length - 1) states.length := by
  obtain ⟨i,j,lt,le,eq⟩ := Actica.Tail.repeatVisit states full s
  have later (m : Nat) : s (i+m) = s (j+m) := by
    induction m with
    | zero => exact eq
    | succ m ih => exact (drive _ _ ih).2
  apply cycle (d := j-i) (by omega) (by omega)
  intro n late
  have h := (drive _ _ (later (n-i))).1.symm
  rwa [show i+(n-i) = n by omega,show j+(n-i) = n+(j-i) by omega] at h

theorem Covers.settled (w : Covers r k p) : Settled r k := by
  intro n late t
  obtain ⟨m,le,eq⟩ := w.returns _ (w.hits n late) t
  exact ⟨m,le,(Prod.mk.inj eq).1⟩

def checkSustained (r : Run G) (k p : Nat) :=
  ((List.range k).all fun n => G.safe (r.mode n) (r.edge n)) &&
  ((window r k p).all fun a => G.safe a.1 a.2) &&
  ((window r k p).any fun a => G.progress a.1 a.2)

theorem sustainedIff (w : Covers r k p) : checkSustained r k p = true ↔ Sustained r := by
  simp only [checkSustained,Bool.and_eq_true,List.all_eq_true,List.any_eq_true,List.mem_range]
  constructor
  · rintro ⟨⟨before,inside⟩,⟨a,mem,good⟩⟩
    constructor
    · intro n
      rcases Nat.lt_or_ge n k with early|late
      · exact before n early
      exact inside _ (w.hits n late)
    intro t
    obtain ⟨n,late,rfl⟩ := w.returns _ mem t
    exact ⟨n,late,good⟩
  rintro ⟨safe,live⟩
  obtain ⟨n,late,good⟩ := live k
  refine ⟨⟨fun i _ => safe i,?_⟩,_,w.hits n late,good⟩
  intro a mem
  obtain ⟨i,_,rfl⟩ := w.returns _ mem 0
  exact safe i

def checkFair [DecidableEq M] [DecidableEq E] (r : Run G) (k p : Nat) :=
  let loop := window r k p
  loop.all fun a => (G.out a.1).all fun e => decide ((a.1,e) ∈ loop)

theorem fairIff [DecidableEq M] [DecidableEq E] (w : Covers r k p) :
    checkFair r k p = true ↔ Fair r := by
  simp only [checkFair,List.all_eq_true,decide_eq_true_eq]
  constructor
  · intro h x hx e ok
    obtain ⟨n,late,rfl⟩ := hx k
    exact w.returns _ (h _ (w.hits n late) e ok)
  intro fair a mem e ok
  obtain ⟨i,late,rfl⟩ := w.returns _ mem k
  obtain ⟨n,le,eq⟩ := fair _ (w.settled i late) e ok k
  exact eq ▸ w.hits n le

namespace Examples

def parallel : Graph Unit Bool where
  modes := [()]
  full := by intro x; exact List.mem_cons_self
  out _ := [false,true]
  next _ _ := ()
  safe _ _ := true
  progress _ e := e

def idle : Run parallel where
  mode _ := ()
  edge _ := false
  enabled _ := List.mem_cons_self
  step _ := rfl

/-- The visited mode never changes. Checking visits to successors without
their edge names would fail to detect starvation of the productive edge. -/
theorem availabilityOnly :
    Bottom parallel () (Recurs idle) ∧ Preserves parallel (Recurs idle) ∧
    Productive parallel (Recurs idle) ∧ ¬ Fair idle ∧ ¬ Sustained idle := by
  have live : ∀ x, Recurs idle x := fun _ t => ⟨t,Nat.le_refl _,rfl⟩
  have w : Covers idle 0 1 := cycle (d := 1) (by decide) (by decide) (fun _ _ => rfl)
  exact ⟨⟨⟨(),.refl,live _⟩,fun _ _ y => ⟨fun _ => live y,fun _ => .refl⟩⟩,
    fun _ _ _ _ => rfl,⟨(),live _,true,by decide,rfl⟩,
    fun h => Bool.noConfusion ((fairIff w).mpr h),
    fun h => Bool.noConfusion ((sustainedIff w).mpr h)⟩

def phase : Nat → Bool
  | 0 => false
  | n+1 => !(phase n)

def alternating : Run parallel where
  mode _ := ()
  edge := phase
  enabled n := by
    change phase n ∈ [false,true]
    cases phase n <;> decide
  step _ := rfl

/-- On exactly the same graph one hidden bit suffices. Both infinite
properties follow by computation on the first three emitted edges. -/
theorem autonomous : Fair alternating ∧ Sustained alternating := by
  have drive : Drives phase alternating := by
    intro i j eq
    exact ⟨congrArg (fun b => ((),b)) eq,congrArg Bool.not eq⟩
  have w := finiteWindow [false,true] (by intro x; cases x <;> decide) drive
  exact ⟨(fairIff w).mp rfl,(sustainedIff w).mp rfl⟩

def fork (intact : Bool) : Graph (Option Bool) Bool where
  modes := [none,some false,some true]
  full := by rintro (_|(_|_)) <;> decide
  out
    | none => [false,true]
    | some b => [b]
  next _ e := some e
  safe x _ := x.isSome || intact
  progress _ e := e

def branch (intact b : Bool) : Run (fork intact) where
  mode
    | 0 => none
    | _+1 => some b
  edge _ := b
  enabled := by
    intro n
    cases n with
    | zero =>
      change b ∈ [false,true]
      cases b <;> decide
    | succ => exact List.mem_cons_self
  step _ := rfl

theorem branchWindow (intact b : Bool) : Covers (branch intact b) 1 1 := by
  apply cycle (d := 1) (by decide) (by decide)
  rintro (_|n) late
  · exact False.elim (Nat.not_succ_le_zero _ late)
  rfl

/-- Strong edge fairness does not prescribe which exit is taken from
the once-visited initial mode. Both limiting classes are closed. -/
theorem fairFork :
    let a := branch true true
    let b := branch true false
    a.mode 0 = b.mode 0 ∧ Fair a ∧ Fair b ∧
    Bottom (fork true) (a.mode 0) (Recurs a) ∧ Bottom (fork true) (b.mode 0) (Recurs b) ∧
    Sustained a ∧ ¬ Sustained b := by
  have wa := branchWindow true true
  have wb := branchWindow true false
  have fa := (fairIff wa).mp rfl
  have fb := (fairIff wb).mp rfl
  exact ⟨rfl,fa,fb,bottom fa wa.settled,bottom fb wb.settled,
    (sustainedIff wa).mp rfl,fun h => Bool.noConfusion ((sustainedIff wb).mpr h)⟩

/-- Even fair, safe, productive circulation does not repair the entry. -/
theorem prefixLoss :
    let a := branch false true
    Fair a ∧ Preserves (fork false) (Recurs a) ∧ Advances a ∧ ¬ Sustained a := by
  have w := branchWindow false true
  refine ⟨(fairIff w).mp rfl,?_,fun t => ⟨t,Nat.le_refl _,rfl⟩,
    fun h => Bool.noConfusion ((sustainedIff w).mpr h)⟩
  intro x hx e _
  obtain ⟨n,late,rfl⟩ := hx 1
  cases n with
  | zero => exact False.elim (Nat.not_succ_le_zero _ late)
  | succ => rfl

end Examples

#print axioms selection
#print axioms criterion
#print axioms finiteWindow
#print axioms sustainedIff
#print axioms fairIff
#print axioms Examples.availabilityOnly
#print axioms Examples.autonomous
#print axioms Examples.fairFork
#print axioms Examples.prefixLoss
end OperationalNetwork.Inquiry.Passive
