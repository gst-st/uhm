import DimensionProduct
set_option autoImplicit false

/-!
Separate the four conditions on scalar response. A transition can be
bijective on the carrier while its inverse is unavailable as a program.
Conversely, a program can restore the observations and miss the state.
-/
namespace OperationalNetwork.SourceIndependence
open ResponseOrigin ResponseOrigin.Control
open IntrinsicPorts (run)
open WordResponse (PairLaw)

variable {A X : Type} {p : A → X → X} {r : X → Int} {o : X}

def Exact (p : A → X → X) (o : X) :=
  ∀ a, ∃ u, ∀ x, Reach p o x → run p (a::u) x = x

def Commute (p : A → X → X) := ∀ a b x, p a (p b x) = p b (p a x)
def Connected (p : A → X → X) := ∀ x y, Reach p x y
def SingleUndo (p : A → X → X) := ∀ a, ∃ b, ∀ x, p b (p a x) = x

def Bijective (p : A → X → X) :=
  ∀ a, ∃ f : X → X, (∀ x, f (p a x) = x) ∧ ∀ x, p a (f x) = x

theorem SingleUndo.bijective (h : SingleUndo p) : Bijective p := by
  intro a
  obtain ⟨b,e⟩ := h a
  obtain ⟨c,d⟩ := h b
  refine ⟨p b,e,fun x => ?_⟩
  have same (z : X) : p a z = p c z := by rw [← d (p a z),e]
  rw [same,d]

/-- For commuting actions, a return from each one-step preparation
is already uniform on the entire orbit. -/
theorem exactIffReturnHome (comm : Commute p) :
    Exact p o ↔ ∀ a, Reach p (p a o) o := by
  constructor
  · intro h a
    obtain ⟨u,e⟩ := h a
    exact ⟨u,e o ⟨[],rfl⟩⟩
  intro h a
  obtain ⟨u,e⟩ := h a
  have move (w : List A) (b : A) (x : X) :
      run p w (p b x) = p b (run p w x) := by
    induction w generalizing x with
    | nil => rfl
    | cons c w ih => rw [run,comm c b,ih,run]
  have keep (w : List A) (x : X) (eq : run p (a::u) x = x) :
      run p (a::u) (run p w x) = run p w x := by
    induction w generalizing x with
    | nil => exact eq
    | cons b w ih =>
      change run p (a::u) (run p w (p b x)) = run p w (p b x)
      exact ih _ (by rw [move,eq])
  refine ⟨u,fun x hx => ?_⟩
  obtain ⟨w,rfl⟩ := hx
  exact keep w o e

/-- Even a return of the reading and the one-step increments restores
the whole state if the pair law holds and continuations separate states. -/
theorem exactIffObserved (h : PairLaw (channel p r o))
    (faithful : ∀ x y, Reach p o x → Reach p o y →
      (∀ w, r (run p w x) = r (run p w y)) → x = y) :
    Exact p o ↔ Returns p r o := by
  refine ⟨returnsOfUndo,?_⟩
  intro ret a
  obtain ⟨u,erase⟩ := (returnsIff h).mp ret a
  refine ⟨u,fun x hx => faithful _ _ (hx.more _) hx ?_⟩
  obtain ⟨w,rfl⟩ := hx
  intro z
  have e := (h.check _).mp erase w z
  simp only [channel,follow] at e
  omega

private theorem walks {x : X} (f : Int → X) (up down : A)
    (start : f 0 = x) (inc : ∀ i, p up (f i) = f (i+1))
    (dec : ∀ i, p down (f i) = f (i-1)) : ∀ i, Reach p x (f i) := by
  have origin : Reach p x (f 0) := ⟨[],start.symm⟩
  have plus (n : Nat) : Reach p x (f n) := by
    induction n with
    | zero => exact origin
    | succ n ih =>
      rw [Int.natCast_succ,← inc]
      exact ih.next up
  have minus (n : Nat) : Reach p x (f (-n)) := by
    induction n with
    | zero => exact origin
    | succ n ih =>
      rw [show -((n+1 : Nat) : Int) = -(n : Int)-1 by omega,← dec]
      exact ih.next down
  rintro (n|n)
  · exact plus n
  exact minus (n+1)

theorem shiftsConnected : Connected shift := by
  intro x y
  have e := walks (p := shift) (x := x) (fun i => x+i) true false (Int.add_zero x)
    (fun i => by simp only [shift,ite_true]; omega)
    (fun i => by simp only [shift,ite_false,Bool.false_eq_true]; omega) (y-x)
  rwa [show x+(y-x) = y by omega] at e

theorem shiftsCommute : Commute shift := by
  intro a b x
  cases a <;> cases b <;> simp only [shift,ite_true,ite_false,Bool.false_eq_true] <;> omega

theorem shiftsUndo : SingleUndo shift := fun a => ⟨!a,reversible a⟩

