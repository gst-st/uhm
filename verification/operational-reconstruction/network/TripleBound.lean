import TripleGlobal
import TripleClear

/-! From the exact coefficient checks to the original 21-row response.
There is no polynomial bound or input-order assumption in the public
gain theorem. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup Poly
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast

namespace Reconstruction
open LocalCertificate
variable {F : Type} [Field F]

theorem eval_row (v : Vec F) (j : Fin 7) : (row j).eval v = populations v j := by
  have cases7 : ∀ t : Fin 7, t = 0 ∨ t = 1 ∨ t = 2 ∨ t = 3 ∨ t = 4 ∨ t = 5 ∨ t = 6 :=
    by decide
  rcases cases7 j with rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> rfl

theorem eval_total (v : Vec F) : totalMass.eval v = total (populations v) := by
  rw [totalMass, eval_sumP v (nil1_zero v)]
  exact sum_eq (eval_row v)

private theorem numerator (v : Vec F) (j : Nat) :
    (LocalCertificate.num j).eval v = qnum ((a j).eval v) ((b j).eval v) ((c j).eval v) ((d j).eval v) := by
  have u1 : (c j).eval v - (d j).eval v = (k j).eval v := by
    rw [c,eval_add,sub_eq_iff]
  have u2 : (b j).eval v - (d j).eval v = (i j).eval v + (k j).eval v := by
    rw [b,c,eval_add,eval_add,sub_eq_iff,add_assoc]
  have u3 : (b j).eval v - (c j).eval v = (i j).eval v := by
    rw [b,eval_add,sub_eq_iff]
  have u4 : (a j).eval v - (d j).eval v = x.eval v + (i j).eval v + (k j).eval v := by
    rw [a,b,c,eval_add,eval_add,eval_add,sub_eq_iff,add_assoc,add_assoc]
  have u5 : (a j).eval v - (c j).eval v = x.eval v + (i j).eval v := by
    rw [a,b,eval_add,eval_add,sub_eq_iff,add_assoc]
  have u6 : (a j).eval v - (b j).eval v = x.eval v := by
    rw [a,eval_add,sub_eq_iff]
  simp only [LocalCertificate.num, sq, qnum, qsq, eval_mul, eval_add, u1, u2, u3, u4, u5, u6]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

variable [DecidableEq F]

theorem one_quartet (v : Vec F) (hv : ∀ i, 0 ≤ v i) (hp : Prepared (populations v))
    (l : Fin 35) :
    (lower l).eval v + 360*qspread (populations v (quartet l).1)
      (populations v (quartet l).2.1) (populations v (quartet l).2.2.1)
      (populations v (quartet l).2.2.2) ≤ (upper l).eval v := by
  let sv := fun h => (embedding l h).eval v
  have e := layout_checked l
  simp only [layout,Bool.and_eq_true] at e
  obtain ⟨⟨⟨⟨e1,e2⟩,e3⟩,e4⟩,e5⟩ := e
  have first := eval_same v hv e1
  have second := eval_same v hv e2
  have third := eval_same v hv e3
  have fourth := eval_same v hv e4
  have ht := eval_same v hv e5
  rw [eval_replace,eval_row] at first second third fourth
  rw [eval_replace,eval_total,hp.2] at ht
  have hj : kind l = 1 ∨ kind l = 2 ∨ kind l = 3 := by
    exact (by decide : ∀ i, kind i = 1 ∨ kind i = 2 ∨ kind i = 3) l
  have le := cleared _ hj sv (fun h => eval_nn v hv _)
  have ed : (den (kind l)).eval sv =
      qden ((a (kind l)).eval sv) ((b (kind l)).eval sv)
        ((c (kind l)).eval sv) ((d (kind l)).eval sv) := rfl
  unfold sv at le ed
  rw [ht,mul_one,numerator,ed,first,second,third,fourth,
      ← clear_quartet (hp.1 _) (hp.1 _) (hp.1 _) (hp.1 _), ← mul_assoc, ← right_distrib] at le
  rw [lower,upper,eval_replace,eval_replace]
  rw [mul_comm _ (qden _ _ _ _), mul_comm _ (qden _ _ _ _)] at le
  exact cancel_order (qden_pos (hp.1 _) (hp.1 _) (hp.1 _) (hp.1 _)) le

