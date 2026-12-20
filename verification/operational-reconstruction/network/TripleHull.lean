import TripleCoupled

/-! Signed secant defects for variable trial directions over a closed hull.
No division by a vertex mass is necessary for the identities. -/
set_option autoImplicit false
namespace UHM.Triples.Hull
open Lean.Grind Semiring CommRing AddCommGroup
open AddCommMonoid (zero_add add_left_comm)
open scoped UHM.Triples.Blind
open Chord
attribute [local instance] Semiring.natCast
variable {F : Type} [Field F] {n m : Nat}

def mean (w a : Fin n → F) := total fun i => w i * a i

theorem mean_add (w a b : Fin n → F) :
    mean w (fun i => a i+b i) = mean w a+mean w b := by
  simp only [mean,left_distrib,sum_add]

theorem mean_sub (w a b : Fin n → F) :
    mean w (fun i => a i-b i) = mean w a-mean w b := by
  simp only [mean,mul_sub,sum_sub]

theorem mean_left (w : Fin n → F) (a : F) (b : Fin n → F) :
    mean w (fun i => a*b i) = a*mean w b := by
  unfold mean
  rw [← sum_mul]
  apply sum_eq
  intro i
  blind_ring

theorem mean_right (w : Fin n → F) (a : Fin n → F) (b : F) :
    mean w (fun i => a i*b) = mean w a*b := by
  rw [mul_comm _ b, ← mean_left]
  exact congrArg (mean w) (funext fun i => mul_comm _ _)

variable {w : Fin n → F}

theorem constant (hw : total w = 1) (a : F) : mean w (fun _ => a) = a := by
  unfold mean
  simp only [mul_comm _ a, sum_mul, hw, mul_one]

def defect (a b m f u v : Fin n → F) (r t : F) (i j : Fin n) :=
  (f i-f j)*(u j-u i) +
  (a i*b j+a j*b i-m i*f j-m j*f i)*r + (m i*v j+m j*v i)*t

/-- u is the part of the trial on positive vertex masses and v the
remaining part. F0 = ab/m, t = F0/m and r = mean u/m at the actual
mixture. The hypotheses include zero mass via cleared equations. -/
theorem secant (hw : total w = 1) (a b m f u v : Fin n → F) (r t F0 : F)
    (hm : mean w m * F0 = mean w a * mean w b)
    (hr : mean w m * r = mean w u) (ht : mean w m * t = F0) :
    mean w (fun i => mean w (defect a b m f u v r t i)) =
    (1+1)*(F0*(mean w u+mean w v)-mean w (fun i => f i*u i)) := by
  have expand (i j : Fin n) : defect a b m f u v r t i j =
      f i*u j+f j*u i-f i*u i-f j*u j+
      (a i*b j+a j*b i-m i*f j-m j*f i)*r+(m i*v j+m j*v i)*t := by
    unfold defect
    blind_ring
  simp only [funext (expand _),mean_add,mean_sub,mean_left,mean_right,constant hw]
  rw [← hm, ← hr, ← ht]
  blind_ring

theorem diagonal (a b m f u v : Fin n → F) (r t : F) (i : Fin n)
    (hi : a i * b i = m i * f i) (hv : m i*v i = 0) :
    defect a b m f u v r t i i = 0 := by
  unfold defect
  rw [hi,hv]
  blind_ring

theorem missing (a b m f u v : Fin n → F) (r t : F) (i j : Fin n)
    (ha : a i=0) (hb : b i=0) (hm : m i=0) (hf : f i=0) (hu : u i=0) :
    defect a b m f u v r t i j = m j*v i*t - f j*u j := by
  unfold defect
  rw [ha,hb,hm,hf,hu]
  blind_ring


variable [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F]
variable [OrderedRing F] [DecidableEq F]
open OrderedAdd (add_le_add sub_nonneg_iff)

