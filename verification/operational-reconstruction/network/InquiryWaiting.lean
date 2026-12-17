import InquiryOccurrence
set_option autoImplicit false

/-! An edge denotes one opportunity. Its reflexive transitive closure
forgets how a target was reached. A dead end keeps the last reading. -/
namespace OperationalNetwork.Inquiry.Waiting

variable {X O : Type} {G : X → X → Prop} {x y z : X}

inductive Path (G : X → X → Prop) : X → X → Prop
  | nil {x : X} : Path G x x
  | cons {x y z : X} : G x y → Path G y z → Path G x z

theorem Path.single (e : G x y) : Path G x y := .cons e .nil

theorem Path.cat (p : Path G x y) (q : Path G y z) : Path G x z := by
  induction p with
  | nil => exact q
  | cons e _ ih => exact .cons e (ih q)

theorem Path.expand {H : X → X → Prop} (h : ∀ i j, G i j → Path H i j)
    (p : Path G x y) : Path H x y := by
  induction p with
  | nil => exact .nil
  | cons e _ ih => exact (h _ _ e).cat ih

theorem hold_invisible : Path (fun i j => i = j ∨ G i j) x y ↔ Path G x y := by
  constructor
  · apply Path.expand
    rintro i j (rfl|e)
    · exact .nil
    exact .single e
  exact Path.expand (fun _ _ e => .single (.inr e))

def Padded (G : X → X → Prop) (x y : X) := G x y ∨ ((∀ z, ¬ G x z) ∧ y = x)

def Silent (G : X → X → Prop) (o : X → O) (x y : X) :=
  Padded G x y ∧ o x = o y

def Walk (H : X → X → Prop) : Nat → X → Prop
  | 0, _ => True
  | n+1, u => ∃ v, H u v ∧ Walk H n v

variable {H : X → X → Prop} {n k : Nat} {o : X → O}

theorem Walk.truncate (h : Walk H n x) (le : k ≤ n) : Walk H k x := by
  induction n generalizing k x with
  | zero => rw [Nat.eq_zero_of_le_zero le]; trivial
  | succ n ih =>
    cases k with
    | zero => trivial
    | succ k =>
      obtain ⟨u,e,rest⟩ := h
      exact ⟨u,e,ih rest (Nat.le_of_succ_le_succ le)⟩

theorem Path.before (p : Path H x y) (run : Walk H n y) : Walk H n x := by
  induction p with
  | nil => exact run
  | cons e _ ih =>
    have more : Walk H (n+1) _ := ⟨_,e,ih run⟩
    exact more.truncate (Nat.le_succ _)

theorem Path.extra (p : Path H x y) (apart : x ≠ y) (run : Walk H n y) :
    Walk H (n+1) x := by
  cases p with
  | nil => exact False.elim (apart rfl)
  | cons e rest => exact ⟨_,e,rest.before run⟩

theorem loop (e : H x y) (p : Path H y x) (n : Nat) : Walk H n x := by
  induction n with
  | zero => trivial
  | succ _ ih => exact ⟨_,e,p.before ih⟩

open Occurrence (Complete)

def Deadline (G : X → X → Prop) (o : X → O) (x : X) (n : Nat) :=
  ∀ f, Complete G x f → ∃ i, i ≤ n ∧ o (f i) ≠ o x

/-- This is a continuation hypothesis, not a fairness principle. -/
def Tails (G : X → X → Prop) := ∀ u, ∃ f, Complete G u f

theorem tails_of_next (next : X → X) (valid : ∀ u, Padded G u (next u)) : Tails G :=
  fun u => ⟨fun n => Nat.repeat next n u,rfl,fun _ => valid _⟩

theorem Padded.path (e : Padded G x y) : Path G x y := by
  rcases e with step | ⟨_,rfl⟩
  · exact .single step
  exact .nil

theorem reaches {f : Nat → X} (h : Complete G x f) (n : Nat) : Path G x (f n) := by
  induction n with
  | zero => rw [h.1]; exact .nil
  | succ i ih => exact ih.cat (Padded.path (h.2 i))

theorem extend (tails : Tails G) (w : Walk (Silent G o) n x) :
    ∃ f, Complete G x f ∧ ∀ i, i ≤ n → o (f i) = o x := by
  induction n generalizing x with
  | zero =>
    obtain ⟨f,h⟩ := tails x
    exact ⟨f,h,fun i le => by rw [Nat.eq_zero_of_le_zero le,h.1]⟩
  | succ n ih =>
    obtain ⟨u,⟨step,same⟩,suffix⟩ := w
    obtain ⟨f,h,quiet⟩ := ih suffix
    let g : Nat → X := fun i => Nat.casesOn i x f
    refine ⟨g,⟨rfl,?_⟩,?_⟩
    · rintro (_|i)
      · change Padded G x (f 0)
        rwa [h.1]
      exact h.2 i
    rintro (_|i) le
    · rfl
    exact (quiet i (Nat.le_of_succ_le_succ le)).trans same.symm