omit [DecidableEq F] in
private theorem nat_pos (m : Nat) (h : 0 < m) : (0 : F) < OfNat.ofNat m := by
  rw [← Semiring.natCast_eq_ofNat m]
  exact OrderedRing.pos_natCast_of_pos (R := F) m h

/-- Quantitative floor correction, with no denominator in the statement. -/
theorem sorted_bound (v : Vec F) (hv : ∀ i, 0 ≤ v i) (hp : Prepared (populations v)) :
    716 * populations v 6 + 2520 * spread (populations v) ≤ (168 : F) := by
  have cub := sound global_injective floor_certificate v hv
  unfold cubicL cubicR at cub
  simp only [eval_add,eval_mul,eval_num v 168,eval_num v 716,eval_num v 7,eval_total,hp.2,
    mul_one,eval_sumP v (nil3_zero v)] at cub
  let L := total (fun i => (lower i).eval v)
  let U := total (fun i => (upper i).eval v)
  let S := spread (populations v)
  change 716 * populations v 6 + 7*U ≤ 168 + 7*L at cub
  have loc : L + 360*S ≤ U := by
    have h := sum_mono (one_quartet v hv hp)
    rw [sum_add, sum_mul, ← spread_quartets] at h
    exact h
  have le := scale_ineq (nat_pos 7 (by decide)) loc
  have h := Std.IsPreorder.le_trans _ _ _
    ((OrderedAdd.add_le_right_iff (716 * populations v 6)).mp le) cub
  rw [left_distrib, ← mul_assoc (7 : F) 360, ← Semiring.ofNat_mul 7 360,
    add_comm (7*L), ← add_assoc] at h
  exact (OrderedAdd.add_le_left_iff (7*L)).mpr h

variable [DecidableLE F]

theorem strict_spread {p : Fin 7 → F} (hp : Prepared p) : 15 * spread p < 1 := by
  obtain ⟨v,hv,pv,eq⟩ := prepared_sorted hp
  rw [eq]
  have h := sorted_bound v hv pv
  have pos := OrderedRing.mul_pos (nat_pos 716 (by decide)) (pv.1 6)
  have lt := (OrderedAdd.add_lt_left_iff (2520 * spread (populations v))).mp pos
  rw [AddCommMonoid.zero_add] at lt
  have bound := Preorder.lt_of_lt_of_le lt h
  have k := nat_pos (F := F) 168 (by decide)
  have no : ¬ (1 : F) ≤ 15 * spread (populations v) := by
    intro bad
    have rev := scale_ineq k bad
    rw [mul_one, ← mul_assoc, ← Semiring.ofNat_mul 168 15] at rev
    exact (Std.lt_iff_le_and_not_ge.mp bound).2 rev
  exact Std.lt_iff_le_and_not_ge.mpr ⟨(Std.IsLinearPreorder.le_total _ _).resolve_right no,no⟩

end Reconstruction

variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] [DecidableLE F]

omit [DecidableEq F] [DecidableLE F] in
private theorem sum_strict {n : Nat} (u : Fin (n+1) → F) (h : ∀ i, u i < 1) :
    total u < ((n+1 : Nat) : F) := by
  have s := sum_mono (fun i : Fin n => Preorder.le_of_lt (h i.succ))
  rw [sum_const,mul_one] at s
  rw [step,Semiring.natCast_succ,add_comm (n : F)]
  exact Preorder.lt_of_lt_of_le ((OrderedAdd.add_lt_left_iff _).mp (h 0))
    ((OrderedAdd.add_le_right_iff (1 : F)).mp s)

/-- Strict ceiling in summed units for any nonempty finite design.
Only the actual input preparation and response hypotheses are needed. -/
theorem strict_gain_ceiling {n : Nat} {d : Fin (n+1) → Fin 7 → F} {g : F}
    (hp : ∀ i, Prepared (d i)) (h : Gain d g) : 2100 * g < ((n+1 : Nat) : F) := by
  have ub := sum_strict _ (fun i => Reconstruction.strict_spread (hp i))
  have pos : (0 : F) < 15 := by
    rw [← natCast_eq_ofNat 15]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  have lo := scale_ineq pos (gain_ceiling h)
  rw [sum_mul] at ub
  rw [← mul_assoc, ← Semiring.ofNat_mul 15 140] at lo
  exact Preorder.lt_of_le_of_lt lo ub

end UHM.Triples
