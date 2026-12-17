import Std
set_option autoImplicit false

/-! First departure of the full state under homogeneous evolution.
A proper subdivision rules out a least departure. To get departure
below *every* positive bound we require arbitrarily fine subdivisions. -/
namespace OperationalNetwork.Inquiry.EventBoundary

variable {T X : Type}

/-- Nonnegative durations with strict linear precedence. No metric,
continuity or assumption about successors enters the order. -/
structure Clock (T : Type) where
  zero : T
  add : T → T → T
  zero_add : ∀ t, add zero t = t
  add_zero : ∀ t, add t zero = t
  assoc : ∀ r s t, add (add r s) t = add r (add s t)
  lt : T → T → Prop
  irrefl : ∀ t, ¬ lt t t
  trans : ∀ {r s t}, lt r s → lt s t → lt r t
  compare : ∀ s t, lt s t ∨ s = t ∨ lt t s
  initial : ∀ t, ¬ lt t zero

/-- The same state and elapsed duration always give the same result. -/
structure Flow (C : Clock T) (X : Type) where
  act : T → X → X
  start : ∀ x, act C.zero x = x
  compose : ∀ s t x, act (C.add s t) x = act t (act s x)

def Clock.First (C : Clock T) (event : T → Prop) (t : T) :=
  event t ∧ ∀ u, event u → t = u ∨ C.lt t u

def Clock.pieces (C : Clock T) (s : T) : Nat → T
  | 0 => C.zero
  | n+1 => C.add (C.pieces s n) s

def Clock.Refinable (C : Clock T) :=
  ∀ t, C.lt C.zero t → ∃ s n, C.lt s t ∧ C.pieces s n = t

def Clock.Fine (C : Clock T) :=
  ∀ t b, C.lt C.zero t → C.lt C.zero b → ∃ s n, C.lt s b ∧ C.pieces s n = t

variable {C : Clock T}

theorem refinable_of_halves
    (half : ∀ t, C.lt C.zero t → ∃ s, C.lt s t ∧ C.add s s = t) : C.Refinable := by
  intro t ht
  obtain ⟨s,hs,e⟩ := half t ht
  exact ⟨s,2,hs,by rw [Clock.pieces,Clock.pieces,Clock.pieces,C.zero_add,e]⟩

theorem Clock.Fine.refinable (fine : C.Fine) : C.Refinable :=
  fun t ht => fine t t ht ht

variable (F : Flow C X) {x : X} {t : T}

theorem Flow.positive (moves : F.act t x ≠ x) : C.lt C.zero t := by
  rcases C.compare C.zero t with h|rfl|h
  · exact h
  · exact False.elim (moves (F.start x))
  exact False.elim (C.initial _ h)

/-- A return after a whole duration need not be a return after a part.
The converse holds by induction even for irreversible dynamics. -/
theorem Flow.fixed_pieces {s : T} (fixed : F.act s x = x) (n : Nat) :
    F.act (C.pieces s n) x = x := by
  induction n with
  | zero => exact F.start x
  | succ n ih => rw [Clock.pieces,F.compose,ih,fixed]

theorem Flow.no_first (refine : C.Refinable) (x : X) (t : T) :
    ¬ C.First (fun s => F.act s x ≠ x) t := by
  rintro ⟨moves,first⟩
  obtain ⟨s,n,earlier,rfl⟩ := refine t (F.positive moves)
  rcases first s (fun e => moves (F.fixed_pieces e n)) with eq|lt
  · rw [eq] at earlier
    exact C.irrefl s earlier
  exact C.irrefl s (C.trans earlier lt)

theorem Flow.immediate (fine : C.Fine) (moves : F.act t x ≠ x) (b : T)
    (positive : C.lt C.zero b) : ∃ s, C.lt C.zero s ∧ C.lt s b ∧ F.act s x ≠ x := by
  obtain ⟨s,n,small,rfl⟩ := fine t b (F.positive moves) positive
  have part : F.act s x ≠ x := fun e => moves (F.fixed_pieces e n)
  exact ⟨s,F.positive part,small,part⟩

theorem Flow.rest (fine : C.Fine) {b : T} (positive : C.lt C.zero b)
    (quiet : ∀ s, C.lt s b → F.act s x = x) (t : T) : F.act t x = x := by
  rcases C.compare C.zero t with h|rfl|h
  · obtain ⟨s,n,small,rfl⟩ := fine t b h positive
    exact F.fixed_pieces (quiet s small) n
  · exact F.start x
  exact False.elim (C.initial _ h)

def ticks : Clock Nat where
  zero := 0
  add := Nat.add
  zero_add := Nat.zero_add
  add_zero := Nat.add_zero
  assoc := Nat.add_assoc
  lt := Nat.lt
  irrefl := Nat.lt_irrefl
  trans := Nat.lt_trans
  compare := Nat.lt_trichotomy
  initial := Nat.not_lt_zero

