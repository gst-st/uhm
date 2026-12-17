import InquiryProduct
set_option autoImplicit false

/-! Signed moments of the four-site contact. Means have denominator
total mass, covariances its square. All formulas use integer numerators. -/
namespace OperationalNetwork.Inquiry.Mixing
open Product

def spin (b : Bool) : Int := if b then 1 else -1
def X (q : Four) := spin q.1
def Y (q : Four) := spin q.2.1
def Z (q : Four) := spin q.2.2.1
def T (q : Four) := spin q.2.2.2

def scale (a : Bias) : Int := a.blank + (a.mark : Int)
def bias (a : Bias) : Int := (a.mark : Int) - a.blank

private def both (f : Bool → Int) := f false + f true
private def sum (g : Four → Int) :=
  both fun t => both fun z => both fun y => both fun x => g (x,y,z,t)

def mean (w : Four → Nat) (g : Four → Int) := sum fun q => (w q : Int) * g q
def covariance (w : Four → Nat) (i j : Four → Int) :=
  (total w : Int) * mean w (fun q => i q * j q) - mean w i * mean w j

private theorem mass (w : Four → Nat) : mean w (fun _ => 1) = (total w : Int) := by
  let n := fun f : Bool → Nat => f false + f true
  change _ = ((n fun t => n fun z => n fun y => n fun x => w (x,y,z,t) : Nat) : Int)
  simp only [mean,sum,both,Int.mul_one,n,Int.natCast_add]

private theorem linear (g h : Four → Int) :
    sum (fun q => g q + h q) = sum g + sum h := by
  simp only [sum,both]
  ac_rfl

private theorem mean_add (w : Four → Nat) (g h : Four → Int) :
    mean w (fun q => g q + h q) = mean w g + mean w h := by
  simp only [mean,Int.mul_add,linear]

private theorem mean_sub (w : Four → Nat) (g h : Four → Int) :
    mean w (fun q => g q - h q) = mean w g - mean w h := by
  have eq := mean_add w (fun q => g q - h q) h
  simp only [Int.sub_add_cancel] at eq
  change mean w g = _ at eq
  rw [eq,Int.add_sub_cancel]

private def coord (a : Bias) (g : Bool → Int) := both fun u => (a.value u : Int) * g u

private theorem factor (a b c d : Bias) (f g h k : Bool → Int) :
    mean (input a b c d) (fun q => f q.1 * g q.2.1 * h q.2.2.1 * k q.2.2.2) =
      coord a f * coord b g * coord c h * coord d k := by
  have collect (u v w r i j l m : Int) :
      u*v*w*r*(i*j*l*m) = u*i*(v*j)*(w*l)*(r*m) := by ac_rfl
  have left (x : Int) (p : Bool → Int) :
      both (fun i => x * p i) = x * both p := (Int.mul_add _ _ _).symm
  have right (x : Int) (p : Bool → Int) :
      both (fun i => p i * x) = both p * x := (Int.add_mul _ _ _).symm
  simp only [mean,sum,input,tensor,Int.natCast_mul,collect,left,right,coord]

private def one (_ : Bool) : Int := 1

private theorem trivial_coord (a : Bias) : coord a one = scale a := by
  simp [coord,both,one,scale,Bias.value]

private theorem signed_coord (a : Bias) : coord a spin = bias a := by
  simp [coord,both,spin,bias,Bias.value]
  omega

theorem pointwise (q : Four) :
    X (step q) * Y (step q) = X q * Y q ∧
    X (step q) - Y (step q) = X q * Z q * T q - Y q * Z q * T q ∧
    X (step q) + Y (step q) + Z (step q) + T (step q) = X q + Y q + Z q + T q := by
  rcases q with ⟨x,y,z,t⟩
  cases x <;> cases y <;> cases z <;> cases t <;> decide

private theorem step_sum (g : Four → Int) : sum (fun q => g (step q)) = sum g := by
  simp [sum,both,step,weight,Product.flip]
  ac_rfl

private theorem reindex {p : Four → Four} {u v : Four → Nat}
    (inv : ∀ g : Four → Int, sum (fun q => g (p q)) = sum g)
    (eq : ∀ q, v (p q) = u q) (g : Four → Int) :
    mean u (g ∘ p) = mean v g := by
  unfold mean
  rw [← inv (fun q => (v q : Int) * g q)]
  simp only [eq,Function.comp_apply]

theorem transfer (a b c d : Bias) (g : Four → Int) :
    mean (input a b c d) (g ∘ step) = mean (output a b c d) g :=
  reindex step_sum (transported a b c d) g

