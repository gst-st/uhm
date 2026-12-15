import Std
set_option autoImplicit false

/-! Independent local units on partially overlapping observations.
A probe names the same comparison wherever it occurs, for example
an ordered pair of distinct sites. All readings are positive counts.
No probe has to occur in every chart. -/
namespace OperationalNetwork.ObserverCalibration

structure Count where
  val : Nat
  pos : 0 < val
  deriving DecidableEq

instance {n : Nat} : OfNat Count (n+1) := ⟨⟨n+1, Nat.succ_pos n⟩⟩
instance : Mul Count := ⟨fun a b => ⟨a.val * b.val, Nat.mul_pos a.pos b.pos⟩⟩

theorem Count.ext {a b : Count} (eq : a.val = b.val) : a = b := by
  cases a; cases b; congr

instance : Std.Commutative (α := Count) (· * ·) :=
  ⟨fun a b => Count.ext (Nat.mul_comm a.val b.val)⟩
instance : Std.Associative (α := Count) (· * ·) :=
  ⟨fun a b c => Count.ext (Nat.mul_assoc a.val b.val c.val)⟩

@[simp] theorem Count.mul_one (a : Count) : a * 1 = a := Count.ext (Nat.mul_one a.val)
@[simp] theorem Count.one_mul (a : Count) : 1 * a = a := Count.ext (Nat.one_mul a.val)

theorem Count.cancel {a b c : Count} (eq : a * c = b * c) : a = b :=
  Count.ext (Nat.eq_of_mul_eq_mul_right c.pos (congrArg Count.val eq))

/-! Positive rational units with equality by cross multiplication. -/

def fractions : Setoid (Count × Count) where
  r p q := p.1 * q.2 = q.1 * p.2
  iseqv := by
    refine ⟨fun _ => rfl, fun h => h.symm, ?_⟩
    rintro ⟨a,b⟩ ⟨c,d⟩ ⟨e,f⟩ (h : a*d = c*b) (k : c*f = e*d)
    change a*f = e*b
    apply Count.cancel (c := d)
    calc
      _ = a*d*f := by ac_rfl
      _ = c*f*b := by rw [h]; ac_rfl
      _ = _ := by rw [k]; ac_rfl

def Scale := Quotient fractions
def ratio (a b : Count) : Scale := Quotient.mk fractions (a,b)
def ticks (a : Count) := ratio a 1

theorem ratioEq {a b c d : Count} : ratio a b = ratio c d ↔ a*d = c*b :=
  ⟨fun h => Quotient.exact h, fun h => Quotient.sound h⟩

theorem ticksInj {a b : Count} (eq : ticks a = ticks b) : a = b := by
  simpa using ratioEq.mp eq

instance : Mul Scale where
  mul := Quotient.lift₂ (fun p q => ratio (p.1*q.1) (p.2*q.2)) (by
    rintro ⟨a,b⟩ ⟨c,d⟩ ⟨e,f⟩ ⟨g,h⟩ (p : a*f = e*b) (q : c*h = g*d)
    apply ratioEq.mpr
    change a*c*(f*h) = e*g*(b*d)
    calc
      _ = (a*f)*(c*h) := by ac_rfl
      _ = _ := by rw [p,q]; ac_rfl)

theorem ratioMul (a b c d : Count) :
    ratio a b * ratio c d = ratio (a*c) (b*d) := rfl

theorem ticksMul (a b : Count) : ticks (a*b) = ticks a * ticks b := by
  rw [ticks, ticks, ticks, ratioMul, Count.one_mul]

theorem ratioTicks (a b : Count) : ratio a b * ticks b = ticks a := by
  rw [ticks, ticks, ratioMul, Count.mul_one, ratioEq, Count.mul_one]

theorem Scale.assoc (x y z : Scale) : x*y*z = x*(y*z) := by
  refine Quotient.inductionOn₃ x y z ?_
  rintro ⟨a,b⟩ ⟨c,d⟩ ⟨e,f⟩
  change ratio (a*c*e) (b*d*f) = ratio (a*(c*e)) (b*(d*f))
  rw [ratioEq]; ac_rfl

theorem Scale.comm (x y : Scale) : x*y = y*x := by
  refine Quotient.inductionOn₂ x y ?_
  rintro ⟨a,b⟩ ⟨c,d⟩
  change ratio (a*c) (b*d) = ratio (c*a) (d*b)
  rw [ratioEq]; ac_rfl

instance : Std.Commutative (α := Scale) (· * ·) := ⟨Scale.comm⟩
instance : Std.Associative (α := Scale) (· * ·) := ⟨Scale.assoc⟩

