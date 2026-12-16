import ActicaAutonomy
import ActicaTail
set_option autoImplicit false

/-! Selection by locally observed error pulses. The state is never
reset, even at a change of pointer. Credits count errors, not elapsed
time. The census and a successful pointer occur only in the proof. -/
namespace OperationalNetwork.Actica.Pulse
open Autonomy
variable {S P : Type} (states : List S) (full : ∀ x, x ∈ states)
  (F : P → S → S) (error : P → S → Bool) (turn : P → P) (h : Nat)

def step : P × Nat × S → P × Nat × S
  | (p,c,x) =>
    let y := F p x
    if error p x then
      match c with
      | 0 => (turn p,h,y)
      | c+1 => (p,c,y)
    else (p,c,y)

local notation "T" => step F error turn h

/-- After at most b steps the pointer and budget stay fixed, and
no further error is observed. The plant may continue to evolve. -/
def Fixed (s : P × Nat × S) (b : Nat) :=
  ∃ q d, ∀ k ≥ b, let z := run T k s; z.1 = q ∧ z.2.1 = d ∧ error z.1 z.2.2 = false

private theorem pull {s : P × Nat × S} {a b t : Nat}
    (fixed : Fixed F error turn h (run T a s) b) (le : a+b ≤ t) :
    Fixed F error turn h s t := by
  obtain ⟨q,d,ok⟩ := fixed
  refine ⟨q,d,fun k late => ?_⟩
  have yes := ok (k-a) (by omega)
  rwa [← append,Nat.add_sub_of_le (by omega : a ≤ k)] at yes

theorem prefixRun (p : P) (c : Nat) (x : S) (n : Nat)
    (silent : ∀ i < n, error p (run (F p) i x) = false) :
    run T n (p,c,x) = (p,c,run (F p) n x) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [append,ih (fun i lt => silent i (Nat.lt_succ_of_lt lt)),append]
    have eq := silent n (Nat.lt_succ_self _)
    change step F error turn h (p,c,run (F p) n x) = (p,c,F p (run (F p) n x))
    simp only [step,eq,Bool.false_eq_true,↓reduceIte]

theorem quiet (p : P) (c : Nat) (x : S)
    (silent : ∀ i, error p (run (F p) i x) = false) :
    Fixed F error turn h (p,c,x) 0 := by
  refine ⟨p,c,fun k _ => ?_⟩
  rw [prefixRun F error turn h p c x k (fun i _ => silent i)]
  exact ⟨rfl,rfl,silent k⟩

private theorem search (f : Nat → Bool) (n : Nat) :
    (∀ i < n, f i = false) ∨ ∃ i < n, (∀ j < i, f j = false) ∧ f i = true := by
  induction n with
  | zero => exact .inl fun i lt => False.elim (Nat.not_lt_zero _ lt)
  | succ n ih =>
    rcases ih with before|⟨i,lt,pre,hit⟩
    · cases test : f n with
      | false =>
        left
        intro i lt
        rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with small|rfl
        · exact before i small
        exact test
      | true => exact .inr ⟨n,Nat.lt_succ_self _,before,test⟩
    exact .inr ⟨i,Nat.lt_succ_of_lt lt,pre,hit⟩

include full in
/-- If a pulse occurs under a fixed pointer the first one is early.
This avoids a classical all-time case split. -/
private theorem first (p : P) (x : S) :
    (∀ i, error p (run (F p) i x) = false) ∨
    ∃ i < states.length, (∀ j < i, error p (run (F p) j x) = false) ∧
      error p (run (F p) i x) = true := by
  rcases search (fun i => error p (run (F p) i x)) states.length with short|hit
  · left
    obtain ⟨a,b,lt,le,eq⟩ := Tail.repeatVisit states full (fun i => run (F p) i x)
    intro i
    induction i using Nat.strongRecOn with
    | ind i ih =>
      rcases Nat.lt_or_ge i states.length with small|late
      · exact short i small
      have tie := congrArg (run (F p) (i-b)) eq
      rw [← append,← append,Nat.add_sub_of_le (by omega : b ≤ i)] at tie
      rw [← tie]
      exact ih _ (by omega)
  exact .inr hit

