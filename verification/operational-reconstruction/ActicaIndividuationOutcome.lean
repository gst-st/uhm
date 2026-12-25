import ActicaIndividuationScale
import ActicaIndividuationWorld
set_option autoImplicit false

namespace UHM.IndividuationWorld
open IndividuationLinear IndividuationBus IndividuationScale NecessityBirth FreeLaw

def pairAt (d x : Nat) := tune (older d x) (younger d x)
def reading (d x t : Nat) :=
  iterate (regulate (pairAt d x) (0,0)) (x,x) t

theorem realized (d x t : Nat) :
    generate (act d) (.seed (initial x) 2) (t+1) =
      embed (.running (filled x) (pairAt d x) (reading d x t)) :=
  (execution (act d) x).2.2.2 t

/-- The full ambient phase test includes disturbances smaller than
the physical seed. State explicitly when the periods are nontrivial. -/
theorem absolute (d x : Nat) :
    (1 < older d x ∧ 1 < younger d x) ∧ Full (pairAt d x) ↔
      0 < d ∧ x = 1 ∧ d%3 ≠ 1 := by
  rw [← activeCoprime]
  exact ⟨fun ⟨p,h⟩ => ⟨p,(tuned _ _ p.1 p.2).mp h⟩,
    fun ⟨p,h⟩ => ⟨p,(tuned _ _ p.1 p.2).mpr h⟩⟩

theorem scaling (d x t : Nat) (px : 0 < x) :
    reading d x t = phases x (reading d 1 t) := by
  have k := linearRun d x px (1,1) (0,0) t
  simp only [phases,Nat.mul_one,Nat.mul_zero] at k
  exact k

/-- This test quantifies over every scaled change and every scaled
target. Its deadline is in packets, independent of amplitude. -/
def Intrinsic (d x : Nat) := ∀ u v, valid (pairAt d 1) u → valid (pairAt d 1) v →
    iterate (regulate (pairAt d x) (phases x v)) (phases x u) (horizon (pairAt d 1)-1) =
      phases x v

theorem intrinsic (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    Intrinsic d x ↔ d%3 ≠ 1 := by
  have complete : Intrinsic d x ↔ Full (pairAt d 1) := by
    constructor
    · intro h
      exact ⟨privateTune _ _,fun u v vu vv =>
        (targetIff d x px u v _).mp (h u v vu vv)⟩
    intro h u v vu vv
    exact (targetIff d x px u v _).mpr (h.2 u v vu vv)
  rw [complete]
  exact ⟨fun h => ((absolute d 1).mp ⟨active d 1 pd Nat.zero_lt_one,h⟩).2.2,
    fun good => ((absolute d 1).mpr ⟨pd,rfl,good⟩).2⟩

/-- An invariant on the generated run for all times. -/
theorem residue (d x t : Nat) :
    let g := Nat.gcd (older d x) (younger d x)
    (reading d x t).1 % g = x % g ∧ (reading d x t).2 % g = x % g := by
  have keep (a : Cell) (k : Nat) : iterate (correct a 0) x k % divisor a = x % divisor a := by
    induction k with
    | zero => rfl
    | succ k ih => rw [iterate,correct,conserved,ih]
  rw [reading,regulate,pairAt,independent (privateTune _ _),residual]
  refine ⟨keep ⟨older d x,younger d x⟩ t,?_⟩
  rw [Nat.gcd_comm]
  exact keep ⟨younger d x,older d x⟩ t

theorem blocked (d x t : Nat) (px : 0 < x) (bad : d%3 = 1) :
    (reading d x t).1 ≠ 0 ∧ (reading d x t).2 ≠ 0 := by
  have h := residue d x t
  dsimp only at h
  rw [periodGcd,ite_eq_left bad,Nat.mod_eq_of_lt (show x < 3*x by omega)] at h
  have ne (v : Nat) (e : v % (3*x) = x) : v ≠ 0 := by
    intro z
    rw [z,Nat.zero_mod] at e
    exact Nat.ne_of_gt px e.symm
  exact ⟨ne _ h.1,ne _ h.2⟩

theorem restoration (d x : Nat) (pd : 0 < d) (px : 0 < x) :
    (∃ t, reading d x t = (0,0)) ↔ d%3 ≠ 1 := by
  constructor
  · rintro ⟨t,e⟩ bad
    exact (blocked d x t px bad).1 (congrArg Prod.fst e)
  intro good
  have live := active d 1 pd Nat.zero_lt_one
  have h := (intrinsic d x pd px).mpr good (1,1) (0,0) live
    ⟨Nat.zero_lt_of_lt live.1,Nat.zero_lt_of_lt live.2⟩
  simp only [phases,Nat.mul_one,Nat.mul_zero] at h
  exact ⟨_,h⟩

end UHM.IndividuationWorld
