import ActicaRenewalFeedback
import ActicaSourceSelection
import InquiryInheritance
set_option autoImplicit false

/-! Each founder has one inherited actuator and a raw resource selector.
Nothing in the transition asks if an observer identifies a source.
The two opposed contacts use the same rule and same alphabet for all
sources and all ways of wiring the readout. -/
namespace UHM.Source.Feedback
open OperationalNetwork.Inquiry.Brood
open Contact

variable {m : Table} {n B A : Nat}

structure Pair (n : Nat) where
  view : Nat → Fin (n+1)
  live : Nat → Bool

def badge (v : Fin (n+1)) := fun x => decide (x = v)
def bank (n : Nat) :=
  (fun _ => true) :: (fun _ => false) :: (List.finRange (n+1)).map badge

/-- A and A+1 are prepared before measuring. The two contacts are
independent of which observer is installed. -/
abbrev displayAt (m : Table) (A : Nat) (d : Pair n) :=
  display d.view (m A 0) (m (A+1) 1)

def census (m : Table) (A : Nat) (d : Pair n) (t : Nat) :=
  pair.total (displayAt m A d) (bank n) t

/-- Every existing copy needs the actual renewal at that age.
A failed production leaves no child at either port. -/
def line (m : Table) (A : Nat) (d : Pair n) (p : Fin (n+1) → Bool) : Nat → Nat
  | 0 => 1
  | t+1 => if d.live t then
      line m A d p t * pair.count (displayAt m A d) p else 0

def population (m : Table) (A : Nat) (d : Pair n) (t : Nat) :=
  ((bank n).map fun p => line m A d p t).sum

def Distinguished (m : Table) (A : Nat) (d : Pair n) :=
  d.view (m A 0) ≠ d.view (m (A+1) 1)

def Works (d : Pair n) := ∀ t, d.live t = true

def Expands (f : Nat → Nat) := Prevails f (fun _ => 1)

variable {d : Pair n}

theorem line_count (d : Pair n) (m : Table) (A : Nat) (p : Fin (n+1) → Bool) (t : Nat) :
    line m A d p t = if (List.range t).all d.live then
      (pair.count (displayAt m A d) p)^t else 0 := by
  induction t with
  | zero => simp [line]
  | succ t ih =>
    rw [line,ih,Nat.pow_succ,List.range_succ,List.all_append,List.all_cons,List.all_nil]
    cases (List.range t).all d.live <;> cases d.live t <;> simp

theorem population_at (d : Pair n) (m : Table) (A t : Nat) :
    population m A d t = if (List.range t).all d.live then census m A d t else 0 := by
  unfold population
  simp only [line_count]
  cases (List.range t).all d.live <;> simp [census,Bed.total]
  generalize bank n = xs
  induction xs with
  | nil => rfl
  | cons p ps ih => rw [List.map_cons,List.sum_cons,ih]

theorem extinction {t : Nat} (fail : d.live t = false) {z : Nat} (after : t < z) :
    population m A d z = 0 := by
  rw [population_at,ite_eq_right]
  exact fun all => Bool.false_ne_true
    (fail.symm.trans ((List.all_eq_true.mp all) t (List.mem_range.mpr after)))

theorem bound (same : ¬ Distinguished m A d) (t : Nat) :
    population m A d t ≤ n+1+1+1 := by
  have e := Decidable.byContradiction same
  rw [population_at]
  split
  · have b := pair.upper (displayAt m A d) (bank n) 1
      (fun p _ => Nat.le_of_eq (blind d.view _ _ e p)) t
    simpa only [census,bank,List.length_cons,List.length_map,List.length_finRange,
      Nat.one_pow,Nat.mul_one] using b
  exact Nat.zero_le _

theorem multiply (ok : Works d) (sep : Distinguished m A d) (t : Nat) :
    2^t ≤ population m A d t := by
  rw [population_at,ite_eq_left (List.all_eq_true.mpr fun a _ => ok a)]
  let v := d.view (m (A+1) 1)
  have member : badge v ∈ bank n := List.mem_cons_of_mem _ (List.mem_cons_of_mem _
    (List.mem_map.mpr ⟨v,List.mem_finRange _,rfl⟩))
  have two := (separate d.view (m A 0) (m (A+1) 1) (badge v)).mpr
    ⟨decide_eq_false sep,decide_eq_true rfl⟩
  have low := pair.lower (displayAt m A d) member t
  unfold displayAt at low
  rw [two] at low
  exact low

theorem wins {p q : Nat → Nat} (grow : ∀ t, 2^t ≤ p t) {N start : Nat}
    (stuck : ∀ t, start ≤ t → q t ≤ N) : Prevails p q := by
  intro k
  refine ⟨start+k*N,fun t late => ?_⟩
  exact Nat.lt_of_le_of_lt (Nat.mul_le_mul_left k (stuck t (by omega)))
    (Nat.lt_of_le_of_lt (by omega : k*N ≤ t) (Nat.lt_of_lt_of_le Nat.lt_two_pow_self (grow t)))

