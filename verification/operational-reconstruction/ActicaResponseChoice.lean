import ActicaRecordTrial
set_option autoImplicit false

/-! Which tables of the *same* record source can share a positive
response experiment? Necessity covers arbitrary calibrated rows.
Sufficiency constructs one integer instrument for both rows. -/
namespace UHM.ResponseChoice
open OperationalNetwork WordResponse Bell RecordWeights

abbrev Command := Plane.V × Plane.V
def plus (x y : Command) : Command := (Plane.add x.1 y.1,Plane.add x.2 y.2)
def pos : List Command → Command
  | [] => ((0,0),(0,0))
  | x::xs => plus x (pos xs)

def square (z : Int) := z*z
def energy (l k h x y a b : Int) :=
  l*(square x + square y + square a + square b) + 2*k*(x*(a+b) + y*(a-b)) + h*a*b
def cost (l k h : Int) (z : Command) := energy l k h z.1.1 z.1.2 z.2.1 z.2.2
def q (l k h : Int) (w : List Command) := cost l k h (pos w)

theorem complete (l k h x y a b : Int) :
    4*l * energy l k h x y a b =
      4*(square (l*x+k*(a+b)) + square (l*y+k*(a-b))) +
        ((2*l*l-4*k*k+l*h)*square (a+b) + (2*l*l-4*k*k-l*h)*square (a-b)) := by
  simp only [energy,square,Int.mul_sub,Int.sub_mul,Int.mul_add,Int.add_mul,
    Int.mul_assoc,Int.mul_comm,Int.mul_left_comm]
  simp only [← Int.mul_assoc]
  omega

private theorem positive (x : Int) : 0 ≤ square x := by
  simpa only [square,Int.pow_succ,Int.pow_zero,Int.one_mul] using Int.sq_nonneg x

def Interval (l k h : Int) :=
  0 ≤ 2*l*l-4*k*k+l*h ∧ 0 ≤ 2*l*l-4*k*k-l*h

theorem floor (l k h : Int) (hl : 0 < l) (hk : Interval l k h) (z : Command) :
    0 ≤ cost l k h z := by
  apply Int.le_of_mul_le_mul_left _ (show 0 < 4*l by omega)
  rw [Int.mul_zero,cost,complete]
  exact Int.add_nonneg (Int.mul_nonneg (by decide) (Int.add_nonneg (positive _) (positive _)))
    (Int.add_nonneg (Int.mul_nonneg hk.1 (positive _)) (Int.mul_nonneg hk.2 (positive _)))

private theorem append (w u : List Command) : pos (w ++ u) = plus (pos w) (pos u) := by
  induction w with
  | nil => simp [pos,plus,Plane.add]
  | cons a w ih => simp only [List.cons_append,pos,ih,plus,Plane.add,Int.add_assoc]

theorem experiment (l k h : Int) (hl : 0 < l) (hk : Interval l k h) :
    Experiment (q l k h) := by
  refine ⟨⟨?_,?_⟩,⟨0,fun w => floor l k h hl hk (pos w)⟩,?_⟩
  · simp [q,cost,pos,energy,square]
  · intro a b w
    simp only [q,cost,effect,energy,square,pos,append,plus,Plane.add,Int.add_zero,
      Int.mul_sub,Int.sub_mul,Int.mul_add,Int.add_mul,Int.mul_comm,Int.mul_assoc,Int.mul_left_comm]
    omega
  intro x
  let v : Command := ((-x.1.1,-x.1.2),(-x.2.1,-x.2.2))
  have e (w) : pos (x :: v :: w) = pos w := by
    simp only [v,pos,plus,Plane.add,← Int.add_assoc,Int.add_right_neg,Int.zero_add]
  refine ⟨[v],?_,fun a => congrArg (fun y => cost l k h (plus a y)) (e []),
    fun a => congrArg (cost l k h) (e [a])⟩
  change cost l k h (pos (x :: v :: [])) = 0
  rw [e];simp [cost,pos,energy,square]

def axis (i : Bool) : Plane.V := if i then (0,1) else (1,0)
def row (l k h : Int) (i : Bool) : Row Command :=
  ⟨q l k h,[(axis i,(0,0))],fun j => [((0,0),axis j)]⟩

theorem calibration (u v h : Int) (hu : 0 < u) (hv : 0 < v) (i : Bool) :
    (row (u+v) (u-v) h i).Match (weights u v hu hv i) := by
  intro j
  rw [Counts.oneLeft,Counts.oneRight,Counts.together]
  cases i <;> cases j <;>
    simp [sq,effect,row,axis,q,cost,pos,energy,square,plus,Plane.add,
      weights,Counts.size,Counts.agree,Int.mul_add,Int.add_mul,Int.mul_sub,Int.sub_mul]
  all_goals
    repeat' apply And.intro
    all_goals omega

