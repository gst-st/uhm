import ActicaSelectionLimit
set_option autoImplicit false

/-! A choice of the winning sign is distinct from agreement. Count
contacts with multiplicity and make no independence assumption about
the initial signs. A balanced parent incidence is testable without
observing a single outcome. -/
namespace UHM.OrientationShare
open SignLineage ArrowAssembly SweepBlocks

variable {V X : Type} {R : V → X → X → Prop} {root : V}
  {p : Field V} {vs : List V} {L : List (Route V)}

/-- Each site appears as an input as often as it appears as an
output across the entire menu, including unchanged ports. -/
def Balanced (vs : List V) (L : List (Route V)) :=
  (L.flatMap fun a => vs.map a.parent).Perm (L.flatMap fun _ => vs)

def share (vs : List V) (p x : Field V) :=
  vs.countP fun i => x i == p i

private theorem repeatCount (xs : List V) (q : V → Bool) (l : List (Route V)) :
    (l.flatMap fun _ => xs).countP q = l.length * xs.countP q := by
  induction l with
  | nil => simp
  | cons a l ih => rw [List.flatMap_cons,List.countP_append,ih,List.length_cons,Nat.succ_mul,Nat.add_comm]

theorem one (hp : Valid R p) (balanced : Balanced vs L)
    (keep : ∀ a ∈ L, Stable R a) (x : Field V) :
    (L.map fun a => share vs p (act x a)).sum = L.length * share vs p x := by
  let q := fun i => x i == p i
  have eq := List.Perm.countP_eq q balanced
  rw [repeatCount,List.countP_flatMap] at eq
  refine Eq.trans ?_ eq
  apply congrArg List.sum
  apply List.map_congr_left
  intro a ha
  rw [Function.comp_apply,List.countP_map]
  unfold share
  apply List.countP_congr
  intro i _
  have m := congrFun (keep a ha p hp) i
  change ((x (a.parent i) ^^ a.mask i) == p i) = true ↔
    (x (a.parent i) == p (a.parent i)) = true
  rw [← m]
  change ((x (a.parent i) ^^ a.mask i) == (p (a.parent i) ^^ a.mask i)) = true ↔ _
  cases a.mask i <;> cases x (a.parent i) <;> cases p (a.parent i) <;> decide

private theorem times (l : List (Route V)) (m : Nat) (q : Route V → Nat) :
    (l.map fun a => m * q a).sum = m * (l.map q).sum := by
  induction l with
  | nil => simp
  | cons a l ih => rw [List.map_cons,List.sum_cons,ih,List.map_cons,List.sum_cons,Nat.mul_add]

theorem conserved (hp : Valid R p) (balanced : Balanced vs L)
    (keep : ∀ a ∈ L, Stable R a) (x : Field V) (n : Nat) :
    ((words L n).map fun w => share vs p (w.foldl act x)).sum =
      L.length ^ n * share vs p x := by
  induction n generalizing x with
  | zero => simp [words]
  | succ n ih =>
    have expand (l : List (Route V)) :
        ((l.flatMap fun a => (words L n).map (a :: ·)).map fun w =>
          share vs p (w.foldl act x)).sum =
        (l.map fun a => L.length ^ n * share vs p (act x a)).sum := by
      induction l with
      | nil => rfl
      | cons a l e =>
        rw [List.flatMap_cons,List.map_append,List.sum_append,e,List.map_map,
          List.map_cons,List.sum_cons]
        exact congrArg (· + _) (ih (act x a))
    rw [words,expand,times L _ (fun a => share vs p (act x a)),
      one hp balanced keep,Nat.pow_succ,Nat.mul_assoc]

variable [DecidableEq (Field V)] [DecidablePred (Valid R)]

def wins (p x : Field V) (L : List (Route V)) (n : Nat) :=
  (words L n).countP fun w => decide (w.foldl act x = p)

private theorem bounds (reach : Reached R root) (hp : Valid R p)
    (vs : List V) (x : Field V) (ws : List (List (Route V))) :
    let sum := (ws.map fun w => share vs p (w.foldl act x)).sum
    let hit := ws.countP fun w => decide (w.foldl act x = p)
    let left := ws.countP fun w => decide (¬ Valid R (w.foldl act x))
    vs.length * hit ≤ sum ∧ sum ≤ vs.length * (hit + left) := by
  dsimp only
  induction ws with
  | nil => simp
  | cons w ws ih =>
    rw [List.countP_cons,List.countP_cons,List.map_cons,List.sum_cons]
    generalize w.foldl act x = y
    have hi : share vs p y ≤ vs.length := List.countP_le_length
    by_cases e : y = p
    · subst y
      have ok : share vs p p = vs.length := by simp [share]
      rw [ite_eq_left (decide_eq_true (Eq.refl p)),
        ite_eq_right (fun h => (show ¬ Valid R p from of_decide_eq_true h) hp),ok,Nat.add_comm vs.length,
        Nat.succ_add,Nat.mul_succ,Nat.mul_succ]
      exact ⟨Nat.add_le_add_right ih.1 _, Nat.add_le_add_right ih.2 _⟩
    rw [ite_eq_right (fun h => e (of_decide_eq_true h))]
    by_cases h : Valid R y
    · have rev := ((two R reach hp).mp h).resolve_left e
      have zero : share vs p y = 0 := by
        rw [rev]
        have ne (i) : (ArrowAssembly.flip p i == p i) = false := by
          unfold ArrowAssembly.flip; cases p i <;> rfl
        have empty (xs : List V) : share xs p (ArrowAssembly.flip p) = 0 := by
          induction xs with
          | nil => rfl
          | cons i xs ih =>
            unfold share at ih ⊢
            rw [List.countP_cons,ne,ite_eq_right (by decide)]
            exact ih
        exact empty vs
      rw [zero,Nat.zero_add,ite_eq_right (fun z => (show ¬ Valid R y from of_decide_eq_true z) h)]
      exact ih
    rw [ite_eq_left (decide_eq_true h), ← Nat.add_assoc,Nat.mul_succ,Nat.add_comm (share vs p y)]
    exact ⟨Nat.le_trans ih.1 (Nat.le_add_right _ _), Nat.add_le_add ih.2 hi⟩

/-- The unresolved fraction is an explicit finite-time error bar on
the eventual share of either named orientation. -/
theorem interval (reach : Reached R root) (hp : Valid R p) (balanced : Balanced vs L)
    (keep : ∀ a ∈ L, Stable R a) (x : Field V) (n : Nat) :
    vs.length * wins p x L n ≤ L.length ^ n * share vs p x ∧
    L.length ^ n * share vs p x ≤ vs.length * (wins p x L n + misses act (Valid R) L x n) := by
  rw [← conserved hp balanced keep]
  exact bounds reach hp vs x (words L n)

end UHM.OrientationShare