theorem sums (a b c d : Bias) :
    let u := input a b c d
    let v := output a b c d
    mean u X + mean u Y + mean u Z + mean u T =
      mean v X + mean v Y + mean v Z + mean v T := by
  intro u v
  simp only [← mean_add]
  rw [← transfer]
  exact congrArg (mean u) (funext fun q => (pointwise q).2.2.symm)

/-- Two positions viewed first, with the other two in either order. -/
structure Pair (u v : Four → Nat) (i j : Four → Int) (a b c d : Bias) : Prop where
  invariant : ∀ q, i (step q) * j (step q) = i q * j q
  joint : (total v : Int) * mean v (fun q => i q * j q) = mean u i * mean u j
  gap : scale c * scale d * (mean v i - mean v j) =
    bias c * bias d * (mean u i - mean u j)
  equal : mean u i = mean u j ↔ Same a b

private theorem same_iff (a b : Bias) :
    bias a * scale b = scale a * bias b ↔ Same a b := by
  unfold bias scale Same
  rw [← Int.ofNat_inj]
  simp only [Int.natCast_mul,Int.mul_add,Int.add_mul,Int.mul_sub,Int.sub_mul,Int.mul_comm]
  constructor <;> intro h <;> omega

private theorem positive (a : Bias) : 0 < scale a := by
  have := a.blank_pos
  unfold scale
  omega

theorem first_pair (a b c d : Bias) :
    Pair (input a b c d) (output a b c d) X Y a b c d := by
  have x := factor a b c d spin one one one
  have y := factor a b c d one spin one one
  have xy := factor a b c d spin spin one one
  have xzt := factor a b c d spin one spin spin
  have yzt := factor a b c d one spin spin spin
  have full := factor a b c d one one one one
  simp only [trivial_coord,signed_coord,one,Int.mul_one,Int.one_mul] at x y xy xzt yzt full
  change mean (input a b c d) X = _ at x
  change mean (input a b c d) Y = _ at y
  constructor
  · exact fun q => (pointwise q).1
  · rw [← mass,← transfer,← transfer]
    have point : (fun q => X q * Y q) ∘ step = (fun q => X q * Y q) :=
      funext fun q => (pointwise q).1
    rw [point]
    simp only [Function.comp_def,X,Y,full,x,y,xy]
    ac_rfl
  · rw [← mean_sub,← transfer]
    have point : (fun q => X q - Y q) ∘ step =
        (fun q => X q * Z q * T q - Y q * Z q * T q) :=
      funext fun q => (pointwise q).2.1
    rw [point,mean_sub]
    simp only [X,Y,Z,T,x,y,xzt,yzt,Int.mul_sub]
    congr 1 <;> ac_rfl
  rw [x,y]
  rw [Int.mul_eq_mul_right_iff (Int.ne_of_gt (positive d)),
    Int.mul_eq_mul_right_iff (Int.ne_of_gt (positive c)),same_iff]

/-! Rotate positions or exchange the middle two. The same calculation
then applies to every pair, with its own complementary biases. -/

private structure View (u v : Four → Nat) (p : Four → Four) (a b c d : Bias) : Prop where
  commute : ∀ q, p (step q) = step (p q)
  pre : ∀ g, mean u (g ∘ p) = mean (input a b c d) g
  post : ∀ g, mean v (g ∘ p) = mean (output a b c d) g

variable {u v : Four → Nat} {p : Four → Four} {a b c d : Bias} {i j : Four → Int}

private theorem View.pair (h : View u v p a b c d) : Pair u v (X ∘ p) (Y ∘ p) a b c d := by
  have base := first_pair a b c d
  constructor
  · intro q
    simp only [Function.comp_apply,h.commute]
    exact base.invariant _
  · have tot : (total v : Int) = (total (output a b c d) : Int) := by
      rw [← mass,← mass]
      exact h.post (fun _ => 1)
    rw [tot,h.pre,h.pre]
    have eq := base.joint
    rw [← h.post] at eq
    exact eq
  · rw [h.post,h.post,h.pre,h.pre]
    exact base.gap
  rw [h.pre,h.pre]
  exact base.equal

private theorem View.change {e f g k : Bias} {r : Four → Four}
    (h : View u v p a b c d)
    (inv : ∀ z : Four → Int, sum (fun q => z (r q)) = sum z)
    (comm : ∀ q, r (step q) = step (r q))
    (eq : ∀ q, input e f g k (r q) = input a b c d q) :
    View u v (r ∘ p) e f g k := by
  constructor
  · intro q
    simp only [Function.comp_apply,h.commute,comm]
  · intro z
    exact (h.pre (z ∘ r)).trans (reindex inv eq z)
  intro z
  have post : ∀ q, output e f g k (r q) = output a b c d q := by
    intro q
    rw [output,← comm,eq,output]
  exact (h.post (z ∘ r)).trans (reindex inv post z)