include full in
/-- One attempt either settles or passes control to the next pointer
with fresh credits. Error-free stretches never replenish the budget. -/
theorem attempt (p : P) (c : Nat) (x : S) :
    Fixed F error turn h (p,c,x) ((c+1)*states.length) ∨
    ∃ t y, t ≤ (c+1)*states.length ∧ run T t (p,c,x) = (turn p,h,y) := by
  induction c generalizing x with
  | zero =>
    rcases first states full F error p x with silent|⟨i,lt,before,hit⟩
    · exact .inl (pull F error turn h (a := 0) (quiet F error turn h p 0 x silent)
        (Nat.zero_le _))
    right
    refine ⟨i+1,F p (run (F p) i x),by simp only [Nat.zero_add,Nat.one_mul]; exact lt,?_⟩
    rw [append,prefixRun F error turn h p 0 x i before]
    simp [run,step,hit]
  | succ c ih =>
    rcases first states full F error p x with silent|⟨i,lt,before,hit⟩
    · exact .inl (pull F error turn h (a := 0) (quiet F error turn h p (c+1) x silent)
        (Nat.zero_le _))
    have fired : run T (i+1) (p,c+1,x) = (p,c,F p (run (F p) i x)) := by
      rw [append,prefixRun F error turn h p (c+1) x i before]
      simp [run,step,hit]
    rw [Nat.succ_mul (c+1)]
    rcases ih (F p (run (F p) i x)) with stay|⟨t,y,le,change⟩
    · left
      rw [← fired] at stay
      exact pull F error turn h stay (by omega)
    exact .inr ⟨i+1+t,y,by omega,by rw [append,fired,change]⟩

variable (g : P) (reachable : ∀ p, ∃ n, run turn n p = g)
    (clean : ∀ x n, h ≤ n → error g (run (F g) n x) = false)

include clean in
/-- Before h ticks a correctly loaded pointer cannot rotate. After
that interval its own error signal has gone quiet. -/
theorem retained (x : S) : Fixed F error turn h (g,h,x) h := by
  have early (n : Nat) (small : n ≤ h) :
      ∃ d, h ≤ d+n ∧ run T n (g,h,x) = (g,d,run (F g) n x) := by
    induction n with
    | zero => exact ⟨h,Nat.le_refl _,rfl⟩
    | succ n ih =>
      obtain ⟨d,le,eq⟩ := ih (Nat.le_of_succ_le small)
      rw [append,eq,append]
      cases d with
      | zero =>
        rw [Nat.zero_add] at le
        exact False.elim (Nat.not_succ_le_self n (Nat.le_trans small le))
      | succ d =>
        cases pulse : error g (run (F g) n x) with
        | false => exact ⟨d+1,Nat.le_succ_of_le le,by simp [run,step,pulse]⟩
        | true => exact ⟨d,by rw [Nat.add_succ,← Nat.succ_add]; exact le,by simp [run,step,pulse]⟩
  obtain ⟨d,_,eq⟩ := early h (Nat.le_refl _)
  apply pull F error turn h (a := h) (b := 0) _ (Nat.le_refl h)
  rw [eq]
  apply quiet F error turn h
  intro k
  rw [← append]
  exact clean x _ (Nat.le_add_right _ _)

include full clean in
theorem fresh (n : Nat) (p : P) (x : S) (path : run turn n p = g) :
    Fixed F error turn h (p,h,x) (n*((h+1)*states.length) + h) := by
  induction n generalizing p x with
  | zero =>
    change p = g at path
    rw [path,Nat.zero_mul,Nat.zero_add]
    exact retained F error turn h g clean x
  | succ n ih =>
    rw [Nat.succ_mul]
    rcases attempt states full F error turn h p h x with fixed|⟨t,y,le,change⟩
    · exact pull F error turn h (a := 0) fixed (by omega)
    have next := ih (turn p) y path
    rw [← change] at next
    exact pull F error turn h next (by omega)

include full clean in
/-- The first credit may be corrupt, even when the pointer is good.
The path from its successor is charged only if a rotation is needed. -/
theorem bounded (n : Nat) (p : P) (c : Nat) (x : S) (path : run turn n (turn p) = g) :
    Fixed F error turn h (p,c,x)
      ((c+1)*states.length + n*((h+1)*states.length) + h) := by
  rcases attempt states full F error turn h p c x with fixed|⟨t,y,le,change⟩
  · exact pull F error turn h (a := 0) fixed (by omega)
  have next := fresh states full F error turn h g clean n (turn p) y path
  rw [← change] at next
  exact pull F error turn h next (by omega)

include full reachable clean in
theorem settles (start : P × Nat × S) :
    ∃ t, ∀ k ≥ t, let z := run T k start; error z.1 z.2.2 = false := by
  obtain ⟨p,c,x⟩ := start
  obtain ⟨n,path⟩ := reachable (turn p)
  obtain ⟨_,_,ok⟩ := bounded states full F error turn h g clean n p c x path
  exact ⟨_,fun k le => (ok k le).2.2⟩

#print axioms attempt
#print axioms retained
#print axioms bounded
#print axioms settles
end OperationalNetwork.Actica.Pulse
