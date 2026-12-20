import Std
set_option autoImplicit false

/-! A table records only real transfers to and from a load. No state
potential is supplied. Both readings use the same units. -/
namespace UHM.Work

structure Offer (X : Type) where
  dst : X
  out : Nat
  supplied : Nat

abbrev Menu (X : Type) := X → List (Offer X)
variable {X : Type} (T : Menu X)

inductive Route : X → X → Nat → Nat → Nat → Prop
  | stop (x) : Route x x 0 0 0
  | take {x y w c n} {e : Offer X} : e ∈ T x → Route e.dst y w c n →
      Route x y (e.out + w) (e.supplied + c) (n+1)

def store (E : X → Nat) :=
  ∀ x, ∀ e ∈ T x, e.out + E e.dst ≤ e.supplied + E x

def passive := ∀ x w c n, Route T x x w c n → w ≤ c

def best (v : X → Nat) : List (Offer X) → Nat
  | [] => 0
  | e :: l => max (e.out + v e.dst - e.supplied) (best v l)

def value : Nat → X → Nat
  | 0, _ => 0
  | n+1, x => best (value n) (T x)

variable {T} {x y : X} {w c n : Nat} {E : X → Nat}

theorem step_bound (h : ∀ e ∈ T x, e.out + value T n e.dst ≤ e.supplied + w) :
    value T (n+1) x ≤ w := by
  rw [value]
  generalize T x = l at *
  induction l with
  | nil => exact Nat.zero_le _
  | cons e l ih =>
    apply Nat.max_le.mpr
    have a := h e List.mem_cons_self
    exact ⟨by omega,ih fun f hf => h f (List.mem_cons_of_mem _ hf)⟩

theorem edge {e : Offer X} (h : e ∈ T x) (k : Nat) :
    e.out + value T k e.dst ≤ e.supplied + value T (k+1) x := by
  rw [value]
  generalize T x = l at *
  induction l with
  | nil => contradiction
  | cons f l ih =>
    rw [best]
    rcases List.mem_cons.mp h with eq|mem
    · subst f
      omega
    exact Nat.le_trans (ih mem) (Nat.add_le_add_left (Nat.le_max_right _ _) _)

theorem mono (T : Menu X) (k : Nat) (z : X) : value T k z ≤ value T (k+1) z := by
  induction k generalizing z with
  | zero => exact Nat.zero_le _
  | succ k ih =>
    apply step_bound
    intro e h
    exact Nat.le_trans (Nat.add_le_add_left (ih e.dst) _) (edge h _)

theorem choose (pos : 0 < value T (n+1) x) :
    ∃ e ∈ T x, value T (n+1) x + e.supplied = e.out + value T n e.dst := by
  rw [value] at *
  generalize T x = l at *
  induction l with
  | nil => exact (Nat.not_lt_zero _ pos).elim
  | cons e l ih =>
    rw [best] at pos ⊢
    rcases Nat.le_total (best (value T n) l) (e.out + value T n e.dst - e.supplied) with le|le
    · exact ⟨e,List.mem_cons_self,by omega⟩
    rw [Nat.max_eq_right le] at pos ⊢
    obtain ⟨f,hf,eq⟩ := ih pos
    exact ⟨f,List.mem_cons_of_mem _ hf,eq⟩

theorem Route.bound (h : Route T x y w c n) : w ≤ c + value T n x := by
  induction h with
  | stop => exact Nat.zero_le _
  | @take a b w c n e he _ ih => have := edge he n; omega

theorem attained (T : Menu X) (k : Nat) (z : X) :
    ∃ y w c n, Route T z y w c n ∧ n ≤ k ∧ value T k z + c = w := by
  induction k generalizing z with
  | zero => exact ⟨z,0,0,0,.stop _,Nat.le_refl _,rfl⟩
  | succ k ih =>
    rcases Nat.eq_zero_or_pos (value T (k+1) z) with eq|pos
    · exact ⟨z,0,0,0,.stop _,Nat.zero_le _,eq⟩
    obtain ⟨e,he,h⟩ := choose pos
    obtain ⟨b,w,c,n,tail,le,eq⟩ := ih e.dst
    exact ⟨b,_,_,_,.take he tail,Nat.succ_le_succ le,by omega⟩

theorem least (h : store T E) (k : Nat) (z : X) : value T k z ≤ E z := by
  induction k generalizing z with
  | zero => exact Nat.zero_le _
  | succ k ih =>
    exact step_bound fun e he => Nat.le_trans (Nat.add_le_add_left (ih e.dst) _) (h z e he)

theorem budget (h : store T E) (p : Route T x y w c n) : w + E y ≤ c + E x := by
  induction p with
  | stop => exact Nat.le_refl _
  | @take a b w c n e he _ ih => have := h a e he; omega

theorem no_gain (h : store T E) : passive T := by
  intro z a b k p
  have := budget h p
  omega

/-- Stabilization is an independently replayable certificate at any horizon. -/
theorem stable : store T (value T n) ↔ ∀ z, value T (n+1) z ≤ value T n z := by
  constructor
  · exact fun h => least h _
  intro stop z e he
  exact Nat.le_trans (edge he _) (Nat.add_le_add_left (stop z) _)

theorem motion (h : store T E) {e : Offer X} (he : e ∈ T x) (paid : e.supplied < e.out) :
    E e.dst < E x ∧ e.dst ≠ x := by
  have g := h x e he
  have lt : E e.dst < E x := by omega
  exact ⟨lt,fun eq => Nat.ne_of_lt lt (congrArg E eq)⟩

end UHM.Work