omit [Field F] [LT F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
private theorem tr {x y z : F} (p : x ≤ y) (q : y ≤ z) : x ≤ z :=
  Std.IsPreorder.le_trans _ _ _ p q

theorem monotone (p : ∀ i, 0 ≤ w i) {x y : Fin n → F} (h : ∀ i, x i ≤ y i) :
    mean w x ≤ mean w y := sum_mono fun i => scale (h i) (p i)

private theorem unscale {a b k : F} (hk : 0 < k) (h : k*a ≤ k*b) : a ≤ b := by
  have t := scale_ineq (pos_inv hk) h
  simpa only [← mul_assoc, Field.inv_mul_cancel (nz hk),one_mul] using t

/-- Both signs of the z/m interval survive interpolation, including
zero-mass terms with u=0. -/
theorem ratio_interval (p : ∀ i, 0 ≤ w i) (u m : Fin n → F) (l h r : F)
    (lo : ∀ i, m i*l ≤ u i) (hi : ∀ i, u i ≤ m i*h)
    (pos : 0 < mean w m) (eq : mean w m * r = mean w u) :
    l ≤ r ∧ r ≤ h := by
  constructor
  · apply unscale pos
    rw [eq, ← mean_right]
    exact monotone p lo
  · apply unscale pos
    rw [eq, ← mean_right]
    exact monotone p hi

/-- The endpoint with no triple mass still contributes its trial.
This bound controls the coefficient multiplying that contribution. -/
theorem quarter {a b m t : F} (ha : 0 ≤ a) (hb : 0 ≤ b) (hm : 0 < m)
    (sub : a+b ≤ m) (eq : m*m*t = a*b) : 0 ≤ t ∧ 4*t ≤ 1 := by
  have pos := OrderedRing.mul_pos hm hm
  constructor
  · apply unscale pos
    rw [eq,mul_zero]
    exact nonneg_prod ha hb
  · apply unscale pos
    have z := nonneg_prod (sub_nonneg_iff.mpr sub)
      (show 0 ≤ m+(a+b) by
        simpa only [zero_add] using add_le_add (Preorder.le_of_lt hm) (add_le_add ha hb))
    apply sub_nonneg_iff.mp
    rw [show m*m*1-m*m*(4*t) = (m-(a+b))*(m+(a+b))+(a-b)*(a-b) by
      rw [show m*m*(4*t) = 4*(m*m*t) by ac_rfl, eq,
        show (4:F) = 2*2 from ofNat_mul 2 2, show (2:F)=1+1 from ofNat_add 1 1]
      blind_ring]
    simpa only [zero_add] using add_le_add z (square_nonneg (a-b))

/-- The budget for ordered off-diagonal pairs is 1-1/n. -/
theorem weight_budget (hw : total w = 1) {c : F}
    (hn : 0 < (n : F)) (hc : (n:F)*(c+c) = (n:F)-1) :
    1-mean w w ≤ c+c := by
  have z := total_nonneg (fun i => square_nonneg ((n:F)*w i-1))
  have e : total (fun i => ((n:F)*w i-1)*((n:F)*w i-1)) =
      (n:F)*((n:F)*mean w w-1) := by
    have sq (i : Fin n) : ((n:F)*w i-1)*((n:F)*w i-1) =
        (n:F)*((n:F)*(w i*w i))-(n:F)*w i-(n:F)*w i+1 := by blind_ring
    rw [sum_eq sq,sum_add,sum_sub,sum_sub,sum_mul,sum_mul,sum_mul,hw,sum_const]
    unfold mean
    blind_ring
  rw [e] at z
  have le : 0 ≤ (n:F)*mean w w-1 := unscale hn (by rwa [mul_zero])
  apply unscale hn
  rw [hc,mul_sub,mul_one]
  exact sub_nonneg_iff.mp (by rw [show (n:F)-1-((n:F)-(n:F)*mean w w) =
    (n:F)*mean w w-1 by blind_ring]; exact le)

theorem off_average (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (d : Fin n → Fin n → F) {b : F}
    (diag : ∀ i, d i i = 0) (hi : ∀ i j, d i j ≤ b) :
    mean w (fun i => mean w (d i)) ≤ (1-mean w w)*b := by
  have row (i : Fin n) : mean w (d i) ≤ b-w i*b := by
    have z := monotone p (x := d i)
      (y := fun j => b - (if j=i then b else 0)) (by
        intro j
        by_cases h : j = i
        · subst j
          rw [diag,ite_eq_left rfl,sub_self]
          exact Std.IsPreorder.le_refl _
        · rw [ite_eq_right h,show b-0=b by blind_ring]
          exact hi i j)
    rw [mean_sub,constant hw, show mean w (fun j => if j=i then b else 0) = w i*b by
      unfold mean
      rw [sum_only _ i (fun j h => by simp only [h, ↓reduceIte, mul_zero])]
      simp only [↓reduceIte]] at z
    exact z
  have z := monotone p row
  rw [mean_sub,constant hw,mean_right] at z
  rw [sub_mul,one_mul]
  exact z


omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem commute (u : Fin n → F) (v : Fin m → F) (x : Fin n → Fin m → F) :
    mean u (fun i => mean v (x i)) = mean v (fun j => mean u (fun i => x i j)) := by
  unfold mean
  simp only [← sum_mul]
  rw [sum_swap]
  apply sum_eq
  intro j
  apply sum_eq
  intro i
  ac_rfl

def inner (x y : Fin m → F) := total fun i => x i*y i

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem im (x : Fin m → F) (u : Fin n → F) (y : Fin n → Fin m → F) :
    mean u (fun i => inner x (y i)) = inner x (fun j => mean u (fun i => y i j)) := by
  unfold inner
  unfold mean
  simp only [← sum_mul]
  rw [sum_swap]
  apply sum_eq
  intro j
  apply sum_eq
  intro i
  ac_rfl

theorem plane (x y : Fin m → F) :
    (inner x y + inner x y) - sqNorm x ≤ sqNorm y := by
  unfold inner sqNorm
  rw [← sum_add, ← sum_sub]
  apply sum_mono
  intro i
  apply sub_nonneg_iff.mp
  rw [show y i*y i - (x i*y i+x i*y i-x i*x i) =
    (y i-x i)*(y i-x i) by blind_ring]
  exact square_nonneg _

/-- A single vertex-pair correction must work for the entire response
vector. The correction carrying the largest energy may depend on i. -/
theorem padded (p : ∀ i, 0 ≤ w i) (hw : total w = 1) {c b : F} (hc : 0 < c)
    (budget : 1-mean w w ≤ c+c)
    (x y : Fin m → F) (d : Fin n → Fin n → Fin m → F)
    (diag : ∀ i j, d i i j = 0)
    (eq : ∀ j, mean w (fun i => mean w (fun k => d i k j)) =
      y j-x j+(y j-x j))
    (base : sqNorm x ≤ b)
    (cross : ∀ i k, sqNorm (fun j => x j+c*d i k j) ≤ b) :
    sqNorm y ≤ b := by
  let s := b - (inner y x+inner y x-sqNorm y)
  have ns : 0 ≤ s := sub_nonneg_iff.mpr (tr (plane y x) base)
  have pair : ∀ i k, (c+c)*inner y (d i k) ≤ s := by
    intro i k
    have z := tr (plane y _) (cross i k)
    rw [show inner y (fun j => x j + c*d i k j) =
        inner y x + c*inner y (d i k) by
      unfold inner
      rw [← sum_mul, ← sum_add]
      apply sum_eq
      intro j
      blind_ring] at z
    apply sub_nonneg_iff.mp
    unfold s
    rw [show b-(inner y x+inner y x-sqNorm y)-(c+c)*inner y (d i k) =
      b-(inner y x+c*inner y (d i k)+(inner y x+c*inner y (d i k))-sqNorm y) by blind_ring]
    exact sub_nonneg_iff.mpr z
  have h := off_average p hw (fun i k => (c+c)*inner y (d i k)) (by
    intro i
    simp only [inner,diag,mul_zero,sum_zero]) pair
  have lim := tr h (show (1-mean w w)*s ≤ (c+c)*s by
    rw [mul_comm _ s,mul_comm _ s]
    exact scale budget ns)
  simp only [mean_left,im,eq] at lim
  have z := unscale (pos_sum hc hc) lim
  rw [show inner y (fun j => y j-x j+(y j-x j)) =
        sqNorm y-inner y x+(sqNorm y-inner y x) by
    unfold sqNorm inner
    rw [← sum_sub,← sum_add]
    apply sum_eq
    intro j
    blind_ring] at z
  apply sub_nonneg_iff.mp
  have z' := sub_nonneg_iff.mpr z
  unfold s at z'
  rw [show b-sqNorm y = b-(inner y x+inner y x-sqNorm y)-
    (sqNorm y-inner y x+(sqNorm y-inner y x)) by blind_ring]
  exact z'


/-- Weighted Jensen by a supporting plane at the actual mixture. -/
theorem average_energy (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (x : Fin n → Fin m → F) (b : Fin n → F) (cap : ∀ i, sqNorm (x i) ≤ b i) :
    sqNorm (fun j => mean w (fun i => x i j)) ≤ mean w b := by
  let y := fun j => mean w fun i => x i j
  have le := monotone p (fun i => tr (plane y (x i)) (cap i))
  rw [mean_sub,mean_add,constant hw,im] at le
  change inner y y+inner y y-sqNorm y ≤ _ at le
  rw [show inner y y = sqNorm y by rfl, show sqNorm y+sqNorm y-sqNorm y=sqNorm y by blind_ring] at le
  exact le

/-- Complete secant envelope for any number of vertices. Inputs are
the row identities after summing the five incident triples. -/
theorem enclosure (p : ∀ i, 0 ≤ w i) (hw : total w = 1) {c : F} (hc : 0 < c)
    (hn : 0 < (n : F)) (mass : (n:F)*(c+c) = (n:F)-1)
    (x : Fin n → Fin m → F) (y : Fin m → F) (d : Fin n → Fin n → Fin m → F)
    (b : Fin n → F) (diag : ∀ i j, d i i j = 0)
    (eq : ∀ j, mean w (fun i => mean w (fun k => d i k j)) =
      (1+1)*(y j-mean w (fun i => x i j)))
    (base : ∀ i, sqNorm (x i) ≤ b i)
    (cross : ∀ l i k, sqNorm (fun j => x l j+c*d i k j) ≤ b l) :
    sqNorm y ≤ mean w b := by
  let e := fun j => y j-mean w (fun i => x i j)
  let z := fun i j => x i j+e j
  have h : y = fun j => mean w (fun i => z i j) := by
    funext j
    unfold z
    rw [mean_add,constant hw]
    unfold e
    blind_ring
  rw [h]
  apply average_energy p hw
  intro i
  exact padded p hw hc (weight_budget hw hn mass) (x i) (z i) d diag
    (fun j => by rw [eq]; unfold z e; blind_ring) (base i) (cross i)

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
/-- Linearity in trial weights does not require positive vertex masses. -/
theorem measured (r : Fin 7 → F) (z : Fin n → Fin 35 → F) (e : Fin 21) :
    response r (fun b => mean w (fun i => z i b)) e =
    mean w (fun i => response r (z i) e) := by
  unfold response table pairSum
  rw [mean_left]
  congr 1
  unfold mean
  simp only [← sum_mul]
  rw [sum_swap (fun i b => w i * (if hits e b then z i b / mass r b else 0))]
  apply sum_eq
  intro b
  cases hits e b
  · simp only [Bool.false_eq_true, ↓reduceIte,mul_zero,sum_zero]
  · simp only [↓reduceIte,Field.div_eq_mul_inv]
    exact (mean_right w (fun i => z i b) _).symm


abbrev Trial (F : Type) := Fin 35 → F

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem balance (u : Fin n → F) (z : Fin n → Trial F)
    (ok : ∀ i k, nodeSum (z i) k=0) (k : Fin 7) :
    nodeSum (fun b => mean u (fun i => z i b)) k=0 := by
  have h : nodeSum (fun b => mean u (fun i => z i b)) k =
      mean u (fun i => nodeSum (z i) k) := by
    unfold mean nodeSum
    simp only [← sum_mul]
    rw [sum_swap (fun i b => u i * (if has b k then z i b else 0))]
    apply sum_eq
    intro b
    cases has b k <;> simp only [Bool.false_eq_true, ↓reduceIte, mul_zero,sum_zero]
  rw [h]
  simp only [mean,ok,mul_zero,sum_zero]

omit [LE F] [LT F] [Std.IsLinearOrder F] [Std.LawfulOrderLT F] [OrderedRing F] [DecidableEq F] in
theorem norm_mean (hw : total w=1) (h : Trial F) (z : Fin n → Trial F) :
    mean w (fun i => tangentNorm h (z i)) = tangentNorm h (fun b => mean w (fun i => z i b)) := by
  have t (x : Trial F) : tangentNorm h x = inner h x+inner h x-sqNorm h := by
    unfold tangentNorm inner sqNorm
    rw [← sum_add,← sum_sub]
    apply sum_eq
    intro i
    blind_ring
  simp only [t,mean_sub,mean_add,constant hw,im]

theorem fixed_cost (p : ∀ i, 0 ≤ w i) (hw : total w = 1)
    (r : Fin 7 → F) (z : Fin n → Trial F) (b : Fin n → F) (cap : ∀ i, cost r (z i) ≤ b i) :
    cost r (fun k => mean w (fun i => z i k)) ≤ mean w b := by
  unfold cost
  rw [funext (measured r z (w:=w))]
  exact average_energy p hw (fun i => response r (z i)) b cap

/-- Apply enclosure in each varying shot, then Jensen in the opposite
index. The same balanced trial and the same tangent occur in both terms.
The finite positive slack may be the minimum strict corner slack. -/
theorem joint {u : Fin n → F} {v : Fin m → F}
    (p : ∀ i, 0 ≤ u i) (q : ∀ j, 0 ≤ v j) (hu : total u = 1) (hv : total v = 1)
    (r s : Fin 7 → F) (z : Fin n → Fin m → Trial F) (h : Trial F)
    (a b : Fin n → Fin m → F) {g e : F} (hg : 0 ≤ g) (he : 0 < e)
    (ok : ∀ i j k, nodeSum (z i j) k = 0)
    (left : ∀ j, cost r (fun k => mean u (fun i => z i j k)) ≤ mean u (fun i => a i j))
    (right : ∀ i, cost s (fun k => mean v (fun j => z i j k)) ≤ mean v (b i))
    (cap : ∀ i j, a i j + b i j + e ≤ g*tangentNorm h (z i j)) :
    ¬ Gain (shots r s) g := by
  let t := fun k => mean u fun i => mean v fun j => z i j k
  have bal : ∀ k, nodeSum t k = 0 :=
    balance u (fun i k => mean v fun j => z i j k) (fun i => balance v (z i) (ok i))
  have l : cost r t ≤ mean u (fun i => mean v (a i)) := by
    rw [show t = (fun k => mean v fun j => mean u fun i => z i j k) from
      funext (fun k => commute u v (fun i j => z i j k)), commute]
    exact fixed_cost q hv r (fun j k => mean u fun i => z i j k) _ left
  have rgt : cost s t ≤ mean u (fun i => mean v (b i)) :=
    fixed_cost p hu s (fun i k => mean v fun j => z i j k) _ right
  have bou := monotone p fun i => monotone q (cap i)
  simp only [mean_add,constant hu,constant hv,mean_left,norm_mean hv,norm_mean hu] at bou
  have fin : cost r t + cost s t + e ≤ g*tangentNorm h t :=
    tr (add_le_add (add_le_add l rgt) (Std.IsPreorder.le_refl _)) bou
  intro gain
  have low := gain t bal
  rw [show energy (shots r s) t = cost r t + cost s t by
    simp [energy, cost,total,Fin.foldr_succ,shots,add_zero]] at low
  have bad := tr fin (tr (scale (norm_le h t) hg) low)
  exact (Std.lt_iff_le_and_not_ge.mp he).2 (by
    apply (OrderedAdd.add_le_right_iff (cost r t + cost s t)).mpr
    simpa only [add_zero] using bad)

end UHM.Triples.Hull
