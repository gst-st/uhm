import Std
set_option autoImplicit false

/-! The information in a fixed sensor, measured by recoverable mass.
Weights are counts for (phase, message) pairs. Probabilities with a
common denominator use these same comparisons. Phase names are arbitrary.
The comparison budget counts tests of equality, with no time penalty. -/
namespace UHM.ActicaPhaseWeights

variable {I R : Type} {xs ys : List I} {q : Nat}

def mass (w : I → Nat) (xs : List I) := (xs.map w).sum

private theorem cons (w : I → Nat) (x : I) (l : List I) :
    mass w (x :: l) = w x + mass w l := by
  rw [mass, List.map_cons, List.sum_cons, mass]

private theorem reorder (w : I → Nat) (p : ys.Perm xs) : mass w ys = mass w xs := by
  induction p with
  | nil => rfl
  | cons _ _ ih => rw [cons,cons,ih]
  | swap => rw [cons,cons,cons,cons,Nat.add_left_comm]
  | trans _ _ a b => exact a.trans b

/-- A leading entry displaces at most one entry of lesser or equal weight. -/
private theorem displace (w : I → Nat) (x : I) (q : Nat)
    (top : ∀ y ∈ xs, w y ≤ w x) :
    mass w (xs.take q) ≤ mass w ((x :: xs).take q) := by
  induction xs generalizing q with
  | nil => cases q <;> exact Nat.zero_le _
  | cons y ys ih =>
    cases q with
    | zero => exact Nat.le_refl _
    | succ q =>
      rw [List.take_succ_cons,List.take_succ_cons,cons,cons]
      cases q with
      | zero => exact Nat.add_le_add (top y List.mem_cons_self) (Nat.le_refl _)
      | succ q =>
        have bound := ih (q+1) (fun z hz => top z (List.mem_cons_of_mem y hz))
        rw [List.take_succ_cons (a := x),cons] at bound
        rw [List.take_succ_cons (a := y),cons,Nat.add_left_comm (w x)]
        exact Nat.add_le_add_left bound _

/-- The sum of the q largest entries bounds the mass of any subsequence
with at most q terms. Equal weights can occur at distinct phases. -/
theorem optimal {w : I → Nat} (order : xs.Pairwise (fun x y => w y ≤ w x))
    (sub : ys.Sublist xs) (fit : ys.length ≤ q) :
    mass w ys ≤ mass w (xs.take q) := by
  induction sub generalizing q with
  | slnil => exact Nat.zero_le _
  | cons x _ ih =>
    obtain ⟨top,tail⟩ := List.pairwise_cons.mp order
    exact Nat.le_trans (ih tail fit) (displace w x q top)
  | cons_cons x _ ih =>
    cases q with
    | zero => exact False.elim (Nat.not_succ_le_zero _ fit)
    | succ q =>
      rw [List.take_succ_cons,cons,cons]
      exact Nat.add_le_add_left (ih (List.pairwise_cons.mp order).2 (Nat.le_of_succ_le_succ fit)) _

private theorem align [DecidableEq I] (nd : ys.Nodup) (sub : ys ⊆ xs) :
    ∃ zs, zs.Sublist xs ∧ ys.Perm zs := by
  induction xs generalizing ys with
  | nil =>
    rw [List.subset_nil.mp sub]
    exact ⟨[],.slnil,.nil⟩
  | cons x xs ih =>
    by_cases use : x ∈ ys
    · obtain ⟨l,r,rfl⟩ := List.append_of_mem use
      have perm : (l ++ x :: r).Perm (x :: (l ++ r)) := List.perm_middle
      obtain ⟨fresh,tail⟩ := List.nodup_cons.mp (perm.nodup nd)
      have rest : l ++ r ⊆ xs := by
        intro y hy
        have h := sub (perm.mem_iff.mpr (List.mem_cons_of_mem x hy))
        rcases List.mem_cons.mp h with rfl|h
        · exact False.elim (fresh hy)
        · exact h
      obtain ⟨zs,short,eq⟩ := ih tail rest
      exact ⟨x :: zs,short.cons_cons x,perm.trans (.cons x eq)⟩
    · have rest : ys ⊆ xs := by
        intro y hy
        rcases List.mem_cons.mp (sub hy) with rfl|h
        · exact False.elim (use hy)
        · exact h
      obtain ⟨zs,short,eq⟩ := ih nd rest
      exact ⟨zs,short.cons x,eq⟩