theorem deadline_iff [DecidableEq O] (tails : Tails G) :
    Deadline G o x n ↔ ¬ Walk (Silent G o) n x := by
  constructor
  · intro bound w
    obtain ⟨f,h,quiet⟩ := extend tails w
    obtain ⟨i,le,diff⟩ := bound f h
    exact diff (quiet i le)
  intro stop
  induction n generalizing x with
  | zero => exact False.elim (stop trivial)
  | succ n ih =>
    intro f h
    by_cases same : o (f 1) = o x
    · have e : Padded G x (f 1) := by
        have p := h.2 0
        rwa [h.1] at p
      have shorter : ¬ Walk (Silent G o) n (f 1) := fun w => stop ⟨_,⟨e,same.symm⟩,w⟩
      obtain ⟨i,le,diff⟩ := ih shorter (fun k => f (k+1)) ⟨rfl,fun k => h.2 (k+1)⟩
      exact ⟨i+1,Nat.succ_le_succ le,fun eq => diff (eq.trans same.symm)⟩
    exact ⟨1,Nat.succ_le_succ (Nat.zero_le _),same⟩

/-- Accessibility allows the next bound to depend on which hidden
branch occurred. It uses no choice of a descendant. -/
abbrev Ends (H : X → X → Prop) (x : X) := Acc (fun v u => H u v) x

theorem ends_of_bound (stop : ¬ Walk H (n+1) x) : Ends H x := by
  induction n generalizing x with
  | zero => exact .intro x fun y e => False.elim (stop ⟨y,e,trivial⟩)
  | succ _ ih => exact .intro x fun y e => ih (fun run => stop ⟨y,e,run⟩)

theorem ends_visible [DecidableEq O] (acc : Ends (Silent G o) x)
    (f : Nat → X) (h : Complete G x f) : ∃ i, o (f i) ≠ o x := by
  induction acc generalizing f with
  | intro x _ ih =>
    by_cases same : o (f 1) = o x
    · have e : Padded G x (f 1) := by
        have p := h.2 0
        rwa [h.1] at p
      obtain ⟨i,diff⟩ := ih (f 1) ⟨e,same.symm⟩ (fun k => f (k+1)) ⟨rfl,fun k => h.2 (k+1)⟩
      exact ⟨i+1,fun eq => diff (eq.trans same.symm)⟩
    exact ⟨1,same⟩


/-- Finite branching local to the silent tree collapses accessibility
to a uniform finite bound. The list enumerates actual silent successors. -/
def Branches (H : X → X → Prop) := ∀ u, ∃ xs : List X, ∀ v, H u v ↔ v ∈ xs

private theorem common (xs : List X) (b : ∀ y ∈ xs, ∃ n, ¬ Walk H (n+1) y) :
    ∃ n, ∀ y ∈ xs, ¬ Walk H (n+1) y := by
  induction xs with
  | nil => exact ⟨0,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons x xs ih =>
    obtain ⟨m,top⟩ := b x (.head _)
    obtain ⟨k,rest⟩ := ih (fun y h => b y (.tail _ h))
    refine ⟨max m k,fun y mem w => ?_⟩
    rcases List.mem_cons.mp mem with rfl | inside
    · exact top (w.truncate (Nat.succ_le_succ (Nat.le_max_left _ _)))
    exact rest y inside (w.truncate (Nat.succ_le_succ (Nat.le_max_right _ _)))

theorem finite_iff (lists : Branches H) :
    Ends H x ↔ ∃ n, ¬ Walk H (n+1) x := by
  constructor
  · intro h
    induction h with
    | intro u _ ih =>
      obtain ⟨xs,spec⟩ := lists u
      obtain ⟨n,b⟩ := common (H := H) xs (fun y hy => ih y ((spec y).mpr hy))
      refine ⟨n+1,?_⟩
      rintro ⟨v,e,w⟩
      exact b v ((spec v).mp e) w
  rintro ⟨_,h⟩
  exact ends_of_bound h

namespace Fork

inductive S where
  | choose
  | hold (remaining : Nat)
  | done
open S

inductive Edge : S → S → Prop
  | select (n : Nat) : Edge choose (hold n)
  | count (n : Nat) : Edge (hold (n+1)) (hold n)
  | release : Edge (hold 0) done

def read : S → Bool
  | done => true
  | _ => false

def next : S → S
  | choose => hold 0
  | hold 0 => done
  | hold (n+1) => hold n
  | done => done

theorem possible : Tails Edge := by
  apply tails_of_next next
  rintro (_|(_|n)|_)
  · exact .inl (.select 0)
  · exact .inl .release
  · exact .inl (.count n)
  exact .inr ⟨(fun _ e => by cases e),rfl⟩

theorem terminates : Ends (Silent Edge read) choose := by
  have aux (n : Nat) : Ends (Silent Edge read) (hold n) := by
    induction n with
    | zero =>
      refine .intro _ ?_
      rintro u ⟨e,same⟩
      rcases e with g | ⟨dead,_⟩
      · cases g
        exact False.elim (Bool.noConfusion same)
      exact False.elim (dead _ .release)
    | succ n ih =>
      refine .intro _ ?_
      rintro u ⟨e,_⟩
      rcases e with g | ⟨dead,_⟩
      · cases g; exact ih
      exact False.elim (dead _ (.count n))
  refine .intro _ ?_
  rintro u ⟨e,_⟩
  rcases e with g | ⟨dead,_⟩
  · cases g; exact aux _
  exact False.elim (dead _ (.select 0))

theorem no_deadline (n : Nat) : ¬ Deadline Edge read choose (n+1) := by
  have wait (k : Nat) : Walk (Silent Edge read) k (hold k) := by
    induction k with
    | zero => trivial
    | succ k ih => exact ⟨_,⟨.inl (.count k),rfl⟩,ih⟩
  exact fun bound => (deadline_iff possible).mp bound ⟨_,⟨.inl (.select n),rfl⟩,wait n⟩

end Fork

end OperationalNetwork.Inquiry.Waiting
