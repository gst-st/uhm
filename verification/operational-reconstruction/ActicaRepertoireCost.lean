import ActicaRepertoireRank
import LayerRenewal
set_option autoImplicit false

/-! Hidden capacity and endogenous renewal. A is the address port, not
the whole state. The layered source must implement the same F. -/
namespace UHM.ActicaRepertoire
open LayerRenewal ActicaCarrier ActicaEffectPair
variable {k d t n b : Nat} {L : Law k} {F : BitVec k → BitVec k}

/-- Does not require transport of the signed table, or a readout goal. -/
theorem physical (W : Source F) (seed : W.State t) (pos : 0 < n)
    (keep : ∀ j < n, Function.Injective (W.step (t+j)))
    (can : ∀ j < n, ∀ a i, W.Can (t+j) a i)
    (small : ∀ a, ∃ b, W.Room (t+n) a b ∧ b < 2^n) :
    Function.Surjective F :=
  finite.mpr (W.noMerge seed pos keep can small)

/-- Thus the sign test follows from physical constraints and an
unordered complete record, with no calibrated action decoder. -/
theorem forcesSigns (c : Closed L F) (W : Source F) (seed : W.State t) (pos : 0 < n)
    (keep : ∀ j < n, Function.Injective (W.step (t+j)))
    (can : ∀ j < n, ∀ a i, W.Can (t+j) a i)
    (small : ∀ a, ∃ b, W.Room (t+n) a b ∧ b < 2^n) :
    L.apparatus.Recover ∧ k ≤ 3 := by
  have recov := (renewed L F (physical W seed pos keep can small)).mp c
  exact ⟨recov,CarrierWidth.upper _ recov⟩

theorem unique (k : Nat) : (ports k).Nodup :=
  List.pairwise_map.mpr ((List.nodup_finRange _).imp
    (fun ne eq => ne (congrArg BitVec.toFin eq)))

theorem count (k : Nat) : (ports k).length = 2^k := by
  rw [ports,List.length_map,List.length_finRange]

/-- Measured before looking at F. -/
def nulls (L : Law k) := (ports k).filter fun x => !(L.f x x)

theorem distinct (L : Law k) : (nulls L).Nodup := List.Pairwise.filter _ (unique _)

namespace Coherent
variable (h : Coherent L F)
include h

theorem null_iff (x : BitVec k) : x ∈ nulls L ↔ F x = 0 := by
  simp only [nulls,List.mem_filter,cover,true_and,h.kernel]
  cases L.f x x <;> decide

/-- Decomposition into one reached address and one null direction. -/
theorem split (x : BitVec k) : ∃ u, (∃ a, F a = u) ∧
    ∃ z ∈ nulls L, u ^^^ z = x := by
  obtain ⟨u,hu,eq⟩ := h.returns x
  exact ⟨u,hu,u ^^^ x,(h.null_iff _).mpr (by
    rw [h.square.add,eq,BitVec.xor_self]; rfl),by
      rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]⟩

theorem cardinal (E : Sector L F d) : 2^d * (nulls L).length = 2^k := by
  let row := fun i : BitVec d => (nulls L).map fun x => E.port i ^^^ x
  have counts (s : List (BitVec d)) :
      (s.flatMap row).length = s.length * (nulls L).length := by
    induction s with
    | nil => simp
    | cons i s ih =>
      rw [List.flatMap_cons,List.length_append,ih,List.length_cons,Nat.succ_mul,
        Nat.add_comm]
      simp only [row,List.length_map]
  have noDup : ((ports d).flatMap row).Nodup := by
    apply List.pairwise_flatMap.mpr
    constructor
    · intro i _
      exact List.pairwise_map.mpr ((distinct L).imp
        (fun ne eq => ne ((BitVec.xor_right_inj (E.port i)).mp eq)))
    · apply List.Pairwise.imp _ (unique d)
      intro i j ne a ha b hb e
      obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
      obtain ⟨y,hy,rfl⟩ := List.mem_map.mp hb
      have eq := congrArg F e
      change F (E.port i ^^^ x) = F (E.port j ^^^ y) at eq
      rw [h.square.add,h.square.add,(h.null_iff _).mp hx,(h.null_iff _).mp hy] at eq
      exact ne (E.inj (h.stable (E.reached i) (E.reached j)
        ((BitVec.xor_left_inj 0).mp eq)))
  have all : ports k ⊆ (ports d).flatMap row := by
    intro x _
    obtain ⟨u,hu,z,hz,eq⟩ := h.split x
    obtain ⟨i,rfl⟩ := (E.all _).mp hu
    exact List.mem_flatMap.mpr ⟨i,cover _,List.mem_map.mpr ⟨z,hz,eq⟩⟩
  have size := Nat.le_antisymm (fit noDup (ys := ports k) (fun _ _ => cover _))
    (fit (unique k) all)
  rwa [counts,count,count] at size

theorem width_le (E : Sector L F d) : d ≤ k := by
  have bound : 2^d ≤ 2^k := Nat.le_of_dvd (Nat.pow_pos (by decide)) ⟨_,(h.cardinal E).symm⟩
  rcases Nat.lt_or_ge k d with lt | ge
  · have big := Nat.pow_le_pow_right (by decide : 0 < 2) lt
    rw [Nat.pow_succ] at big
    have pos : 0 < 2^k := Nat.pow_pos (by decide)
    omega
  · exact ge

theorem missing (E : Sector L F d) : (nulls L).length = 2^(k-d) := by
  have eq := h.cardinal E
  have le := h.width_le E
  apply Nat.mul_left_cancel (Nat.pow_pos (by decide : 0 < 2) (n := d))
  rw [eq,← Nat.pow_add,Nat.add_sub_of_le le]

/-- It suffices to realize all null inputs after one reset. -/
theorem price (E : Sector L F d) (W : Source F) (seed : W.State t) (pos : 0 < n)
    (keep : ∀ j < n, Function.Injective (W.step (t+j)))
    (can : ∀ j < n, ∀ i ∈ nulls L, W.Can (t+j) (if j = 0 then W.port t seed else 0) i)
    (room : W.Room (t+n) 0 b) :
    2^((k-d)*n) ≤ b := by
  rw [Nat.pow_mul,← h.missing E]
  exact W.cost seed pos _ (distinct _) (fun x hx => (h.null_iff x).mp hx) keep can room

theorem floor (W : Source F) (seed : W.State t) (pos : 0 < n)
    (keep : ∀ j < n, Function.Injective (W.step (t+j)))
    (can : ∀ j < n, ∀ i ∈ nulls L, W.Can (t+j) (if j = 0 then W.port t seed else 0) i)
    (room : W.Room (t+n) 0 b) :
    2^((k-3)*n) ≤ b := by
  obtain ⟨d,⟨E⟩⟩ := h.chart
  exact Nat.le_trans (Nat.pow_le_pow_right (by decide)
    (Nat.mul_le_mul_right n (Nat.sub_le_sub_left (h.rank E) k))) (h.price E W seed pos keep can room)

end Coherent
end UHM.ActicaRepertoire
