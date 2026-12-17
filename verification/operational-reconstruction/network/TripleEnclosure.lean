import TripleBase
import TripleWitness

/-! Integer-only evaluator for the two-shot Schur certificate. The input
is a point and arbitrary changes of basis, never computed signs or
derivatives. Proposals failing a positivity test are rejected. -/
set_option autoImplicit false
namespace UHM.Triples.Enclosure

def unit : Int := 2^208
def radius : Int := 2^100
def extent : Int := 2^175

structure B where
  m : Int
  r : Int
  deriving Repr, DecidableEq

def absI (x : Int) := (x.natAbs : Int)
instance : Zero B := ⟨⟨0,0⟩⟩
instance : One B := ⟨⟨unit,0⟩⟩
instance : Add B := ⟨fun a b => ⟨a.m+b.m,a.r+b.r⟩⟩
instance : Neg B := ⟨fun a => ⟨-a.m,a.r⟩⟩
instance : Sub B := ⟨fun a b => a + -b⟩
instance : Mul B := ⟨fun a b =>
  ⟨a.m*b.m / unit, (absI a.m * b.r + a.r*(absI b.m+b.r)) / unit + 2⟩⟩

def B.times (a : B) (k : Int) : B := ⟨a.m*k,a.r*absI k⟩
def B.mag (a : B) := absI a.m + a.r
def B.inv (a : B) : B :=
  let lo := unit*unit / (a.m+a.r)
  let hi := -((-unit*unit) / (a.m-a.r))
  let mid := (hi+lo)/2
  ⟨mid,hi-mid⟩

abbrev Mat (m n : Nat) := Vector (Vector B n) m
abbrev make {m n : Nat} (f : Fin m → Fin n → B) : Mat m n :=
  Vector.ofFn fun i => Vector.ofFn (f i)

variable {m n k : Nat}

def read (a : Array Nat) (i j : Nat) : Int :=
  Int.ofNat ((a[i]! >>> (256*j)) % 2^256) - 2^255

def input (a : Array Nat) (m n : Nat) : Mat m n :=
  make fun i j => ⟨read a i j, 0⟩

def all (n : Nat) (p : Fin n → Bool) := (List.finRange n).all p

def summ (n : Nat) (f : Fin n → B) : B := Fin.foldl n (fun x i => x+f i) 0

def plus (a b : Mat m n) : Mat m n := make fun i j => a[i][j]+b[i][j]
def minus (a b : Mat m n) : Mat m n := make fun i j => a[i][j]-b[i][j]
def times (a : Mat m n) (c : Int) : Mat m n := make fun i j => a[i][j].times c
def mul (a : Mat m k) (b : Mat k n) : Mat m n :=
  make fun i j => summ k (fun t => a[i][t]*b[t][j])
def tr (a : Mat m n) : Mat n m := make fun i j => a[j][i]
def eye (n : Nat) : Mat n n := make fun i j => if i = j then 1 else 0
def prod (a b : Mat m n) : B := summ m fun i => summ n fun j => a[i][j]*b[i][j]
def norm (a : Mat m n) : Int :=
  a.foldl (fun s row => max s (row.foldl (fun t b => t+b.mag) 0)) 0

def margins (a : Mat n n) : Vector Int n :=
  Vector.ofFn fun i => 2*a[i][i].m - a[i].foldl (fun t b => t+b.mag) 0
def pd (a : Mat n n) : Bool := (margins a).all (0 < ·)

def inverse (a r : Mat n n) : Mat n n × Bool :=
  let residual := minus (eye n) (mul r a)
  let e := norm residual
  let err := e*e*norm r/(unit*(unit-e)) + 1
  let v := plus r (mul residual r)
  (make (fun i j => v[i][j] + ⟨0,err⟩), decide (e < unit))

def lift2 (i : Fin 26) : Fin 28 := ⟨i.val+2, by omega⟩
def trim (a : Mat 28 n) : Mat 26 n := make fun i j => a[lift2 i][j]

def primal (y : Vector B 15) (later : Bool) : Vector B 7 :=
  let p : Vector B 6 := Vector.ofFn fun i : Fin 6 =>
    if later then y[i.val+6] else y[i.val]
  Vector.ofFn fun i => if h : i.val < 6 then p[i.val] else 1 - p.foldl (·+·) 0