private def rot (q : Four) : Four := (q.2.1,q.2.2.1,q.2.2.2,q.1)
private def mid (q : Four) : Four := (q.1,q.2.2.1,q.2.1,q.2.2.2)

private theorem View.rotate (h : View u v p a b c d) :
    View u v (rot ∘ p) b c d a := by
  apply h.change
  · intro z
    simp only [sum,both,rot]
    ac_rfl
  · intro q
    have w : weight (rot q) = weight q := by simp only [weight,rot]; ac_rfl
    unfold step
    rw [w]
    split <;> rfl
  intro q
  simp only [input,tensor,rot]
  ac_rfl

private theorem View.swap (h : View u v p a b c d) :
    View u v (mid ∘ p) a c b d := by
  apply h.change
  · intro z
    simp only [sum,both,mid]
    ac_rfl
  · intro q
    have w : weight (mid q) = weight q := by simp only [weight,mid]; ac_rfl
    unfold step
    rw [w]
    split <;> rfl
  intro q
  simp only [input,tensor,mid]
  ac_rfl

theorem pairs (a b c d : Bias) :
    let u := input a b c d
    let v := output a b c d
    Pair u v X Y a b c d ∧ Pair u v X Z a c b d ∧ Pair u v T X d a b c ∧
    Pair u v Y Z b c d a ∧ Pair u v Y T b d c a ∧ Pair u v Z T c d a b := by
  intro u v
  have h : View u v id a b c d := ⟨fun _ => rfl,fun _ => rfl,fun _ => rfl⟩
  exact ⟨h.pair,h.swap.pair,h.rotate.rotate.rotate.pair,
    h.rotate.pair,h.rotate.swap.pair,h.rotate.rotate.pair⟩

/-! Full support makes each complementary mean strictly smaller than
one in absolute value. Hence each nonzero gap strictly contracts. -/

private theorem strict (a : Bias) : (bias a).natAbs < (scale a).natAbs := by
  have x := a.blank_pos
  have y := a.mark_pos
  have p := Int.natAbs_of_nonneg (Int.le_of_lt (positive a))
  rcases Int.natAbs_eq (bias a) with h|h <;> unfold scale bias at * <;> omega

private theorem strict_pair (c d : Bias) :
    (bias c * bias d).natAbs < (scale c * scale d).natAbs := by
  rw [Int.natAbs_mul,Int.natAbs_mul]
  exact Nat.lt_of_le_of_lt (Nat.mul_le_mul_right _ (Nat.le_of_lt (strict c)))
    (Nat.mul_lt_mul_of_pos_left (strict d) (Nat.zero_lt_of_lt (strict c)))

theorem Pair.contract (h : Pair u v i j a b c d) (different : ¬ Same a b) :
    (mean v i - mean v j).natAbs < (mean u i - mean u j).natAbs := by
  have pos : 0 < (mean u i - mean u j).natAbs :=
    Int.natAbs_pos.mpr fun eq => different (h.equal.mp (Int.sub_eq_zero.mp eq))
  have e := congrArg Int.natAbs h.gap
  rw [Int.natAbs_mul,Int.natAbs_mul (bias c * bias d)] at e
  apply Nat.lt_of_not_ge
  intro le
  exact Nat.not_le_of_gt (Nat.mul_lt_mul_of_pos_right (strict_pair c d) pos)
    (Nat.le_trans (Nat.mul_le_mul_left _ le) (Nat.le_of_eq e))

def squareGap (w : Four → Nat) (i j : Four → Int) :=
  (mean w i - mean w j) * (mean w i - mean w j)

theorem Pair.squares (h : Pair u v i j a b c d) :
    squareGap v i j ≤ squareGap u i j ∧ (squareGap v i j = squareGap u i j → Same a b) := by
  by_cases eq : mean u i = mean u j
  · have e := h.gap
    rw [eq,Int.sub_self,Int.mul_zero] at e
    have z := (Int.mul_eq_zero.mp e).resolve_left
      (Int.ne_of_gt (Int.mul_pos (positive c) (positive d)))
    refine ⟨?_,fun _ => h.equal.mp eq⟩
    simp only [squareGap,z,eq,Int.sub_self,Int.le_refl]
  have lt : squareGap v i j < squareGap u i j := by
    unfold squareGap
    rw [← Int.natAbs_mul_self,← Int.natAbs_mul_self,Int.ofNat_lt]
    exact Nat.mul_self_lt_mul_self (h.contract fun same => eq (h.equal.mpr same))
  exact ⟨Int.le_of_lt lt,fun bad => False.elim (Int.ne_of_lt lt bad)⟩

