import TripleFamily

/-! Which losses survive another experiment on the same line?
Clear all three denominators together. For a fixed u the resulting
conditions are bilinear in two of the three settings. -/
set_option autoImplicit false
namespace UHM.Triples.Persistence
open Lean.Grind Semiring CommRing AddCommGroup
open scoped UHM.Triples.Blind
open Family
variable {F : Type} [Field F]
variable {p q r s t : Point F} {u : Vec F}

def cross (p q : Point F) (u : Vec F) := ker (massAction p (massAction q u))

theorem swap (p q : Point F) (u : Vec F) :
    massAction p (massAction q u) = massAction q (massAction p u) := by
  funext i
  unfold massAction
  ac_rfl

theorem across {a b c d : F} (det : a*d-b*c ≠ 0)
    (l : cross (mix a b p q) t u) (m : cross (mix c d p q) t u) (i j : F) :
    cross (mix i j p q) t u := by
  intro e
  let x := pairSum (massAction p (massAction t u)) e
  let y := pairSum (massAction q (massAction t u)) e
  have lx : a*x+b*y = 0 := (pair_mass_mix a b p q _ e).symm.trans (l e)
  have my : c*x+d*y = 0 := (pair_mass_mix c d p q _ e).symm.trans (m e)
  have eq : (a*d-b*c)*(i*x+j*y) =
      (d*i-c*j)*(a*x+b*y)+(a*j-b*i)*(c*x+d*y) := by blind_ring
  rw [lx,my,mul_zero,mul_zero,add_zero] at eq
  rw [pair_mass_mix]
  exact vanishes det eq

def AllCross (p q : Point F) (u : Vec F) :=
  ∀ a b c d, cross (mix a b p q) (mix c d p q) u

theorem propagate {a b c d f g : F}
    (rs : a*d-b*c ≠ 0) (rt : a*g-b*f ≠ 0) (st : c*g-d*f ≠ 0)
    (x : cross (mix c d p q) (mix f g p q) u)
    (y : cross (mix a b p q) (mix f g p q) u)
    (z : cross (mix a b p q) (mix c d p q) u) : AllCross p q u := by
  intro i j k l
  have xs : cross (mix f g p q) (mix c d p q) u := by unfold cross; rw [swap]; exact x
  have ys : cross (mix f g p q) (mix a b p q) u := by unfold cross; rw [swap]; exact y
  have zs : cross (mix c d p q) (mix a b p q) u := by unfold cross; rw [swap]; exact z
  have one := across st zs ys k l
  have two := across rt z xs k l
  unfold cross at one two
  rw [swap] at one two
  exact across rs one two i j

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable [IsCharP F 0]

def Three (r s t : Point F) : Prop :=
  ∃ z, (∃ i, z i ≠ 0) ∧ (∀ i, nodeSum z i = 0) ∧
    (∀ e, response r z e = 0) ∧ (∀ e, response s z e = 0) ∧ (∀ e, response t z e = 0)

omit [IsCharP F 0] in
private theorem strip {z : Vec F} (hp : Prepared p)
    (hr : ∀ e, response p z e = 0) (eq : massAction p u = z) : ker u := by
  have h : (fun i => z i / mass p i) = u := by
    funext i
    apply cancel (nz (mass_pos hp i))
    rw [div_out _ (nz (mass_pos hp i)),← eq]
    rfl
  intro e
  have b : table p z e = 0 := vanishes (nzprod (nz (hp.1 _)) (nz (hp.1 _))) (hr e)
  unfold table at b
  rwa [h] at b

/-- The right hand side makes no reference to the three selected points. -/
theorem three_iff {a b c d f g : F}
    (rs : a*d-b*c ≠ 0) (rt : a*g-b*f ≠ 0) (st : c*g-d*f ≠ 0)
    (hr : Prepared (mix a b p q)) (hs : Prepared (mix c d p q)) (ht : Prepared (mix f g p q)) :
    Three (mix a b p q) (mix c d p q) (mix f g p q) ↔
      ∃ u, (∃ i, u i ≠ 0) ∧ AllCross p q u := by
  let r := mix a b p q
  let s := mix c d p q
  let t := mix f g p q
  constructor
  · rintro ⟨z,⟨i,hi⟩,_,x,y,w⟩
    let h := fun j => mass r j * (mass s j * mass t j)
    let u := fun j => z j / h j
    have val (j) : h j * u j = z j := div_out _ (nzprod (nz (mass_pos hr j))
      (nzprod (nz (mass_pos hs j)) (nz (mass_pos ht j))))
    have eq : massAction r (massAction s (massAction t u)) = z := by
      funext j
      rw [← val j]
      unfold h massAction
      ac_rfl
    refine ⟨u, ⟨i, fun he => hi ?_⟩, propagate rs rt st (strip hr x eq) (strip hs y ?_) (strip ht w ?_)⟩
    · rw [← val i, he, mul_zero]
    · rw [swap]; exact eq
    · rw [swap, swap t s]; exact eq
  · rintro ⟨u,⟨i,hi⟩,all⟩
    let z := massAction r (massAction s (massAction t u))
    refine ⟨z,⟨i, nzprod (nz (mass_pos hr i)) (nzprod (nz (mass_pos hs i))
      (nzprod (nz (mass_pos ht i)) hi))⟩,node_mass_kernel r (all c d f g),
      cancel_response (fun j => nz (mass_pos hr j)) (all c d f g),?_,?_⟩
    · unfold z
      rw [swap r s]
      exact cancel_response (fun j => nz (mass_pos hs j)) (all a b f g)
    · unfold z
      rw [swap s t, swap r t]
      exact cancel_response (fun j => nz (mass_pos ht j)) (all a b c d)

/-- A single nonzero direction works for every admissible point whenever
the two masses are proportional on the support of a pair-kernel vector.
The proportionality off its support is entirely unrestricted. -/
theorem persistent (hq : Prepared q) (hu : ker u) (hn : ∃ i, u i ≠ 0)
    {k : F} (ratio : ∀ i, mass p i*u i = k*(mass q i*u i)) :
    let z := massAction q u
    (∃ i, z i ≠ 0) ∧ (∀ i, nodeSum z i = 0) ∧
      ∀ a b, Prepared (mix a b p q) → ∀ e, response (mix a b p q) z e = 0 := by
  obtain ⟨i,hi⟩ := hn
  have h := nzprod (nz (mass_pos hq i)) hi
  refine ⟨⟨i,h⟩,node_mass_kernel q hu,?_⟩
  intro a b hr e
  have rep (j) : massAction (mix a b p q) u j = (a*k+b)*massAction q u j := by
    simp only [massAction, mass_mix,right_distrib, mul_assoc,ratio]
  have fac : a*k+b ≠ 0 := by
    intro he
    have bad := rep i
    rw [he,zero_mul] at bad
    exact nzprod (nz (mass_pos hr i)) hi bad
  have eq := cancel_response (fun j => nz (mass_pos hr j)) hu e
  rw [funext rep] at eq
  unfold response at eq ⊢
  rw [table_scale] at eq
  apply vanishes fac
  apply Eq.trans _ eq
  ac_rfl

end UHM.Triples.Persistence
