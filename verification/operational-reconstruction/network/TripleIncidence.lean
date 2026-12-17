import TripleSums

/-! Off-diagonal pair sums determine the full second moment, including
the diagonal. The same identity preserves all seven cover constraints. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]

def joint (z : Fin 35 → F) (i j : Fin 7) : F :=
  total fun b => if has b i then (if has b j then z b else 0) else 0

theorem joint_edge (z : Fin 35 → F) (e : Fin 21) :
    joint z (pair e).1 (pair e).2 = pairSum z e := by
  apply sum_eq
  intro b
  unfold hits
  cases has b (pair e).1 <;> cases has b (pair e).2 <;> rfl

theorem joint_symm (z : Fin 35 → F) (i j : Fin 7) : joint z i j = joint z j i := by
  apply sum_eq
  intro b
  cases has b i <;> cases has b j <;> rfl

theorem joint_diag (z : Fin 35 → F) (i : Fin 7) : joint z i i = nodeSum z i := by
  apply sum_eq
  intro b
  cases has b i <;> rfl

theorem joint_row (z : Fin 35 → F) (i : Fin 7) :
    total (joint z i) = nodeSum z i + nodeSum z i + nodeSum z i := by
  unfold joint nodeSum
  rw [sum_swap, ← sum_add, ← sum_add]
  apply sum_eq
  intro b
  cases has b i
  · simp only [Bool.false_eq_true, ↓reduceIte, sum_zero, add_zero]
  · simp only [↓reduceIte]
    exact gate_sum (fun _ => z b) b

theorem char_nz [IsCharP F 0] (n : Nat) (hn : n ≠ 0) : (n : F) ≠ 0 := by
  intro h
  exact hn (by simpa using (IsCharP.natCast_eq_zero_iff (α := F) (p := 0) n).mp h)

theorem complete_pairs [IsCharP F 0] {z : Fin 35 → F} (h : ∀ e, pairSum z e = 0)
    (i j : Fin 7) : joint z i j = 0 := by
  have ordered : ∀ a c, a < c → joint z a c = 0 := by
    intro a c hac
    obtain ⟨e, he⟩ := enumeration.1 a c hac
    have eq := (joint_edge z e).trans (h e)
    rw [he] at eq
    exact eq
  have off : ∀ k, k ≠ i → joint z i k = 0 := by
    intro k hk
    rcases Nat.lt_or_gt_of_ne (show k.val ≠ i.val from fun e => hk (Fin.ext e)) with lt | gt
    · exact (joint_symm z i k).trans (ordered k i lt)
    · exact ordered i k gt
  by_cases hij : j = i
  · subst j
    have eq := joint_row z i
    rw [sum_only _ i off, joint_diag, add_comm (_ + _)] at eq
    have two : nodeSum z i + nodeSum z i = 0 := by
      have e := congrArg (fun x => x - nodeSum z i) eq.symm
      simpa only [add_comm (nodeSum z i) (_ + _), add_sub_cancel, sub_self] using e
    rw [joint_diag]
    apply vanishes (char_nz 2 (by decide))
    rw [natCast_succ, natCast_one, right_distrib, one_mul, two]
  · exact off j hij

theorem pair_zero [IsCharP F 0] {z : Fin 35 → F} (h : ∀ e, pairSum z e = 0)
    (i : Fin 7) : nodeSum z i = 0 := (joint_diag z i).symm.trans (complete_pairs h i i)

theorem node_sub (w v : Fin 35 → F) (i : Fin 7) :
    nodeSum (fun b => w b - v b) i = nodeSum w i - nodeSum v i := by
  unfold nodeSum
  rw [← sum_sub]
  apply sum_eq
  intro b
  cases has b i <;> simp [sub_self]

theorem node_scale (c : F) (w : Fin 35 → F) (i : Fin 7) :
    nodeSum (fun b => c * w b) i = c * nodeSum w i := by
  unfold nodeSum
  rw [← sum_mul]
  apply sum_eq
  intro b
  cases has b i <;> simp [mul_zero]

theorem pair_scale (c : F) (w : Fin 35 → F) (e : Fin 21) :
    pairSum (fun b => c * w b) e = c * pairSum w e := by
  unfold pairSum
  rw [← sum_mul]
  apply sum_eq
  intro b
  cases hits e b <;> simp [mul_zero]

theorem pair_sub (w v : Fin 35 → F) (e : Fin 21) :
    pairSum (fun b => w b - v b) e = pairSum w e - pairSum v e := by
  unfold pairSum
  rw [← sum_sub]
  apply sum_eq
  intro b
  cases hits e b <;> simp [sub_self]

theorem count_site (c : F) (i : Fin 7) : nodeSum (fun _ => c) i = 15 * c := by
  have counts : ∀ j : Fin 7, total (fun b => if has b j then 1 else 0) = (15 : Nat) := by
    decide
  have cast (n : Nat) (f : Fin n → Nat) :
      total (fun j => (f j : F)) = ((total f : Nat) : F) := by
    induction n with
    | zero => exact natCast_zero.symm
    | succ n ih =>
      rw [step, ih (fun j => f j.succ)]
      unfold total
      rw [Fin.foldr_succ (n := n)]
      exact (Semiring.natCast_add (α := F) (f 0) (total (fun j : Fin n => f j.succ))).symm
  have one : nodeSum (fun _ => (1 : F)) i = 15 := by
    rw [← natCast_eq_ofNat 15, ← counts i]
    refine Eq.trans ?_ (cast 35 (fun b => if has b i then 1 else 0))
    apply sum_eq
    intro b
    cases has b i <;> simp [natCast_zero, natCast_one]
  have h := node_scale c (fun _ => (1 : F)) i
  simpa only [mul_one, one_mul, one, mul_comm c] using h

end UHM.Triples
