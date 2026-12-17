import TripleRecord
import TripleDominance
import TripleLocalMaximum

/-! Relating the fifteen equations to the gain for admissible changes
of the original thirty-five weights. This interface separates analytic
requirements on the whole box from conclusions at a root. -/
set_option autoImplicit false
namespace UHM.Triples.LocalMaximum
open Lean.Grind Semiring CommRing AddCommGroup
open UHM.Triples.Contraction
open UHM.Triples.Enclosure (unit radius extent recorded recorded_pass recorded_level scale_pos Boxes Dense Matrices pd_positive pd)
open scoped UHM.Triples.Blind
attribute [local instance] Ring.intCast
variable {F : Type} [Field F]

def pairOf (x : V F) : Pair F := fun j i =>
  let u := fun k : Fin 6 => x ⟨6*j.val+k.val, by omega⟩
  if hi : i.val < 6 then u ⟨i.val,hi⟩ else 1-total u

def dualOf (x : V F) : Sym F := ⟨x 13,x 14,1-x 13⟩

def distance : F := (extent : F) / (unit : F)

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
  [OrderedRing F] [DecidableEq F]

/-- The analytic data describe every possible location of the root.
In particular no root, vanishing Schur block, stationary gradient,
or upper bound on the gain of a competitor is a field of this record. -/
structure Model (a : Matrices) (c : Cube F) (s : Segment F) (f : V F → V F) where
  scale : (unit : F)*c.r = (radius : F)
  precond : Square F
  jac : Square F
  precondBox : Boxes a.preconditioner precond
  jacBox : Boxes a.jac jac
  residualBox : Boxes a.residual (fun i _ => f c.centre i)
  secant : ∀ x y, Inside c x → Inside c y → ∃ g : Square F,
    Boxes a.jac g ∧ (fun i => f x i - f y i) = applyMatrix g (fun i => x i-y i)
  centre : ∀ i : Fin 15, (unit : F)*c.centre i = (Enclosure.read Witness.centre 0 i : F)
  chart : ∀ x, Inside c x → ChartData s (pairOf x) distance (x 12) 4 (dualOf x)
  residual : ∀ x hx,
    let a := chart x hx
    let t := (a.blocks (pairOf x)).schur
    f x 0 = t.a ∧ f x 1 = t.b ∧ f x 2 = t.c ∧
    ∀ j : Fin 2, ∀ i : Fin 6, f x ⟨3+6*j.val+i.val,by omega⟩ =
      tr (dualOf x) (a.first (pairOf x) j i)
  -- Pull back each Hessian on the segment to the tested congruence.
  -- The sign is obtained from interval diagonal dominance.
  variation : ∀ x hx q, Feasible (pairOf x) q distance → ∀ t : F, 0 < t → t < 1 →
    ∀ w : Direction F, w ≠ (fun _ _ => 0) →
    let b := chart x hx
    let p := ray (pairOf x) q t
    ∃ v : Dense 12 12 F, Boxes a.curvature v ∧ (∀ i k, v i k = v k i) ∧
      ∃ z : Fin 12 → F, z ≠ (fun _ => 0) ∧
        0 - curvature (dualOf x) 4 (b.blocks p).schur
          (along w (b.first p)) (twice w (b.second p)) =
        total (fun i => total (fun k => v i k * z i * z k))

variable {a : Matrices} {c : Cube F} {s : Segment F} {f r j : V F → V F}

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem sym_zero {a : Sym F} (ha : 0 = a.a) (hb : 0 = a.b)
    (hc : 0 = a.c) : a = zero := by
  cases a
  simp only at ha hb hc
  rw [← ha,← hb,← hc]
  rfl

def LevelBound (x : V F) : Prop :=
  (recorded.level : F) - (radius : F) ≤ (unit : F)*x 12 ∧
  (unit : F)*x 12 ≤ (recorded.level : F) + (radius : F)

private theorem level_bound (m : Model a c s f) (b : Encloses recorded c f r j)
    (x : V F) (hx : Inside c x) : LevelBound x := by
  have aux (u v : V F) (h : c.d u v ≤ c.r) :
      (unit : F)*u 12 - (unit : F)*v 12 ≤ (radius : F) := by
    rw [← mul_sub, ← b.scale]
    exact scale_ineq scale_pos
      (Std.IsPreorder.le_trans _ _ _ (c.bounds u v 12) h)
  have l := aux c.centre x (by rw [c.symm]; exact hx)
  have h := aux x c.centre hx
  have cv : (unit : F)*c.centre 12 = (recorded.level : F) := by
    rw [m.centre,← recorded_level]; rfl
  rw [cv] at l h
  constructor
  · apply OrderedAdd.sub_nonneg_iff.mp
    have t := OrderedAdd.sub_nonneg_iff.mpr l
    exact (show (0 : F) ≤ _ from by
      rw [show (unit : F)*x 12 - ((recorded.level : F) - (radius : F)) =
          (radius : F) - ((recorded.level : F) - (unit : F)*x 12) by blind_ring]
      exact t)
  · apply OrderedAdd.sub_nonneg_iff.mp
    rw [show (recorded.level : F) + (radius : F) - (unit : F)*x 12 =
      (radius : F) - ((unit : F)*x 12 - (recorded.level : F)) by blind_ring]
    exact OrderedAdd.sub_nonneg_iff.mpr h

theorem certified_maximum (hc : Compact c) (replay : a.summary = recorded)
    (m : Model a c s f) :
    ∃ x, Inside c x ∧ LevelBound x ∧ f x = (fun _ => 0) ∧
      (∀ z, Inside c z → f z = (fun _ => 0) → z = x) ∧
      Gain (pairOf x) (x 12/500000) ∧
      (∀ g, Gain (pairOf x) g → g ≤ x 12/500000) ∧
      (∀ q, Feasible (pairOf x) q distance → q ≠ pairOf x →
          ∀ g, Gain q g → g < x 12/500000) := by
  have b : Encloses recorded c f (applyMatrix m.precond) (applyMatrix m.jac) := by
    rw [← replay]
    exact of_matrix_boxes m.scale rfl rfl rfl m.precondBox m.jacBox m.residualBox m.secant
  have pass : pd a.curvature = true := by
    have p := recorded_pass
    rw [← replay] at p
    exact (Enclosure.pass_conditions p).2.2
  obtain ⟨x,hx,hz,unique⟩ := unique_zero recorded_pass hc b
  refine ⟨x,hx,level_bound m b x hx,hz,unique,?_⟩
  have cond := m.residual x hx
  rw [hz] at cond
  obtain ⟨ha,hb,hc',dg⟩ := cond
  refine strict_local_maximum (c := s) (ρ := 4) (y := dualOf x)
    ⟨⟨m.chart x hx,?_⟩,sym_zero ha hb hc',fun j i => (dg j i).symm⟩
  intro q hq t ht ht' w hw
  obtain ⟨v,hv,hs,z,hz',eq⟩ := m.variation x hx q hq t ht ht' w hw
  apply OrderedAdd.sub_pos_iff.mp
  rw [eq]
  exact pd_positive hv pass hs z hz'

end UHM.Triples.LocalMaximum
