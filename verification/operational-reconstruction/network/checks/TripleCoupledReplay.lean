import TripleFamily

/-! Replay coupled hull certificates. The stream supplies directions,
a reference vector and, for the fan, a split/leaf instruction at each node.
All roots, children, radii, mixed terms and panel covers are reconstructed. -/
set_option autoImplicit false
open UHM.Triples
namespace CoupledReplay

abbrev Row := Vector Int 7
abbrev Dir := Vector Int 35
def sum (p : Row) := p.foldl (·+·) 0
def dot (u v : Dir) := total fun i : Fin 35 => u[i]*v[i]
def absI (x : Int) := (x.natAbs : Int)
def blocks := Array.ofFn fun e : Fin 21 => (List.finRange 35).filter (hits e)
def kernel (z : Dir) : Bool :=
  blocks.all fun bs => bs.foldl (fun s k => s+z[k]) 0 == 0

def primitive (p : Row) : Row :=
  let g := p.foldl (fun d x => Nat.gcd d x.natAbs) 0
  p.map (· / (g : Int))

/-- The end on the side of p is proportional to q[k]p - p[k]q, where
p[k]/q[k] is minimal among positive q[k]. At a vertex the two active
constraints must give exactly the same primitive ray. -/
def endRay (p q : Row) : Option Row := do
  let mut rays := #[]
  for k in List.finRange 7 do
    let r : Row := Vector.ofFn fun j => q[k]*p[j] - p[k]*q[j]
    if r.all (· ≥ 0) && sum r > 0 then rays := rays.push (primitive r)
  let r ← rays[0]?
  guard (rays.all (· == r))
  return r

def masses (r : Row) : Dir := Vector.ofFn fun i => mass (fun j => r[j]) i

/-- Enumerate all six face vertices with admixture 1/125. -/
def face (r : Row) : Option (Array Row) := do
  let mut rows := #[]
  for i in List.finRange 7 do
    if r[i] > 0 then
      let p : Row := Vector.ofFn fun j => 124*r[j] + if i == j then sum r else 0
      rows := rows.push p
  guard (rows.size == 6 && rows.toList.eraseDups.length == 6)
  return rows

/-- Bound the deviation from the secant over one closed interval in
counts. Each endpoint sum is rounded outwards on its own. -/
def peak (p q : Row) (z : Dir) : Int := Id.run do
  let u := masses p
  let v := masses q
  let mut left := 0
  let mut right := 0
  for e in List.finRange 21 do
    let (i,j) := pair e
    let mut lo := 0
    let mut hi := 0
    let mut error := 0
    for k in blocks[e.val]! do
      let x := p[i]*p[j]*z[k]
      let y := q[i]*q[j]*z[k]
      lo := lo+x/u[k]
      hi := hi+y/v[k]
      let numer := (p[i]*q[j]+p[j]*q[i])*z[k]*u[k]*v[k] - x*v[k]^2 - y*u[k]^2
      let denom := u[k]*v[k]*min u[k] v[k]
      error := error + (absI numer + denom - 1)/denom
    let n : Int := (blocks[e.val]!).length
    let pad := (error+3)/4
    left := left + (max (-lo) (lo+n) + pad)^2
    right := right + (max (-hi) (hi+n) + pad)^2
  return max left right

structure Frame where
  p : Dir
  q : Dir
  v : Dir
  w : Dir

def cross (a b x y : Dir) : Dir := Vector.ofFn fun k => a[k]*y[k] + b[k]*x[k]

/-- The two faces have the same cardinality and scale. Radius r/d
is measured in max norm. The threshold is in hundred-millionths. -/
structure Hull where
  p : Row
  q : Row
  r : Int
  d : Int
  threshold : Int
  depth : Nat

def hull (xs ys : Array Row) (scale threshold : Int) (depth : Nat) : Option Hull := do
  guard (xs.size == ys.size && xs.size > 0 && scale > 0 && threshold > 0)
  let centre (vs : Array Row) :=
    vs.foldl (fun a b => a.zipWith (·+·) b) (Vector.replicate 7 0)
  let u := centre xs
  let v := centre ys
  let n : Int := xs.size
  let mut r : Int := 0
  for (vs,m) in [(xs,u),(ys,v)] do
    guard (sum m == n*scale && vs.toList.eraseDups.length == vs.size)
    for p in vs do
      guard (sum p == scale && p.all (· ≥ 0) && (masses p).all (· > 0))
      for j in List.finRange 7 do
        r := max r (absI (n*p[j]-m[j]))
  return ⟨u,v,r,n*scale,threshold,depth⟩

