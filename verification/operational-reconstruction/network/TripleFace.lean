import TripleHull

/-! An obstruction to global interpolation on the pure-shot faces.
The six inputs per coefficient are cleared row equations, not sampled
singular values. Pure-corner balance and uniform pair sums are explicit. -/
set_option autoImplicit false
namespace UHM.Triples.Face
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
attribute [local instance] Semiring.natCast
variable {F : Type} [Field F]

/-- Three positive evaluations recover the value at zero of a quadratic. -/
def row (x y u v t : F) := t*(x+t*y)+(1+(t+t))*(u+t*v)

def samples (u : F) : Prop :=
  ∃ x y v : F, row x y u v 1 = 0 ∧ row x y u v 2 = 0 ∧ row x y u v 3 = 0

theorem recover {u : F} (p : samples u) : u = 0 := by
  obtain ⟨x,y,v,h,j,k⟩ := p
  have h3 : (3:F)=1+1+1 := by rw [←ofNat_add 1 1,←ofNat_add 2 1]
  have e : 3*row x y u v 1 + row x y u v 3 = u + 3*row x y u v 2 := by
    unfold row
    rw [h3,show (2:F)=1+1 from ofNat_add 1 1]
    blind_ring
  rw [h,j,k,mul_zero,zero_add,add_zero] at e
  exact e.symm

/-- At the anchor outside a triple, the two rays give coefficients
12/3 and 12/4 on that triple and identical constant terms elsewhere. -/
def rays (z : F) : Prop := ∃ r : F, samples (4*z+r) ∧ samples (3*z+r)

theorem isolate {z : F} (h : rays z) : z = 0 := by
  obtain ⟨r,h1,h2⟩ := h
  have a := recover h1
  have b := recover h2
  rw [show (4:F)=3+1 from ofNat_add 3 1, right_distrib,one_mul,
      show 3*z+z+r=z+(3*z+r) by ac_rfl,b,add_zero] at a
  exact a

set_option maxHeartbeats 4000000 in
private theorem third :
    ∀ i j, i ≠ j → ∀ b, has b i → has b j →
    ∃ k, has b k ∧ ∀ t, has t i → has t j → has t k → t = b := by decide

set_option maxHeartbeats 4000000 in
private theorem opposite :
    ∀ j b, has b j → ∃ e, hits e b ∧ ∀ t, has t j → hits e t → t = b := by decide

abbrev Corners (F : Type) := Fin 7 → Fin 7 → Hull.Trial F

/-- The first pure coordinate and the second must both belong to a
surviving triple. At distinct coordinates, balance at the third site
isolates its coefficient. -/
theorem off_diagonal (z : Corners F) (i j : Fin 7) (ne : i ≠ j)
    (bal : ∀ k, nodeSum (z i j) k=0)
    (left : ∀ t, has t i = false → rays (z i j t))
    (right : ∀ t, has t j = false → rays (z i j t))
    (b : Fin 35) : z i j b = 0 := by
  cases hi : has b i with
  | false => exact isolate (left b hi)
  | true =>
    cases hj : has b j with
    | false => exact isolate (right b hj)
    | true =>
      obtain ⟨k,hk,uniq⟩ := third i j ne b hi hj
      have h := bal k
      unfold nodeSum at h
      rw [sum_only _ b,ite_eq_left hk] at h
      · exact h
      intro t different
      split
      · rename_i ht
        cases hti : has t i with
        | false => exact isolate (left t hti)
        | true =>
          cases htj : has t j with
          | false => exact isolate (right t htj)
          | true => exact False.elim (different (uniq t hti htj ht))
      · rfl

theorem corners_zero (z : Corners F)
    (bal : ∀ i j k, nodeSum (z i j) k=0)
    (left : ∀ i j t, has t i = false → rays (z i j t))
    (right : ∀ i j t, has t j = false → rays (z i j t))
    (uniform : ∀ j e, pairSum (fun t => total (fun i => z i j t)) e=0)
    (i j : Fin 7) (b : Fin 35) : z i j b = 0 := by
  have off (u v : Fin 7) (h : u ≠ v) := off_diagonal z u v h (bal u v) (left u v) (right u v)
  by_cases ne : i = j
  · subst i
    cases hj : has b j with
    | false => exact isolate (right j j b hj)
    | true =>
      obtain ⟨e,he,uniq⟩ := opposite j b hj
      have only (t) : total (fun i => z i j t) = z j j t :=
        sum_only _ j (fun i hij => off i j hij t)
      have h := uniform j e
      unfold pairSum at h
      simp only [only] at h
      rw [sum_only _ b,ite_eq_left he] at h
      · exact h
      intro t different
      split
      · rename_i ht
        cases htj : has t j with
        | false => exact isolate (right j j t htj)
        | true => exact False.elim (different (uniq t htj ht))
      · rfl
  · exact off i j ne b

