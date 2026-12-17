import GrowthDimension
set_option autoImplicit false

/-! An exact finite measurement of the exponent. Computation touches
only a table of individual and ordered-pair readings. Its soundness
requires the response theorem independently of the calibration data. -/
namespace OperationalNetwork.DimensionMeter
open WordResponse
variable {A I : Type} {q : List A → Int}

/-- Fraction-free projection. The outer factor makes the new table
literally the Gram table of executable integer programs. -/
def project (K : I → I → Int) (b i j : I) :=
  K b b * (K b b * K i j - K i b * K b j)

def pivots (K : I → I → Int) : List I → Nat
  | [] => 0
  | i::is => if K i i = 0 then pivots K is else pivots (project K i) is + 1

def table (q : List A → Int) (v : I → List A) (i j : I) := effect q (v i) (v j)

def measure (q : List A → Int) (alphabet : List A) :=
  pivots (table q (fun a => [a])) alphabet

private theorem reduction (h : WordResponse.Experiment q) (v : I → List A) (b : I)
    (pos : 0 < table q v b b) :
    ∃ u : I → List A, table q u = project (table q v) b ∧
      (∀ i, effect q (v b) (u i) = 0) ∧
      ∀ x y, effect q x (v b) = effect q y (v b) → ∀ i,
        (effect q x (u i) = effect q y (u i) ↔ effect q x (v i) = effect q y (v i)) := by
  obtain ⟨w,inv⟩ := h.inverse (v b)
  have undo : Undo q (v b) w := inv
  let times : Int → List A := fun z =>
    match z with
    | .ofNat n => copiesOf (v b) n
    | .negSucc n => copiesOf w (n+1)
  have mult (z : Int) (x : List A) : effect q (times z) x = z * effect q (v b) x := by
    cases z with
    | ofNat n => exact copiesPair h (v b) x n
    | negSucc n =>
      change effect q (copiesOf w (n+1)) x = -((↑(n+1 : Nat)) : Int) * effect q (v b) x
      rw [copiesPair h,undo.first h.toPairLaw,Int.mul_neg,Int.neg_mul]
  let K := table q v
  let u := fun i => copiesOf (v i) (K b b).toNat ++ times (-K i b)
  have row (i : I) (z : List A) :
      effect q (u i) z = K b b * effect q (v i) z - K i b * effect q (v b) z := by
    unfold u
    rw [h.left,copiesPair h,mult,Int.toNat_of_nonneg (Int.le_of_lt pos),
      Int.neg_mul,Int.sub_eq_add_neg]
  have zero (i : I) : effect q (v b) (u i) = 0 := by
    rw [h.symm,row]
    change K b b * K i b - K i b * K b b = 0
    rw [Int.mul_comm,Int.sub_self]
  refine ⟨u,?_,zero,?_⟩
  · funext i j
    change effect q (u i) (u j) = _
    rw [h.symm,row,zero,Int.mul_zero,Int.sub_zero,h.symm,row]
    change K b b * (K b b * K i j - K i b * K b j) = _
    rfl
  intro x y eq i
  rw [h.symm x,h.symm y,row,row,h.symm (v b) x,h.symm (v b) y,eq,
    h.symm (v i) x,h.symm (v i) y]
  constructor
  · intro e
    have a : K b b * effect q x (v i) = K b b * effect q y (v i) := by omega
    exact Int.eq_of_mul_eq_mul_left (Int.ne_of_gt pos) a
  intro e
  rw [e]

private theorem realize (h : WordResponse.Experiment q) (v : I → List A) (is : List I) :
    ∃ bs, Axes q bs ∧ bs.length = pivots (table q v) is ∧
      (∀ x y, Agree q bs x y → ∀ i ∈ is, effect q x (v i) = effect q y (v i)) ∧
      (∀ x y, (∀ i ∈ is, effect q x (v i) = effect q y (v i)) → Agree q bs x y) := by
  induction is generalizing v with
  | nil =>
    exact ⟨[],True.intro,rfl,(fun _ _ _ _ e => by cases e),fun _ _ _ _ e => by cases e⟩
  | cons b is ih =>
    by_cases zero : table q v b b = 0
    · obtain ⟨ts,axes,len,forward,back⟩ := ih v
      refine ⟨ts,axes,by rw [pivots,ite_eq_left zero,len],?_,?_⟩
      · intro x y e i m
        rcases List.mem_cons.mp m with rfl|tail
        · have same := (h.sameRows (v i) []).mpr (fun z => (h.flat _).mp zero z)
          rw [h.symm x,h.symm y,same,same,h.emptyLeft,h.emptyLeft]
        exact forward _ _ e i tail
      exact fun x y e => back x y (fun i m => e i (.tail _ m))
    have nn : 0 ≤ table q v b b := h.positive _
    have pos : 0 < table q v b b := by omega
    obtain ⟨u,reduced,orth,test⟩ := reduction h v b pos
    obtain ⟨ts,axes,len,forward,back⟩ := ih u
    have free : Agree q ts (v b) [] := back _ _ (fun i _ => (orth i).trans (h.emptyLeft _).symm)
    refine ⟨v b :: ts,⟨pos,fun t e => (free t e).trans (h.emptyLeft t),axes⟩,?_,?_,?_⟩
    · rw [pivots,ite_eq_right zero,List.length_cons,len,reduced]
    · intro x y e i m
      have head := e (v b) (.head _)
      rcases List.mem_cons.mp m with rfl|tail
      · exact head
      exact (test x y head i).mp (forward x y (fun t g => e t (.tail _ g)) i tail)
    intro x y e t m
    have head := e b (.head _)
    rcases List.mem_cons.mp m with rfl|tail
    · exact head
    exact back x y (fun i g => (test x y head i).mpr (e i (.tail _ g))) t tail

theorem measuredFrame (h : WordResponse.Experiment q) (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    ∃ bs, Frame q bs ∧ bs.length = measure q alphabet := by
  obtain ⟨bs,axes,len,sees,_⟩ := realize h (fun i => [i]) alphabet
  exact ⟨bs,⟨axes,fun x y e => (h.singleProbes x y).mp (fun a => sees x y e a (full a))⟩,len⟩

theorem sound (h : WordResponse.Experiment q) (alphabet : List A) (full : ∀ a, a ∈ alphabet) :
    Growth q steps (measure q alphabet) ∧ Growth q (ball q) (measure q alphabet) := by
  obtain ⟨bs,fr,len⟩ := measuredFrame h alphabet full
  rw [← len]
  exact fr.growth h alphabet full

theorem independent (h : WordResponse.Experiment q) {xs ys : List A} (left : ∀ a, a ∈ xs)
    (right : ∀ a, a ∈ ys) : measure q xs = measure q ys :=
  (sound h xs left).1.unique (sound h ys right).1

#print axioms sound
#print axioms independent
end OperationalNetwork.DimensionMeter