def iterate (step : X → X) : Flow ticks X where
  act := Nat.repeat step
  start _ := rfl
  compose s t x := by
    induction t with
    | zero => rfl
    | succ t ih => exact congrArg step ih

/-- Discrete iteration can have a first departure, always at the first tick. -/
theorem discrete (step : X → X) {n : Nat} (moves : Nat.repeat step n x ≠ x) :
    ticks.First (fun k => Nat.repeat step k x ≠ x) 1 := by
  have count : ticks.pieces 1 n = n := by
    clear moves
    induction n with
    | zero => rfl
    | succ n ih => rw [Clock.pieces,ih]; rfl
  constructor
  · intro fixed
    apply moves
    rw [← count]
    exact (iterate step).fixed_pieces (s := 1) (x := x) fixed n
  intro k hk
  cases k with
  | zero => exact False.elim (hk rfl)
  | succ k =>
    rcases Nat.eq_zero_or_pos k with rfl|pos
    · exact .inl rfl
    exact .inr (Nat.succ_lt_succ pos)

/-! A concrete divisible clock. Cross multiplication makes both addition
and comparison independent of the choice of fraction representative. -/
namespace Fractions

structure Fraction where
  num : Nat
  den : Nat
  pos : 0 < den

private theorem scale {a b c : Nat} (p : 0 < c) : a*c < b*c ↔ a < b := by
  refine ⟨fun h => ?_,fun h => Nat.mul_lt_mul_of_pos_right h p⟩
  rcases Nat.lt_or_ge a b with lt|le
  · exact lt
  exact False.elim (Nat.not_lt_of_ge (Nat.mul_le_mul_right _ le) h)

private theorem chain {r : Nat → Nat → Prop}
    (trans : ∀ {a b c}, r a b → r b c → r a c)
    (cancel : ∀ {a b c}, 0 < c → (r (a*c) (b*c) ↔ r a b))
    {a b c : Fraction} (h : r (a.num*b.den) (b.num*a.den))
    (k : r (b.num*c.den) (c.num*b.den)) : r (a.num*c.den) (c.num*a.den) := by
  apply (cancel b.pos).mp
  rw [Nat.mul_right_comm a.num,Nat.mul_right_comm c.num]
  have left := (cancel c.pos).mpr h
  rw [Nat.mul_right_comm b.num] at left
  exact trans left ((cancel a.pos).mpr k)

def same : Setoid Fraction where
  r a b := a.num*b.den = b.num*a.den
  iseqv := ⟨fun _ => rfl,fun e => Eq.symm e,fun {a b c} h k =>
    chain (r := Eq) Eq.trans
      (fun p => ⟨Nat.eq_of_mul_eq_mul_right p,fun e => congrArg (· * _) e⟩)
      (a := a) (b := b) (c := c) h k⟩

abbrev Duration := Quotient same
def q := Quotient.mk same

private theorem common {a c : Fraction} (b d : Fraction)
    (e : a.num*c.den = c.num*a.den) :
    a.num*b.den*(c.den*d.den) = c.num*d.den*(a.den*b.den) := by
  calc
    _ = a.num*c.den*(b.den*d.den) := by ac_rfl
    _ = _ := by rw [e]; ac_rfl

def before (s t : Duration) : Prop := Quotient.liftOn₂ s t
  (fun a b => a.num*b.den < b.num*a.den) (by
    intro a b c d h k
    apply propext
    rw [← scale (Nat.mul_pos c.pos d.pos),common (a := a) (c := c) b d h,
        Nat.mul_comm c.den d.den,common (a := b) (c := d) a c k,Nat.mul_comm b.den a.den]
    exact scale (Nat.mul_pos a.pos b.pos))

def plus (a b : Fraction) : Fraction :=
  ⟨a.num*b.den+b.num*a.den,a.den*b.den,Nat.mul_pos a.pos b.pos⟩

def add (s t : Duration) : Duration := Quotient.liftOn₂ s t
  (fun a b => q (plus a b)) (by
    intro a b c d h k
    apply Quotient.sound
    change (plus a b).num*(plus c d).den = (plus c d).num*(plus a b).den
    dsimp only [plus]
    rw [Nat.add_mul,Nat.add_mul,common (a := a) (c := c) b d h,Nat.mul_comm c.den d.den,
        common (a := b) (c := d) a c k,Nat.mul_comm b.den a.den])