def delta (k : Fin 6) (i : Fin 7) : B :=
  if i.val = 6 then -1 else if i.val = k.val then 1 else 0

structure Term where
  site : Fin 35
  val : B
  d : Vector B 6
  dd : Mat 6 6

def terms (p : Vector B 7) (e : Fin 21) : List Term :=
  let i := (pair e).1
  let j := (pair e).2
  let a := p[i]
  let b := p[j]
  ((List.finRange 35).filter (hits e)).map fun t =>
    let inv := (mass (fun k => p[k]) t).inv
    let f := a*b*inv
    let s := Vector.ofFn fun k : Fin 6 => mass (delta k) t
    let df := Vector.ofFn fun k : Fin 6 =>
      (delta k i*b + delta k j*a - f*s[k])*inv
    let part := fun (k l : Fin 6) => delta k i * delta l j - df[k]*s[l]
    ⟨t, f, df, make fun k l => (part k l + part l k)*inv⟩

abbrev Table := Vector (List Term) 21
def act (table : Table) (f : Term → B) (w : Mat 35 n) : Mat 21 n :=
  make fun i j => table[i].foldl (fun a t => a + f t*w[t.site][j]) 0

structure Shot where
  table : Table
  v : Mat 21 28
  d : Vector (Mat 21 28) 6

def shot (p : Vector B 7) (w : Mat 35 28) : Shot :=
  let a := Vector.ofFn (terms p)
  ⟨a, act a Term.val w, Vector.ofFn fun i => act a (fun t => t.d[i]) w⟩

def gram (w : Mat 35 28) (p q : Shot) (level : B) : Mat 28 28 :=
  let g := plus (mul (tr p.v) p.v) (mul (tr q.v) q.v)
  let u := mul (tr w) w
  make fun i j => g[i][j].times 500000 - level*u[i][j]

def basis (g : Mat 28 28) : Mat 28 2 × Mat 26 26 × Bool :=
  let h : Mat 26 26 := make fun i j => g[lift2 i][lift2 j]
  let (r,ok) := inverse h (input Witness.blockInverse 26 26)
  let lower := mul r (make fun i (j : Fin 2) => g[lift2 i][j.val])
  (make (fun i j => if h : i.val < 2 then
      if i.val = j.val then 1 else 0
    else -lower[i.val-2][j]), r, ok && pd h)

structure Variation where
  first : Vector (Mat 28 2) 6
  second : Mat 6 6

def vary (p : Shot) (t : Mat 28 2) (z : Mat 35 2) (dual : Mat 2 2) : Variation :=
  let vt := mul p.v t
  let dt := p.d.map fun a => mul a t
  let yy := mul vt dual
  let first := Vector.ofFn fun i : Fin 6 =>
    times (plus (mul (tr p.d[i]) vt) (mul (tr p.v) dt[i])) 500000
  let second : Mat 6 6 := make fun i j =>
    let dd := act p.table (fun t => t.dd[i][j]) z
    (prod dd yy + prod (mul dt[i] dual) dt[j]).times 1000000
  ⟨first,second⟩

structure Result where
  residual : Mat 15 1
  jac : Mat 15 15
  hessian : Mat 12 12
  ok : Bool