/-- Sort by weight and keep the phase names so that the selected
set can be implemented by a return schedule. -/
def select (w : I → Nat) (q : Nat) (xs : List I) :=
  (xs.mergeSort (fun x y => decide (w y ≤ w x))).take q

theorem eligible (nd : xs.Nodup) (w : I → Nat) (q : Nat) :
    (select w q xs).Nodup ∧ select w q xs ⊆ xs ∧ (select w q xs).length ≤ q := by
  have perm := List.mergeSort_perm xs (fun x y => decide (w y ≤ w x))
  unfold select
  exact ⟨(List.take_sublist _ _).nodup (perm.symm.nodup nd),
    fun _ h => perm.subset (List.take_subset _ _ h), List.length_take_le _ _⟩

private theorem ranking (w : I → Nat) (xs : List I) :
    (xs.mergeSort (fun x y => decide (w y ≤ w x))).Pairwise (fun x y => w y ≤ w x) := by
  let rel := fun x y => decide (w y ≤ w x)
  have h := List.pairwise_mergeSort (le := rel)
    (fun _ _ _ h g => decide_eq_true (Nat.le_trans (of_decide_eq_true g) (of_decide_eq_true h)))
    (fun x y => by simp only [rel,Bool.or_eq_true,decide_eq_true_eq]; exact Nat.le_total _ _) xs
  simpa only [rel,decide_eq_true_eq] using h

theorem best [DecidableEq I] (w : I → Nat)
    (nd : ys.Nodup) (sub : ys ⊆ xs) (fit : ys.length ≤ q) :
    mass w ys ≤ mass w (select w q xs) := by
  let rel := fun x y => decide (w y ≤ w x)
  have perm := List.mergeSort_perm xs rel
  have order := ranking w xs
  have inside : ys ⊆ xs.mergeSort rel := fun _ h => perm.symm.subset (sub h)
  obtain ⟨zs,short,eq⟩ := align nd inside
  rw [reorder w eq]
  exact optimal order short (eq.length_eq ▸ fit)

theorem saturated (w : I → Nat) (fit : xs.length ≤ q) :
    mass w (select w q xs) = mass w xs := by
  have perm := List.mergeSort_perm xs (fun x y => decide (w y ≤ w x))
  unfold select
  rw [List.take_of_length_le (Nat.le_trans (Nat.le_of_eq perm.length_eq) fit)]
  exact reorder w perm

/-- Relabelling the order of the displayed phases does not change the score. -/
theorem sameMass [DecidableEq I] (w : I → Nat) (q : Nat)
    (nd : xs.Nodup) (perm : xs.Perm ys) :
    mass w (select w q xs) = mass w (select w q ys) := by
  obtain ⟨fresh,sub,limit⟩ := eligible nd w q
  obtain ⟨fresh',sub',limit'⟩ := eligible (perm.nodup nd) w q
  exact Nat.le_antisymm (best w fresh (fun _ h => perm.subset (sub h)) limit)
    (best w fresh' (fun _ h => perm.symm.subset (sub' h)) limit')

/-- Each symbol can have its own schedule and its own budget.
Weights are joint counts, so no divisions by empty columns occur. -/
theorem table [DecidableEq I] (symbols : List R) (w : R → I → Nat)
    (budget : R → Nat) (served : R → List I)
    (ok : ∀ r, (served r).Nodup ∧ served r ⊆ xs ∧ (served r).length ≤ budget r) :
    mass (fun r => mass (w r) (served r)) symbols ≤
      mass (fun r => mass (w r) (select (w r) (budget r) xs)) symbols := by
  induction symbols with
  | nil => exact Nat.le_refl _
  | cons r rs ih =>
    rw [cons,cons]
    exact Nat.add_le_add (best (w r) (ok r).1 (ok r).2.1 (ok r).2.2) ih

