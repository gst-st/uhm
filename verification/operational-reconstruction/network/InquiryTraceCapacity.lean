import InquiryWaiting
set_option autoImplicit false

/-! Trace capacity before the observed event. Bits need not be state
coordinates. No factual claim about a physical register follows from
the existence of derived Boolean predicates. -/
namespace OperationalNetwork.Inquiry.TraceCapacity
open Waiting

variable {X O : Type} {G : X → X → Prop} {o : X → O} {s x y : X} {n : Nat}

/-- Only the first n predicates are counted. No initial blankness or
independence is assumed. Only silent edges before the event matter. -/
structure Record (G : X → X → Prop) (o : X → O) (s : X) (n : Nat) where
  bit : X → Nat → Bool
  enabled : ∀ x, Path (Silent G o) s x → ∃ y, G x y
  keep : ∀ x y, Path (Silent G o) s x → G x y → o x = o y →
    ∀ k, k < n → bit x k = true → bit y k = true
  fresh : ∀ x y, Path (Silent G o) s x → G x y → o x = o y →
    ∃ k, k < n ∧ bit x k = false ∧ bit y k = true

def used (b : Nat → Bool) : Nat → Nat
  | 0 => 0
  | k+1 => used b k + (b k).toNat

theorem size (b : Nat → Bool) (k : Nat) : used b k ≤ k := by
  induction k with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    rw [used]
    cases b k <;> simp <;> omega

theorem monotone {b c : Nat → Bool} (keep : ∀ i, i < n → b i = true → c i = true) :
    used b n ≤ used c n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    rw [used,used]
    refine Nat.add_le_add (ih (fun i lt => keep i (Nat.lt_succ_of_lt lt))) ?_
    have last := keep k (Nat.lt_succ_self _)
    cases hb : b k <;> cases hc : c k <;> simp_all

theorem grows {b c : Nat → Bool} (keep : ∀ i, i < n → b i = true → c i = true)
    (new : ∃ i, i < n ∧ b i = false ∧ c i = true) : used b n < used c n := by
  induction n with
  | zero => exact False.elim (new.elim fun _ h => Nat.not_lt_zero _ h.1)
  | succ k ih =>
    have small := fun i (lt : i < k) => keep i (Nat.lt_succ_of_lt lt)
    rw [used,used]
    obtain ⟨i,lt,left,right⟩ := new
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ lt) with early|rfl
    · have prev := ih small ⟨i,early,left,right⟩
      have last := keep k (Nat.lt_succ_self _)
      cases hb : b k <;> cases hc : c k <;> simp_all <;> omega
    have prev := monotone small
    rw [left,right]
    simp; omega

theorem capacity (r : Record G o s n) (k : Nat) (p : Path (Silent G o) s x)
    (w : Walk (Silent G o) k x) : used (r.bit x) n + k ≤ n := by
  induction k generalizing x with
  | zero => exact size _ _
  | succ k ih =>
    obtain ⟨y,e,t⟩ := w
    have g : G x y := by
      rcases e.1 with g|⟨dead,_⟩
      · exact g
      obtain ⟨_,ok⟩ := r.enabled _ p
      exact False.elim (dead _ ok)
    have more := grows (r.keep _ _ p g e.2) (r.fresh _ _ p g e.2)
    have upper := ih (p.cat (.single e)) t
    omega

theorem response [DecidableEq O] (tails : Tails G) (r : Record G o s n) :
    Deadline G o s (n - used (r.bit s) n + 1) := by
  apply (deadline_iff tails).mpr
  intro w
  have bad := capacity r _ .nil w
  omega

/-- A decision procedure for finite silent prefixes. In a finite graph
this is just repeated predecessor search. -/
structure Search (H : X → X → Prop) where
  can : X → Nat → Bool
  spec : ∀ x k, can x k = true ↔ Walk H k x

/-- Enumerate successors with evidence of exactness. No bound on
branching uniform in the state is required. -/
def probe (succ : X → List X) (x : X) : Nat → Bool
  | 0 => true
  | k+1 => (succ x).any (fun y => probe succ y k)

