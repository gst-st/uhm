import SourceExchange
set_option autoImplicit false

/-!
Each improvement appends a finite program to the current history.
A program cancelling the row of a history need not cancel its reading.
The residual offset is enough to transport a local floor to every word.
-/
namespace OperationalNetwork.SourceDescent
open SourceExchange
open ResponseOrigin
open WordResponse (PairLaw effect)

variable {A X : Type} {p : A → X → X} {r : X → Int} {o : X} {q : List A → Int}

def Minimum (q : List A → Int) := ∃ w, ∀ u, q w ≤ q (w ++ u)

def execution (w : List A) (blocks : Nat → List A) : Nat → List A
  | 0 => w
  | n+1 => execution w blocks n ++ blocks n

/-- Positive termination supplies an index where strict descent fails. -/
def Stops (q : List A → Int) :=
  ∀ w blocks, ∃ n, q (execution w blocks n) ≤ q (execution w blocks (n+1))

def NoInfinite (q : List A → Int) :=
  ∀ w blocks, ¬ ∀ n, q (execution w blocks (n+1)) < q (execution w blocks n)

theorem stopsOfLower (h : Lower q) : Stops q := by
  obtain ⟨floor,safe⟩ := h
  intro w blocks
  let f := fun n => q (execution w blocks n)
  suffices all : ∀ k : Nat, ∀ n, f n - floor ≤ k → ∃ j, f j ≤ f (j+1) from
    all (f 0 - floor).toNat 0 (by omega)
  intro k
  induction k with
  | zero =>
    intro n bound
    have lo : floor ≤ f (n+1) := safe _
    exact ⟨n,by omega⟩
  | succ k ih =>
    intro n bound
    by_cases e : f n ≤ f (n+1)
    · exact ⟨n,e⟩
    exact ih (n+1) (by omega)

theorem Stops.noInfinite (h : Stops q) : NoInfinite q := by
  intro w blocks fall
  obtain ⟨n,e⟩ := h w blocks
  exact Int.not_le_of_gt (fall n) e

/-- Concatenate the home programs in reverse order. Only their rows
of future corrections are known to vanish. -/
theorem cancelRow (h : PairLaw q) (home : ∀ a, ∃ u, Restored q (a::u)) (w : List A) :
    ∃ v, ∀ z, effect q (w ++ v) z = 0 := by
  induction w with
  | nil => exact ⟨[],fun z => by simp [effect,h.zero]⟩
  | cons a w ih =>
    obtain ⟨v,ev⟩ := ih
    obtain ⟨u,eu⟩ := home a
    refine ⟨v ++ u,fun z => ?_⟩
    have zero : effect q ([a] ++ u) z = 0 := eu.row h z
    rw [h.left] at zero
    change effect q ([a] ++ (w ++ (v ++ u))) z = _
    rw [← List.append_assoc w v,h.left,h.left (w ++ v),ev,Int.zero_add,zero]

theorem lowerOfMinimum (h : PairLaw q) (home : ∀ a, ∃ u, Restored q (a::u))
    (stop : Minimum q) : Lower q := by
  obtain ⟨w,best⟩ := stop
  obtain ⟨v,back⟩ := cancelRow h home w
  refine ⟨q w - q (w ++ v),fun z => ?_⟩
  have e := back z
  unfold effect at e
  have le := best (v ++ z)
  rw [← List.append_assoc] at le
  omega

theorem fromMinimum (exchange : Exchange p r o) (home : Home p r o)
    (stop : Minimum (channel p r o)) :
    WordResponse.Experiment (channel p r o) :=
  SourceExchange.experimentIff.mpr
    ⟨exchange,home,lowerOfMinimum (exchangeIff.mp exchange) home.tests stop⟩

/-- The same stopping point is globally minimal once the experiment
has been reconstructed. -/
theorem global (exchange : Exchange p r o) (home : Home p r o)
    (w : List A) (stop : ∀ u, channel p r o w ≤ channel p r o (w ++ u)) :
    ∀ z, channel p r o w ≤ channel p r o z := by
  obtain ⟨v,back⟩ := (fromMinimum exchange home ⟨w,stop⟩).inverse w
  intro z
  have eq := back [] z
  simp only [List.nil_append,List.append_assoc] at eq
  exact Int.le_trans (stop (v ++ z)) (Int.le_of_eq eq)