/-- Compare sqrt(A)+sqrt(B) < sqrt(C) by two strict integer inequalities.
Return zero if even one subinterval is unresolved. The endpoint scale
doubles after a split. The radius remains that of the original hull. -/
def cover (g : Hull) (z : Dir) (tangent : Int) : Nat → Row → Row → Nat
  | 0, _, _ => 0
  | fuel+1, p, q =>
    let a := peak p q z * (g.d*10^8)^2
    let b := 15*dot z z * (g.r*sum p*10^8)^2
    let c := tangent * (g.threshold*g.d*sum p)^2
    if a+b < c ∧ 4*a*b < (c-a-b)^2 then 1 else
      let m := p.zipWith (·+·) q
      let l := cover g z tangent fuel (p.map (2*·)) m
      let r := cover g z tangent fuel m (q.map (2*·))
      if l == 0 || r == 0 then 0 else l+r

/-- The two factors of a polarized term can be different vertices. -/
def panel (g : Hull) (h : Dir) (s t : Frame) (endpointsOnly : Bool) : Nat := Id.run do
  if dot h (cross s.p t.p s.w t.w) < 0 || dot h (cross s.q t.q s.v t.v) < 0 then
    return 0
  let x := cross s.p t.p s.v t.v
  let y := cross s.q t.q s.w t.w
  let tangent := total fun i : Fin 35 => h[i]*(2*(x[i]+y[i])-h[i])
  if tangent ≤ 0 then return 0
  let z := x.zipWith (·-·) y
  if endpointsOnly then
    let upper (a : Int) : Int := a.toNat.sqrt + (1 : Int)
    let err := upper (15*g.r^2*dot z z)
    let a := upper (peak g.p g.p z) + err
    let b := upper (peak g.q g.q z) + err
    let lhs : Int := (a*a+b*b)*(10 : Int)^16
    let rhs : Int := 2*tangent*(g.threshold*g.d)^2
    return if lhs < rhs then 1 else 0
  return cover g z tangent (g.depth+1) g.p g.q

def read (n : Nat) : IO (Array Int) := do
  let line ← (← IO.getStdin).getLine
  let some xs := (line.trimAscii.toString.splitOn " ").mapM String.toInt? |
    throw (IO.userError "invalid integer")
  unless xs.length == n do throw (IO.userError "invalid row length")
  return xs.toArray

def replay (xs ys : Array Row) (scale threshold : Int) (depth : Nat)
    (endpointsOnly : Bool := false) : IO Nat := do
  let some g := hull xs ys scale threshold depth | throw (IO.userError "invalid hull")
  let raw ← read 35
  let h : Dir := Vector.ofFn fun i => 2*scale*raw[i.val]!
  unless dot h h > 0 do throw (IO.userError "zero support")
  let mut frames : Array Frame := #[]
  for x in xs do
    for y in ys do
      let ns ← read 70
      let j : Dir := Vector.ofFn fun i => ns[i.val]!
      let k : Dir := Vector.ofFn fun i => ns[35+i.val]!
      unless kernel j && kernel k do throw (IO.userError "invalid pair kernel")
      frames := frames.push ⟨masses x,masses y,j,k⟩
  let mut count := 0
  for hi : i in [:frames.size] do
    for hj : j in [i:frames.size] do
      let n := panel g h frames[i] frames[j] endpointsOnly
      if n == 0 then throw (IO.userError s!"failed mixed test {i},{j}")
      count := count+n
  return count

def check (a : Int) : IO Unit := do
  unless (← read 1) == #[a] do throw (IO.userError "wrong family")
  let q : Row := Vector.ofFn fun i => (i.val : Int)+1
  let p := q.map (fun j => a+3*j^2)
  let some l := endRay p q | throw (IO.userError "missing first ray")
  let some r := endRay q p | throw (IO.userError "missing second ray")
  let some xs := face (l.map (· * sum r)) | throw (IO.userError "invalid first face")
  let some ys := face (r.map (· * sum l)) | throw (IO.userError "invalid second face")
  let n ← replay xs ys (125*sum l*sum r) 49900 0
  unless n == 666 do throw (IO.userError "incomplete polarization")
  IO.println s!"a={a}: {xs.size*ys.size} corners, {n} panels"

abbrev Ray := Row × Row
abbrev Arc := Ray × Ray

def anchor : Row := Vector.ofFn fun i => (i.val : Int)+1

/-- Lexicographic order on normalized coordinates, without division. -/
def le (p q : Row) : Bool := Id.run do
  for i in List.finRange 7 do
    let d := p[i]*sum q - q[i]*sum p
    if d != 0 then return d < 0
  return true

def arcLe (x y : Arc) : Bool :=
  if x.1.1 == y.1.1 then le x.2.1 y.2.1 else le x.1.1 y.1.1

def reverseArc (a : Arc) : Arc :=
  let x := a.1.swap
  let y := a.2.swap
  if le x.1 y.1 then (x,y) else (y,x)

