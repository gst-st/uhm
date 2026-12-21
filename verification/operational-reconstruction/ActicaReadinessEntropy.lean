import ActicaPairRenewal
set_option autoImplicit false

/-! A strict gain above half reduces the binary uncertainty of
disagreement. Apply the full count ledger to the actual implementing
permutation, without postulating independent outputs. -/
namespace UHM.ReadinessEntropy
open EntropyLedger PairRenewal

theorem concentration {a b c d : Nat} (total : a+b = c+d) (initial : b ≤ a)
    (gain : a < c) : weight [a,b] < weight [c,d] := by
  have cross : a^a * b^b ≤ a^c * b^d := by
    obtain ⟨k,h⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt gain)
    have eq : b = k + d := by omega
    calc
      _ = a^a * (b^k * b^d) := by rw [← Nat.pow_add,← eq]
      _ ≤ a^a * (a^k * b^d) :=
        Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ (Nat.pow_le_pow_left initial _))
      _ = _ := by rw [← Nat.mul_assoc,← Nat.pow_add,← h]
  let p := fun x : Bool => if x then d else c
  let q := fun x : Bool => if x then b else a
  apply Nat.lt_of_not_ge
  intro le
  have bound : 1^(bits.map p).sum * weight (bits.map p) ≤
      (bits.map fun x => q x ^ p x).prod := by
    rw [Nat.one_pow,Nat.one_mul]
    change weight [c,d] ≤ a^c * (b^d * 1)
    rw [Nat.mul_one]
    have t : weight [a,b] = a^a * b^b := by simp [weight]
    exact Nat.le_trans le (t.symm ▸ cross)
  have m : (bits.map q).sum = (bits.map p).sum * 1 := by simp [bits,p,q,total]
  have eq := gibbs m bound false List.mem_cons_self
  rw [Nat.one_mul] at eq
  exact (Nat.ne_of_lt gain) eq.symm

def input (P : Pool) (s : Counts) (e : Bool) (h : Pair) := PairRenewal.joint P s (e,h)
def output (P : Pool) (s : Counts) (e : Bool) (h : Pair) := PairRenewal.joint P s (gate (e,h))

variable (P : Pool) (s : Counts)

theorem product : Independent bits ports (input P s) := by
  have rowMap (e : Bool) :
      row ports (input P s) e = (if e then s.2 else s.1) * P.total := by
    simp [input,PairRenewal.joint,ports,row,Pool.total,Pool.weight,Nat.mul_add,Nat.add_assoc]
  have colMap (h : Pair) :
      col bits (input P s) h = (s.1+s.2) * P.weight h := by
    simp [input,PairRenewal.joint,bits,col,Nat.add_mul]
  have tot : (cells bits ports (input P s)).sum = (s.1+s.2)*P.total := by
    simp [cells,grid,input,PairRenewal.joint,ports,bits,Pool.total,Pool.weight,
      Nat.add_mul,Nat.mul_add,Nat.add_assoc]
    ac_rfl
  intro e _ h _
  rw [tot,rowMap,colMap]
  unfold input PairRenewal.joint
  dsimp only
  ac_rfl

theorem permutation :
    (cells bits ports (input P s)).Perm (cells bits ports (output P s)) := by
  have perm := (PairRenewal.exchange (PairRenewal.joint P s)).1
  have h := (perm.map (PairRenewal.joint P s)).symm
  rw [List.map_map] at h
  exact h

theorem counts :
    rows bits ports (input P s) = [s.1 * P.total, s.2 * P.total] ∧
    rows bits ports (output P s) = [(advance P s).1,(advance P s).2] := by
  constructor
  · simp [rows,bits,ports,row,input,PairRenewal.joint,Pool.weight,Pool.total,
      Nat.mul_add,Nat.add_assoc]
  simp [rows,bits,ports,row,output,PairRenewal.joint,gate,FibreCost.exchange,Pool.weight,
    advance,Nat.add_mul,Nat.mul_add,Nat.add_assoc,Nat.add_left_comm,Nat.add_comm]

theorem cost (initial : s.2 ≤ s.1) (push : s.1 * P.b < s.2 * P.a) :
    weight (rows bits ports (input P s)) < weight (rows bits ports (output P s)) ∧
    weight (cols bits ports (output P s)) < weight (cols bits ports (input P s)) ∧
    (marginal bits ports (output P s) < marginal bits ports (input P s) ↔
       ¬ Independent bits ports (output P s)) := by
  have drop : weight (rows bits ports (input P s)) < weight (rows bits ports (output P s)) := by
    rw [(counts P s).1,(counts P s).2]
    apply concentration _ (Nat.mul_le_mul_right _ initial)
    · rw [← PairRenewal.forward,← PairRenewal.before]; exact (improves P s).mpr push
    simp only [Pool.total,advance,Nat.mul_add,Nat.add_mul]
    ac_rfl
  exact ⟨drop,transfer (permutation P s) (product P s) drop⟩

end UHM.ReadinessEntropy
