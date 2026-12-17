import EchoTurn
set_option autoImplicit false

/-!
The two observers may choose different signals and different ports of
the same drive. The determining weight is the actual input at the
observed port. Calibration does not use an axis, a fitted ratio or a
program selected after seeing the output.
-/
namespace OperationalNetwork.EchoSource
open WordResponse

variable {A I R : Type} {D : Drive A I} {v w : I → Int} {i j : I}

def observe (D : Drive A I) (v : I → Int) (i : I) (x : List A) := -D x (D x v) i

/-- No copy, word, ceiling or wiring assumption. This equivalence
includes zero and negative port values. -/
theorem copyIff (port : I) (add : ∀ x (v w : I → Int) i,
    D x (fun j => v j + w j) i = D x v i + D x w i) :
    (∀ x (v : I → Int) i, D x (D x (fun _ => v i)) port = D x (D x v) i) ↔
    ∀ v i x, observe D v i x = v i * observe D (ones I) port x := by
  constructor
  · intro copy v i x
    have linear (a b : Int) :
        observe D (fun _ => a+b) port x =
          observe D (fun _ => a) port x + observe D (fun _ => b) port x := by
      unfold observe
      rw [show D x (fun _ => a+b) =
        (fun j => D x (fun _ => a) j + D x (fun _ => b) j) from
          funext (add x (fun _ => a) (fun _ => b)),add]
      omega
    unfold observe
    rw [← copy x v i]
    exact integerScale (fun n => observe D (fun _ => n) port x) linear (v i)
  intro all x v i
  apply Int.neg_inj.mp
  change observe D (fun _ => v i) port x = observe D v i x
  rw [all,all v i]

theorem Bench.calibration (B : Bench D) (v : I → Int) (i : I) (x : List A) :
    observe D v i x = v i * B.q x := by
  rw [observe,B.echo,Int.neg_mul,Int.neg_neg,Int.mul_comm]

theorem Bench.correction (B : Bench D) (v : I → Int) (i : I) (x y : List A) :
    effect (observe D v i) x y = v i * effect B.q x y := by
  simp only [effect,B.calibration,Int.mul_sub]

theorem Bench.distance (B : Bench D) (v : I → Int) (i : I) (x y : List A) :
    separation (observe D v i) x y = v i * separation B.q x y := by
  simp only [separation,sq,B.correction,Int.mul_sub,Int.mul_add,Int.mul_left_comm (v i) 2]

/-- Relative calibration precedes the wiring and dimension tests. -/
theorem Bench.common (B : Bench D) (left : 0 < v i) (right : 0 < w j) :
    AtScale (observe D v i) (observe D w j) (w j) (v i) ∧
    SameGeometry (observe D v i) (observe D w j) := by
  have scale : AtScale (observe D v i) (observe D w j) (w j) (v i) := by
    intro x y
    rw [B.distance,B.distance,Int.mul_left_comm]
  exact ⟨scale,_,_,right,left,scale⟩

theorem Wiring.observed (W : Wiring D R) (B : Bench D) (live : 0 < v i) :
    WordResponse.Experiment (observe D v i) := by
  have h := W.valid B
  refine ⟨⟨by rw [B.calibration,h.zero,Int.mul_zero],?_⟩,?_,?_⟩
  · intro a b x
    simpa only [B.calibration,B.correction,Int.mul_sub,Int.mul_add] using
      congrArg (v i * ·) (h.ends a b x)
  · obtain ⟨lo,safe⟩ := h.bounded
    refine ⟨v i * lo,fun x => ?_⟩
    rw [B.calibration]
    exact (Int.mul_le_mul_left live).mpr (safe x)
  intro a
  obtain ⟨u,zero,pre,post⟩ := h.cancel a
  exact ⟨u,by rw [B.calibration,zero,Int.mul_zero],
    fun b => by rw [B.calibration,pre,B.calibration],
    fun b => by rw [B.calibration,post,B.calibration]⟩

/-- A nonzero response fixes the squared-distance ratio uniquely.
The inverse weights are represented by cross multiplication. -/
theorem Wiring.units (W : Wiring D R) (B : Bench D) (p : Plural B.q)
    (v w : I → Int) (i j : I) (a b : Int) :
    AtScale (observe D v i) (observe D w j) a b ↔ a * v i = b * w j := by
  constructor
  · intro g
    obtain ⟨x,px,_⟩ := p.off (W.valid B) []
    have e := g x []
    rw [B.distance,B.distance,← Int.mul_assoc,← Int.mul_assoc] at e
    have pos : 0 < separation B.q x [] := by
      simpa only [separation,sq,B.pair.emptyRight,Int.mul_zero,Int.sub_zero,Int.add_zero] using px
    exact Int.eq_of_mul_eq_mul_right (Int.ne_of_gt pos) e
  intro eq x y
  rw [B.distance,B.distance,← Int.mul_assoc,← Int.mul_assoc,eq]

/-- For a live reference, a zero or negative weight cannot give the
reference geometry with a positive unit conversion. -/
theorem Wiring.referenceIff (W : Wiring D R) (B : Bench D) (p : Plural B.q)
    (v : I → Int) (i : I) : SameGeometry B.q (observe D v i) ↔ 0 < v i := by
  constructor
  · rintro ⟨a,b,ha,hb,scale⟩
    have eq := (W.units B p (ones I) v B.port i a b).mp scale
    rw [ones,Int.mul_one] at eq
    exact Int.pos_of_mul_pos_right (eq ▸ ha) hb
  intro live
  exact ⟨v i,1,live,by decide,fun x y => by rw [B.distance,Int.one_mul]⟩

theorem Wiring.observerGrowth (W : Wiring D R) (B : Bench D) (p : Plural B.q)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) (live : 0 < v i) :
    Growth (observe D v i) steps 3 ∧ Growth (observe D v i) (ball (observe D v i)) 3 := by
  have same := (W.referenceIff B p v i).mpr live
  exact TurnSelection.sharedDimension same (W.valid B) (W.observed B live) alphabet full
    (W.dimension B p alphabet full).1

theorem Wiring.observers (W : Wiring D R) (B : Bench D) (p : Plural B.q)
    (alphabet : List A) (full : ∀ a, a ∈ alphabet) (left : 0 < v i) (right : 0 < w j) :
    let q := observe D v i
    let s := observe D w j
    WordResponse.Experiment q ∧ WordResponse.Experiment s ∧
    AtScale q s (w j) (v i) ∧ SameGeometry q s ∧
    (∀ x y, (∀ z, q (x ++ z) = q (y ++ z)) ↔ ∀ z, s (x ++ z) = s (y ++ z)) ∧
    Growth q steps 3 ∧ Growth q (ball q) 3 ∧ Growth s steps 3 ∧ Growth s (ball s) 3 := by
  intro q s
  have h := W.observed B left
  have k := W.observed B right
  obtain ⟨scale,same⟩ := B.common left right
  obtain ⟨time,space⟩ := W.observerGrowth B p alphabet full left
  exact ⟨h,k,scale,same,same.futures h k,time,space,W.observerGrowth B p alphabet full right⟩

#print axioms copyIff
#print axioms Bench.calibration
#print axioms Wiring.observed
#print axioms Bench.common
#print axioms Wiring.units
#print axioms Wiring.referenceIff
#print axioms Wiring.observers
end OperationalNetwork.EchoSource