/-- Total recoverable count. Each column uses its own optimal phase set. -/
def score (symbols : List R) (xs : List I) (w : R → I → Nat) (q : Nat) :=
  mass (fun r => mass (w r) (select (w r) q xs)) symbols

/-- Count the distinct possible phases when the input list has no repetitions. -/
def support (w : I → Nat) := mass (fun i => if 0 < w i then 1 else 0)

private theorem prefixBound {w : I → Nat} (order : xs.Pairwise (fun x y => w y ≤ w x))
    (q : Nat) : mass w (xs.take q) ≤ mass w xs ∧
    (mass w (xs.take q) = mass w xs ↔ support w xs ≤ q) := by
  induction xs generalizing q with
  | nil => cases q <;> exact ⟨Nat.le_refl _, ⟨fun _ => Nat.zero_le _, fun _ => rfl⟩⟩
  | cons x xs ih =>
    obtain ⟨top,tail⟩ := List.pairwise_cons.mp order
    rcases Nat.lt_or_ge 0 (w x) with pos|pos
    · cases q with
      | zero =>
        change 0 ≤ mass w (x :: xs) ∧ (0 = mass w (x :: xs) ↔ support w (x :: xs) ≤ 0)
        rw [cons,support,cons,ite_eq_left pos]
        exact ⟨Nat.zero_le _, ⟨fun h => False.elim (Nat.ne_of_lt (Nat.lt_of_lt_of_le pos
          (Nat.le_add_right _ _)) h), fun h => False.elim (Nat.not_succ_le_zero _
            (Nat.le_trans (Nat.le_add_right 1 _) h))⟩⟩
      | succ q =>
        obtain ⟨le,h⟩ := ih tail q
        rw [List.take_succ_cons,cons,cons,support,cons,ite_eq_left pos]
        unfold support at h
        rw [Nat.add_comm 1, Nat.succ_le_succ_iff, Nat.add_left_cancel_iff]
        exact ⟨Nat.add_le_add_left le _,h⟩
    · have zero (l : List I) (bound : ∀ y ∈ l, w y ≤ w x) :
          mass w l = 0 ∧ support w l = 0 := by
        induction l with
        | nil => exact ⟨rfl,rfl⟩
        | cons y ys step =>
          obtain ⟨le,rest⟩ := List.forall_mem_cons.mp bound
          obtain ⟨m,s⟩ := step rest
          unfold support at s ⊢
          have h := Nat.eq_zero_of_le_zero (Nat.le_trans le pos)
          rw [cons,cons,h,m,s]
          exact ⟨rfl,rfl⟩
      have bound : ∀ y ∈ x :: xs, w y ≤ w x := List.forall_mem_cons.mpr ⟨Nat.le_refl _,top⟩
      rw [(zero _ bound).1,(zero _ bound).2,(zero _ (fun _ h => bound _ (List.take_subset _ _ h))).1]
      exact ⟨Nat.le_refl _, ⟨fun _ => Nat.zero_le _, fun _ => rfl⟩⟩

private theorem concave {w : I → Nat} (order : xs.Pairwise (fun x y => w y ≤ w x))
    (q : Nat) : mass w (xs.take (q+2)) + mass w (xs.take q) ≤
    mass w (xs.take (q+1)) + mass w (xs.take (q+1)) := by
  induction xs generalizing q with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨top,tail⟩ := List.pairwise_cons.mp order
    cases q with
    | zero =>
      have h := displace w x 1 top
      simp only [List.take_succ_cons, List.take_zero,cons] at h ⊢
      omega
    | succ q =>
      have h := ih tail q
      simp only [List.take_succ_cons,cons]
      omega

/-- The second extra check never adds more mass than the first. -/
theorem diminishing (symbols : List R) (xs : List I) (w : R → I → Nat) (q : Nat) :
    score symbols xs w (q+2) + score symbols xs w q ≤
    score symbols xs w (q+1) + score symbols xs w (q+1) := by
  unfold score select
  induction symbols with
  | nil => exact Nat.le_refl _
  | cons r rs ih =>
    have h := concave (ranking (w r) xs) q
    rw [cons,cons,cons]
    omega

