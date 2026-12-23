import ActicaContactSource
set_option autoImplicit false

/-! Structural alternatives and a minimum-scale realization. -/
namespace UHM.ContactMeter
open OperationalNetwork WordResponse MathFoundations.Autogeny.ActionDynamics
open ContactBalance RouteGrid

variable {m k c b g : Int} {xs : List Int}

def Possible (m k c b : Int) (xs : List Int) (z : Int) :=
  ∃ t, Finish step (start b xs) t ∧ sq (raw m k t) cross = c*z

theorem spectrum (valid : Universal m k c b xs) (z : Int) :
    Possible m k c b xs z ↔ ∃ d, Routes xs d ∧ 24*c+4*d = c*z := by
  constructor
  · rintro ⟨t,e,h⟩
    exact ⟨_,(exactRange b xs _).mp ⟨t,e,rfl⟩,(heldOut (valid t e).1).symm.trans h⟩
  · rintro ⟨d,r,h⟩
    obtain ⟨t,e,rfl⟩ := (exactRange b xs d).mpr r
    exact ⟨t,e,(heldOut (valid t e).1).trans h⟩

private theorem recover (p : 0 < c) (z f : Int) (u : c*f = c*z) : z = f :=
  Int.eq_of_mul_eq_mul_left (Int.ne_of_gt p) u.symm

theorem noContest (p : 0 < c) (valid : Universal m k c b []) (z : Int) :
    Possible m k c b [] z ↔ z = 24 := by
  rw [spectrum valid z]
  constructor
  · rintro ⟨d,r,h⟩
    cases r
    exact recover p _ _ (by omega)
  · rintro rfl
    exact ⟨0,.nil,by omega⟩

theorem oneContest (p : 0 < c) (u : c = 2*g) (valid : Universal m k c b [g]) (z : Int) :
    Possible m k c b [g] z ↔ z = 22 ∨ z = 26 := by
  rw [spectrum valid z]
  constructor
  · rintro ⟨d,r,h⟩
    cases r with
    | left _ r => cases r; exact .inr (recover p _ _ (by omega))
    | right _ r => cases r; exact .inl (recover p _ _ (by omega))
  · rintro (rfl|rfl)
    · exact ⟨_,.right g .nil,by omega⟩
    · exact ⟨_,.left g .nil,by omega⟩

theorem twoContests (p : 0 < c) (u : c = 4*g) (valid : Universal m k c b [g,g]) (z : Int) :
    Possible m k c b [g,g] z ↔ z = 22 ∨ z = 24 ∨ z = 26 := by
  rw [spectrum valid z]
  constructor
  · rintro ⟨d,r,h⟩
    cases r with
    | left _ r =>
      cases r with
      | left _ r => cases r; exact .inr (.inr (recover p _ _ (by omega)))
      | right _ r => cases r; exact .inr (.inl (recover p _ _ (by omega)))
    | right _ r =>
      cases r with
      | left _ r => cases r; exact .inr (.inl (recover p _ _ (by omega)))
      | right _ r => cases r; exact .inl (recover p _ _ (by omega))
  · rintro (rfl|rfl|rfl)
    · exact ⟨_,.right g (.right g .nil),by omega⟩
    · exact ⟨_,.right g (.left g .nil),by omega⟩
    · exact ⟨_,.left g (.left g .nil),by omega⟩

theorem leastScale (pos : 0 < c) (base : 0 ≤ b) (paid : Positive xs) (has : xs ≠ [])
    (valid : Universal m k c b xs) : c = 12*b ∧ 24 ≤ c := by
  obtain ⟨p,shape⟩ := (classify pos base paid).mp valid
  have total := reserve p pos
  have a : c = 12*b := by
    rcases shape with nil | ⟨g,rfl,h⟩ | ⟨g,rfl,h⟩
    · exact (has nil).elim
    · simp at total;omega
    · simp at total;omega
  refine ⟨a,?_⟩
  have sq := p.left
  by_cases h : m ≤ -9
  · have e := Int.mul_le_mul (show 9 ≤ -m by omega) (show 9 ≤ -m by omega)
      (by decide) (by omega)
    rw [Int.neg_mul_neg] at e
    omega
  by_cases high : 9 ≤ m
  · have e := Int.mul_le_mul high high (by decide) (by omega)
    omega
  · have e := Int.mul_nonneg (show 0 ≤ 8-m by omega) (show 0 ≤ 8+m by omega)
    rw [Int.sub_mul,Int.mul_add,Int.mul_add] at e
    omega

/-- Existence at the lower bound for each branch structure. -/
theorem examples :
    Universal 12 8 24 8 [] ∧ Universal 12 8 24 2 [12] ∧ Universal 12 8 24 2 [6,6] := by
  refine ⟨?_,?_,?_⟩
  · apply (classify (by decide) (by decide) (by simp [Positive])).mpr
    exact ⟨⟨rfl,rfl,rfl⟩,.inl rfl⟩
  · apply (classify (by decide) (by decide) (by simp [Positive])).mpr
    exact ⟨⟨rfl,rfl,rfl⟩,.inr (.inl ⟨12,rfl,rfl⟩)⟩
  · apply (classify (by decide) (by decide) (by simp [Positive])).mpr
    exact ⟨⟨rfl,rfl,rfl⟩,.inr (.inr ⟨6,rfl,rfl⟩)⟩

/-- A refinement preserves the available total and the original
calibration. Requiring an integer meter on every path now fails. -/
theorem refined :
    (∀ t, Finish step (start 2 [3,3,6]) t → Measured 12 8 24 t) ∧
    ¬ Universal 12 8 24 2 [3,3,6] := by
  refine ⟨fun _ e => (prepared e).mpr ⟨rfl,rfl,rfl⟩,fun all => ?_⟩
  have bad := (gridIff.mp (allOutcomes.mp all).2).2 3 (by simp)
  exact (by decide : ¬ (24 : Int) ∣ 4*3) bad

end UHM.ContactMeter