theorem mirrorConnected : Connected mirror := by
  intro x y
  have e := walks (p := mirror) (x := x) (fun i => x+i) (some true) (some false)
    (Int.add_zero x) (fun i => by simp only [mirror,shift,ite_true]; omega)
    (fun i => by simp only [mirror,shift,ite_false,Bool.false_eq_true]; omega) (y-x)
  rwa [show x+(y-x) = y by omega] at e

theorem mirrorUndo : SingleUndo mirror := by
  rintro (_|b)
  · exact ⟨none,Int.neg_neg⟩
  exact ⟨some (!b),reversible b⟩

namespace Counter
open DimensionProduct (operate productChannel combineExperiment)

abbrev Command := Bool ⊕ Unit
abbrev State := Int × Int
def tick (_ : Unit) (n : Int) := n+1
def step : Command → State → State := operate shift tick
def start : State := (0,0)
def total (x : State) := square x.1 + x.2
def first (x : State) := square x.1

theorem commute : Commute step := by
  rintro (a|a) (b|b) x
  · exact congrArg (fun z => (z,x.2)) (shiftsCommute a b x.1)
  all_goals rfl

theorem bijective : Bijective step := by
  rintro (b|u)
  · refine ⟨step (.inl (!b)),fun x => ?_,fun x => ?_⟩
    · simp only [step,operate,reversible]
    have e := reversible (!b) x.1
    rw [Bool.not_not] at e
    simp only [step,operate,e]
  exact ⟨fun x => (x.1,x.2-1),fun x => by simp [step,operate,tick],
    fun x => by simp [step,operate,tick]⟩

theorem advances (w : List Command) (x : State) : x.2 ≤ (run step w x).2 := by
  induction w generalizing x with
  | nil => exact Int.le_refl _
  | cons a w ih =>
    exact Int.le_trans (show x.2 ≤ (step a x).2 by
      cases a <;> simp only [step,operate,tick] <;> omega) (ih _)

theorem reachable (x : State) : Reach step start x ↔ 0 ≤ x.2 := by
  constructor
  · rintro ⟨w,rfl⟩
    exact advances w start
  obtain ⟨a,b⟩ := x
  intro h
  have base : Reach step start (a,0) :=
    walks (fun i => (i,0)) (.inl true) (.inl false) rfl (fun _ => rfl) (fun _ => rfl) a
  have all (n : Nat) : Reach step start (a,n) := by
    induction n with
    | zero => exact base
    | succ n ih => exact ih.next (.inr ())
  simpa only [Int.toNat_of_nonneg (show 0 ≤ b from h)] using all b.toNat

theorem noReturn : ¬ Returns step total start := by
  intro ret
  obtain ⟨u,e⟩ := ret (.inr ())
  have base := (e start ⟨[],rfl⟩).1
  let x := run step u (step (.inr ()) start)
  have inc : 1 ≤ x.2 := advances u _
  have lower : 0 ≤ square x.1 := by
    simpa [square,Int.pow_succ] using Int.sq_nonneg x.1
  change square x.1 + x.2 = 0 at base
  omega

theorem increments (b : Command) (x : State) :
    diff step b total x = match b with
      | .inl a => diff shift a square x.1
      | .inr _ => 1 := by
  cases b <;> simp only [diff,step,operate,total,tick] <;> omega

/-- All command functions have inverses, but the alphabet lacks a
decrement of the second register. The other three properties hold. -/
theorem withoutReturns :
    ¬ Returns step total start ∧ Ordered step total start ∧
    Closed step total start ∧ Storage step total start := by
  refine ⟨noReturn,?_,?_,⟨total,fun x hx => ⟨?_,fun _ => Int.le_refl _⟩⟩⟩
  · intro a b x y _ _ le
    rw [increments,increments] at le ⊢
    cases b with
    | inr => exact Int.le_refl _
    | inl b =>
      cases a with
      | inr => exact le
      | inl a =>
        exact orderedOfPair valid.toPairLaw a b _ _ (shiftsConnected 0 x.1)
          (shiftsConnected 0 y.1) le
  · intro b x y z _ _ _
    refine ⟨(x.1+y.1-z.1,0),(reachable _).mpr (Int.le_refl _),?_⟩
    rcases b with (b|b)
    · cases b <;> simp only [increments,squareIncrement,ite_true,ite_false,Bool.false_eq_true] <;>
        omega
    simp only [increments]
    omega
  have lower : 0 ≤ square x.1 := by
    simpa [square,Int.pow_succ] using Int.sq_nonneg x.1
  exact Int.add_nonneg lower ((reachable _).mp hx)

/-- Ignoring the second register restores the full experiment without
restoring the physical source. -/
theorem observedOnly :
    ¬ Exact step start ∧ WordResponse.Experiment (channel step first start) ∧
    Returns step first start := by
  have silent : WordResponse.Experiment (channel tick (fun _ => 0) 0) :=
    ⟨⟨rfl,fun _ _ _ => rfl⟩,⟨0,fun _ => Int.le_refl _⟩,
      fun _ => ⟨[],rfl,fun _ => rfl,fun _ => rfl⟩⟩
  have exp := combineExperiment valid silent
  rw [← productChannel] at exp
  simp only [Int.add_zero] at exp
  exact ⟨fun h => noReturn (returnsOfUndo h),exp,(experimentIff.mp exp).1⟩

