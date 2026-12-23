import ActicaExperimentBoundary
import ActicaReturnFamily
set_option autoImplicit false

namespace UHM.SelfExperiment.Controls
open ContactTransport ActicaReturnFamily Order
variable (m : Nat) [NeZero m]

theorem chart : Chart (@reflect m _) m (mark m) := by
  refine ⟨Nat.pos_of_ne_zero (NeZero.ne m),?_,fun i j => by rw [mirror,show 2*i=i+i by omega]⟩
  intro i j
  have pos := Int.natCast_pos.mpr (Nat.pos_of_ne_zero (NeZero.ne m))
  constructor
  · intro eq
    have e := congrArg (fun u : Fin m => (u.val : Int)) eq
    change ((i % m).toNat : Int) = (j % m).toNat at e
    rwa [Int.toNat_of_nonneg (Int.emod_nonneg _ (Int.ne_of_gt pos)),
      Int.toNat_of_nonneg (Int.emod_nonneg _ (Int.ne_of_gt pos))] at e
  intro eq
  exact Fin.ext (congrArg Int.toNat eq)

theorem all : Function.Surjective (mark m) := fun i => ⟨_,ActicaReturnFamily.repr i⟩

theorem law : Law (@reflect m _) := by
  refine ⟨fun i j => ⟨_,involution i j⟩,fun i =>
    Function.LeftInverse.injective (involution i),(overlap _).mpr ?_⟩
  intro x y z
  obtain ⟨i,rfl⟩ := all m x
  obtain ⟨j,rfl⟩ := all m y
  obtain ⟨k,rfl⟩ := all m z
  simp only [mirror]
  exact congrArg _ (by omega)

theorem eight : Clash (@reflect 8 _) (mark 8 0) (mark 8 1) ∧ Insulated (@reflect 8 _) := by
  refine ⟨fun eq => ?_,((chart 8).insulation (all 8)).mpr (by decide)⟩
  have e := (law 8).same _ _ |>.mpr eq
  exact (by decide : ¬ (↑(8:Nat) : Int) ∣ 4*(0-1)) (((chart 8).quiet (all 8) 0 1).mp e)

theorem sixteen :
    Gain (@reflect 16 _) (mark 16 0,mark 16 0,mark 16 1) ∧
    ¬ ∃ p, Gain (@reflect 16 _) p ∧ Consequence (@reflect 16 _) p := by
  constructor
  · rw [criterion (law 16),(chart 16).triggering (all 16)]
    decide
  intro h
  exact ((chart 16).possible (all 16) (law 16)).mp h (by decide)

def seed : Three (Fin 5) := (0,1,3)

def alternating (p : Three (Fin 5)) := right reflect (left reflect p)

/-- Each edge fires every other step, yet in the entire run no actual
contact ever encounters the silent pair needed for activation. -/
theorem skipped (n : Nat) :
    let p := Nat.repeat alternating n seed
    ¬ Quiet reflect p.2.1 p.1 ∧ ¬ Quiet reflect p.2.2 (left reflect p).2.1 := by
  have orbit (k : Nat) : ∃ j : Fin 6, Nat.repeat alternating k seed = Nat.repeat alternating j.val seed := by
    induction k with
    | zero => exact ⟨0,rfl⟩
    | succ k ih =>
      obtain ⟨j,e⟩ := ih
      rw [Nat.repeat,e]
      by_cases wrap : j.val = 5
      · rw [wrap]; exact ⟨0,rfl⟩
      exact ⟨⟨j.val+1,by omega⟩,rfl⟩
  obtain ⟨j,e⟩ := orbit n
  rw [e]
  have neq : ∀ i : Fin 6, let p := Nat.repeat alternating i.val seed
      p.2.1 ≠ p.1 ∧ p.2.2 ≠ (left reflect p).2.1 := by decide
  have test (x r : Fin 5) (diff : x ≠ r) : ¬ Quiet reflect x r := by
    have unique : ∀ a b : Fin 5, reflect (reflect a b) 0 = reflect b 0 → a = b := by decide
    exact fun quiet => diff (unique _ _ (congrFun quiet 0))
  exact ⟨test _ _ (neq j).1,test _ _ (neq j).2⟩

theorem opened : Gain reflect (sample reflect seed 2) ∧ Consequence reflect (sample reflect seed 2) := by
  have e : sample reflect seed 2 = (0,0,2) := rfl
  rw [e]
  exact ⟨⟨rfl,fun bad => absurd (congrFun bad 0) (by decide)⟩,
    fun bad => absurd (congrFun bad 0) (by decide)⟩

end UHM.SelfExperiment.Controls