theorem expanding :
    Expands (population m A d) ↔ Works d ∧ Distinguished m A d := by
  constructor
  · intro winsAll
    constructor
    · intro t
      cases e : d.live t with
      | true => rfl
      | false =>
        obtain ⟨s,l⟩ := winsAll 0
        have l' := l (s+t+1) (by omega)
        rw [extinction e (by omega : t < s+t+1)] at l'
        exact False.elim (Nat.not_lt_zero _ l')
    intro same
    obtain ⟨s,l⟩ := winsAll (n+1+1+1)
    exact Nat.not_lt_of_ge (bound (fun neq => neq same) s)
      (by simpa only [Nat.mul_one] using l s (Nat.le_refl _))
  exact fun h => wins (multiply h.1 h.2) (start := 0) (N := 1) (fun _ _ => Nat.le_refl 1)

def Compatible (m : Table) (d : Pair n) := Works d ∧ Identifies d.view m

theorem detects (h : Candidate 0 m) (fw : Forward m) (wide : n ≤ A)
    (comp : LawInterval.Congruent (dyn m) (kernel d.view)) :
    Distinguished m A d ↔ Identifies d.view m := by
  obtain ⟨k,le,cut⟩ := finite_shape h fw _ comp
  obtain ⟨_,_,scale⟩ := h.tested
  have shift := scale.shift A 0
  rw [identifiable cut h fw,← lower h (Nat.le_trans le wide)]
  unfold Distinguished
  rw [shift,Ne,cut]
  constructor <;> intro hyp <;> omega

theorem selection (h : Candidate 0 m) (fw : Forward m) (wide : n ≤ A)
    (comp : LawInterval.Congruent (dyn m) (kernel d.view)) :
    Expands (population m A d) ↔ Compatible m d := by
  rw [expanding,detects h fw wide comp]
  rfl

/-- Direct comparison, allowing different raw sources and alphabets.
The loser has an actual loss or is unable to resolve its own law. -/
theorem preference {g : Table} {N : Nat} {other : Pair N}
    (h : Candidate 0 m) (fw : Forward m) (w : n ≤ A)
    (c : LawInterval.Congruent (dyn m) (kernel d.view)) (good : Compatible m d)
    (u : Candidate 0 g) (fg : Forward g) (v : N ≤ A)
    (r : LawInterval.Congruent (dyn g) (kernel other.view))
    (bad : (∃ t, other.live t = false) ∨ ¬ Identifies other.view g) :
    Prevails (population m A d) (population g A other) := by
  have grow := multiply good.1 ((detects h fw w c).mpr good.2)
  rcases bad with ⟨t,fail⟩|same
  · exact wins grow (start := t+1) (N := 0)
      (fun _ late => Nat.le_of_eq (extinction fail late))
  exact wins grow (start := 0) fun t _ => bound (fun a => same ((detects u fg v r).mp a)) t

/-- A different physical wiring. Both ports accept the same orientation.
With successful production even the constant response occupies both. -/
def parallel : Bed Bool Bool Unit :=
  { pair with slots := fun _ turn => if turn then [()] else [] }

def parallelCount (m : Table) (A : Nat) (d : Pair n) :=
  parallel.total (displayAt m A d) (bank n)

theorem no_selection {N : Nat} {g : Table} (a : Pair n) (b : Pair N) :
    ¬ Prevails (parallelCount m A a) (parallelCount g A b) := by
  intro win
  obtain ⟨s,larger⟩ := win (bank n).length
  have upper := parallel.upper (displayAt m A a) (bank n) 2 (fun p _ => by
    simp only [parallel,Bed.count,Bed.children,pair,List.flatMap_cons,List.flatMap_nil]
    split <;> split <;> decide) s
  have lower := parallel.lower (displayAt g A b)
    (show (fun _ => true) ∈ bank N from List.mem_cons_self) s
  have two : parallel.count (displayAt g A b) (fun _ => true) = 2 := rfl
  rw [two] at lower
  exact Nat.not_lt_of_ge (Nat.le_trans upper (Nat.mul_le_mul_left _ lower))
    (larger s (Nat.le_refl _))

/-- Two physical outputs sampled after T additional renewals. No rewind
or access to an unbounded stage counter is built into the raw report. -/
def delayed (m : Table) (T : Nat) (i j : Nat) := play m i j (T+1)

theorem deadline {T : Nat} (h : Motion m B)
    (late : B*(A+1) ≤ T) {k : Nat}
    (cut : ∀ i j, d.view i = d.view j ↔ min i k = min j k) :
    Expands (population (delayed m T) A d) ↔
      Works d ∧ effective m B A 0 + T < k := by
  have a := h.stable A 0 T (by simpa only [Nat.sub_zero] using late)
  have b := h.stable (A+1) 1 T (by simpa using late)
  have shift := (h.scale (show 1 < 2 by decide)).shift A 0
  rw [expanding]
  apply and_congr_right
  intro _
  unfold Distinguished delayed
  rw [a,b,shift,Ne,cut]
  constructor <;> intro lt <;> omega

theorem expires {T : Nat} (h : Motion m B) (lag : Tracks m 0 1)
    (wide : n ≤ A) (late : B*(A+1) ≤ T)
    (comp : LawInterval.Congruent (dyn (effective m B)) (kernel d.view)) :
    ¬ Expands (population (delayed m T) A d) := by
  obtain ⟨k,le,eq⟩ := finite_shape (h.candidate lag) h.fw _ comp
  have wait := Nat.mul_le_mul_right (A+1) (show 1 ≤ B from h.width)
  rw [Nat.one_mul] at wait
  intro win
  have := ((deadline h late eq).mp win).2
  omega

end UHM.Source.Feedback
