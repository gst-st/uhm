import ActicaOrientationBias
import ActicaFibreCost
import ActicaEntropyLedger
set_option autoImplicit false

/-! A finite environment can improve a readiness event by a reversible
interaction exactly when some excluded microstate is heavier than an
included one. No prior over microstates or locality of a swap is assumed. -/
namespace UHM.ReadyOrder
open OrientationBias FibreCost
variable {X : Type} {xs : List X} {w : X → Nat} {g : X → Bool}

def Sorted (w : X → Nat) (g : X → Bool) :=
  ∀ x y, g x = false → g y = true → w x ≤ w y

private def floorOf (w : X → Nat) (g : X → Bool) : List X → Nat
  | [] => 0
  | x :: l => max (if g x then 0 else w x) (floorOf w g l)

theorem cut (ok : Sorted w g) (xs : List X) :
    ∃ c : Nat, (∀ x ∈ xs, g x = false → w x ≤ c) ∧ (∀ y, g y = true → c ≤ w y) := by
  refine ⟨floorOf w g xs,?_⟩
  induction xs with
  | nil => exact ⟨by simp,fun _ _ => Nat.zero_le _⟩
  | cons z l ih =>
    rw [floorOf]
    constructor
    · intro x hx h
      rcases List.mem_cons.mp hx with rfl|m
      · rw [h]; exact Nat.le_max_left _ _
      exact Nat.le_trans (ih.1 x m h) (Nat.le_max_right _ _)
    intro y hy
    apply Nat.max_le.mpr
    refine ⟨?_,ih.2 y hy⟩
    cases e : g z
    · exact ok z y e hy
    exact Nat.zero_le _

private theorem dual (w : X → Nat) (g f : X → Bool) (c : Nat)
    (l : List X) (lo : ∀ x ∈ l, g x = false → w x ≤ c)
    (hi : ∀ y, g y = true → c ≤ w y) :
    mass l w f + l.countP g * c ≤ mass l w g + l.countP f * c := by
  induction l with
  | nil => simp [mass]
  | cons x l ih =>
    have rem := ih (fun i m => lo i (.tail _ m))
    simp only [mass,List.map_cons,List.sum_cons,List.countP_cons,restrict] at rem ⊢
    cases e : g x
    · have hx := lo x List.mem_cons_self e
      cases f x <;> simp only [Bool.false_eq_true,ite_false,ite_true,Nat.add_zero,Nat.succ_mul] <;> omega
    have hx := hi x e
    cases f x <;> simp only [ite_true,Nat.succ_mul,Bool.false_eq_true,ite_false,Nat.add_zero] <;> omega

theorem optimal (ok : Sorted w g) (xs : List X) (f : X → Bool)
    (slots : xs.countP f = xs.countP g) : mass xs w f ≤ mass xs w g := by
  obtain ⟨c,lo,hi⟩ := cut ok xs
  have h := dual w g f c xs lo hi
  rw [slots] at h
  exact Nat.le_of_add_le_add_right h

theorem bound (ok : Sorted w g) (f : X → Bool) (slots : xs.countP f = xs.countP g)
    (T : X → X) (perm : Closed xs T) : mass xs w (f ∘ T) ≤ mass xs w g := by
  apply optimal ok
  rw [← List.countP_map]
  exact (List.Perm.countP_eq f perm).trans slots

private theorem invariant {l r : List X} (p : l.Perm r) (w : X → Nat) (g : X → Bool) :
    mass l w g = mass r w g :=
  (p.map _).sum_nat

variable [DecidableEq X]

theorem swapGain (once : xs.Nodup) (full : ∀ x, x ∈ xs) (x y : X)
    (bad : g x = false) (good : g y = true) (w : X → Nat) :
    Closed xs (exchange x y) ∧
    mass xs w (g ∘ exchange x y) + w y = mass xs w g + w x := by
  have ne : y ≠ x := fun e => Bool.false_ne_true (bad.symm.trans (e ▸ good))
  obtain ⟨left,first⟩ := EntropyLedger.front (full x)
  have mem : y ∈ left := (List.mem_cons.mp (first.mem_iff.mp (full y))).resolve_left ne
  obtain ⟨tail,second⟩ := EntropyLedger.front mem
  have perm := first.trans (List.Perm.cons x second)
  have nd := perm.nodup_iff.mp once
  have idle (i) (mi : i ∈ tail) : exchange x y i = i := by
    have a : i ≠ x := by intro e; subst i; exact (List.nodup_cons.mp nd).1 (.tail _ mi)
    have b : i ≠ y := by intro e; subst i; exact (List.nodup_cons.mp (List.nodup_cons.mp nd).2).1 mi
    simp [exchange,a,b]
  have rest : tail.map (exchange x y) = tail :=
    Eq.trans (List.map_congr_left (g := id) idle) (List.map_id _)
  constructor
  · refine (perm.map _).trans (List.Perm.trans ?_ perm.symm)
    rw [List.map_cons,List.map_cons,rest]
    simpa [exchange,ne] using List.Perm.swap x y tail
  have h : mass tail w (g ∘ exchange x y) = mass tail w g := by
    apply congrArg List.sum
    exact List.map_congr_left (fun i mi => by simp [restrict,idle i mi])
  rw [invariant perm,invariant perm w g]
  simp only [mass,List.map_cons,List.sum_cons] at h ⊢
  rw [h]
  simp [restrict,exchange,ne,good,bad,Nat.add_comm,Nat.add_left_comm]

/-- Only transpositions are needed for necessity. The conclusion
also rules out any global restructuring by a permutation. -/
theorem frontier (once : xs.Nodup) (full : ∀ x, x ∈ xs) :
    Sorted w g ↔ ∀ T : X → X, Closed xs T → mass xs w (g ∘ T) ≤ mass xs w g := by
  constructor
  · exact fun h => bound h _ rfl
  intro maximal x y bad good
  obtain ⟨closed,eq⟩ := swapGain once full x y bad good w
  have h := Nat.add_le_add_right (maximal _ closed) (w y)
  rw [eq] at h
  exact Nat.le_of_add_le_add_left h
end UHM.ReadyOrder
