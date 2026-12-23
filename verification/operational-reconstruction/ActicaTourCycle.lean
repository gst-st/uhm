import ActicaTourMotion
set_option autoImplicit false

namespace UHM.Organization.JointTour
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {d r q : X × X} {m n : Nat}

theorem window {k : Nat} (pos : 0 < n) (small : k < m*n) :
    ∃ i j, i < m ∧ j < n ∧ k = n*i+j := by
  refine ⟨k/n,k%n,?_,Nat.mod_lt _ pos,(Nat.div_add_mod k n).symm⟩
  have eq := Nat.div_add_mod k n
  rw [Nat.mul_comm] at small
  exact Nat.lt_of_not_ge fun le => Nat.not_lt_of_ge
    (Nat.le_trans (Nat.mul_le_mul_left n le) (by omega)) small

theorem once (h : Flat L) (cd : Period L d m) (cq : Period L q n)
    (r : X × X) (x y : X) {k l : Nat} (sk : k < m*n) (sl : l < m*n)
    (same : (atStep L d r q n x y k).1 = (atStep L d r q n x y l).1) : k = l := by
  obtain ⟨i,j,hi,hj,rfl⟩ := window cq.pos sk
  obtain ⟨a,b,ha,hb,rfl⟩ := window cq.pos sl
  rw [position h _ _ _ _ _ _ _ hj,position h _ _ _ _ _ _ _ hb] at same
  obtain ⟨first,last⟩ := Prod.mk.inj same
  cases cd.distinct x i a hi ha first
  rw [cq.distinct _ j b hj hb last]

private theorem multiple (wrap : ∀ x, run L q x m = x) (y : X) (k : Nat) :
    run L q y (k*m) = y := by
  induction k with
  | zero => rw [Nat.zero_mul]; rfl
  | succ k ih => rw [Nat.succ_mul,later,ih,wrap]

theorem finish {F : X → X} (h : Flat L) (cd : Period L d m) (cq : Period L q n)
    (wrap : ∀ t, run L q t m = t) (hs : Sends F (effect L d) (effect L r)) (x : X) :
    atStep L d r q n x (F x) (m*n) = ((x,F x),0) := by
  rw [Nat.mul_comm,boundary h cq.pos,site,← hs.path,cd.back,multiple wrap]
  rfl

theorem shifted (cq : Period L q n) (x y : X) (k : Nat) :
    Accessible L (run L q x k) [q] y ↔ Accessible L x [q] y := by
  rw [cq.reduce x k,positive,positive]
  constructor
  · rintro ⟨j,hit⟩
    exact ⟨_,(later q x _ _).trans hit⟩
  rintro ⟨j,hit⟩
  refine ⟨n-k%n+j,?_⟩
  rw [← later,← Nat.add_assoc,Nat.add_sub_of_le (Nat.le_of_lt (Nat.mod_lt k cq.pos)),
    later,cq.back,hit]

end UHM.Organization.JointTour