/-- An explicit search procedure, when available. It may propose any
strict improvement. A failed proposal must certify optimality against
all finite continuation programs. -/
structure Search (q : List A → Int) where
  next : List A → List A
  certifies : ∀ w, q w ≤ q (w ++ next w) → ∀ u, q w ≤ q (w ++ u)

def history (s : Search q) : Nat → List A
  | 0 => []
  | n+1 => history s n ++ s.next (history s n)

theorem Search.trace (s : Search q) (n : Nat) :
    execution [] (fun i => s.next (history s i)) n = history s n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [execution,ih]; rfl

theorem Search.minimum (s : Search q) (stop : Stops q) : Minimum q := by
  obtain ⟨n,halt⟩ := stop [] (fun i => s.next (history s i))
  rw [s.trace,s.trace] at halt
  exact ⟨history s n,s.certifies _ halt⟩

theorem lowerIffStops (exchange : Exchange p r o) (home : Home p r o)
    (s : Search (channel p r o)) :
    Lower (channel p r o) ↔ Stops (channel p r o) :=
  ⟨stopsOfLower,fun stop => (fromMinimum exchange home (s.minimum stop)).bounded⟩

theorem lowerIffMinimum (exchange : Exchange p r o) (home : Home p r o)
    (s : Search (channel p r o)) :
    Lower (channel p r o) ↔ Minimum (channel p r o) :=
  ⟨fun low => s.minimum (stopsOfLower low),fun stop => (fromMinimum exchange home stop).bounded⟩

/-- Mere exclusion of an infinite descent already propagates the
home tests. A negative column would exhibit an explicit infinite run
of the same restored program. No selection of improvements is needed. -/
theorem column (h : PairLaw q) (stop : NoInfinite q) {d : List A}
    (test : Restored q d) (w : List A) : 0 ≤ effect q w d := by
  let blocks := fun _ : Nat => d
  have eq (n : Nat) : effect q (execution w blocks n) d = effect q w d := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change effect q (execution w blocks n ++ d) d = _
      rw [h.left,test.row h,Int.add_zero,ih]
  apply Int.le_of_not_gt
  intro neg
  apply stop w blocks
  intro n
  change q (execution w blocks n ++ d) < q (execution w blocks n)
  have e := eq n
  rw [effect,test.1] at e
  omega

theorem returnsOfNoInfinite (exchange : Exchange p r o) (home : Home p r o)
    (stop : NoInfinite (channel p r o)) : Returns p r o := by
  have h := exchangeIff.mp exchange
  apply (returnsIff h).mpr
  intro a
  obtain ⟨u,test⟩ := home.tests a
  refine ⟨u,test.1,fun b => ?_,test.2⟩
  obtain ⟨v,ok⟩ := home.tests b
  have e : effect (channel p r o) ([b] ++ v) (a::u) = 0 := ok.row h _
  rw [h.left] at e
  have := column h stop test [b]
  have := column h stop test v
  have zero : effect (channel p r o) [b] (a::u) = 0 := by omega
  rw [effect,test.1,List.cons_append,List.nil_append] at zero
  omega

/-- Negative termination alone gives a double negation in constructive
logic. Positive termination in lowerIffStops is a separate statement. -/
theorem negativeIff (exchange : Exchange p r o) (home : Home p r o)
    (s : Search (channel p r o)) :
    NoInfinite (channel p r o) ↔ ¬ ¬ Lower (channel p r o) := by
  constructor
  · intro stop no
    apply stop [] (fun i => s.next (history s i))
    intro n
    rw [s.trace,s.trace]
    apply Int.lt_of_not_ge
    intro halt
    exact no ((lowerIffMinimum exchange home s).mpr ⟨history s n,s.certifies _ halt⟩)
  intro nn w blocks fall
  exact nn (fun low => (stopsOfLower low).noInfinite w blocks fall)

#print axioms stopsOfLower
#print axioms fromMinimum
#print axioms global
#print axioms lowerIffStops
#print axioms lowerIffMinimum
#print axioms returnsOfNoInfinite
#print axioms negativeIff
end OperationalNetwork.SourceDescent