/-- A single check suffices precisely when each symbol rules out all
but at most one phase. A never-sent symbol costs no checks. -/
theorem full (symbols : List R) (xs : List I) (w : R → I → Nat) (q : Nat) :
    score symbols xs w q ≤ mass (fun r => mass (w r) xs) symbols ∧
    (score symbols xs w q = mass (fun r => mass (w r) xs) symbols ↔
      ∀ r ∈ symbols, support (w r) xs ≤ q) := by
  unfold score select
  induction symbols with
  | nil => exact ⟨Nat.le_refl _, ⟨fun _ _ h => (nomatch h), fun _ => rfl⟩⟩
  | cons r rs ih =>
    have h := prefixBound (ranking (w r) xs) q
    have perm := List.mergeSort_perm xs (fun x y => decide (w r y ≤ w r x))
    unfold support at h ⊢
    rw [reorder (w r) perm,reorder (fun i => if 0 < w r i then 1 else 0) perm] at h
    rw [cons,cons,List.forall_mem_cons]
    unfold support at ih
    rw [←h.2,←ih.2]
    refine ⟨Nat.add_le_add h.1 ih.1, ⟨fun eq => ?_, fun e => by rw [e.1,e.2]⟩⟩
    have le := h.1
    have rl := ih.1
    constructor <;> omega

namespace Dial

/- Four changed phases. There are two equally likely outcomes of a
fresh coin at each phase. For the signal zero we count the outcomes
sending zero, and for one we take the complementary count. -/
def phases : List (Fin 4) := [0,1,2,3]

def coin (_ : Fin 4) : Nat := 1
def pair (i : Fin 4) : Nat := if i.val < 2 then 2 else 0
def middle (i : Fin 4) : Nat := if i.val = 0 then 2 else if i.val = 3 then 0 else 1

def counts (zero : Fin 4 → Nat) (r : Bool) (i : Fin 4) :=
  if r then 2 - zero i else zero i

/-- Every phase has two trials. Each symbol occurs on four of the
eight trials. The two test budgets use exactly the same sensor. -/
def profile (zero : Fin 4 → Nat) (one two : Nat) :=
  (∀ i, counts zero false i + counts zero true i = 2) ∧
  (∀ r, mass (counts zero r) phases = 4) ∧
  score [false,true] phases (counts zero) 1 = one ∧
  score [false,true] phases (counts zero) 2 = two

private theorem exactScore (zero : Fin 4 → Nat)
    (left : phases.Pairwise (fun x y => counts zero false y ≤ counts zero false x))
    (right : phases.reverse.Pairwise (fun x y => counts zero true y ≤ counts zero true x))
    (q : Nat) :
    score [false,true] phases (counts zero) q =
    mass (counts zero false) (phases.take q) +
    mass (counts zero true) (phases.reverse.take q) := by
  have fix {l : List (Fin 4)} (w : Fin 4 → Nat)
      (h : l.Pairwise (fun x y => w y ≤ w x)) :
      select w q l = l.take q := by
    unfold select
    rw [List.mergeSort_of_pairwise (by simpa only [decide_eq_true_eq] using h)]
  have nd : phases.Nodup := by decide
  rw [score,cons,cons]
  have empty (w : Bool → Nat) : mass w [] = 0 := rfl
  rw [empty, Nat.add_zero]
  rw [sameMass (counts zero true) q nd (List.reverse_perm _).symm,fix _ left,fix _ right]

theorem controls :
    phases.Nodup ∧ (∀ i, i ∈ phases) ∧
    profile coin 2 4 ∧ profile pair 4 8 ∧ profile middle 4 6 := by
  refine ⟨by decide, ?_, ?_⟩
  · intro i
    have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
    simpa only [phases, List.mem_cons, List.not_mem_nil, or_false] using h
  unfold profile
  simp only [exactScore coin (by decide) (by decide), exactScore pair (by decide) (by decide),
    exactScore middle (by decide) (by decide)]
  decide

end Dial
end UHM.ActicaPhaseWeights