theorem Scale.cancel (x : Scale) {y z : Scale} (eq : x*y = x*z) : y = z := by
  revert eq
  refine Quotient.inductionOn₃ x y z ?_
  rintro ⟨a,b⟩ ⟨c,d⟩ ⟨e,f⟩ (h : ratio (a*c) (b*d) = ratio (a*e) (b*f))
  change ratio c d = ratio e f
  apply ratioEq.mpr
  apply Count.cancel (c := a*b)
  calc
    _ = a*c*(b*f) := by ac_rfl
    _ = _ := by rw [ratioEq.mp h]; ac_rfl

theorem Scale.factor (x y : Scale) : ∃ k : Scale, y = k*x := by
  refine Quotient.inductionOn₂ x y ?_
  rintro ⟨a,b⟩ ⟨c,d⟩
  refine ⟨ratio (c*b) (d*a), ?_⟩
  change ratio c d = ratio (c*b*a) (d*a*b)
  rw [ratioEq]; ac_rfl

/-- A record can be missing or repeated. If two records disagree even
within a single chart, the one-step loop detects the conflict. -/
abbrev Records (O E : Type) := O → E → Count → Prop

variable {O E : Type}

inductive Route (R : Records O E) : O → O → Count → Count → Prop
  | stay (i) : Route R i i 1 1
  | compare {i j e a b} : R i e a → R j e b → Route R i j a b
  | chain {i j k a b c d} : Route R i j a b → Route R j k c d → Route R i k (a*c) (b*d)

variable {R : Records O E} {i j root : O} {e : E} {a b : Count}

theorem Route.reverse (p : Route R i j a b) : Route R j i b a := by
  induction p with
  | stay => exact .stay _
  | compare x y => exact .compare y x
  | @chain i j k a b c d _ _ f g =>
    rw [show b*d = d*b by ac_rfl, show a*c = c*a by ac_rfl]
    exact .chain g f

structure Access (R : Records O E) (root : O) where
  out : O → Count
  back : O → Count
  route : ∀ i, Route R root i (out i) (back i)

structure Coverage (R : Records O E) where
  owner : E → O
  reading : E → Count
  seen : ∀ e, R (owner e) e (reading e)

def Fits (R : Records O E) (unit : O → Scale) (size : E → Scale) : Prop :=
  ∀ {i e a}, R i e a → unit i * ticks a = size e

def Closed (R : Records O E) (root : O) : Prop :=
  ∀ {a b}, Route R root root a b → a = b

section Integration
variable {unit : O → Scale} {size : E → Scale}

theorem Fits.integrate (h : Fits R unit size) (p : Route R i j a b) :
    unit i * ticks a = unit j * ticks b := by
  induction p with
  | stay => rfl
  | compare x y => exact (h x).trans (h y).symm
  | @chain i j k a b c d _ _ f g =>
    rw [ticksMul, ticksMul, ← Scale.assoc, f]
    calc
      _ = unit j * ticks c * ticks b := by ac_rfl
      _ = _ := by rw [g]; ac_rfl

theorem Fits.closed (h : Fits R unit size) (root : O) : Closed R root :=
  fun p => ticksInj (Scale.cancel _ (h.integrate p))

theorem Fits.propagate (h : Fits R unit size) (p : Route R i j a b) :
    unit j = unit i * ratio a b := by
  apply Scale.cancel (ticks b)
  rw [Scale.comm (ticks b), Scale.comm (ticks b), Scale.assoc (unit i),
    ratioTicks, h.integrate p]

theorem obstruction (p : Route R i i a b) (ne : a ≠ b) :
    ¬ ∃ u d, Fits R u d := by
  rintro ⟨u,d,h⟩
  exact ne (h.closed i p)

end Integration

def Access.unit (A : Access R root) (i : O) := ratio (A.out i) (A.back i)

def Coverage.size (C : Coverage R) (unit : O → Scale) (e : E) :=
  unit (C.owner e) * ticks (C.reading e)

/-- For each observation, go out to its observer, compare it with the
chosen record of the very same probe, then return by the other route. -/
theorem testLoop (A : Access R root) (C : Coverage R) (h : R i e a) :
    Route R root root (A.out i * a * A.back (C.owner e))
      (A.back i * C.reading e * A.out (C.owner e)) :=
  .chain (.chain (A.route i) (.compare h (C.seen e))) (A.route (C.owner e)).reverse

abbrev Matches (A : Access R root) (C : Coverage R) (i : O) (e : E) (a : Count) :=
  A.out i * a * A.back (C.owner e) = A.back i * C.reading e * A.out (C.owner e)