/-- Every side is identified by its dark coordinate. Intersect it with
all fourteen rays, order its points, and keep consecutive intervals.
Require both orientations of every resulting arc. -/
def roots : Option (List Arc) := do
  let mut vertices : List Row := []
  for a in List.finRange 7 do
    let b := (a+1 : Fin 7)
    let p : Row := Vector.ofFn fun i =>
      ((i.val : Int)-a.val)*((i.val : Int)-b.val)
    let r := primitive (if sum p < 0 then p.map (· * (-1)) else p)
    guard (sum r > 0 && r.all (· ≥ 0) && r.toList.count 0 == 2)
    vertices := r :: vertices
  let cuts ← vertices.mapM (endRay anchor)
  let rays := vertices ++ cuts
  guard (rays.eraseDups.length == 14)
  for x in rays do
    let y ← endRay anchor x
    guard (rays.contains y && (← endRay anchor y) == x)
  let mut arcs : List Arc := []
  for i in List.finRange 7 do
    let nodes := (rays.filter fun x => x[i] == 0).mergeSort le
    let ends := vertices.filter fun x => x[i] == 0
    guard (ends.length == 2 && nodes.head? == (ends.mergeSort le).head? &&
      nodes.getLast? == (ends.mergeSort le).getLast?)
    for (x,y) in nodes.zip nodes.tail do
      let l ← endRay anchor x
      let r ← endRay anchor y
      guard ((List.finRange 7).any fun j => l[j] == 0 && r[j] == 0)
      arcs := ((x,l),(y,r)) :: arcs
  guard (arcs.length == 14 && arcs.eraseDups.length == 14)
  for arc in arcs do
    guard (arcs.contains (reverseArc arc) && arc != reverseArc arc)
  let first := arcs.filter fun arc => arcLe arc (reverseArc arc)
  guard (first.length == 7)
  return first.mergeSort arcLe

/-- The second midpoint is the central projection of the first. Check
that it lies between the opposite endpoints on their common face. -/
def split (arc : Arc) : Option Ray := do
  let ((a,r),(b,s)) := arc
  let mid : Row := primitive (Vector.ofFn fun i => sum b*a[i]+sum a*b[i])
  let other ← endRay anchor mid
  guard ((List.finRange 7).any fun j => r[j] == 0 && s[j] == 0 && other[j] == 0)
  for i in List.finRange 7 do
    let l := r[i]*sum s*sum other
    let t := other[i]*sum r*sum s
    let u := s[i]*sum r*sum other
    guard (min l u ≤ t ∧ t ≤ max l u)
  return (mid,other)

def fan : IO Unit := do
  let some initial := roots | throw (IO.userError "invalid quadratic sectors")
  let mut stack := initial.reverse
  let mut visited := 0
  let mut closed := 0
  let mut panels := 0
  repeat
    let arc :: rest := stack | break
    visited := visited+1
    let tag ← read 1
    if tag == #[0] then
      let some m := split arc | throw (IO.userError "invalid sector split")
      stack := (m,arc.2) :: (arc.1,m) :: rest
    else
      unless tag == #[1] do throw (IO.userError "expected split or leaf")
      let ((a,r),(b,s)) := arc
      let scale := [a,b,r,s].foldl (fun d p => Nat.lcm d (sum p).toNat) 1
      let norm (p : Row) := p.map (· * ((scale : Int) / sum p))
      let n ← replay #[norm a,norm b] #[norm r,norm s] scale 45000 6
      closed := closed+1
      panels := panels+n
      stack := rest
  unless visited+initial.length == 2*closed do throw (IO.userError "unfinished fan")
  IO.println s!"{initial.length} roots, {visited} nodes, {closed} leaves, {panels} panels"

def primary : Row :=
  #v[1026555970,2479789908,6038791953,10822018521,11364992600,14556049703,53711801345]
def companion : Row :=
  #v[10736302640,8314154595,6355127990,31336563897,20090024829,9138977754,14028848295]

def paired (p q : Row) (den goal : Int) : IO Unit := do
  let cell (r : Row) : Array Row := Array.ofFn fun i : Fin 7 =>
    Vector.ofFn fun j => (den-1)*r[j] + if i == j then 10^11 else 0
  let n ← replay (cell p) (cell q) (den*10^11) goal 0 true
  unless n == 1225 do throw (IO.userError "missing paired tests")
  IO.println s!"Endpoint admixture 1/{den}, {n} mixed tests"

end CoupledReplay
open CoupledReplay

def main (args : List String) : IO Unit := do
  match args with
  | [] => for a in [28,34,52,322] do CoupledReplay.check a
  | ["--fan"] => CoupledReplay.fan
  | ["--residual"] =>
    let n ← replay #[primary] #[companion] (10^11) 68133 16
    IO.println s!"Single residual upper bound, {n} panels"
  | ["--paired"] =>
    paired primary companion 2000000 50000
    paired #v[1825347286,3598624524,4028909914,6254039353,10019491141,11755831943,62517755839]
      #v[10039721437,2688068183,7272652647,31679568553,19612970988,14612272404,14094745788]
      50000 49900
  | _ => throw (IO.userError "expected --fan, --residual, --paired or no arguments")
  unless (← (← IO.getStdin).getLine).isEmpty do throw (IO.userError "trailing data")