/-- A separately affine field is its own barycentric extension. -/
theorem obstruction (z : Corners F)
    (bal : ∀ i j k, nodeSum (z i j) k=0)
    (left : ∀ i j t, has t i = false → rays (z i j t))
    (right : ∀ i j t, has t j = false → rays (z i j t))
    (uniform : ∀ j e, pairSum (fun t => total (fun i => z i j t)) e=0)
    (p q : Fin 7 → F) (b : Fin 35) :
    Hull.mean p (fun i => Hull.mean q (fun j => z i j b)) = 0 := by
  simp only [Hull.mean,corners_zero z bal left right uniform,mul_zero,sum_zero]

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F] [DecidableEq F]

/-- Signed error in a cleared constant coefficient. -/
def small (z e : F) := z ≤ e ∧ 0-z ≤ e

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem difference {z r e : F} (h : small (4*z+r) e) (k : small (3*z+r) e) :
    small z (e+e) := by
  have l := OrderedAdd.add_le_add h.1 k.2
  have v := OrderedAdd.add_le_add k.1 h.2
  rw [show 4*z+r+(0-(3*z+r))=z by rw [show (4:F)=3+1 from ofNat_add 3 1]; blind_ring] at l
  rw [show 3*z+r+(0-(4*z+r))=0-z by rw [show (4:F)=3+1 from ofNat_add 3 1]; blind_ring] at v
  exact ⟨l,v⟩

omit [Std.LawfulOrderLT F] [DecidableEq F] in
theorem charge {z : Hull.Trial F} {e : F} {b : Fin 35} {k : Fin 7}
    (bal : nodeSum z k = 0) (hk : has b k)
    (lo : ∀ t, t ≠ b → has t k → 0-z t ≤ e) : z b ≤ 14*e := by
  let a := fun t => if has t k then z t+e else 0
  have eq : total a = 15*e := by
    have p : total a = nodeSum z k + nodeSum (fun _ => e) k := by
      unfold nodeSum
      rw [←sum_add]
      apply sum_eq
      intro t
      unfold a
      cases has t k <;> simp [zero_add]
    rw [p,bal,count_site,zero_add]
  have h : z b+e ≤ total a := by
    rw [←sum_delta (fun t => z t+e) b]
    apply sum_mono
    intro t
    unfold a
    by_cases same : t = b
    · subst t
      simp only [hk, ↓reduceIte,Std.IsPreorder.le_refl]
    · rw [ite_eq_right same]
      split
      · rename_i hit
        have s := OrderedAdd.sub_nonneg_iff.mpr (lo t same hit)
        rw [show e-(0-z t)=z t+e by blind_ring] at s
        exact s
      · exact Std.IsPreorder.le_refl _
  rw [eq,show (15:F)=14+1 from ofNat_add 14 1,right_distrib,one_mul] at h
  exact (OrderedAdd.add_le_left_iff e).mpr h

/-- Quantitative pure-corner obstruction. Each ray pair gives the two
cleared limiting values with the same nuisance contribution. -/
theorem corner_bound (z : Hull.Trial F) (i j : Fin 7) (ne : i ≠ j)
    (bal : ∀ k, nodeSum z k=0) {e : F} (he : 0 ≤ e)
    (test : ∀ t, has t i = false ∨ has t j = false →
      ∃ r, small (4*z t+r) e ∧ small (3*z t+r) e) (b : Fin 35) :
    small (z b) (14*(e+e)) := by
  have outside (t) (h : has t i = false ∨ has t j = false) : small (z t) (e+e) := by
    obtain ⟨_,a,c⟩ := test t h
    exact difference a c
  by_cases miss : has b i = false ∨ has b j = false
  · have le : e+e ≤ 14*(e+e) := by
      have up : (1:F) ≤ 14 := by
        rw [←natCast_eq_ofNat 1, ←natCast_eq_ofNat 14]
        exact OrderedRing.natCast_le_natCast_of_le 1 14 (by decide)
      have u := Chord.scale up (show 0 ≤ e+e from
        by simpa only [add_zero] using OrderedAdd.add_le_add he he)
      rwa [mul_one, mul_comm] at u
    exact ⟨Std.IsPreorder.le_trans _ _ _ (outside b miss).1 le,
      Std.IsPreorder.le_trans _ _ _ (outside b miss).2 le⟩
  obtain ⟨k,hk,uniq⟩ := third i j ne b
    (by cases h : has b i with
        | false => exact False.elim (miss (.inl h))
        | true => rfl)
    (by cases h : has b j with
        | false => exact False.elim (miss (.inr h))
        | true => rfl)
  have rest (t) (h : t ≠ b) (hit : has t k) : small (z t) (e+e) := by
    apply outside
    cases a : has t i with
    | false => exact .inl rfl
    | true =>
      cases d : has t j with
      | false => exact .inr rfl
      | true => exact False.elim (h (uniq t a d hit))
  have neg : nodeSum (fun t => 0-z t) k = 0 := by
    rw [show nodeSum (fun t => 0-z t) k = total (fun _ : Fin 35 => (0:F))-nodeSum z k by
      unfold nodeSum
      rw [←sum_sub]
      apply sum_eq
      intro t
      cases has t k <;> simp [sub_self], sum_zero,bal,sub_self]
  refine ⟨charge (bal k) hk (fun t h hit => (rest t h hit).2),charge neg hk ?_⟩
  intro t h hit
  rw [show 0-(0-z t)=z t by blind_ring]
  exact (rest t h hit).1

end UHM.Triples.Face
