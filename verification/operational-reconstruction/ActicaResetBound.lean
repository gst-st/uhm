import ActicaResetCapacity
import ActicaPhaseMeter
set_option autoImplicit false

/-! One resource unit is the capacity to restore an arbitrary b-valued
register to its blank. Output units o have to work on all independent
data; consumed input units i become available places to store the data.
h and j count possible hidden records before and after the run. -/
namespace UHM.ResetBound
open ResetCapacity

def Pack (b h j i o : Nat) :=
  ∃ f : Fin (h*b^o) → Fin (j*b^i), Function.Injective f

variable {b h j k i o : Nat}

theorem threshold (hb : 1 < b) (le : i ≤ o) :
    Pack b h j (k*i) (k*o) ↔ h*b^(k*(o-i)) ≤ j := by
  rw [Pack,storageIff (Nat.lt_trans Nat.zero_lt_one hb)
    (Nat.mul_le_mul_left k le),Nat.mul_sub]

theorem bounded (hb : 1 < b) (space : j < h*b^k)
    (run : Pack b h j (k*i) (k*o)) : o ≤ i := by
  apply Nat.le_of_not_lt
  intro lt
  have grow : k ≤ k*(o-i) := Nat.le_mul_of_pos_right _ (by omega)
  have lower := (threshold hb (Nat.le_of_lt lt)).mp run
  exact Nat.not_lt_of_ge (Nat.le_trans (Nat.mul_le_mul_left h
    (Nat.pow_le_pow_right (by omega : 0 < b) grow)) lower) space

/-- Exact failure at equality. A tape of k blank symbols can absorb
k unknown symbols without any nominal input capacity. -/
theorem tape (hb : 1 < b) (h i k : Nat) :
    Pack b h (h*b^k) (k*i) (k*(i+1)) := by
  apply (threshold hb (Nat.le_succ _)).mpr
  rw [show i.succ-i = 1 by omega,Nat.mul_one]
  exact Nat.le_refl _

theorem decoder {A B : Type} (f : A → B) (g : B → A) (undo : ∀ x, g (f x) = x) :
    Function.Injective f := fun x y e => (undo x).symm.trans ((congrArg g e).trans (undo y))

/-- A bounded stock is sufficient, but not required. The cost test
only needs one batch whose hidden space grows by less than b^k. -/
def Batch (b i o : Nat) := ∃ h j k : Nat,
  0 < h ∧ j < h*b^k ∧ Pack b h j (k*i) (k*o)

theorem batch (hb : 1 < b) : Batch b i o ↔ o ≤ i := by
  constructor
  · rintro ⟨_,_,_,_,space,run⟩
    exact bounded hb space run
  · intro le
    refine ⟨1,1,1,by decide,by simpa only [Nat.one_mul,Nat.pow_one] using hb,?_⟩
    exact (budgetIff hb (by decide : 0 < 1)).mpr (Nat.mul_le_mul_left 1 le)

/-- Explicit nonnegative, measured resource units, without truncation.
Existence of some packing alone is an equivalent restatement of an
inequality. A physical claim needs an independently supplied encoder. -/
def Supply (b : Nat) (input output : Int) := ∃ u v : Nat,
  input = (u : Int) ∧ output = (v : Int) ∧ Batch b u v

def Both (b : Nat) (input output : Int) :=
  Supply b input output ∧ Supply b output input

variable {a c : Int}
theorem weak (hb : 1 < b) (p : Supply b a c) : c ≤ a := by
  obtain ⟨u,v,rfl,rfl,t⟩ := p
  exact Int.ofNat_le.mpr ((batch hb).mp t)

theorem passive (hb : 1 < b) (p : Supply b a c) : PhaseMeter.Passive a c :=
  (PhaseMeter.budget a c).mpr (weak hb p)

theorem precise (hb : 1 < b) (p : Both b a c) : a = c :=
  Int.le_antisymm (weak hb p.2) (weak hb p.1)

theorem buffered (hb : 1 < b) (p : Both b a c) : BornChannel.Buffered a c :=
  (BornChannel.noLeak _ _).mpr (precise hb p)

end UHM.ResetBound
