import ScaleTail
set_option autoImplicit false

/-! Stabilization by at most N-1 strict identifications. The count
uses last representatives, not the enumeration of all input words. -/
namespace UHM.ScaleTail
universe u v
variable {A : Type u} {X : Type v} (f : A → X → X)

def Halt (n : Nat) := ∀ x y, By f (n+1) x y → By f n x y

variable {f} {n : Nat}

theorem Halt.bound (h : Halt f n) {x y : X} (e : Tail f x y) : By f n x y := by
  obtain ⟨m,g⟩ := e
  induction m generalizing x y with
  | zero => exact g.later (Nat.zero_le _)
  | succ m ih => exact h x y (succ.mpr (fun a => ih (succ.mp g a)))

theorem Halt.next (h : Halt f n) : Halt f (n+1) :=
  fun _ _ e => (h.bound ⟨_,e⟩).later (Nat.le_succ _)

theorem Halt.limit (h : Halt f n) : Common f ↔ LimitAt f n :=
  ⟨fun common w le _ _ => ⟨fun e => common ⟨w,e⟩,fun e => h.bound e w le⟩,enough⟩

structure Menu (A : Type u) where
  letters : List A
  cover : ∀ a, a ∈ letters

namespace Menu
variable (M : Menu A) (f : A → X → X) [DecidableEq X]

@[instance_reducible] def check : ∀ n, DecidableRel (By f n)
  | 0, x, y => decidable_of_iff (x=y) zero.symm
  | n+1, x, y =>
    letI : DecidableRel (By f n) := check n
    decidable_of_iff (∀ a ∈ M.letters, By f n (f a x) (f a y))
      ⟨fun h => succ.mpr (fun a => h a (M.cover a)),fun h a _ => succ.mp h a⟩

def old (n : Nat) (x : X) (xs : List X) := ∃ y ∈ xs, By f n x y

@[instance_reducible] def test (n : Nat) (x : X) (xs : List X) : Decidable (old f n x xs) :=
  letI : DecidableRel (By f n) := M.check f n
  inferInstanceAs (Decidable (∃ y ∈ xs, By f n x y))

def count (n : Nat) : List X → Nat
  | [] => 0
  | x::xs => @ite _ (old f n x xs) (M.test f n x xs) (count n xs) (count n xs+1)

theorem upper (n : Nat) (xs : List X) : M.count f n xs ≤ xs.length := by
  induction xs with
  | nil => exact Nat.zero_le _
  | cons x xs ih => rw [count,List.length_cons]; split <;> omega

theorem positive (n : Nat) (x : X) (xs : List X) : 0 < M.count f n (x::xs) := by
  induction xs generalizing x with
  | nil =>
    rw [count]
    split
    · next h => obtain ⟨_,bad,_⟩ := h; contradiction
    · exact Nat.zero_lt_succ _
  | cons y xs ih =>
    rw [count]
    split
    · exact ih y
    · exact Nat.zero_lt_succ _

omit [DecidableEq X] in
theorem grow (n : Nat) (x : X) (xs : List X) (e : old f n x xs) : old f (n+1) x xs := by
  obtain ⟨y,mem,h⟩ := e
  exact ⟨y,mem,h.later (Nat.le_succ _)⟩

theorem down (n : Nat) (xs : List X) : M.count f (n+1) xs ≤ M.count f n xs := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    rw [count,count]
    have h := grow f n x xs
    split
    · split
      · exact ih
      · exact Nat.le.step ih
    · next later =>
      rw [ite_eq_right (mt h later)]
      exact Nat.succ_le_succ ih

theorem same (n : Nat) (xs : List X) (e : M.count f n xs ≤ M.count f (n+1) xs) :
    ∀ x ∈ xs, ∀ y ∈ xs, By f (n+1) x y → By f n x y := by
  induction xs with
  | nil => simp
  | cons z xs ih =>
    have d := M.down f n xs
    have g := grow f n z xs
    have pair : M.count f n xs ≤ M.count f (n+1) xs ∧
        (old f (n+1) z xs → old f n z xs) := by
      rw [count,count] at e
      split at e
      · next hz =>
        rw [ite_eq_left (g hz)] at e
        exact ⟨e,fun _ => hz⟩
      · split at e
        · exact False.elim (Nat.not_succ_le_self _ (Nat.le_trans e d))
        · next hz => exact ⟨Nat.le_of_succ_le_succ e,fun h => (hz h).elim⟩
    have tail := ih pair.1
    have link (y : X) (hy : y ∈ xs) (p : By f (n+1) z y) : By f n z y := by
      obtain ⟨u,mem,zu⟩ := pair.2 ⟨y,hy,p⟩
      exact (By.eqv f n).trans zu (tail u mem y hy ((By.eqv f _).trans
        ((By.eqv f _).symm (zu.later (Nat.le_succ _))) p))
    intro x hx y hy p
    rcases List.mem_cons.mp hx with rfl|mx <;> rcases List.mem_cons.mp hy with rfl|my
    · exact (By.eqv f n).refl _
    · exact link _ my p
    · exact (By.eqv f n).symm (link _ mx ((By.eqv f _).symm p))
    · exact tail x mx y my p

include M in
theorem depth (xs : List X) (full : ∀ x, x ∈ xs) : Halt f (xs.length - 1) := by
  have progress (n : Nat) : Halt f n ∨ M.count f n xs + n ≤ xs.length := by
    induction n with
    | zero => exact Or.inr (M.upper f 0 xs)
    | succ n ih =>
      rcases ih with h|h
      · exact Or.inl h.next
      rcases Nat.lt_or_ge (M.count f (n+1) xs) (M.count f n xs) with l|l
      · exact Or.inr (by omega)
      · exact Or.inl (Halt.next (n := n) (fun x y => M.same f n xs l x (full x) y (full y)))
  rcases progress (xs.length - 1) with h|h
  · exact h
  intro x y e
  apply M.same f _ xs _ x (full x) y (full y) e
  cases xs with
  | nil => exact False.elim (List.not_mem_nil (full x))
  | cons z zs =>
    have pos := M.positive f ((z::zs).length - 1 + 1) z zs
    simp only [List.length_cons] at *
    omega

end Menu
end UHM.ScaleTail