def Checks (A : Access R root) (C : Coverage R) : Prop :=
  ∀ {i e a}, R i e a → Matches A C i e a

theorem construct (A : Access R root) (C : Coverage R) (ok : Checks A C) :
    Fits R A.unit (C.size A.unit) := by
  intro i e a h
  unfold Coverage.size Access.unit ticks
  rw [ratioMul, ratioMul, Count.mul_one, Count.mul_one, ratioEq, ok h]
  ac_rfl

/-- No search over routes or rational units is needed once a route per
observer and one record per covered probe have been supplied. -/
theorem checkCriterion (A : Access R root) (C : Coverage R) :
    (∃ u d, Fits R u d) ↔ Checks A C := by
  constructor
  · rintro ⟨u,d,h⟩ i e a obs
    exact h.closed root (testLoop A C obs)
  · exact fun ok => ⟨_, _, construct A C ok⟩

theorem cycleCriterion (A : Access R root) (C : Coverage R) :
    (∃ u d, Fits R u d) ↔ Closed R root := by
  constructor
  · rintro ⟨u,d,h⟩
    exact h.closed root
  · intro closed
    exact (checkCriterion A C).mpr fun h => closed (testLoop A C h)

theorem pathIndependent (closed : Closed R root) {c d : Count}
    (p : Route R root i a b) (q : Route R root i c d) : ratio a b = ratio c d := by
  rw [ratioEq, closed (p.chain q.reverse)]
  ac_rfl

theorem normalized (A : Access R root) (closed : Closed R root) :
    A.unit root = ticks 1 := pathIndependent closed (A.route root) (.stay root)

/-- Both the observers' units and the values on the whole covered domain
are determined up to a single common positive factor. -/
theorem unique (A : Access R root) (C : Coverage R)
    {u v : O → Scale} {d f : E → Scale} (h : Fits R u d) (k : Fits R v f) :
    ∃ c : Scale, (∀ i, v i = c * u i) ∧ (∀ e, f e = c * d e) ∧
      ∀ c' : Scale, (∀ i, v i = c' * u i) → c' = c := by
  obtain ⟨c, start⟩ := Scale.factor (u root) (v root)
  have units (i : O) : v i = c * u i := by
    rw [k.propagate (A.route i), h.propagate (A.route i), start, Scale.assoc]
  refine ⟨c, units, ?_, ?_⟩
  · intro e
    rw [← k (C.seen e), ← h (C.seen e), units, Scale.assoc]
  · intro c' same
    apply Scale.cancel (u root)
    rw [Scale.comm, ← same root, start, Scale.comm]

theorem Fits.rescale {unit : O → Scale} {size : E → Scale} (h : Fits R unit size) (c : Scale) :
    Fits R (fun i => c * unit i) (fun e => c * size e) := by
  intro i e a obs
  exact (Scale.assoc _ _ _).trans (congrArg (c * ·) (h obs))

/-! Agreement on shared measurements alone need not imply triangle
inequalities across different charts. All three lengths can be written
in one positive unit, and the test is independent of that unit. -/

def AtMostSum (x y z : Scale) : Prop :=
  ∃ (u : Scale) (a b c : Count),
    x = u * ticks a ∧ y = u * ticks b ∧ z = u * ticks c ∧ a.val ≤ b.val + c.val

theorem AtMostSum.rescale {x y z : Scale} (h : AtMostSum x y z) (k : Scale) :
    AtMostSum (k*x) (k*y) (k*z) := by
  obtain ⟨u,a,b,c,rfl,rfl,rfl,le⟩ := h
  exact ⟨k*u,a,b,c,(Scale.assoc _ _ _).symm,(Scale.assoc _ _ _).symm,
    (Scale.assoc _ _ _).symm,le⟩

private theorem cross {u v : Scale} {a b m n : Count}
    (x : u * ticks a = v * ticks m) (y : u * ticks b = v * ticks n) :
    a.val * n.val = b.val * m.val := by
  have eq : a*n = b*m := by
    apply ticksInj
    apply Scale.cancel u
    rw [ticksMul, ticksMul, ← Scale.assoc, x, ← Scale.assoc u, y]
    ac_rfl
  exact congrArg Count.val eq

theorem localTriangle (u : Scale) (a b c : Count) :
    AtMostSum (u * ticks a) (u * ticks b) (u * ticks c) ↔ a.val ≤ b.val + c.val := by
  constructor
  · rintro ⟨v,m,n,p,x,y,z,le⟩
    apply Nat.le_of_mul_le_mul_right _ m.pos
    rw [Nat.add_mul, ← cross x y, ← cross x z, ← Nat.mul_add]
    exact Nat.mul_le_mul_left _ le
  · exact fun le => ⟨u,a,b,c,rfl,rfl,rfl,le⟩

