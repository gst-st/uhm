import ResponseLocality
set_option autoImplicit false

/-! Online reconstruction by a tally and one prospective increment
per command. The two tables are read off experiments. The meter is an
equivalent realization of the pair law, not an assumption about the
hidden state or a preassigned spatial embedding. -/
namespace OperationalNetwork.WordResponse

variable {A : Type} {q : List A → Int}

structure Meter (A : Type) where
  tally : Int
  next : A → Int

def start (q : List A → Int) : Meter A := ⟨0,fun i => q [i]⟩

def step (q : List A → Int) (a : A) (s : Meter A) : Meter A :=
  ⟨s.tally + s.next a, fun b => s.next b + effect q [a] [b]⟩

def drive (q : List A → Int) (s : Meter A) (w : List A) :=
  w.foldl (fun t a => step q a t) s

def trace (q : List A → Int) (w : List A) := drive q (start q) w

def predict (q : List A → Int) (w : List A) := (trace q w).tally

theorem append (q : List A → Int) (x y : List A) :
    trace q (x ++ y) = drive q (trace q x) y := List.foldl_append

theorem advance (q : List A → Int) (x : List A) (b : A) :
    trace q (x ++ [b]) = step q b (trace q x) := by rw [append];rfl

theorem nextGap (q : List A → Int) (b : A) (x : List A) (s t : Meter A) :
    (drive q s x).next b - (drive q t x).next b = s.next b - t.next b := by
  induction x generalizing s t with
  | nil => rfl
  | cons i x ih =>
    change (drive q (step q i s) x).next b - (drive q (step q i t) x).next b = _
    rw [ih]
    simp only [step]
    omega

theorem contrast (q : List A → Int) (a b : A) (x : List A) :
    predict q (a :: (x ++ [b])) - predict q (a :: x) -
    predict q (x ++ [b]) + predict q x = effect q [a] [b] := by
  have g := nextGap q b x (step q a (start q)) (start q)
  change (trace q (a :: x)).next b - (trace q x).next b =
      (start q).next b + effect q [a] [b] - (start q).next b at g
  change predict q ((a :: x) ++ [b]) - _ - _ + _ = _
  unfold predict
  rw [advance,advance]
  simp only [step]
  omega

theorem PairLaw.next (h : PairLaw q) (x : List A) (a b : A) :
    q (x ++ [a] ++ [b]) - q (x ++ [a]) =
      q (x ++ [b]) - q x + effect q [a] [b] := by
  have e := h.suffix x [a] b
  unfold effect at *
  omega

theorem PairLaw.exact (h : PairLaw q) (w : List A) :
    predict q w = q w ∧ ∀ a, (trace q w).next a = q (w ++ [a]) - q w := by
  suffices rev : ∀ v : List A, predict q v.reverse = q v.reverse ∧
      ∀ a, (trace q v.reverse).next a = q (v.reverse ++ [a]) - q v.reverse by
    simpa only [List.reverse_reverse] using rev w.reverse
  intro v
  induction v with
  | nil => simp [predict,trace,drive,start,h.zero]
  | cons a v ih =>
    obtain ⟨value,next⟩ := ih
    unfold predict at *
    rw [List.reverse_cons,advance]
    constructor
    · simp only [step,value,next]
      omega
    intro b
    exact (congrArg (· + effect q [a] [b]) (next b)).trans (h.next _ a b).symm

theorem meterIff (q : List A → Int) : PairLaw q ↔ ∀ w, predict q w = q w := by
  constructor
  · exact fun h w => (h.exact w).1
  intro ok
  refine ⟨(ok []).symm,fun a b w => ?_⟩
  simpa only [ok] using contrast q a b w

/-- The tally is redundant for future equivalence when cancellation
and boundedness hold. Equality of all prospective increments suffices. -/
theorem Experiment.memory (h : Experiment q) (x y : List A) :
    (∀ a, (trace q x).next a = (trace q y).next a) ↔ ∀ z, q (x ++ z) = q (y ++ z) := by
  rw [← h.singleProbes]
  apply forall_congr'
  intro a
  rw [(h.exact x).2,(h.exact y).2]
  unfold effect
  constructor <;> intro eq <;> omega

/-- A reversible finite register can pass every cancellation test and
still lie outside the regime. -/
def toggle (w : List Unit) : Int := ↑(w.length % 2)

theorem toggleControl :
    (∀ w, 0 ≤ toggle w) ∧ (∀ a, Erases toggle [a,a]) ∧
    toggle [()] = 1 ∧ ¬ PairLaw toggle := by
  refine ⟨fun _ => Int.natCast_nonneg _,?_,rfl,?_⟩
  · intro a
    simp only [Erases,toggle,List.length_append,List.length_cons,List.length_nil]
    exact ⟨by decide,fun _ => trivial,fun _ => trivial⟩
  intro h
  have e := h.ends () () [()]
  exact (by decide : toggle [(),(),()] - toggle [(),()] - toggle [(),()] + toggle [()] ≠
    effect toggle [()] [()]) e

#print axioms meterIff
#print axioms Experiment.memory
#print axioms toggleControl
end OperationalNetwork.WordResponse