def time : Clock Duration where
  zero := q ⟨0,1,by decide⟩
  add := add
  zero_add s := by
    refine Quotient.inductionOn s fun a => ?_
    change q (plus ⟨0,1,by decide⟩ a) = q a
    simp only [plus,Nat.zero_mul,Nat.zero_add,Nat.mul_one,Nat.one_mul]
  add_zero s := by
    refine Quotient.inductionOn s fun a => ?_
    change q (plus a ⟨0,1,by decide⟩) = q a
    simp only [plus,Nat.zero_mul,Nat.add_zero,Nat.mul_one]
  assoc s t u := by
    refine Quotient.inductionOn₃ s t u fun a b c => ?_
    change q (plus (plus a b) c) = q (plus a (plus b c))
    simp only [plus,Nat.add_mul,Nat.mul_assoc,Nat.add_assoc]
    simp only [Nat.mul_comm]
  lt := before
  irrefl s := Quotient.inductionOn s fun a => Nat.lt_irrefl (a.num*a.den)
  trans := by
    intro s t u
    exact Quotient.inductionOn₃ s t u fun a b c =>
      chain (r := Nat.lt) Nat.lt_trans scale (a := a) (b := b) (c := c)
  compare s t := by
    refine Quotient.inductionOn₂ s t fun a b => ?_
    rcases Nat.lt_trichotomy (a.num*b.den) (b.num*a.den) with h|h|h
    · exact .inl h
    · exact .inr (.inl (Quotient.sound h))
    exact .inr (.inr h)
  initial s := by
    refine Quotient.inductionOn s fun a => ?_
    change ¬ a.num*1 < 0*a.den
    rw [Nat.zero_mul]
    exact Nat.not_lt_zero _

private theorem pieces (a : Fraction) (n : Nat) :
    time.pieces (q a) n = q ⟨n*a.num,a.den,a.pos⟩ := by
  induction n with
  | zero =>
    apply Quotient.sound
    change 0*a.den = 0*a.num*1
    rw [Nat.zero_mul,Nat.zero_mul,Nat.zero_mul]
  | succ n ih =>
    rw [Clock.pieces,ih]
    apply Quotient.sound
    change (n*a.num*a.den+a.num*a.den)*a.den = (n+1)*a.num*(a.den*a.den)
    rw [Nat.succ_mul,← Nat.add_mul,Nat.mul_assoc]

/-- For t = a/d and bound b/e > 0 take n = a*e+1. Then
the equal part a/(d*n) is strictly smaller than b/e. -/
theorem fine : time.Fine := by
  intro t u
  refine Quotient.inductionOn₂ t u fun a b _ hb => ?_
  change 0*b.den < b.num*1 at hb
  rw [Nat.zero_mul,Nat.mul_one] at hb
  let n := a.num*b.den+1
  let s : Fraction := ⟨a.num,a.den*n,Nat.mul_pos a.pos (Nat.zero_lt_succ _)⟩
  refine ⟨q s,n,?_,?_⟩
  · change a.num*b.den < b.num*(a.den*n)
    exact Nat.lt_of_lt_of_le (Nat.lt_succ_self _) (Nat.le_trans
      (Nat.le_mul_of_pos_left n a.pos) (Nat.le_mul_of_pos_left _ hb))
  rw [pieces]
  apply Quotient.sound
  change n*a.num*a.den = a.num*(a.den*n)
  ac_rfl

def one := q ⟨1,1,by decide⟩

def translation : Flow time Duration where
  act t x := time.add x t
  start := time.add_zero
  compose s t x := (time.assoc x s t).symm

def signal (x : Duration) := time.lt x one

/-- The same trajectory departs arbitrarily early but its threshold
signal first changes at one. A delay in a readout need not be a
delay in the departure of the state driving the readout. -/
theorem contrast :
    (∀ b, time.lt time.zero b → ∃ s, time.lt time.zero s ∧ time.lt s b ∧
      translation.act s time.zero ≠ time.zero) ∧
    (∀ t, ¬ time.First (fun s => translation.act s time.zero ≠ time.zero) t) ∧
    time.First (fun s => signal (translation.act s time.zero) ≠ signal time.zero) one := by
  have orbit (t) : translation.act t time.zero = t := time.zero_add t
  have start : signal time.zero := Nat.zero_lt_succ 0
  have moved : translation.act one time.zero ≠ time.zero := by
    rw [orbit]
    intro e
    have h : time.lt time.zero one := start
    rw [e] at h
    exact time.irrefl _ h
  refine ⟨translation.immediate fine moved,translation.no_first fine.refinable time.zero,?_,?_⟩
  · simp only [orbit]
    exact fun e => time.irrefl one (Eq.mpr e start)
  intro s hit
  rw [orbit] at hit
  rcases time.compare one s with h|h|h
  · exact .inr h
  · exact .inl h
  exact False.elim (hit (propext ⟨fun _ => start,fun _ => h⟩))

end Fractions

end OperationalNetwork.Inquiry.EventBoundary
