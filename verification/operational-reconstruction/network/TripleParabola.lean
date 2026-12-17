import TripleIntervalArithmetic

/-! Exact common null directions on the strictly convex preparation curve
(q_i,p_i) proportional to (i, a+3i²), 1 ≤ i ≤ 7. A and B are certificates
in the pair-incidence kernel. The two mass-weighted lifts agree. -/
set_option autoImplicit false
namespace UHM.Triples.Parabola
open Lean.Grind Semiring CommRing
open Enclosure (positive_int)
attribute [local instance] Ring.intCast
def shift (k : Fin 4) : Int := #[28,34,52,322][k.val]
def q (i : Fin 7) : Int := i.val+1
def p (k : Fin 4) (i : Fin 7) : Int := shift k + 3*q i*q i

def A (k : Fin 4) (b : Fin 35) : Int :=
  #[
    #v[1,-1,0,0,0,0,-1,0,0,1,0,0,0,0,0,0,0,-1,0,0,1,0,0,0,0,0,0,0,1,0,0,-1,0,0,0],
    #v[1,0,-1,0,0,0,0,-1,0,0,0,0,1,0,0,0,0,0,-1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,-1],
    #v[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,-1,1,0,0,0,1,0,-1,0,0,0,0,1,0,-1,0,0,0,-1,1],
    #v[2925,-45864,172224,-231660,102375,144000,-931500,1546875,-762300,828000,-2395800,1469664,910800,-979524,169785,-117000,934375,-1730300,910000,-1447160,4685824,-3075800,-2223364,2563925,-500500,460000,-1859000,1372000,1549625,-2012500,492800,-253000,412160,-178024,15939]][k.val][b.val]

def B (k : Fin 4) (b : Fin 35) : Int :=
  #[
    #v[21,-21,0,0,0,0,-21,0,0,21,0,0,0,0,0,0,0,-21,0,0,21,0,0,0,0,0,0,0,21,0,0,-21,0,0,0],
    #v[24,0,-24,0,0,0,0,-24,0,0,0,0,24,0,0,0,0,0,-24,0,0,0,0,24,0,0,0,0,0,0,24,0,0,0,-24],
    #v[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,-27,27,0,0,0,27,0,-27,0,0,0,0,27,0,-27,0,0,0,-27,27],
    #v[491400,-6742008,22733568,-28030860,11547900,18792000,-110848500,170775000,-79209900,90417600,-245025000,142557408,87436800,-89739468,14844060,-13689000,100912500,-175074900,87360000,-144847560,442810368,-277531800,-198563508,219765000,-41141100,42780000,-164307000,116424000,130168500,-163012500,38438400,-20189400,31839360,-13288968,1147608]][k.val][b.val]

def z (k : Fin 4) (b : Fin 35) := mass (p k) b * A k b

set_option maxRecDepth 4096 in
set_option maxHeartbeats 1200000 in
theorem witness : ∀ k,
    (∀ i, 0 < p k i) ∧ 0 < total (p k) ∧
    (∃ b, 0 < z k b) ∧ (∀ b, z k b = mass q b * B k b) ∧
    (∀ i, total (fun b => if has b i then z k b else 0) = 0) ∧
    (∀ e, pairSum (A k) e = 0) ∧ (∀ e, pairSum (B k) e = 0) := by
  decide +kernel

theorem distinct : ∀ k, ∀ i j : Fin 7, i < j →
    q i < q j ∧ p k i < p k j ∧ q i*p k j ≠ q j*p k i ∧
    ∀ l : Fin 7, j < l → (q j-q i)*(p k l-p k i) ≠ (q l-q i)*(p k j-p k i) := by
  decide +kernel

variable {F : Type} [Field F]

def normalized (x : Fin 7 → Int) : Fin 7 → F := fun i => (x i : F)/((total x : Int) : F)

private theorem transfer {n : Nat} (f : Fin n → Int) :
    total (fun i => (f i : F)) = ((total f : Int) : F) := by
  induction n with
  | zero => exact Ring.intCast_zero.symm
  | succ n ih =>
    rw [step, ih (fun i => f i.succ)]
    unfold total
    rw [Fin.foldr_succ (n := n)]
    exact (Ring.intCast_add (α := F) (f 0) (total (fun i : Fin n => f i.succ))).symm

private theorem masked (m : Fin 35 → Bool) (d : Fin 35 → Int)
    (h : total (fun i => if m i then d i else 0) = 0) :
    total (fun i => if m i then (d i : F) else 0) = 0 := by
  have eq := transfer (F := F) (fun i => if m i then d i else 0)
  rw [h,Ring.intCast_zero] at eq
  refine Eq.trans (sum_eq ?_) eq
  intro b
  cases m b
  · exact Ring.intCast_zero.symm
  · rfl

variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F]

theorem prepared {x : Fin 7 → Int} (h : ∀ i, 0 < x i) (ht : 0 < total x) :
    Prepared (normalized x : Fin 7 → F) := by
  have pp : (0 : F) < ((total x : Int) : F) := positive_int _ ht
  constructor
  · intro i
    rw [normalized,Field.div_eq_mul_inv]
    exact OrderedRing.mul_pos (positive_int _ (h i)) (pos_inv pp)
  · apply cancel (nz pp)
    rw [mul_one, ← sum_mul]
    simp only [normalized, div_out _ (nz pp)]
    exact transfer x

theorem vanishing {x : Fin 7 → Int} {d v : Fin 35 → Int}
    (ht : 0 < total x) (hx : Prepared (normalized x : Fin 7 → F))
    (eq : ∀ b, d b = mass x b * v b) (hp : ∀ e, pairSum v e = 0) (e : Fin 21) :
    response (normalized x) (fun b => (d b : F)) e = 0 := by
  have pp : (0 : F) < ((total x : Int) : F) := positive_int _ ht
  have red : (fun b => (d b : F) / mass (normalized x) b) =
      (fun b => ((total x : Int) : F) * (v b : F)) := by
    funext b
    apply cancel (nz (mass_pos hx b))
    rw [div_out _ (nz (mass_pos hx b)),eq,Ring.intCast_mul,← mul_assoc,
      mul_comm (mass _ _) ((total x : Int) : F)]
    unfold mass normalized
    rw [Ring.intCast_add,Ring.intCast_add,left_distrib,left_distrib,
      div_out _ (nz pp),div_out _ (nz pp),div_out _ (nz pp)]
  have elem : pairSum (fun i => (v i : F)) e = 0 := masked (hits e) v (hp e)
  unfold response table
  rw [red,pair_scale,elem,mul_zero,mul_zero]

theorem blind (k : Fin 4) :
    Prepared (normalized (p k) : Fin 7 → F) ∧ Prepared (normalized q : Fin 7 → F) ∧
    ∃ d : Fin 35 → F, d ≠ (fun _ => 0) ∧ (∀ i, nodeSum d i = 0) ∧
      (∀ e, response (normalized (p k)) d e = 0) ∧ (∀ e, response (normalized q) d e = 0) := by
  obtain ⟨hp,ht,⟨b,hb⟩,eq,hn,h1,h2⟩ := witness k
  have tq : 0 < total q := by decide
  have a := prepared (F := F) hp ht
  have c := prepared (F := F) (x := q) (by decide) tq
  refine ⟨a,c,fun i => (z k i : F),?_,fun i => masked (fun b => has b i) (z k) (hn i),
    vanishing ht a (fun _ => rfl) h1,vanishing tq c eq h2⟩
  intro h
  exact nz (positive_int (F := F) _ hb) (congrFun h b)

end UHM.Triples.Parabola