def searchOf {H : X → X → Prop} (succ : X → List X)
    (p : ∀ u v, v ∈ succ u ↔ H u v) : Search H where
  can := probe succ
  spec u k := by
    induction k generalizing u with
    | zero => exact ⟨fun _ => trivial,fun _ => rfl⟩
    | succ k ih =>
      rw [probe,List.any_eq_true]
      exact ⟨fun ⟨v,inList,yes⟩ => ⟨v,(p _ _).mp inList,(ih _).mp yes⟩,
        fun ⟨v,e,w⟩ => ⟨v,(p _ _).mpr e,(ih _).mpr w⟩⟩

theorem last_length {H : X → X → Prop} (q : Search H) (stop : ¬ Walk H (n+1) x) :
    ∃ k, k ≤ n ∧ Walk H k x ∧ ¬ Walk H (k+1) x := by
  induction n with
  | zero => exact ⟨0,Nat.le_refl _,trivial,stop⟩
  | succ n ih =>
    cases eq : q.can x (n+1) with
    | true => exact ⟨_,Nat.le_refl _,(q.spec _ _).mp eq,stop⟩
    | false =>
      obtain ⟨k,le,h⟩ := ih (fun w => Bool.noConfusion (eq.symm.trans ((q.spec _ _).mpr w)))
      exact ⟨k,Nat.le_succ_of_le le,h⟩

/-- A deadline supplies an abstract record. Bit k says that it is
already impossible to wait k+1 further steps. -/
def derive [DecidableEq O] (tails : Tails G) (q : Search (Silent G o))
    (d : Deadline G o s (n+1)) : Record G o s n where
  bit u k := !(q.can u (k+1))
  enabled u path := by
    obtain ⟨f,h⟩ := tails u
    have step := h.2 0
    rw [h.1] at step
    rcases step with g | ⟨dead,_⟩
    · exact ⟨_,g⟩
    exact False.elim ((deadline_iff tails).mp d
      (path.before (loop (H := Silent G o) (x := u) (y := u) ⟨.inr ⟨dead,rfl⟩,rfl⟩ .nil _)))
  keep u v _ g eq k _ := by
    simp only [Bool.not_eq_true']
    intro early
    cases val : q.can v (k+1) with
    | false => rfl
    | true =>
      have w := (q.spec _ _).mp val
      have lifted := (q.spec u (k+1)).mpr ⟨v,⟨.inl g,eq⟩,w.truncate (Nat.le_succ _)⟩
      exact Bool.noConfusion (early.symm.trans lifted)
  fresh u v path g eq := by
    have stop : ¬ Walk (Silent G o) n v := fun w =>
      (deadline_iff tails).mp d (path.before ⟨v,⟨.inl g,eq⟩,w⟩)
    cases n with
    | zero => exact False.elim (stop trivial)
    | succ n =>
      obtain ⟨k,le,w,last⟩ := last_length q stop
      have yes := (q.spec u (k+1)).mpr ⟨v,⟨.inl g,eq⟩,w⟩
      have no : q.can v (k+1) = false := by
        cases val : q.can v (k+1) with
        | false => rfl
        | true => exact False.elim (last ((q.spec _ _).mp val))
      exact ⟨k,Nat.lt_succ_of_le le,by rw [yes]; rfl,by rw [no]; rfl⟩

theorem exact [DecidableEq O] (tails : Tails G) (q : Search (Silent G o)) :
    Deadline G o s (n+1) ↔ Nonempty (Record G o s n) := by
  refine ⟨fun d => ⟨derive tails q d⟩,?_⟩
  rintro ⟨r⟩ f h
  obtain ⟨i,le,diff⟩ := response tails r f h
  exact ⟨i,Nat.le_trans le (Nat.succ_le_succ (Nat.sub_le _ _)),diff⟩

end OperationalNetwork.Inquiry.TraceCapacity
