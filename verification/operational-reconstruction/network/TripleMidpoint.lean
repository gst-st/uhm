import TripleCollision
import TripleDisjoint

/-! Every strictly positive two-shot design is a midpoint of two
strictly positive designs with joint collisions on different label pairs.
Thus even *exact* vertex gains alone cannot bound a convex cell. -/
set_option autoImplicit false
namespace UHM.Triples.Midpoint
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add)
open scoped UHM.Triples.Blind
variable {F : Type} [Field F]
abbrev Row (F : Type) := Fin 7 → F

def put (p : Row F) (a : Fin 7) (x : F) (i : Fin 7) := if i = a then x else p i

theorem put_sum (p : Row F) (a : Fin 7) (x : F) :
    total (put p a x) = total p + (x-p a) := by
  have eq : put p a x = fun i => p i + (if i = a then x-p a else 0) := by
    funext i
    by_cases h : i = a
    · subst i
      simp only [put, ↓reduceIte]
      blind_ring
    · simp only [put, h, ↓reduceIte, add_zero]
  rw [eq, sum_add, sum_only _ a (fun i h => ite_eq_right h),ite_eq_left rfl]

variable {a b c d : Fin 7}
structure Separate (a b c d : Fin 7) : Prop where
  ab : a ≠ b
  ac : a ≠ c
  ad : a ≠ d
  bc : b ≠ c
  bd : b ≠ d
  cd : c ≠ d

def fill (p : Row F) (a b c d : Fin 7) (x y z w : F) :=
  put (put (put (put p a x) b y) c z) d w

theorem fill_sum (p : Row F) (s : Separate a b c d) (x y z w : F) :
    total (fill p a b c d x y z w) =
      total p + (x+y+(z+w)) - (p a+p b+(p c+p d)) := by
  unfold fill
  rw [put_sum,put_sum,put_sum,put_sum]
  simp only [put,Ne.symm s.ab,Ne.symm s.ac,Ne.symm s.ad,Ne.symm s.bc,Ne.symm s.bd,
    Ne.symm s.cd, ↓reduceIte]
  blind_ring

private theorem spare (a b c d : Fin 7) :
    ∃ i, i ≠ a ∧ i ≠ b ∧ i ≠ c ∧ i ≠ d := by
  exact (show ∀ i j k l : Fin 7, ∃ t : Fin 7, t ≠ i ∧ t ≠ j ∧ t ≠ k ∧ t ≠ l by
    decide) a b c d

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]
variable {p : Row F}

theorem room (hp : Prepared p) (s : Separate a b c d) :
    0 < 1-(p a+p b+(p c+p d)) := by
  obtain ⟨j,ha,hb,hc,hd⟩ := spare a b c d
  have low : total (fun i => if i=j then p i else 0) ≤ total (fill p a b c d 0 0 0 0) := by
    apply sum_mono
    intro i
    by_cases e : i = j
    · subst i
      simp only [fill,put,ha,hb,hc,hd, ↓reduceIte]
      exact Std.IsPreorder.le_refl _
    · rw [ite_eq_right e]
      simp only [fill,put]
      repeat' first | exact Std.IsPreorder.le_refl _ | exact Preorder.le_of_lt (hp.1 _) | split
  rw [sum_delta,fill_sum p s,hp.2,add_zero,add_zero,add_zero] at low
  exact Preorder.lt_of_lt_of_le (hp.1 j) low

omit [Std.LawfulOrderLT F] [OrderedRing F] in
private theorem small (x y : F) (hx : 0 < x) (hy : 0 < y) :
    ∃ t, 0 < t ∧ t ≤ x ∧ t ≤ y := by
  rcases Std.IsLinearPreorder.le_total x y with h|h
  · exact ⟨x,hx,Std.IsPreorder.le_refl _,h⟩
  · exact ⟨y,hy,h,Std.IsPreorder.le_refl _⟩

private theorem keep {x t : F} (hx : 0 < x) (h : t ≤ x) : 0 < x+x-t := by
  have e := OrderedAdd.add_le_add (Std.IsPreorder.le_refl x) (OrderedAdd.sub_nonneg_iff.mpr h)
  rw [add_zero,show x+(x-t)=x+x-t by blind_ring] at e
  exact Preorder.lt_of_lt_of_le hx e

