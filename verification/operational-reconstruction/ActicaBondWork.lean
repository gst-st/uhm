import ActicaBondCapture
set_option autoImplicit false

/-! Derive the microstates stable against a transfer in either direction
from the same occupation energy on each half. Sign and scale are free.
All balances concern endpoints, not a bound on dissipation. -/
namespace UHM.BondWork
open BondCell BondPress BondCapture
open CarrierContact (digit idle)

def energy (e : Nat → Int) (p : Patch) :=
  e (p.1.toNat + p.2.1.toNat) + e (p.2.2.1.toNat + p.2.2.2.toNat)

def gap (e : Nat → Int) := e 0 + e 2 - 2 * e 1

def Stable (e : Nat → Int) (p : Patch) :=
  energy e p ≤ energy e (forward p) ∧ energy e p ≤ energy e (backward p)

variable (e : Nat → Int)

theorem sector (p : Patch) (h : charge p = 2) :
    energy e p = 2 * e 1 + (if mode p = idle then gap e else 0) := by
  obtain ⟨a,b,c,d⟩ := p
  cases a <;> cases b <;> cases c <;> cases d <;>
    simp [charge,energy,mode,idle,gap] at h ⊢ <;> omega

theorem stable (p : Patch) (h : charge p = 2) :
    Stable e p ↔ if mode p = idle then gap e ≤ 0 else 0 ≤ gap e := by
  have rev : charge (backward p) = 2 := by simp [backward,h]
  rw [Stable,sector e p h,sector e _ ((conserved p).trans h),sector e _ rev]
  have f : mode (forward p) = turn (mode p) := rfl
  have b : mode (backward p) = revertTurn (mode p) := rfl
  rw [f,b,Int.add_le_add_iff_left,Int.add_le_add_iff_left]
  rcases (CarrierContact.valid_iff _).mp ((valid_mode_iff _).mpr h) with a|a|a <;> rw [a]
  · change (gap e ≤ 0 ∧ gap e ≤ 0) ↔ gap e ≤ 0
    exact ⟨And.left,fun t => ⟨t,t⟩⟩
  · change (0 ≤ gap e ∧ (0 : Int) ≤ 0) ↔ 0 ≤ gap e
    exact ⟨And.left,fun t => ⟨t,Int.le_refl _⟩⟩
  change ((0 : Int) ≤ 0 ∧ 0 ≤ gap e) ↔ 0 ≤ gap e
  exact ⟨And.right,fun t => ⟨Int.le_refl _,t⟩⟩

theorem positive (p : Patch) (h : charge p = 2) (sign : 0 < gap e) :
    Stable e p ↔ Paired p := by
  rw [stable e p h,occupancy]
  simp [h,Int.not_le_of_gt sign,Int.le_of_lt sign]

theorem negative (p : Patch) (h : charge p = 2) (sign : gap e < 0) :
    Stable e p ↔ mode p = idle := by
  rw [stable e p h]
  simp [Int.not_le_of_gt sign,Int.le_of_lt sign]

theorem flat (p : Patch) (h : charge p = 2) (sign : gap e = 0) : Stable e p := by
  rw [stable e p h,sign]
  split <;> exact Int.le_refl _

def block (x : Triple Patch) := energy e x.1 + energy e x.2.1 + energy e x.2.2

theorem paid (x : Triple Patch) (fresh : Fresh x) (sign : 0 < gap e) :
    block e x + gap e ≤ block e (execute press x) := by
  obtain ⟨a,u⟩ := (occupancy _).mp fresh.1
  obtain ⟨b,v⟩ := (occupancy _).mp fresh.2.1
  obtain ⟨c,w⟩ := (occupancy _).mp fresh.2.2
  let y := execute press x
  have h := preserved press x
  have q : charge y.1 = 2 := (congrArg (fun t => t.1.2) h).trans a
  have r : charge y.2.1 = 2 := (congrArg (fun t => t.2.1.2) h).trans b
  have s : charge y.2.2 = 2 := (congrArg (fun t => t.2.2.2) h).trans c
  have first : mode y.1 = idle := release x fresh
  change _ ≤ block e y
  unfold block
  rw [sector e _ a,sector e _ b,sector e _ c,sector e _ q,sector e _ r,sector e _ s,
    ite_eq_right u,ite_eq_right v,ite_eq_right w,ite_eq_left first]
  split <;> split <;> omega

end UHM.BondWork