theorem triangleFractions (a b c d e f : Count) :
    AtMostSum (ratio a b) (ratio c d) (ratio e f) ↔
      (a*d*f).val ≤ (c*b*f).val + (e*b*d).val := by
  let u := ratio 1 (b*d*f)
  have x : ratio a b = u * ticks (a*d*f) := by
    unfold u ticks
    rw [ratioMul, Count.one_mul, Count.mul_one, ratioEq]; ac_rfl
  have y : ratio c d = u * ticks (c*b*f) := by
    unfold u ticks
    rw [ratioMul, Count.one_mul, Count.mul_one, ratioEq]; ac_rfl
  have z : ratio e f = u * ticks (e*b*d) := by
    unfold u ticks
    rw [ratioMul, Count.one_mul, Count.mul_one, ratioEq]; ac_rfl
  rw [x,y,z,localTriangle]

def Geometry (R : Records O E) (relay : E → E → E → Prop)
    (u : O → Scale) (d : E → Scale) :=
  Fits R u d ∧ ∀ x y z, relay x y z → AtMostSum (d x) (d y) (d z)

abbrev Bounds (A : Access R root) (C : Coverage R) (x y z : E) :=
  let num e := A.out (C.owner e) * C.reading e
  let den e := A.back (C.owner e)
  (num x * den y * den z).val ≤
    (num y * den x * den z).val + (num z * den x * den y).val

def TriangleChecks (A : Access R root) (C : Coverage R) (relay : E → E → E → Prop) :=
  ∀ x y z, relay x y z → Bounds A C x y z

/-- Agreement and all requested relay inequalities, even for triples
with no single common observer. Each test uses only count products. -/
theorem geometryCriterion (A : Access R root) (C : Coverage R) (relay : E → E → E → Prop) :
    (∃ u d, Geometry R relay u d) ↔ Checks A C ∧ TriangleChecks A C relay := by
  have formula (e : E) : C.size A.unit e =
      ratio (A.out (C.owner e) * C.reading e) (A.back (C.owner e)) := by
    unfold Coverage.size Access.unit ticks
    rw [ratioMul, Count.mul_one]
  constructor
  · rintro ⟨u,d,h,tri⟩
    have ok : Checks A C := (checkCriterion A C).mp ⟨u,d,h⟩
    obtain ⟨k,_,lengths,_⟩ := unique A C h (construct A C ok)
    refine ⟨ok, ?_⟩
    intro x y z rel
    have t := (tri x y z rel).rescale k
    rw [← lengths, ← lengths, ← lengths, formula, formula, formula, triangleFractions] at t
    exact t
  · rintro ⟨ok, tests⟩
    refine ⟨_,_,construct A C ok,?_⟩
    intro x y z rel
    rw [formula, formula, formula, triangleFractions]
    exact tests x y z rel

/-! A finite audit. The checks use only the supplied routes, the chosen
owners, and the data. No equality decision on observers or probe names
is needed. The completeness hypotheses say what the lists enumerate. -/

inductive Verdict where
  | conflict
  | brokenTriangle
  | accepted
  deriving Repr, DecidableEq

section Finite
variable (A : Access R root) (C : Coverage R)
    (rows : List (O × E × Count)) (triples : List (E × E × E))

def rowsOK : Bool :=
  rows.all fun (i,e,a) => decide (Matches A C i e a)

def triplesOK : Bool :=
  triples.all fun (x,y,z) => decide (Bounds A C x y z)

def audit : Verdict :=
  if rowsOK A C rows then
    if triplesOK A C triples then .accepted else .brokenTriangle
  else .conflict

theorem auditCriterion {relay : E → E → E → Prop}
    (data : ∀ i e a, R i e a ↔ (i,e,a) ∈ rows)
    (requests : ∀ x y z, relay x y z ↔ (x,y,z) ∈ triples) :
    (audit A C rows triples = .conflict ↔ ¬ ∃ u d, Fits R u d) ∧
    (audit A C rows triples = .brokenTriangle ↔
      (∃ u d, Fits R u d) ∧ ¬ ∃ u d, Geometry R relay u d) ∧
    (audit A C rows triples = .accepted ↔ ∃ u d, Geometry R relay u d) := by
  have obs : rowsOK A C rows = true ↔ Checks A C := by
    rw [rowsOK, List.all_eq_true]
    constructor
    · intro h i e a r
      exact of_decide_eq_true (h (i,e,a) ((data i e a).mp r))
    · rintro ok ⟨i,e,a⟩ mem
      exact decide_eq_true (ok ((data i e a).mpr mem))
  have tri : triplesOK A C triples = true ↔ TriangleChecks A C relay := by
    rw [triplesOK, List.all_eq_true]
    constructor
    · intro h x y z r
      exact of_decide_eq_true (h (x,y,z) ((requests x y z).mp r))
    · rintro ok ⟨x,y,z⟩ mem
      exact decide_eq_true (ok x y z ((requests x y z).mpr mem))
  rw [checkCriterion A C, geometryCriterion A C, ← obs, ← tri]
  unfold audit
  cases rowsOK A C rows <;> cases triplesOK A C triples <;> decide

