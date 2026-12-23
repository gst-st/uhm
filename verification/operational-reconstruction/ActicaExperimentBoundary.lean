import ActicaExperimentOrders
set_option autoImplicit false

/-! Two independent obstructions. Noncommuting actions may never open
a previously quiet channel. Even if they do, the change of the instrument
may still have no effect on the operation of the next receiver. -/
namespace UHM.SelfExperiment
open ContactTransport
variable {X : Type} (L : X → X → X)
def Consequence (p : Three X) :=
  let q := sweep L p
  L (left L q).2.1 ≠ L (L p.2.1 q.1)

namespace Chart
variable {L} {m : Nat} {c : Int → X} (h : Chart L m c) (all : Function.Surjective c)
include h all

theorem quiet (x r : Int) : Quiet L (c x) (c r) ↔ (m : Int) ∣ 4*(x-r) := by
  unfold Quiet
  constructor
  · intro same
    have e := congrFun same (c 0)
    rw [h.act,h.act,h.act,h.congr,show 2*(2*x-r)-0-(2*r-0)=4*(x-r) by omega] at e
    exact e
  intro multiple
  funext t
  obtain ⟨i,rfl⟩ := all t
  rw [h.act,h.act,h.act,h.congr,show 2*(2*x-r)-i-(2*r-i)=4*(x-r) by omega]
  exact multiple

omit h all in
private theorem shiftDvd (u v : Int) (prior : (m : Int) ∣ 4*(u-v)) (z : Int) :
    (m : Int) ∣ 4*(u-(2*z-v)) ↔ (m : Int) ∣ 8*(z-v) := by
  obtain ⟨k,e⟩ := prior
  constructor <;> rintro ⟨l,f⟩ <;> exact ⟨k-l,by rw [Int.mul_sub (m : Int)];omega⟩

theorem triggering (x r z : Int) :
    Trigger L (c r) (c x) (c z) ↔ (m : Int) ∣ 4*(x-r) ∧ ¬ (m : Int) ∣ 8*(z-r) := by
  unfold Trigger
  rw [h.act,h.quiet all,h.quiet all]
  exact and_congr_right fun e => not_congr (shiftDvd x r e z)

variable (law : Law L)
include law
theorem cutoff (r x z : Int) (silent : Quiet L (c x) (c r)) :
    Consequence L (c r,c x,c z) ↔ ¬ (m : Int) ∣ 16*(z-r) := by
  change L (L (L (L (c z) (L (c x) (c r))) (c x)) (L (c z) (L (c x) (c r)))) ≠
    L (L (c x) (L (c z) (L (c x) (c r)))) ↔ _
  rw [intervention law,criterion law,h.act,h.act,h.triggering all]
  rw [and_iff_right (by simp : (m : Int) ∣ 4*((2*z-(2*x-r))-(2*z-(2*x-r))))]
  apply not_congr
  obtain ⟨k,e⟩ := (h.quiet all x r).mp silent
  constructor <;> rintro ⟨l,f⟩ <;>
    exact ⟨6*k-l,by rw [Int.mul_sub (m : Int),← Int.mul_assoc,Int.mul_comm (m : Int) 6,Int.mul_assoc];omega⟩

omit law in
theorem insulation : Insulated L ↔ (m : Int) ∣ 8 := by
  constructor
  · intro rigid
    have zero := (h.quiet all 0 0).mpr (by simp)
    have one := rigid _ _ (c 1) zero
    rw [h.act,h.quiet all] at one
    obtain ⟨j,e⟩ := one
    exact ⟨-j,by rw [Int.mul_neg];omega⟩
  intro block x r z
  obtain ⟨i,rfl⟩ := all x
  obtain ⟨j,rfl⟩ := all r
  obtain ⟨k,rfl⟩ := all z
  rw [h.act,h.quiet all,h.quiet all]
  exact fun e => (shiftDvd i j e k).mpr (Int.dvd_mul_of_dvd_left block)

theorem possible :
    (∃ p, Gain L p ∧ Consequence L p) ↔ ¬ (m : Int) ∣ 16 := by
  constructor
  · rintro ⟨⟨r,x,z⟩,new,change⟩ bad
    obtain ⟨i,rfl⟩ := all r
    obtain ⟨j,rfl⟩ := all x
    obtain ⟨k,rfl⟩ := all z
    exact ((h.cutoff all law i j k new.1).mp change) (Int.dvd_mul_of_dvd_left bad)
  intro ok
  have small : ¬ (m : Int) ∣ 8 := fun e => ok (Int.dvd_trans e (by decide))
  have start : Gain L (c 0,c 0,c 1) := by
    rw [criterion law,h.triggering all]
    simpa using small
  exact ⟨_,start,(h.cutoff all law 0 0 1 start.1).mpr (by simpa using ok)⟩

end Chart
end UHM.SelfExperiment
