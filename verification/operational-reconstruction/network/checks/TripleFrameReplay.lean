import TripleBase

/-! Executable replay of the two positive rank-two controls from
triple_frame.py --stream. Input contains only balanced integer columns,
in left-major corner order. All comparisons use exact integer arithmetic. -/
set_option autoImplicit false
open UHM.Triples
namespace FrameReplay

abbrev Row := Vector Int 7
abbrev Dir := Vector Int 35
abbrev Frame := Vector Dir 2
abbrev Field49 := Vector Frame 49
abbrev Axis := Vector (Fin 7) 49

def readColumn : IO Dir := do
  let line ← (← IO.getStdin).getLine
  let some xs := (line.trimAscii.toString.splitOn " ").mapM String.toInt? |
    throw (IO.userError "invalid frame integer")
  let z : Dir ← if h : xs.toArray.size = 35 then pure ⟨xs.toArray,h⟩
    else throw (IO.userError "expected 35 entries per column")
  for i in List.finRange 7 do
    unless total (fun t : Fin 35 => if has t i then z[t] else 0) == 0 do
      throw (IO.userError "unbalanced frame column")
  return z

def dot (u v : Dir) : Int := total fun t : Fin 35 => u[t]*v[t]
def absI (x : Int) := (x.natAbs : Int)

/-- Maximum absolute row sum of the two-by-two Gram matrix. -/
def gram (z : Frame) :=
  max (dot z[0] z[0]) (dot z[1] z[1]) + absI (dot z[0] z[1])

/-- Smallest diagonal margin of HᵀZ + ZᵀH. A positive margin
certifies twice the pairing constant, uniformly in the coefficients. -/
def margin (h z : Frame) :=
  2*min (dot h[0] z[0]) (dot h[1] z[1]) - absI (dot h[0] z[1]+dot h[1] z[0])

structure Vertex where
  p : Row
  m : Dir

def vertices (seed : Row) (d : Int) : Vector Vertex 7 :=
  Vector.ofFn fun i =>
    let p : Row := Vector.ofFn fun j => (d-1)*seed[j] + if i == j then 10^11 else 0
    ⟨p, Vector.ofFn (mass fun k => p[k])⟩

structure Ratio where
  z : Int
  m : Int

/-- Extreme z/m values across the entire product, independently at
each triple and column. The replay checks every denominator is positive. -/
def ratios (vs : Vector Vertex 7) (axis : Axis) (zs : Field49) (t : Fin 35) (c : Fin 2) :
    Ratio × Ratio := Id.run do
  let atCorner (k : Fin 49) : Ratio := ⟨zs[k][c][t],vs[axis[k]].m[t]⟩
  let mut lo := atCorner 0
  let mut hi := lo
  for k in List.finRange 49 do
    let x := atCorner k
    if x.z*lo.m < lo.z*x.m then lo := x
    if x.z*hi.m > hi.z*x.m then hi := x
  return (lo,hi)

structure Term where
  t : Fin 35
  left : Int
  right : Int
  den : Int
  shift : Vector (Int × Int) 2

abbrev Rows := Vector (List Term) 21
abbrev Table := Vector (Vector Rows 7) 7

def incident := Vector.ofFn fun e : Fin 21 => (List.finRange 35).filter (hits e)

/-- For masses m,n the numerator over m*n of twice the polarized
coefficient is B + D*r. Here B is integral and r lies in the ratio
interval. Round D*r outward once for each pair of preparation rows. -/
def coefficients (vs : Vector Vertex 7) (axis : Axis) (zs : Field49) : Table :=
  let ranges := Vector.ofFn fun t => Vector.ofFn (ratios vs axis zs t)
  vs.map fun x => vs.map fun y => Vector.ofFn fun e =>
    let (a,b) := pair e
    let u := x.p[a]*x.p[b]
    let v := y.p[a]*y.p[b]
    let mix := x.p[a]*y.p[b]+y.p[a]*x.p[b]
    incident[e].map fun t =>
      let m := x.m[t]
      let n := y.m[t]
      let d := mix*m*n-v*m*m-u*n*n
      let shifts := ranges[t].map fun (lo,hi) =>
        let (l,r) := if d < 0 then (hi,lo) else (lo,hi)
        (d*l.z/l.m,-((-d*r.z)/r.m))
      ⟨t,v*m,u*n,m*n,shifts⟩

