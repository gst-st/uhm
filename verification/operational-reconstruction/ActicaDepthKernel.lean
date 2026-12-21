import Std
set_option autoImplicit false

namespace UHM.DepthKernel

variable {X : Type} (l r : X → X)

/-- Equality of the endpoints of every common sequence of exactly n turns. -/
def Same : Nat → X → X → Prop
  | 0, x, y => x = y
  | n + 1, x, y => Same n (l x) (l y) ∧ Same n (r x) (r y)

instance same_decidable [DecidableEq X] (n : Nat) : DecidableRel (Same l r n) :=
  Nat.rec (motive := fun k => DecidableRel (Same l r k))
    (fun x y => decEq x y)
    (fun _ ih x y => @instDecidableAnd _ _ (ih (l x) (l y)) (ih (r x) (r y))) n

theorem same_equivalence (n : Nat) : Equivalence (Same l r n) := by
  induction n with
  | zero => exact ⟨fun _ => rfl, Eq.symm, Eq.trans⟩
  | succ n ih =>
    exact ⟨fun _ => ⟨ih.refl _, ih.refl _⟩,
      fun h => ⟨ih.symm h.1, ih.symm h.2⟩,
      fun h k => ⟨ih.trans h.1 k.1, ih.trans h.2 k.2⟩⟩

theorem same_step (n : Nat) (x y : X) : Same l r n x y → Same l r (n+1) x y := by
  induction n generalizing x y with
  | zero => intro h; exact ⟨congrArg l h, congrArg r h⟩
  | succ _ ih => exact fun h => ⟨ih _ _ h.1, ih _ _ h.2⟩

theorem same_mono {m n : Nat} {x y : X} (h : m ≤ n) : Same l r m x y → Same l r n x y := by
  induction h with
  | refl => exact id
  | step _ ih => exact fun h => same_step l r _ x y (ih h)

/-- A single unchanged step absorbs all later equalities. -/
theorem same_fixed {n : Nat} (fixed : ∀ x y, Same l r (n+1) x y → Same l r n x y)
    {m : Nat} {x y : X} (h : Same l r m x y) : Same l r n x y := by
  induction m generalizing x y with
  | zero => exact same_mono l r (Nat.zero_le _) h
  | succ _ ih => exact fixed x y ⟨ih h.1, ih h.2⟩

/-- Count each class at its last occurrence in the list. -/
private def classes (R : X → X → Prop) [DecidableRel R] : List X → Nat
  | [] => 0
  | x :: xs => classes R xs + if ∃ y ∈ xs, R x y then 0 else 1

private theorem classes_bounds (R : X → X → Prop) [DecidableRel R] (xs : List X) :
    classes R xs ≤ xs.length ∧ (0 < xs.length → 0 < classes R xs) := by
  induction xs with
  | nil => simp [classes]
  | cons x xs ih =>
    simp only [classes, List.length_cons]
    split
    · next h =>
      obtain ⟨y, hy, _⟩ := h
      exact ⟨Nat.le.step ih.1, fun _ => ih.2 (List.length_pos_of_mem hy)⟩
    · exact ⟨Nat.succ_le_succ ih.1, fun _ => Nat.succ_pos _⟩

