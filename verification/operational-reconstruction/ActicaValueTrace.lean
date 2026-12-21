import ActicaValueStep
set_option autoImplicit false

/-! Unroll a controller along successful dormant shifts. The first
argument is a position in its transcript. A physical finite generator
must supply this transcript without being handed that position. -/
namespace UHM.InternalValue
open Recontact

abbrev Policy := Nat → Nat → Nat → Bool

def run (g : Nat → Nat) (q : Policy) (t : Nat) (z : Pair) : Nat → Prop
  | 0 => True
  | n+1 => wired g (q t) z ≠ z ∧
      run g q (if z.awake then t else t+1) (wired g (q t) z) n

def offset (g : Nat → Nat) : Nat → Nat
  | 0 => 0
  | i+1 => offset g i + (i-g i+1)

def Row (g : Nat → Nat) (q : Policy) (i : Nat) :=
  ∀ r, g i ≤ r → r ≤ i →
    (q (offset g i + (r-g i)) (i+1) (r+1) = true ↔ r = i)

def Productive (g : Nat → Nat) (q : Policy) :=
  ∀ n, run g q 0 (ready 0) n

variable {g : Nat → Nat} {q : Policy} {t i r n : Nat} {z : Pair}

theorem available (h : run g q t z n) : Future g z n := by
  induction n generalizing t z with
  | zero => exact .stop _
  | succ n ih =>
    rw [run] at h
    exact .step _ h.1 (ih h.2)

theorem prefix_run (h : run g q t z n) {k : Nat} (le : k ≤ n) : run g q t z k := by
  induction k generalizing t z n with
  | zero => exact True.intro
  | succ k ih =>
    cases n with
    | zero => exact False.elim (Nat.not_succ_le_zero _ le)
    | succ n =>
      rw [run] at h ⊢
      exact ⟨h.1,ih h.2 (Nat.le_of_succ_le_succ le)⟩

theorem observed (h : run g q t z (n+2)) : Normal z :=
  short (available (prefix_run h (by omega)))

theorem start :
    run g q t (ready i) (n+1) ↔ run g q t (spent i (g i)) n := by
  have e : wired g (q t) (ready i) = spent i (g i) := engage g i
  rw [run,e]
  exact ⟨fun h => h.2,fun h =>
    ⟨fun eq => Bool.false_ne_true (congrArg Pair.awake eq),h⟩⟩

theorem shift_run (le : r ≤ i) :
    run g q t (spent i r) (n+1) ↔
      run g q (t+1) ⟨i+1,r+1,q t (i+1) (r+1)⟩ n := by
  rw [run,spent,shift _ _ (Nat.le_succ_of_le le)]
  exact ⟨fun h => h.2,fun h =>
    ⟨fun eq => Nat.succ_ne_self _ (congrArg Pair.peer eq),h⟩⟩

theorem two_ready (retain : g i ≤ i) : run g q t (ready i) 2 := by
  rw [start,shift_run retain]
  exact True.intro