/-- Each response row uses its five signed contributions together.
The squared norm is summed over both columns of the same corner pair. -/
def energy (rows : Rows) (x y : Frame) : Int := Id.run do
  let mut result : Int := 0
  for c in List.finRange 2 do
    let a := x[c]
    let b := y[c]
    for row in rows do
      let mut lo : Int := 0
      let mut hi : Int := 0
      for term in row do
        let base := term.left*a[term.t]+term.right*b[term.t]
        let (l,r) := term.shift[c]
        lo := lo + (base+l)/term.den
        hi := hi - ((-base-r)/term.den)
      result := result + (max (-lo) hi)^2
  return result

def replay (p q : Row) (d target factor : Int) : IO Nat := do
  let scale : Int := d*10^11
  let xs := vertices p d
  let ys := vertices q d
  unless d > 1 && target > 0 && factor > 0 do throw (IO.userError "invalid parameters")
  for v in xs.toList ++ ys.toList do
    unless v.p.all (· > 0) && v.p.foldl (·+·) 0 == scale && v.m.all (· > 0) do
      throw (IO.userError "invalid positive vertex")
  let zs : Field49 ← Vector.ofFnM fun _ => Vector.ofFnM fun _ => readColumn
  let h := zs.foldl (fun a b => a.zipWith (fun u v => u.zipWith (·+·) v) b)
    (Vector.replicate 2 (Vector.replicate 35 0))
  let c := zs.foldl (fun k z => min k (margin h z)) (margin h zs[0])
  unless c > 0 do throw (IO.userError "nonpositive frame margin")
  let sides : Vector (Fin 7) 7 := Vector.ofFn id
  let left : Axis := sides.flatMap fun i => Vector.replicate 7 i
  let right : Axis := (Vector.replicate 7 sides).flatten
  let a := coefficients xs left zs
  let b := coefficients ys right zs
  let mut diam : Int := 0
  let mut count := 0
  for i in List.finRange 49 do
    for j in List.finRange 49 do
      if i > j then continue
      let x := zs[i]
      let y := zs[j]
      let cross := dot x[0] y[0] + dot x[1] y[1]
      unless cross > 0 do throw (IO.userError s!"nonpositive Frobenius product at {i},{j}")
      diam := max diam (gram (x.zipWith (fun u v => u.zipWith (·-·) v) y))
      let cost := energy a[left[i]][left[j]] x y + energy b[right[i]][right[j]] x y
      -- Doubled coefficients and the average over two shots give factor 8.
      let lhs : Int := cost*10^12
      let rhs : Int := 8*(target*scale)^2*cross
      unless lhs < rhs do
        throw (IO.userError s!"failed polarized gain bound at {i},{j}")
      count := count+1
  unless 4*factor*gram h*diam < c*c do throw (IO.userError "failed squared variation bound")
  unless count == 1225 do throw (IO.userError "incomplete corner pairs")
  return count

end FrameReplay

def main : IO Unit := do
  let primary ← FrameReplay.replay
    #v[1026555970,2479789908,6038791953,10822018521,11364992600,14556049703,53711801345]
    #v[10736302640,8314154595,6355127990,31336563897,20090024829,9138977754,14028848295]
    1500 500 64
  let secondary ← FrameReplay.replay
    #v[1825347286,3598624524,4028909914,6254039353,10019491141,11755831943,62517755839]
    #v[10039721437,2688068183,7272652647,31679568553,19612970988,14612272404,14094745788]
    800 499 1
  unless (← (← IO.getStdin).getLine).isEmpty do throw (IO.userError "trailing data")
  IO.println s!"Rank, variation and gain verified for {primary+secondary} corner pairs"
