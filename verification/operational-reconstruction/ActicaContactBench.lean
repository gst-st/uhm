import ActicaContactParity
import ActicaContactSweep
set_option autoImplicit false

/-! Realization for every odd size and a false approval on a proper
orbit, with the same physical law and a different second reference. -/
namespace UHM.ContactTrace.Panel
open ActicaReturnFamily Ring
variable {n : Nat} [NeZero n]

theorem atStep (j : Nat) :
    Nat.repeat (shift n) j (mark n 0) = expand (mark n 0) (mark n j) := by
  unfold expand
  induction j with
  | zero => rw [mirror]; rfl
  | succ j ih =>
    change reflect (mark n 1) (reflect (mark n 0) (Nat.repeat (shift n) j (mark n 0))) = _
    rw [ih,mirror,mirror,mirror,mirror]
    exact congrArg (mark n) (by omega)

theorem rings (k : Nat) (half : k+k=n+1) :
    Tour (shift n) (mark n 0) n ∧ Spans (shift n) (mark n 0) n := by
  have same : mark n (n : Int) = mark n 0 := by
    apply Fin.ext
    change ((n : Int) % n).toNat = ((0 : Int) % n).toNat
    rw [Int.emod_self,Int.zero_emod]
  have origin : expand (mark n 0) (mark n 0) = mark n 0 := (atStep 0).symm
  constructor
  · refine ⟨Nat.pos_of_ne_zero (NeZero.ne _),?_,?_⟩
    · rw [atStep,same,origin]
    intro j pos lt eq
    rw [atStep] at eq
    have e := (laws k half).2.cancel _ (eq.trans origin.symm)
    have val := congrArg Fin.val e
    change ((j : Int) % (n : Int)).toNat = ((0 : Int) % n).toNat at val
    rw [Int.emod_eq_of_lt (by omega) (by omega),Int.zero_emod] at val
    omega
  · intro x
    obtain ⟨y,rfl⟩ := rightOnto k half (mark n 0) x
    exact List.mem_map.mpr ⟨y.val,List.mem_range.mpr y.isLt,by
      rw [atStep,ActicaReturnFamily.repr]⟩

/-- The worked example gives arbitrary input contents and arbitrary
private waiting schedules. -/
theorem ringCost (k : Nat) (half : k+k=n+1) (s : Device (Fin n))
    (ts : List (Device (Fin n) × Pause)) :
    let p := prepare reflect (sensor n) (mark n 0) (mark n 1) s
    (Function.Injective (report reflect (sensor n) (p false ts)) ↔ n/2 ≤ ts.length) ∧
    ((∀ x, visible reflect (sensor n) (p true ts) x = true) ↔ (n+1)/2 ≤ ts.length) :=
  optimum (laws k half).1 spot (by rfl) (involution _) (involution _) (rings k half).1
    (rings k half).2 s ts

/-- The marker returns after three steps on nine sites. Deleting a
route is accepted locally and loses a genuine distinction elsewhere. -/
theorem blindApproval :
    let primary : Device (Fin 9) := ⟨(0,3),(0,0),(0,3)⟩
    let other : Device (Fin 9) := ⟨(0,3),(0,1),(0,3)⟩
    let before := [primary,other]
    let after := [primary]
    let p := reflect (3 : Fin 9) ∘ reflect 0
    Tour p 0 3 ∧
    judge p 0 (sensor 9) (visible reflect (sensor 9) before)
      (visible reflect (sensor 9) after) 3 = some true ∧
    ¬ Keeps reflect (sensor 9) before after := by
  dsimp only
  refine ⟨⟨by decide,by decide,?_⟩,by decide,?_⟩
  · intro j pos lt
    rcases (show j = 1 ∨ j = 2 by omega) with rfl|rfl <;> decide
  · intro ok
    have e := ok 1 7 (by decide)
    exact absurd e (by decide)

end UHM.ContactTrace.Panel