def spread (w : Four → Nat) :=
  squareGap w X Y + squareGap w X Z + squareGap w T X +
  squareGap w Y Z + squareGap w Y T + squareGap w Z T

def sumCov (w : Four → Nat) :=
  covariance w X Y + covariance w X Z + covariance w T X +
  covariance w Y Z + covariance w Y T + covariance w Z T

theorem contraction (a b c d : Bias) :
    spread (output a b c d) ≤ spread (input a b c d) ∧
    (spread (output a b c d) = spread (input a b c d) → Aligned a b c d) := by
  obtain ⟨xy,xz,tx,yz,yt,zt⟩ := pairs a b c d
  obtain ⟨l₁,e₁⟩ := xy.squares
  obtain ⟨l₂,e₂⟩ := xz.squares
  obtain ⟨l₃,e₃⟩ := tx.squares
  have l₄ := yz.squares.1
  have l₅ := yt.squares.1
  have l₆ := zt.squares.1
  unfold spread
  refine ⟨by omega,fun eq => ⟨e₁ (by omega),e₂ (by omega),?_⟩⟩
  exact Eq.symm (e₃ (by omega))

private def cross (w : Four → Nat) :=
  mean w X * mean w Y + mean w X * mean w Z + mean w T * mean w X +
  mean w Y * mean w Z + mean w Y * mean w T + mean w Z * mean w T

private theorem identity (w : Four → Nat) :
    spread w + 8 * cross w =
      3 * ((mean w X + mean w Y + mean w Z + mean w T) *
        (mean w X + mean w Y + mean w Z + mean w T)) := by
  unfold spread squareGap cross
  simp only [Int.add_mul,Int.mul_add,Int.mul_sub,Int.mul_comm]
  omega

private theorem sum_eq (a b c d : Bias) :
    sumCov (output a b c d) = cross (input a b c d) - cross (output a b c d) := by
  obtain ⟨xy,xz,tx,yz,yt,zt⟩ := pairs a b c d
  unfold sumCov covariance cross
  rw [xy.joint,xz.joint,tx.joint,yz.joint,yt.joint,zt.joint]
  omega

/-- The signed change of the sum of squared mean differences measures
exactly eight times the sum of the six output covariances. -/
theorem change (a b c d : Bias) :
    spread (output a b c d) = spread (input a b c d) + 8 * sumCov (output a b c d) := by
  have src := identity (input a b c d)
  have dst := identity (output a b c d)
  have eq := sums a b c d
  dsimp only at eq
  rw [eq] at src
  rw [sum_eq]
  omega

theorem negative_iff (a b c d : Bias) :
    sumCov (output a b c d) < 0 ↔ ¬ Aligned a b c d := by
  have eq := change a b c d
  constructor
  · intro neg same
    rw [stationary same] at neg eq
    omega
  intro diff
  obtain ⟨le,rigid⟩ := contraction a b c d
  have ne : spread (output a b c d) ≠ spread (input a b c d) := fun e => diff (rigid e)
  omega

theorem strict_contraction (a b c d : Bias) :
    spread (output a b c d) < spread (input a b c d) ↔ ¬ Aligned a b c d := by
  rw [← negative_iff]
  have eq := change a b c d
  constructor <;> intro h <;> omega

theorem dependence (a b c d : Bias) :
    sumCov (output a b c d) < 0 ↔ ¬ Independent (output a b c d) := by
  rw [negative_iff,independent_iff]

/-- With odds (2,2,1,1) the first pair has positive covariance even
though the sum is negative. Both numerators have denominator 36². -/
theorem mixed_signs :
    ∃ a b : Bias, let w := output a a b b
      total w = 36 ∧ covariance w X Y = 108 ∧ covariance w X Z = -36 ∧ sumCov w = -72 := by
  refine ⟨⟨2,1,by decide,by decide⟩,⟨1,1,by decide,by decide⟩,?_⟩
  exact ⟨rfl,rfl,rfl,rfl⟩

#print axioms mass
#print axioms linear
#print axioms mean_add
#print axioms mean_sub
#print axioms factor
#print axioms trivial_coord
#print axioms signed_coord
#print axioms pointwise
#print axioms step_sum
#print axioms reindex
#print axioms transfer
#print axioms sums
#print axioms same_iff
#print axioms positive
#print axioms first_pair
#print axioms View.pair
#print axioms View.change
#print axioms View.rotate
#print axioms View.swap
#print axioms pairs
#print axioms strict
#print axioms strict_pair
#print axioms Pair.contract
#print axioms Pair.squares
#print axioms contraction
#print axioms identity
#print axioms sum_eq
#print axioms change
#print axioms negative_iff
#print axioms strict_contraction
#print axioms dependence
#print axioms mixed_signs
end OperationalNetwork.Inquiry.Mixing
