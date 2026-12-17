import TripleAmbiguity
import TripleDecoder
import TripleTilts

/-! Sharp experiment counts for full, noiseless block covariance.
A preparation is a strictly positive normalized vector. A cover may
have zero coordinates. The obstruction holds inside its positive part. -/
set_option autoImplicit false
namespace UHM.Triples
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)

attribute [local instance] Semiring.natCast Ring.intCast
variable {F : Type} [Field F]
variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [IsCharP F 0] [DecidableEq F] {r : F}

def Identifies {n : Nat} (rate : F) (design : Fin n → Fin 7 → F) : Prop :=
  (∀ j, Prepared (design j)) ∧
  ∀ w v, Cover w → Cover v →
    (∀ j, covariance rate (design j) w = covariance rate (design j) v) → w = v

def Achievable (rate : F) (n : Nat) : Prop :=
  ∃ design : Fin n → Fin 7 → F, Identifies rate design

theorem one_insufficient (hr : 0 < r) {p : Fin 7 → F} (hp : Prepared p) :
    ∃ v, Cover v ∧ (∀ b, 0 < v b) ∧ v ≠ center ∧ covariance r p v = covariance r p center := by
  obtain ⟨v, hv, pos, ne, _, same⟩ := uniform_obstruction hr hp
  exact ⟨v, hv, pos, ne, same⟩

/-- The threshold is exact for every finite number of observations. -/
theorem exact_minimum (hr : 0 < r) (n : Nat) : Achievable r n ↔ 2 ≤ n := by
  constructor
  · rintro ⟨design, hp, inj⟩
    match n with
    | 0 =>
      obtain ⟨v, hv, _, ne, _⟩ := one_insufficient hr uniform_prepared
      exact absurd (inj v center hv center_cover (fun j => Fin.elim0 j)) ne
    | 1 =>
      obtain ⟨v, hv, _, ne, h⟩ := one_insufficient hr (hp 0)
      exact absurd (inj v center hv center_cover (fun j => by
        rw [show j = 0 from Fin.ext (by omega)]; exact h)) ne
    | _ + 2 => omega
  · intro hn
    let design := fun j : Fin n => if j.val = 0 then input first else input second (F := F)
    refine ⟨design, fun j => ?_, ?_⟩
    · unfold design
      split
      · exact first_prepared
      · exact second_prepared
    · intro w v hw hv h
      exact two_identify hr hw hv (h ⟨0, by omega⟩) (h ⟨1, by omega⟩)

/-- The second input may depend arbitrarily on the first measured matrix. -/
theorem adaptive_obstruction (hr : 0 < r) (choose : (Fin 7 → Fin 7 → F) → Fin 7 → F)
    (admissible : Prepared (choose (covariance r uniform center))) :
    ∃ v, Cover v ∧ (∀ b, 0 < v b) ∧ v ≠ center ∧
      covariance r uniform v = covariance r uniform center ∧
      covariance r (choose (covariance r uniform v)) v =
        covariance r (choose (covariance r uniform center)) center := by
  obtain ⟨v, hv, pos, ne, hu, h⟩ := uniform_obstruction hr admissible
  exact ⟨v, hv, pos, ne, hu, by rw [hu]; exact h⟩

/-- With the first input prescribed to be uniform, exactly two additional
preparations are needed. The other two can both be one-axis tilts. -/
theorem uniform_minimum (hr : 0 < r) (n : Nat) :
    (∃ design : Fin (n+1) → Fin 7 → F, Identifies r design ∧ design 0 = uniform) ↔
      2 ≤ n := by
  constructor
  · rintro ⟨design, ⟨hp, inj⟩, first_eq⟩
    match n with
    | 0 =>
      have h := (exact_minimum hr 1).mp ⟨design, hp, inj⟩
      omega
    | 1 =>
      obtain ⟨v, hv, _, ne, hu, h⟩ := uniform_obstruction hr (hp 1)
      apply absurd (inj v center hv center_cover ?_) ne
      intro j
      have cases : j = 0 ∨ j = 1 := (show ∀ x : Fin 2, x = 0 ∨ x = 1 by decide) j
      rcases cases with rfl | rfl
      · rw [first_eq]; exact hu
      · exact h
    | _ + 2 => omega
  · intro hn
    let t := (1 + 1 : F)⁻¹
    have h1 : (0 : F) < 1 := OrderedRing.zero_lt_one
    have h2 := pos_sum h1 h1
    have ht : 0 < t := pos_inv h2
    have lt : t < 1 := by
      have e : t + t = 1 := by
        have eq := Field.mul_inv_cancel (nz h2)
        rw [right_distrib, one_mul] at eq
        exact eq
      have h := OrderedAdd.add_lt_left ht t
      rw [zero_add, e] at h
      exact h
    let design := fun i : Fin (n+1) => if i.val = 0 then uniform
      else tilt uniform (if i.val = 1 then 0 else 1) t
    refine ⟨design, ⟨fun i => ?_, ?_⟩, rfl⟩
    · unfold design
      split
      · exact uniform_prepared
      · exact prepared_tilt uniform_prepared _ ht lt
    · intro w v hw hv h
      exact controlled_covariance hr uniform_prepared hw hv (show (0 : Fin 7) ≠ 1 by decide)
        ht lt ht lt (h 0) (h ⟨1, by omega⟩) (h ⟨2, by omega⟩)

end UHM.Triples