/-- Coarsening never increases the count. At equal counts the two
relations coincide on all entries, including repeated entries. -/
private theorem classes_compare {R S : X → X → Prop} [DecidableRel R] [DecidableRel S]
    (eR : Equivalence R) (eS : Equivalence S) (sub : ∀ x y, R x y → S x y) (xs : List X) :
    classes S xs ≤ classes R xs ∧
    (classes S xs = classes R xs → ∀ x ∈ xs, ∀ y ∈ xs, S x y → R x y) := by
  induction xs with
  | nil => simp [classes]
  | cons z zs ih =>
    have inc : (∃ x ∈ zs, R z x) → ∃ x ∈ zs, S z x := by
      rintro ⟨x,hx,h⟩
      exact ⟨x,hx,sub _ _ h⟩
    have cost : (if ∃ x ∈ zs, S z x then 0 else 1) ≤ (if ∃ x ∈ zs, R z x then 0 else 1) := by
      split
      · exact Nat.zero_le _
      · next fresh => simp [mt inc fresh]
    simp only [classes]
    refine ⟨Nat.add_le_add ih.1 cost, ?_⟩
    intro eq
    have tail := ih.2 (by omega)
    have head (x : X) (hx : x ∈ zs) (h : S z x) : R z x := by
      rw [ite_eq_left (show ∃ y ∈ zs, S z y from ⟨x,hx,h⟩)] at eq
      by_cases hit : ∃ y ∈ zs, R z y
      · obtain ⟨y,hy,zy⟩ := hit
        exact eR.trans zy (tail y hy x hx (eS.trans (eS.symm (sub _ _ zy)) h))
      rw [ite_eq_right hit] at eq
      omega
    intro x hx y hy h
    rcases List.mem_cons.mp hx with rfl | mx <;> rcases List.mem_cons.mp hy with rfl | my
    · exact eR.refl _
    · exact head _ my h
    · exact eR.symm (head _ mx (eS.symm h))
    · exact tail _ mx _ my h

variable [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)

/-- Materialize one layer at a time, starting with the diagonal. Each
step tests at most length² pairs against the single preceding table,
using at most two linear membership scans per pair. -/
def table : Nat → List (X × X)
  | 0 => xs.map fun x => (x,x)
  | k + 1 =>
    let prev := table k
    (xs.flatMap fun x => xs.map fun y => (x,y)).filter fun p =>
      decide ((l p.1,l p.2) ∈ prev ∧ (r p.1,r p.2) ∈ prev)

include full

theorem table_iff (k : Nat) (x y : X) : (x,y) ∈ table l r xs k ↔ Same l r k x y := by
  induction k generalizing x y with
  | zero => simp [table, List.mem_map, full, Same]
  | succ k ih =>
    have mem : (x,y) ∈ xs.flatMap (fun a => xs.map fun b => (a,b)) :=
      List.mem_flatMap.mpr ⟨x,full x,List.mem_map.mpr ⟨y,full y,rfl⟩⟩
    simp only [table, List.mem_filter, mem, true_and, decide_eq_true_eq, ih, Same]

/-- Each strict step merges classes. A nonempty list has at least one
class left, so at most length minus one strict steps are possible. -/
theorem same_eventually (x y : X) : (∃ n, Same l r n x y) ↔ Same l r (xs.length - 1) x y := by
  refine ⟨?_, fun h => ⟨_,h⟩⟩
  rintro ⟨m,h⟩
  apply Decidable.byContradiction
  intro late
  have budget (i : Nat) (hi : i ≤ xs.length) :
      classes (Same l r i) xs + i ≤ xs.length := by
    induction i with
    | zero => exact (classes_bounds _ _).1
    | succ i ih =>
      have prev := ih (by omega)
      have cmp := classes_compare (same_equivalence l r i) (same_equivalence l r (i+1))
        (same_step l r i) xs
      rcases Nat.lt_or_eq_of_le cmp.1 with drop | eq
      · omega
      have fixed := fun a b => cmp.2 eq a (full a) b (full b)
      exact False.elim (late (same_mono l r (by omega : i ≤ xs.length - 1) (same_fixed l r fixed h)))
  have bound := budget xs.length (Nat.le_refl _)
  have pos := (classes_bounds (Same l r xs.length) xs).2 (List.length_pos_of_mem (full x))
  omega

theorem same_stable {n : Nat} (hn : xs.length - 1 ≤ n) (x y : X) :
    Same l r n x y ↔ Same l r (xs.length - 1) x y :=
  ⟨fun h => (same_eventually l r xs full x y).mp ⟨n,h⟩, same_mono l r hn⟩

end UHM.DepthKernel
