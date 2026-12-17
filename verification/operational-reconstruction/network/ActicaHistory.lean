import ActicaReach
import ActicaAutonomy
set_option autoImplicit false

/-! The history of a line contains only tests of equality between its
own readings. No comparison between two different alphabets is made. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy
variable {B C X I : Type}

def Same (f : Nat → B) (g : Nat → C) :=
  ∀ i j, f i = f j ↔ g i = g j

def Prefix (f : Nat → B) (g : Nat → C) (n : Nat) :=
  ∀ i j, i < n → j < n → (f i = f j ↔ g i = g j)

section
variable [DecidableEq B] [DecidableEq C] (f : Nat → B) (g : Nat → C)

/-- Append one comparison with the newest sample. The polarity
(repeated before fresh) is a convention, independent of port names. -/
def row (f : Nat → B) (t h : Nat) : Nat → Nat
  | 0 => h
  | j+1 => 2 * row f t h j + if f j = f t then 0 else 1

def code (f : Nat → B) : Nat → Nat
  | 0 => 0
  | t+1 => row f t (code f t) t

theorem rowEq (t a b n : Nat) :
    row f t a n = row g t b n ↔ a = b ∧ ∀ j < n, (f j = f t ↔ g j = g t) := by
  induction n with
  | zero => exact ⟨fun e => ⟨e,fun _ lt => False.elim (Nat.not_lt_zero _ lt)⟩,And.left⟩
  | succ n ih =>
    have pair : row f t a (n+1) = row g t b (n+1) ↔
        row f t a n = row g t b n ∧ (f n = f t ↔ g n = g t) := by
      rw [row,row]
      by_cases p : f n = f t <;> by_cases q : g n = g t
      · rw [ite_eq_left p,ite_eq_left q,and_iff_left (iff_of_true p q)]; constructor <;> intro <;> omega
      · rw [ite_eq_left p,ite_eq_right q]
        exact iff_of_false (by omega) (fun h => q (h.2.mp p))
      · rw [ite_eq_right p,ite_eq_left q]
        exact iff_of_false (by omega) (fun h => p (h.2.mpr q))
      · rw [ite_eq_right p,ite_eq_right q,and_iff_left (iff_of_false p q)]; constructor <;> intro <;> omega
    rw [pair,ih]
    constructor
    · rintro ⟨⟨e,r⟩,l⟩
      refine ⟨e,fun i h => ?_⟩
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ h) with m|rfl
      · exact r i m
      exact l
    rintro ⟨e,r⟩
    exact ⟨⟨e,fun i h => r i (Nat.lt_succ_of_lt h)⟩,r n (Nat.lt_succ_self _)⟩

theorem codeEq (n : Nat) : code f n = code g n ↔ Prefix f g n := by
  induction n with
  | zero => exact ⟨fun _ _ _ lt => False.elim (Nat.not_lt_zero _ lt),fun _ => rfl⟩
  | succ n ih =>
    rw [code,code,rowEq,ih]
    constructor
    · rintro ⟨old,last⟩ i j r s
      rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ r) with a|rfl <;>
        rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ s) with b|rfl
      · exact old i j a b
      · exact last i a
      · exact ⟨fun e => ((last j b).mp e.symm).symm,fun e => ((last j b).mpr e.symm).symm⟩
      exact iff_of_true rfl rfl
    intro p
    exact ⟨fun i j a b => p i j (Nat.lt_succ_of_lt a) (Nat.lt_succ_of_lt b),
      fun i a => p i n (Nat.lt_succ_of_lt a) (Nat.lt_succ_self _)⟩

theorem prior (n m : Nat) (lt : n ≤ m) (e : code f n < code g n) :
    code f m < code g m := by
  have ext (t a b : Nat) (p : a < b) (k : Nat) : row f t a k < row g t b k := by
    induction k with
    | zero => exact p
    | succ k ih => rw [row,row]; split <;> split <;> omega
  induction lt with
  | refl => exact e
  | step _ ih => exact ext _ _ _ ih _

theorem codeIff : (∀ n, code f n = code g n) ↔ Same f g := by
  constructor
  · intro e i j
    exact (codeEq f g _).mp (e (i+j+1)) i j (by omega) (by omega)
  exact fun h n => (codeEq f g _).mpr fun i j _ _ => h i j
end

/-- A finite hidden state bounds how long even coarsened readings
need to be watched. The same finite run drives both observers. -/
theorem revisit [DecidableEq X] (states : List X) (full : ∀ x, x ∈ states)
    (T : X → X) (x : X) (n : Nat) :
    ∃ j < states.length, run T j x = run T n x := by
  have trace (w : List Unit) (y : X) :
      Bond.effect y (fun _ : Unit => T) w = run T w.length y := by
    induction w generalizing y with
    | nil => rfl
    | cons p w ih => exact ih (T y)
  obtain ⟨v,size,e⟩ := Bond.shortenStrict full x (fun _ : Unit => T) (List.replicate n ())
  rw [trace,trace,List.length_replicate] at e
  exact ⟨_,size,e⟩

def see (T : X → X) (x : X) (f : X → B) (n : Nat) := f (run T n x)

theorem horizon [DecidableEq X] [DecidableEq B] [DecidableEq C]
    (states : List X) (full : ∀ x, x ∈ states)
    (T : X → X) (x : X) (f : X → B) (g : X → C) :
    code (see T x f) states.length = code (see T x g) states.length ↔
    Same (see T x f) (see T x g) := by
  rw [codeEq]
  constructor
  · intro p i j
    obtain ⟨a,ha,r⟩ := revisit states full T x i
    obtain ⟨b,hb,s⟩ := revisit states full T x j
    unfold see
    rw [← r,← s]
    exact p a b ha hb
  exact fun h i j _ _ => h i j

#print axioms rowEq
#print axioms codeEq
#print axioms codeIff
#print axioms prior
#print axioms horizon
end OperationalNetwork.Actica.Temporal
