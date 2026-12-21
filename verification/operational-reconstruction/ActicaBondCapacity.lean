import ActicaFibreCost
import Std
set_option autoImplicit false

/-! Reversible preparation on a fixed block of patches. Zero denotes
idle and the two nonzero modes are occupied. Polarities are spectators.
The permutation can act on the whole block, with no locality or time
bound. Only the designated prefix has a prescribed final value. -/

namespace UHM.BondCapacity
open UHM.FibreCost

abbrev Word (k : Nat) := { w : List (Fin 3) // w.length = k }

def Prepares (k j : Nat) (allowed : Fin 3 → Prop) : Prop :=
  ∃ p : Shuffle (Word k), ∀ w, (∀ d ∈ w.val, allowed d) →
    (p.run w).val.take j = List.replicate j 0

section Packing
variable {A : Type}

private theorem get_injective {xs : List A} (nd : xs.Nodup) :
    Function.Injective xs.get := by
  intro i j eq
  apply Fin.ext
  rcases Nat.lt_trichotomy i.val j.val with lt|same|gt
  · exact False.elim (List.pairwise_iff_getElem.mp nd _ _ i.isLt j.isLt lt eq)
  · exact same
  exact False.elim (List.pairwise_iff_getElem.mp nd _ _ j.isLt i.isLt gt eq.symm)

/-- Match by position, then extend the matching to the whole state space. -/
private theorem packing [DecidableEq A] (xs ys : List A) (hx : xs.Nodup) (hy : ys.Nodup) :
    (∃ p : Shuffle A, ∀ x ∈ xs, p.run x ∈ ys) ↔ xs.length ≤ ys.length := by
  constructor
  · rintro ⟨p,hp⟩
    have nd : (xs.map p.run).Nodup :=
      List.Pairwise.map p.run (fun _ _ ne eq => ne (p.injective eq)) hx
    have sub : xs.map p.run ⊆ ys := by
      intro y hy'
      obtain ⟨x,mem,rfl⟩ := List.mem_map.mp hy'
      exact hp x mem
    simpa only [List.length_map] using fit nd sub
  intro le
  let t := fun i : Fin xs.length => ys.get (i.castLE le)
  have inj : Function.Injective t := by
    intro i j eq
    have same : i.castLE le = j.castLE le := get_injective hy eq
    exact Fin.ext (congrArg (@Fin.val ys.length) same)
  refine ⟨complete xs.get t (List.finRange xs.length),?_⟩
  intro x mem
  obtain ⟨i,rfl⟩ := List.get_of_mem mem
  rw [completed _ _ (get_injective hx) inj (List.nodup_finRange _) i (List.mem_finRange i)]
  exact List.get_mem _ _

end Packing

variable {k j : Nat}

private def prepend (d : Fin 3) (w : Word k) : Word (k+1) :=
  ⟨d :: w.val,by rw [List.length_cons,w.property]⟩

private def words (alphabet : List (Fin 3)) : (n : Nat) → List (Word n)
  | 0 => [⟨[],rfl⟩]
  | n+1 => alphabet.flatMap fun d => (words alphabet n).map (prepend d)

private theorem count (a : List (Fin 3)) (k : Nat) : (words a k).length = a.length ^ k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [words,List.length_flatMap,List.length_map,ih,List.map_const',
      List.sum_replicate_nat,Nat.pow_succ']

private theorem distinct {a : List (Fin 3)} (ha : a.Nodup) (k : Nat) : (words a k).Nodup := by
  induction k with
  | zero => simp [words]
  | succ k ih =>
    rw [words]
    apply List.pairwise_flatMap.mpr
    constructor
    · intro d _
      exact List.Pairwise.map (prepend d) (fun _ _ ne eq =>
        ne (Subtype.ext (List.cons.inj (congrArg Subtype.val eq)).2)) ih
    apply ha.imp
    intro d e ne x hx y hy eq
    obtain ⟨u,_,rfl⟩ := List.mem_map.mp hx
    obtain ⟨v,_,rfl⟩ := List.mem_map.mp hy
    exact ne (List.cons.inj (congrArg Subtype.val eq)).1

private theorem mem_words (a : List (Fin 3)) (w : Word k) :
    w ∈ words a k ↔ ∀ d ∈ w.val, d ∈ a := by
  induction k with
  | zero =>
    obtain ⟨w,h⟩ := w
    obtain rfl := List.eq_nil_of_length_eq_zero h
    simp [words]
  | succ k ih =>
    rw [words]
    constructor
    · intro mem
      obtain ⟨d,hd,h⟩ := List.mem_flatMap.mp mem
      obtain ⟨v,hv,rfl⟩ := List.mem_map.mp h
      exact List.forall_mem_cons.mpr ⟨hd,(ih v).mp hv⟩
    obtain ⟨_ | ⟨d,t⟩,len⟩ := w
    · contradiction
    let v : Word k := ⟨t,Nat.succ.inj len⟩
    intro h
    obtain ⟨hd,ht⟩ := List.forall_mem_cons.mp h
    exact List.mem_flatMap.mpr ⟨d,hd,List.mem_map.mpr ⟨v,(ih v).mpr ht,rfl⟩⟩

private def prefixIdle (le : j ≤ k) (w : Word (k-j)) : Word k :=
  ⟨List.replicate j 0 ++ w.val,by
    rw [List.length_append,List.length_replicate,w.property,Nat.add_sub_of_le le]⟩

private def targets (le : j ≤ k) :=
  (words (List.finRange 3) (k-j)).map (prefixIdle le)

private theorem targets_distinct (le : j ≤ k) : (targets le).Nodup :=
  List.Pairwise.map (prefixIdle le) (fun _ _ ne eq =>
    ne (Subtype.ext (List.append_cancel_left (congrArg Subtype.val eq))))
      (distinct (List.nodup_finRange _) _)

private theorem mem_targets (le : j ≤ k) (w : Word k) :
    w ∈ targets le ↔ w.val.take j = List.replicate j 0 := by
  constructor
  · intro h
    obtain ⟨v,_,rfl⟩ := List.mem_map.mp h
    change (List.replicate j 0 ++ v.val).take j = _
    rw [List.take_append_of_le_length (by simp),List.take_replicate,Nat.min_self]
  intro h
  let v : Word (k-j) := ⟨w.val.drop j,by rw [List.length_drop,w.property]⟩
  refine List.mem_map.mpr ⟨v,(mem_words _ _).mpr (fun d _ => List.mem_finRange d),?_⟩
  apply Subtype.ext
  change List.replicate j 0 ++ w.val.drop j = w.val
  rw [← h,List.take_append_drop]

/-- The input alphabet can list the allowed modes in any order, once each.
Each of the remaining output positions ranges over all three modes. -/
theorem alphabet_iff (k j : Nat) (le : j ≤ k) (a : List (Fin 3)) (ha : a.Nodup)
    (allowed : Fin 3 → Prop) (recognizes : ∀ d, d ∈ a ↔ allowed d) :
    Prepares k j allowed ↔ a.length ^ k ≤ 3 ^ (k-j) := by
  have h := packing (words a k) (targets le) (distinct ha _) (targets_distinct le)
  rw [count,targets,List.length_map,count,List.length_finRange] at h
  rw [← h]
  unfold Prepares
  apply exists_congr
  intro p
  apply forall_congr'
  intro w
  rw [mem_words,← mem_targets le]
  simp only [recognizes,targets]

/-- All binary choices are unknown. A single permutation must work for
all of them and remain reversible even on words containing idle modes. -/
theorem occupied_iff (k j : Nat) (le : j ≤ k) :
    Prepares k j (· ≠ 0) ↔ 2 ^ k ≤ 3 ^ (k-j) :=
  alphabet_iff k j le [1,2] (by decide) _ (by
    intro d
    rw [List.mem_cons,List.mem_cons,iff_false_intro List.not_mem_nil,or_false]
    match d with
    | ⟨0,_⟩ | ⟨1,_⟩ | ⟨2,_⟩ => decide +revert)

private theorem fits {allowed : Fin 3 → Prop} (h : Prepares k j allowed) (one : allowed 1) :
    j ≤ k := by
  obtain ⟨p,hp⟩ := h
  let w : Word k := ⟨List.replicate k 1,List.length_replicate⟩
  have eq := congrArg List.length (hp w (fun _ mem => (List.mem_replicate.mp mem).2.symm ▸ one))
  rw [List.length_take,(p.run w).property,List.length_replicate] at eq
  exact eq ▸ Nat.min_le_right j k

/-- Keep the size constraint explicit even when the block is empty. -/
theorem capacity (k j : Nat) :
    Prepares k j (· ≠ 0) ↔ j ≤ k ∧ 2 ^ k ≤ 3 ^ (k-j) := by
  constructor
  · intro h
    have le := fits h (by decide)
    exact ⟨le,(occupied_iff k j le).mp h⟩
  rintro ⟨le,bound⟩
  exact (occupied_iff k j le).mpr bound

/-- Without an input restriction, no positive prefix can be prepared. -/
theorem full_iff (k j : Nat) :
    Prepares k j (fun _ => True) ↔ j = 0 := by
  constructor
  · rintro ⟨p,h⟩
    let w : Word k := ⟨List.replicate k 1,List.length_replicate⟩
    have eq := h (p.undo w) (fun _ _ => trivial)
    rw [p.right] at eq
    change (List.replicate k 1).take j = List.replicate j (0 : Fin 3) at eq
    rw [List.take_replicate] at eq
    by_cases hz : j = 0
    · exact hz
    have mem : (0 : Fin 3) ∈ List.replicate j 0 := List.mem_replicate.mpr ⟨hz,rfl⟩
    rw [← eq] at mem
    exact False.elim ((by decide : (0 : Fin 3) ≠ 1) (List.mem_replicate.mp mem).2)
  rintro rfl
  exact ⟨⟨id,id,fun _ => rfl,fun _ => rfl⟩,fun _ _ => rfl⟩

/-- Three occupied patches are necessary and sufficient for the first idle mode. -/
theorem one_idle_iff (k : Nat) : Prepares k 1 (· ≠ 0) ↔ 3 ≤ k := by
  rw [capacity]
  constructor
  · rintro ⟨le,bound⟩
    rcases (show k = 1 ∨ k = 2 ∨ 3 ≤ k by omega) with rfl|rfl|large
    · exact False.elim ((by decide : ¬ 2 ^ 1 ≤ 3 ^ (1-1)) bound)
    · exact False.elim ((by decide : ¬ 2 ^ 2 ≤ 3 ^ (2-1)) bound)
    exact large
  intro h
  refine ⟨by omega,?_⟩
  obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le h
  rw [Nat.sub_add_comm (by decide : 1 ≤ 3),Nat.pow_add,Nat.pow_add]
  exact Nat.mul_le_mul (by decide) (Nat.pow_le_pow_left (by decide) n)

end UHM.BondCapacity