end Counter

def downhill (x : Int) := -square x

/-- Reversing the sign preserves every order test (both comparisons
reverse), as well as closure and exact one-command undo. -/
theorem withoutStorage :
    Returns shift downhill 0 ∧ Ordered shift downhill 0 ∧ Closed shift downhill 0 ∧
    ¬ Storage shift downhill 0 := by
  obtain ⟨_,order,closed,_⟩ := experimentIff.mp valid
  have changeSign (a : Bool) (x : Int) : diff shift a downhill x = -diff shift a square x := by
    unfold diff downhill
    omega
  refine ⟨undo _,?_,?_,?_⟩
  · intro a b x y hx hy le
    rw [changeSign,changeSign,Int.neg_le_neg_iff] at le ⊢
    exact order a b y x hy hx le
  · intro b x y z hx hy hz
    obtain ⟨t,ht,e⟩ := closed b x y z hx hy hz
    refine ⟨t,ht,?_⟩
    simp only [changeSign,e]
    omega
  intro stock
  obtain ⟨floor,h⟩ := storageIff.mp stock
  have base : floor ≤ 0 := h []
  obtain ⟨w,e⟩ := shiftsConnected 0 (1-floor)
  have far := h w
  rw [channel,e] at far
  change floor ≤ -((1-floor)*(1-floor)) - 0 at far
  have le := Int.mul_le_mul_of_nonneg_left (show 1 ≤ 1-floor by omega)
    (show 0 ≤ 1-floor by omega)
  rw [Int.mul_one] at le
  omega

inductive Condition where
  | returns | ordered | closed | storage
  deriving DecidableEq

def Holds (p : A → X → X) (r : X → Int) (o : X) : Condition → Prop
  | .returns => Returns p r o
  | .ordered => Ordered p r o
  | .closed => Closed p r o
  | .storage => Storage p r o

/-- For each omission the other three tests pass on a deterministic
source with at most three bijective commands. Outside the return control
the action is transitive and exact inverse commands are offered. Outside
the order control the commands commute. -/
theorem independent (missing : Condition) :
    ∃ (A X : Type) (p : A → X → X) (r : X → Int) (o : X) (labels : List A),
      labels.length ≤ 3 ∧ (∀ a, a ∈ labels) ∧ Bijective p ∧
      (missing ≠ .returns → Connected p ∧ SingleUndo p) ∧
      (missing ≠ .ordered → Commute p) ∧
      ∀ c, Holds p r o c ↔ c ≠ missing := by
  cases missing with
  | returns =>
    obtain ⟨bad,b,c,d⟩ := Counter.withoutReturns
    refine ⟨_,_,Counter.step,Counter.total,Counter.start,[.inl false,.inl true,.inr ()],
      by decide,?_,Counter.bijective,fun ne => False.elim (ne rfl),fun _ => Counter.commute,?_⟩
    · rintro (a|u)
      · cases a <;> decide
      cases u; decide
    intro k
    cases k <;> simp [Holds,bad,b,c,d]
  | ordered =>
    obtain ⟨a,c,d,bad,_⟩ := withoutOrder
    refine ⟨_,_,mirror,square,0,[none,some false,some true],by decide,?_,mirrorUndo.bijective,
      fun _ => ⟨mirrorConnected,mirrorUndo⟩,fun ne => False.elim (ne rfl),?_⟩
    · rintro (_|b)
      · decide
      cases b <;> decide
    intro k
    cases k <;> simp [Holds,bad,a,c,d]
  | closed =>
    obtain ⟨_,_,a,b,d,bad,_⟩ := finiteAgreement 0
    refine ⟨_,_,shift,kink 0,0,[false,true],by decide,fun i => by cases i <;> decide,
      shiftsUndo.bijective,fun _ => ⟨shiftsConnected,shiftsUndo⟩,fun _ => shiftsCommute,?_⟩
    intro k
    cases k <;> simp [Holds,bad,a,b,d]
  | storage =>
    obtain ⟨a,b,c,bad⟩ := withoutStorage
    refine ⟨_,_,shift,downhill,0,[false,true],by decide,fun i => by cases i <;> decide,
      shiftsUndo.bijective,fun _ => ⟨shiftsConnected,shiftsUndo⟩,fun _ => shiftsCommute,?_⟩
    intro k
    cases k <;> simp [Holds,bad,a,b,c]

#print axioms exactIffReturnHome
#print axioms exactIffObserved
#print axioms Counter.reachable
#print axioms Counter.withoutReturns
#print axioms Counter.observedOnly
#print axioms withoutStorage
#print axioms independent
end OperationalNetwork.SourceIndependence
