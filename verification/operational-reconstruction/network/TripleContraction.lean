import TripleCeiling

/-! A fixed point proof on a closed real box. Compactness is used only
for attainment of a minimum of a scalar Lipschitz function. Neither a
root, an inverse, nor a fixed point theorem is part of the interface. -/
set_option autoImplicit false
namespace UHM.Triples.Contraction
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind

abbrev V (F : Type) := Fin 15 → F
variable {F : Type} [Field F] [LE F] [LT F] [Std.IsLinearOrder F]
  [OrderedRing F]

structure Cube (F : Type) [Field F] [LE F] where
  d : V F → V F → F
  centre : V F
  r : F
  refl : ∀ x, d x x = 0
  symm : ∀ x y, d x y = d y x
  triangle : ∀ x y z, d x z ≤ d x y + d y z
  nn : ∀ x y, 0 ≤ d x y
  sep : ∀ x y, d x y ≤ 0 → x = y
  -- Identify this metric with the sup norm on all fifteen free entries.
  bounds : ∀ x y i, x i - y i ≤ d x y
  peak : ∀ x y, ∃ i, d x y = x i - y i ∨ d x y = y i - x i

def Inside (c : Cube F) (x : V F) := c.d x c.centre ≤ c.r

def Compact (c : Cube F) :=
  ∀ f : V F → F, (∀ x y, Inside c x → Inside c y →
    f x ≤ f y + (c.d x y + c.d x y)) →
      ∃ x, Inside c x ∧ ∀ y, Inside c y → f x ≤ f y

def Small (c : Cube F) (t : V F → V F) :=
  ∀ x y, Inside c x → Inside c y → c.d (t x) (t y) + c.d (t x) (t y) ≤ c.d x y

private theorem half {a b : F} (h : a+a ≤ b+b) : a ≤ b := by
  rcases Std.IsLinearPreorder.le_total a b with ab | ba
  · exact ab
  · have cmp := Std.IsPreorder.le_trans _ _ _ (OrderedAdd.add_le_add ba (Std.IsPreorder.le_refl a)) h
    exact (OrderedAdd.add_le_right_iff b).mpr cmp

theorem shrink {a : F} (h : a+a ≤ a) : a ≤ 0 := by
  apply (OrderedAdd.add_le_right_iff a).mpr
  rwa [add_zero]

variable {c : Cube F} {t : V F → V F}

theorem fixed (compact : Compact c) (hr : 0 ≤ c.r)
    (hc : c.d (t c.centre) c.centre + c.d (t c.centre) c.centre ≤ c.r)
    (small : Small c t) :
    ∃ x, Inside c x ∧ t x = x ∧ ∀ y, Inside c y → t y = y → y = x := by
  have centre : Inside c c.centre := by rw [Inside, c.refl]; exact hr
  have maps (x : V F) (hx : Inside c x) : Inside c (t x) := by
    have d := c.triangle (t x) (t c.centre) c.centre
    apply half
    refine Std.IsPreorder.le_trans _ _ _ (OrderedAdd.add_le_add d d) ?_
    rw [show ∀ a b : F, a+b+(a+b) = a+a+(b+b) from fun _ _ => by ac_rfl]
    exact OrderedAdd.add_le_add (Std.IsPreorder.le_trans _ _ _ (small x _ hx centre) hx) hc
  have lips (x y : V F) (hx : Inside c x) (hy : Inside c y) :
      c.d (t x) x ≤ c.d (t y) y + (c.d x y + c.d x y) := by
    have a := OrderedAdd.add_le_add (Std.IsPreorder.le_refl (c.d (t x) (t y))) (c.nn (t x) (t y))
    rw [add_zero] at a
    have b := c.triangle (t y) y x
    rw [c.symm y x] at b
    refine Std.IsPreorder.le_trans _ _ _ (c.triangle (t x) (t y) x) ?_
    rw [show c.d (t y) y + (c.d x y + c.d x y) =
      c.d x y + (c.d (t y) y + c.d x y) by ac_rfl]
    exact OrderedAdd.add_le_add (Std.IsPreorder.le_trans _ _ _ a (small x y hx hy)) b
  obtain ⟨x,hx,h⟩ := compact (fun x => c.d (t x) x) lips
  have cmp := h (t x) (maps x hx)
  have he := c.sep (t x) x (shrink (Std.IsPreorder.le_trans _ _ _
    (OrderedAdd.add_le_add cmp cmp) (small (t x) x (maps x hx) hx)))
  refine ⟨x,hx,he,?_⟩
  intro y hy hy'
  have u := small y x hy hx
  rw [he,hy'] at u
  exact c.sep _ _ (shrink u)

end UHM.Triples.Contraction