end Finite

/-! Three observers. Each pair shares exactly one probe. The readings
on p and q propagate relative units 1, 2, 6 from A to B to C. The
last comparison, on r, can disprove this propagation. -/
namespace Controls

inductive Observer where | A | B | C
inductive Probe where | p | q | r

inductive Ring (l t : Count) : Observer → Probe → Count → Prop
  | ap : Ring l t .A .p 2
  | bp : Ring l t .B .p 1
  | bq : Ring l t .B .q 3
  | cq : Ring l t .C .q 1
  | cr : Ring l t .C .r l
  | ar : Ring l t .A .r t

theorem noCommon (l t : Count) : ¬ ∃ e, ∀ i, ∃ a, Ring l t i e a := by
  rintro ⟨e,h⟩
  cases e with
  | p => obtain ⟨_,bad⟩ := h .C; cases bad
  | q => obtain ⟨_,bad⟩ := h .A; cases bad
  | r => obtain ⟨_,bad⟩ := h .B; cases bad

def access (l t : Count) : Access (Ring l t) .A where
  out
    | .A => 1
    | .B => 2
    | .C => 6
  back _ := 1
  route
    | .A => .stay _
    | .B => .compare .ap .bp
    | .C => (Route.compare (Ring.ap (l := l) (t := t)) .bp).chain (.compare .bq .cq)

def coverage (l t : Count) : Coverage (Ring l t) where
  owner
    | .p => .A
    | .q => .B
    | .r => .C
  reading
    | .p => 2
    | .q => 3
    | .r => l
  seen
    | .p => .ap
    | .q => .bq
    | .r => .cr

theorem ringIff (l t : Count) : (∃ u d, Fits (Ring l t) u d) ↔ t = 6*l := by
  constructor
  · rintro ⟨u,d,h⟩
    have eq := h.closed .A (((access l t).route .C).chain (.compare .cr .ar))
    change 6*l = 1*t at eq
    rw [Count.one_mul] at eq
    exact eq.symm
  · rintro rfl
    apply (checkCriterion (access l _) (coverage l _)).mpr
    intro i e a obs
    cases obs <;> simp [Matches,access,coverage] <;> first | rfl | ac_rfl

inductive Triangle : Probe → Probe → Probe → Prop
  | p : Triangle .p .q .r
  | q : Triangle .q .r .p
  | r : Triangle .r .p .q

/-- Closure fixes the common lengths at 2, 6, 6*l up to scale.
At l=2 and t=12 every comparison fits, but 12 exceeds 2+6. -/
theorem triangleIff (l t : Count) :
    (∃ u d, Geometry (Ring l t) Triangle u d) ↔ t = 6*l ∧ l = 1 := by
  rw [geometryCriterion (access l t) (coverage l t), ← checkCriterion, ringIff]
  apply and_congr Iff.rfl
  constructor
  · intro h
    have le := h .r .p .q .r
    simp [Bounds,access,coverage] at le
    change 6*l.val ≤ 2+6 at le
    apply Count.ext
    change l.val = 1
    have := l.pos
    omega
  · rintro rfl x y z tri
    cases tri <;> simp [Bounds,access,coverage] <;> decide

def run (l t : Count) : Verdict :=
  audit (access l t) (coverage l t)
    [(.A,.p,2), (.B,.p,1), (.B,.q,3), (.C,.q,1), (.C,.r,l), (.A,.r,t)]
    [(.p,.q,.r), (.q,.r,.p), (.r,.p,.q)]

theorem examples : run 1 7 = .conflict ∧ run 2 12 = .brokenTriangle ∧
    run 1 6 = .accepted := by decide

end Controls

#print axioms checkCriterion
#print axioms cycleCriterion
#print axioms unique
#print axioms geometryCriterion
#print axioms auditCriterion
#print axioms Controls.ringIff
#print axioms Controls.triangleIff

end OperationalNetwork.ObserverCalibration