def system (w : Mat 35 28) (y : Vector B 15) (penalty : Int) : Result :=
  let row1 := primal y false
  let row2 := primal y true
  let p := shot row1 w
  let q := shot row2 w
  let g := gram w p q y[12]
  let (t,inv,ok) := basis g
  let s := mul (tr t) (mul g t)
  let d : Mat 2 2 := #[#[y[13],y[14]].toVector,#[y[14],(1 : B)-y[13]].toVector].toVector
  let dual := minus d (times s penalty)
  let z := mul w t
  let a := vary p t z dual
  let b := vary q t z dual
  let level := times (mul (mul (tr w) w) t) (-1)
  let gt := Vector.ofFn fun i : Fin 13 =>
    if _h : i.val < 6 then a.first[i.val]
    else if _h : i.val < 12 then b.first[i.val-6] else level
  let ds := gt.map fun x => mul (tr t) x
  let u := gt.map trim
  let vi := u.map fun x => mul inv x
  let uy := u.map fun x => mul x dual
  let h : Mat 12 13 := make fun i j =>
    let v := if _h : i.val < 6 ∧ j.val < 6 then a.second[i.val][j.val]
      else if _h : i.val ≥ 6 ∧ j.val ≥ 6 ∧ j.val < 12 then b.second[i.val-6][j.val-6] else 0
    v - (prod uy[i.val] vi[j]).times 2
  let hessian : Mat 12 12 := make fun i j =>
    let x := ds[i.val]
    let y := ds[j.val]
    let c := x[0][0]*y[0][0] + (x[0][1]*y[0][1]).times 2 + x[1][1]*y[1][1]
    h[i][j.val] - c.times penalty
  let read3 := fun (u : Mat 2 2) (i : Nat) =>
    if i = 0 then u[0][0] else if i = 1 then u[0][1] else u[1][1]
  let residual : Mat 15 1 := make fun i _ =>
    if _h : i.val < 3 then read3 s i else prod ds[i.val-3] dual
  let jac : Mat 15 15 := make fun i j =>
    if _h : i.val < 3 then
      if _k : j.val < 13 then read3 ds[j.val] i else 0
    else if _k : j.val < 13 then h[i.val-3][j.val]
    else
      let v := ds[i.val-3]
      if j.val = 13 then v[0][0]-v[1][1] else v[0][1].times 2
  let valid := fun (x : Vector B 7) => x.all (fun v => 0 ≤ v.r && v.r < v.m)
  ⟨residual, jac, hessian, ok && pd d && pd dual && valid row1 && valid row2⟩

def nodeCheck (w : Mat 35 28) : Bool :=
  all 7 fun i => all 28 fun j =>
    (summ 35 (fun b => if has b i then w[b][j] else 0)) == 0

structure Summary where
  frameOK : Bool
  systemsOK : Bool
  curvature : Vector Int 12
  centreError : Vector Int 15
  defect : Vector Int 15
  reverse : Vector Int 15
  level : Int
  deriving Repr

def rowSizes (a : Mat m n) := a.map fun row => row.foldl (fun x v => x+v.mag) (0 : Int)

structure Matrices where
  frameOK : Bool
  systemsOK : Bool
  curvature : Mat 12 12
  residual : Mat 15 1
  preconditioner : Mat 15 15
  jac : Mat 15 15
  level : Int

def Matrices.summary (m : Matrices) : Summary :=
  ⟨m.frameOK, m.systemsOK, margins m.curvature,
   rowSizes (mul m.preconditioner m.residual),
   rowSizes (minus (eye 15) (mul m.preconditioner m.jac)),
   rowSizes (minus (eye 15) (mul m.jac m.preconditioner)), m.level⟩

def compute (w : Mat 35 28) (point : Vector B 15) (r : Mat 15 15) (u : Mat 12 12) : Matrices :=
  let box := fun (size : Int) => Vector.ofFn fun i : Fin 15 =>
    point[i] + ⟨0, if i.val < 12 then size + radius else radius⟩
  let base := system w point 0
  let root := system w (box 0) 0
  let region := system w (box extent) 4
  let curvature := times (mul (mul u region.hessian) (tr u)) (-1)
  ⟨nodeCheck w && pd (mul (tr w) w), base.ok && root.ok && region.ok,
   curvature, base.residual, r, root.jac, point[12].m⟩

def supplied (_ : Unit) : Matrices :=
  compute (input Witness.frame 35 28) (input Witness.centre 1 15)[0]
    (input Witness.preconditioner 15 15) (input Witness.transform 12 12)

def actual (u : Unit) : Summary := (supplied u).summary

/-- Squared-gain level converted with integer products. -/
def Summary.pass (s : Summary) : Bool :=
  s.frameOK && s.systemsOK && s.curvature.all (0 < ·) &&
  s.centreError.all (fun n => 0 ≤ n && 2*n < radius) &&
  s.defect.all (fun n => 0 ≤ n && 2*n < unit) &&
  s.reverse.all (fun n => 0 ≤ n && 2*n < unit) &&
  (s.level-radius)*10^60 ≥ unit*10^6*499436892314931930841971805^2 &&
  (s.level+radius)*10^60 ≤ unit*10^6*499436892314931930841971806^2

theorem pass_conditions {s : Summary} (h : s.pass = true) :
    s.frameOK = true ∧ s.systemsOK = true ∧ s.curvature.all (0 < ·) = true := by
  simp only [Summary.pass, Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1.1.1.1,h.1.1.1.1.1.1.2,h.1.1.1.1.1.2⟩

end UHM.Triples.Enclosure