theorem overlap (l k h : Int) (i : Bool) : (row l k h i).internal = h := by
  simp [Row.internal,effect,row,axis,q,cost,pos,energy,square,plus,Plane.add]
  omega

private theorem axisBound {A : Type} (r : Row A) {C : Bool → Counts} (l k : Int)
    (hl : 0 < l) (ok : r.Calibrated C (2*l)) (s : Int) (unit : s*s = 1)
    (read : (C false).cross + s*(C true).cross = 4*k) :
    0 ≤ 2*l*l-4*k*k + l*(s*r.internal) := by
  obtain ⟨v,e⟩ := ok.dynamics.signed (r.b true) s
  have right (z : List A) : effect r.q z v = s * effect r.q z (r.b true) := by
    rw [ok.dynamics.symm z v,e,ok.dynamics.symm]
  obtain ⟨w,p⟩ := trial ok.dynamics r.a (r.b false ++ v) (-(2*k)) l
  rw [ok.unitA,ok.dynamics.plus,ok.dynamics.normMul e,ok.unitB,ok.unitB,
      Int.mul_assoc (2*l),unit,Int.mul_one,ok.dynamics.right,right,right,ok.joint,ok.joint,read] at p
  have bound : 0 ≤ sq r.q w := ok.dynamics.positive w
  rw [p] at bound
  apply Int.le_of_mul_le_mul_left _ (show 0 < 2*l by omega)
  rw [Int.mul_zero]
  unfold Row.internal
  generalize effect r.q (r.b false) (r.b true) = z at *
  simp only [Int.mul_sub,Int.mul_add,Int.mul_neg,Int.neg_mul,
    Int.mul_assoc,Int.mul_comm,Int.mul_left_comm] at bound ⊢
  simp only [← Int.mul_assoc] at bound ⊢
  omega

/-- The readings may even use different command types. The measured
mixed response between the right probes has to agree. -/
def Admits (C : Box) (h : Int) :=
  ∃ (A B : Type) (l : Row A) (r : Row B), Experiment l.q ∧ Experiment r.q ∧
    l.Match (C false) ∧ r.Match (C true) ∧ l.internal = h ∧ r.internal = h