/-- The decisions in a row are forced by the remaining physical
contacts. In particular the last choice still needs two test events. -/
theorem row_run (q : Policy) (g : Nat → Nat) (i t r d k : Nat) (endAt : r+d = i) :
    run g q t (spent i r) (d+1+(k+2)) ↔
      (∀ s, r ≤ s → s ≤ i → (q (t+(s-r)) (i+1) (s+1) = true ↔ s = i)) ∧
      run g q (t+(d+1)) (ready (i+1)) (k+2) := by
  induction d generalizing t r with
  | zero =>
    rw [Nat.add_zero] at endAt
    subst r
    rw [Nat.add_comm 1,shift_run (Nat.le_refl _)]
    constructor
    · intro h
      have eq : q t (i+1) (i+1) = true := (observed h).2.mpr rfl
      rw [eq] at h
      refine ⟨?_,h⟩
      intro s lo hi
      have e := Nat.le_antisymm hi lo
      subst s
      rw [Nat.sub_self,Nat.add_zero,eq]
      exact ⟨fun _ => rfl,fun _ => rfl⟩
    rintro ⟨row,h⟩
    have eq := (row i (Nat.le_refl _) (Nat.le_refl _)).mpr rfl
    rw [Nat.sub_self,Nat.add_zero] at eq
    rw [eq]
    exact h
  | succ d ih =>
    have lt : r < i := by omega
    have tail := ih (t+1) (r+1) (by omega)
    rw [show t+1+(d+1) = t+(d+1+1) by omega] at tail
    rw [show d+1+1+(k+2) = d+1+(k+2)+1 by omega,shift_run (Nat.le_of_lt lt)]
    constructor
    · intro h
      have check : Normal ⟨i+1,r+1,q t (i+1) (r+1)⟩ := short
        (available (prefix_run h (by omega)))
      have eq : q t (i+1) (r+1) = false :=
        Bool.eq_false_iff.mpr fun on => Nat.ne_of_lt lt (Nat.succ.inj (check.2.mp on))
      rw [eq] at h
      obtain ⟨rest,next⟩ := tail.mp h
      refine ⟨?_,next⟩
      intro s lo hi
      rcases Nat.eq_or_lt_of_le lo with e|l
      · subst s
        rw [Nat.sub_self,Nat.add_zero,eq]
        exact ⟨fun b => False.elim (Bool.false_ne_true b),
          fun b => False.elim (Nat.ne_of_lt lt b)⟩
      rw [show t+(s-r) = t+1+(s-(r+1)) by omega]
      exact rest s l hi
    rintro ⟨row,next⟩
    have eq := row r (Nat.le_refl _) (Nat.le_of_lt lt)
    rw [Nat.sub_self,Nat.add_zero] at eq
    rw [Bool.eq_false_iff.mpr (mt eq.mp (Nat.ne_of_lt lt))]
    refine tail.mpr ⟨?_,next⟩
    intro s lo hi
    rw [show t+1+(s-(r+1)) = t+(s-r) by omega]
    exact row s (by omega) hi

theorem through (g : Nat → Nat) (q : Policy) (i k : Nat) :
    run g q 0 (ready 0) (i+offset g i+(k+2)) ↔
      (∀ j, j < i → g j ≤ j ∧ Row g q j) ∧
      run g q (offset g i) (ready i) (k+2) := by
  induction i generalizing k with
  | zero =>
    rw [offset,Nat.zero_add]
    exact ⟨fun h => ⟨fun j l => False.elim (Nat.not_lt_zero j l),h⟩,fun h => h.2⟩
  | succ i ih =>
    rw [offset,show i+1+(offset g i+(i-g i+1))+(k+2) =
        i+offset g i+((i-g i+1+k+1)+2) by omega,ih]
    rw [show i-g i+1+k+1+2 = i-g i+1+(k+2)+1 by omega,start]
    constructor
    · rintro ⟨earlier,h⟩
      have good : Normal (spent i (g i)) := short (available (prefix_run h (by omega)))
      have le : g i ≤ i := Nat.le_of_lt_succ (Nat.lt_of_le_of_ne good.1
        (fun e => Bool.false_ne_true (good.2.mpr e)))
      obtain ⟨row,forward⟩ := (row_run q g i _ _ _ k (Nat.add_sub_of_le le)).mp h
      refine ⟨?_,forward⟩
      intro j l
      rcases Nat.eq_or_lt_of_le (Nat.le_of_lt_succ l) with e|lt
      · subst j
        exact ⟨le,row⟩
      exact earlier j lt
    rintro ⟨all,next⟩
    obtain ⟨le,row⟩ := all i (Nat.lt_succ_self _)
    exact ⟨fun j l => all j (Nat.lt_succ_of_lt l),
      (row_run q g i _ _ _ k (Nat.add_sub_of_le le)).mpr ⟨row,next⟩⟩

theorem criterion : Productive g q ↔ ∀ i, g i ≤ i ∧ Row g q i := by
  constructor
  · intro h i
    exact ((through g q (i+1) 0).mp (h _)).1 i (Nat.lt_succ_self _)
  intro all n
  exact prefix_run ((through g q n 0).mpr
    ⟨fun j _ => all j,two_ready (all n).1⟩) (by omega)

end UHM.InternalValue