def light (p : Row F) (a b : Fin 7) := 0 < 1-((p a+p b)+(p a+p b))

theorem divide (hp : Prepared p) (s : Separate a b c d) (ha : light p a b) (hb : light p c d) :
    ∃ u v : Row F, Prepared u ∧ Prepared v ∧ u a = u b ∧ v c = v d ∧
      ∀ i, u i+v i = p i+p i := by
  obtain ⟨x,hx,hxa,hxb⟩ := small _ _ (hp.1 a) (hp.1 b)
  obtain ⟨y,hy,hyc,hyd⟩ := small _ _ (hp.1 c) (hp.1 d)
  obtain ⟨t,ht,hx',hy'⟩ := small _ _ hx hy
  have ka := keep (hp.1 a) (Std.IsPreorder.le_trans _ _ _ hx' hxa)
  have kb := keep (hp.1 b) (Std.IsPreorder.le_trans _ _ _ hx' hxb)
  have kc := keep (hp.1 c) (Std.IsPreorder.le_trans _ _ _ hy' hyc)
  have kd := keep (hp.1 d) (Std.IsPreorder.le_trans _ _ _ hy' hyd)
  let A := p a+p b
  let B := p c+p d
  let R := 1-(A+B)
  have hr : 0 < R := room hp s
  let f := (1-(B+B))*R⁻¹
  let g := (1-(A+A))*R⁻¹
  have hf : 0 < f := OrderedRing.mul_pos hb (pos_inv hr)
  have hg : 0 < g := OrderedRing.mul_pos ha (pos_inv hr)
  have fe : f*R=1-(B+B) := by unfold f; rw [mul_assoc,Field.inv_mul_cancel (nz hr),mul_one]
  have ge : g*R=1-(A+A) := by unfold g; rw [mul_assoc,Field.inv_mul_cancel (nz hr),mul_one]
  have fg : f+g=1+1 := by
    apply cancel (nz hr)
    rw [mul_comm R (f+g),right_distrib,fe,ge]
    unfold R
    blind_ring
  let u := fill (fun i => f*p i) a b c d t t (p c+p c-t) (p d+p d-t)
  let v := fill (fun i => g*p i) a b c d (p a+p a-t) (p b+p b-t) t t
  refine ⟨u,v,⟨?_,?_⟩,⟨?_,?_⟩,?_,?_,?_⟩
  · intro i
    simp only [u,fill,put]
    repeat' first | exact ht | exact kc | exact kd | exact OrderedRing.mul_pos hf (hp.1 i) | split
  · unfold u
    rw [fill_sum _ s,sum_mul,hp.2]
    calc
      _ = f*R+(B+B) := by unfold R A B; blind_ring
      _ = 1 := by rw [fe]; blind_ring
  · intro i
    simp only [v,fill,put]
    repeat' first | exact ht | exact ka | exact kb | exact OrderedRing.mul_pos hg (hp.1 i) | split
  · unfold v
    rw [fill_sum _ s,sum_mul,hp.2]
    calc
      _ = g*R+(A+A) := by unfold R A B; blind_ring
      _ = 1 := by rw [ge]; blind_ring
  · simp only [u,fill,put,s.ad,s.ac,s.ab,s.bd,s.bc, ↓reduceIte]
  · simp only [v,fill,put,s.cd, ↓reduceIte]
  · intro i
    by_cases e : i=d
    · subst i; simp only [u,v,fill,put, ↓reduceIte]; blind_ring
    by_cases j : i=c
    · subst i; simp only [u,v,fill,put,e, ↓reduceIte]; blind_ring
    by_cases k : i=b
    · subst i; simp only [u,v,fill,put,e,j, ↓reduceIte]; blind_ring
    by_cases l : i=a
    · subst i; simp only [u,v,fill,put,e,j,k, ↓reduceIte]; blind_ring
    simp only [u,v,fill,put,e,j,k,l, ↓reduceIte,← right_distrib,fg]
    rw [right_distrib,one_mul]

abbrev Design (F : Type) := Fin 2 → Row F

def Tied (d : Design F) (a b : Fin 7) :=
  a ≠ b ∧ (∀ k, Prepared (d k)) ∧ ∀ k, d k a = d k b

/-- Both endpoints are interior. Their collisions use disjoint pairs.
No assumption about the rank or the gain of the midpoint. -/
theorem universal [DecidableLE F] (r : Design F) (ok : ∀ k, Prepared (r k)) :
    ∃ (u v : Design F) (a b c d : Fin 7), Separate a b c d ∧
      Tied u a b ∧ Tied v c d ∧ ∀ k i, u k i+v k i=r k i+r k i := by
  let bad := fun (k : Fin 2) (i j : Fin 7) => 1 ≤ (r k i+r k j)+(r k i+r k j)
  have rule (k : Fin 2) (a b c d : Fin 7) (ab : a < b) (cd : c < d)
      (ac : a ≠ c) (ad : a ≠ d) (bc : b ≠ c) (bd : b ≠ d)
      (x : bad k a b) (y : bad k c d) : False := by
    have positive := room (ok k) (show Separate a b c d from
      ⟨Fin.ne_of_lt ab,ac,ad,bc,bd,Fin.ne_of_lt cd⟩)
    have smaller := OrderedAdd.sub_pos_iff.mp positive
    have z := OrderedAdd.add_lt_add smaller smaller
    have ge := OrderedAdd.add_le_add x y
    rw [show r k a+r k b+(r k a+r k b)+(r k c+r k d+(r k c+r k d)) =
        r k a+r k b+(r k c+r k d)+(r k a+r k b+(r k c+r k d)) by ac_rfl] at ge
    exact (Std.lt_iff_le_and_not_ge.mp z).2 ge
  obtain ⟨a,b,c,d,ab,cd,ac,ad,bc,bd,A,B⟩ := Disjoint.pair bad rule
  have s : Separate a b c d := ⟨Fin.ne_of_lt ab,ac,ad,bc,bd,Fin.ne_of_lt cd⟩
  have can (k i j) (e : ¬bad k i j) : light (r k) i j :=
    OrderedAdd.sub_pos_iff.mpr (Std.lt_iff_le_and_not_ge.mpr
      ⟨(Std.IsLinearPreorder.le_total _ _).resolve_left e,e⟩)
  have splitRow (k) := divide (ok k) s (can k a b (A k)) (can k c d (B k))
  obtain ⟨u,v,hu,hv,eu,ev,t⟩ := splitRow 0
  obtain ⟨x,y,hx,hy,ex,ey,m⟩ := splitRow 1
  refine ⟨Chord.shots u x,Chord.shots v y,a,b,c,d,s,⟨s.ab,?_,?_⟩,⟨s.cd,?_,?_⟩,?_⟩
  all_goals intro k; rcases (show ∀ j : Fin 2, j=0 ∨ j=1 by decide) k with h|h <;> subst k
  · exact hu
  · exact hx
  · exact eu
  · exact ex
  · exact hv
  · exact hy
  · exact ev
  · exact ey
  · exact t
  · exact m

/-- The only extra inputs are the common sparse witness and the scalar
contrast lemma of TripleCollision. A tied pair has zero contrast. -/
theorem no_gain [DecidableEq F] {r : Design F} {g : F}
    (tie : Tied r a b) (check : Collision.Contrast F) (w : Collision.Witnesses r)
    (hg : 0 < g) : ¬ Gain r (2*g) := by
  intro gain
  have h := Collision.contrast_bound a b tie.1 check tie.2.1 w gain
  rw [tie.2.2 0,tie.2.2 1,sub_self,sub_self] at h
  simp only [Collision.square,mul_zero,add_zero] at h
  have pos : (0 : F) < 64 := by
    rw [← natCast_eq_ofNat 64]; exact OrderedRing.pos_natCast_of_pos _ (by decide)
  exact (Std.lt_iff_le_and_not_ge.mp (OrderedRing.mul_pos pos hg)).2 h

end UHM.Triples.Midpoint