theorem intervalIff (u v h : Int) (hu : 0 < u) (hv : 0 < v) :
    Admits (weights u v hu hv) h ↔ Interval (u+v) (u-v) h := by
  constructor
  · rintro ⟨_,_,l,r,p,q',a,b,e,f⟩
    have d := (family u v hu hv).1.1
    have x := axisBound l (u+v) (u-v) (by omega) (l.calibrate p (d.2 false) a)
      1 rfl (by simp [weights,Counts.cross];omega)
    have y := axisBound r (u+v) (u-v) (by omega) (r.calibrate q' (d.2 true) b)
      (-1) rfl (by simp [weights,Counts.cross];omega)
    rw [e,Int.one_mul] at x
    rw [f,Int.neg_one_mul,Int.mul_neg,← Int.sub_eq_add_neg] at y
    exact ⟨x,y⟩
  · intro e
    have w := experiment (u+v) (u-v) h (by omega) e
    exact ⟨Command,Command,row (u+v) (u-v) h false,row (u+v) (u-v) h true,w,w,
      calibration u v h hu hv false,calibration u v h hu hv true,overlap ..,overlap ..⟩

theorem criterion (u v : Int) (hu : 0 < u) (hv : 0 < v) :
    (∃ h, Admits (weights u v hu hv) h) ↔ 2*(u-v)*(u-v) ≤ (u+v)*(u+v) := by
  constructor
  · rintro ⟨h,r⟩
    have e := (intervalIff _ _ _ hu hv).mp r
    unfold Interval at e
    simp only [Int.mul_assoc] at e ⊢
    omega
  · intro e
    refine ⟨0,(intervalIff _ _ _ hu hv).mpr ?_⟩
    unfold Interval
    simp only [Int.mul_assoc,Int.mul_zero] at e ⊢
    constructor <;> omega

open RecordTrial SelectionCost

/-- All cells use the same list. Lower bounds hold for any sublist
whose empirical cell counts fit, even before ordering the exceptions. -/
def Minimum (C : Box) (D b : Int) :=
  (∃ good bad : List Trial, (good.length : Int) = D-b ∧ (bad.length : Int) = b ∧
    (∀ c ∈ good, Composes c) ∧ (∀ c ∈ bad, ¬ Composes c) ∧
    ∀ i j a d, (cells (good ++ bad) i j a d : Int) = count (C i j) a d) ∧
  ∀ l : List Trial, (∀ c ∈ l, Composes c) → Below (table l) C → (l.length : Int) ≤ D-b

theorem tradeoff (u v : Int) (hv : 0 < v) (high : 3*v ≤ u) :
    let C := weights u v (by omega) hv
    let D := 2*(u+v)
    let b := 2*(u-3*v)
    Minimum C D b ∧ score C = 2*(D+b) ∧
      ∀ h, Admits C h ↔ square (D+b) + 2*D*(h.natAbs : Int) ≤ 2*D*D := by
  dsimp only
  have eq : 2*(u+v) - 2*(u-3*v) = 8*v := by omega
  refine ⟨?_,?_,?_⟩
  · unfold Minimum
    rw [eq]
    exact ⟨⟨_,_,attainable u v hv high⟩,necessary u v hv high⟩
  · rw [(family _ _ _ _).2]; omega
  · intro h
    rw [intervalIff,show 2*(u+v)+2*(u-3*v) = 4*(u-v) by omega]
    have pos : 0 < u+v := by omega
    generalize u+v = l at pos ⊢
    generalize u-v = k
    unfold Interval square
    have abs : (h.natAbs : Int) = h ∨ (h.natAbs : Int) = -h := by omega
    rcases abs with e|e
    · rw [e]
      have sign := Int.mul_nonneg (show 0 ≤ l by omega) (show 0 ≤ h by omega)
      simp only [Int.mul_comm,Int.mul_left_comm] at sign ⊢
      simp only [← Int.mul_assoc]
      constructor
      · rintro ⟨_,_⟩; omega
      · intro _; constructor <;> omega
    · rw [e]
      have sign := Int.mul_nonneg (show 0 ≤ l by omega) (show 0 ≤ -h by omega)
      rw [Int.mul_neg] at sign
      rw [Int.mul_neg]
      simp only [Int.mul_comm,Int.mul_left_comm] at sign ⊢
      simp only [← Int.mul_assoc]
      constructor
      · rintro ⟨_,_⟩; omega
      · intro _; constructor <;> omega

theorem distinct (h : Int) : Admits (weights 5 1 (by decide) (by decide)) h ↔
    -1 ≤ h ∧ h ≤ 1 := by
  rw [intervalIff]
  unfold Interval
  constructor <;> rintro ⟨_,_⟩ <;> constructor <;> omega

/-- The second witness is an executable word using a signed copy.
The first reading is taken on the actual concatenated probes. -/
theorem distances {A : Type} (r : Row A) {C : Bool → Counts} {D : Int}
    (p : r.Calibrated C D) :
    r.overlap = 2*D + 2*r.internal ∧
    ∃ w, sq r.q w = 2*D - 2*r.internal := by
  obtain ⟨w,e⟩ := trial p.dynamics (r.b false) (r.b true) 1 (-1)
  rw [p.unitB,p.unitB] at e
  change sq r.q w = _ + _ + _ * r.internal at e
  exact ⟨by rw [r.overlapLaw p]; omega,w,by omega⟩

/-- The observable restriction quantifies over instruments. Nothing
in this definition requires a particular value for the mixed term. -/
def Reading (C : Box) (z : Int) :=
  ∃ (A B : Type) (l : Row A) (r : Row B), Experiment l.q ∧ Experiment r.q ∧
    l.Match (C false) ∧ r.Match (C true) ∧ l.overlap = z ∧ r.overlap = z

theorem measuredIff {C : Box} {D : Int} (fair : Fair C D) (z : Int) :
    Reading C z ↔ ∃ h, Admits C h ∧ z = 2*D + 2*h := by
  constructor
  · rintro ⟨A,B,l,r,p,w,a,b,e,f⟩
    have x := (distances l (l.calibrate p (fair.2 false) a)).1
    have y := (distances r (r.calibrate w (fair.2 true) b)).1
    exact ⟨l.internal,⟨A,B,l,r,p,w,a,b,rfl,by omega⟩,e.symm.trans x⟩
  · rintro ⟨h,⟨A,B,l,r,p,w,a,b,e,f⟩,rfl⟩
    have x := (distances l (l.calibrate p (fair.2 false) a)).1
    have y := (distances r (r.calibrate w (fair.2 true) b)).1
    exact ⟨A,B,l,r,p,w,a,b,by rw [x,e],by rw [y,f]⟩

theorem readings (z : Int) :
    Reading (weights 5 1 (by decide) (by decide)) z ↔ z = 22 ∨ z = 24 ∨ z = 26 := by
  rw [measuredIff (family 5 1 (by decide) (by decide)).1.1]
  constructor
  · rintro ⟨h,p,e⟩
    have f := (distinct h).mp p
    by_cases low : h = -1
    · exact .inl (by omega)
    by_cases mid : h = 0
    · exact .inr (.inl (by omega))
    exact .inr (.inr (by omega))
  · rintro (rfl|rfl|rfl)
    · exact ⟨-1,(distinct _).mpr (by decide),rfl⟩
    · exact ⟨0,(distinct _).mpr (by decide),rfl⟩
    · exact ⟨1,(distinct _).mpr (by decide),rfl⟩

end UHM.ResponseChoice
