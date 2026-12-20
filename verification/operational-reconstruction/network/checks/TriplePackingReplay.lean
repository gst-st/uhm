import Std

/-! Independent finite replay for seven points (4Np(1-p),4Nq(1-q)),
also after scaling each preparation to total mass 25/24, 20/19 or 224/213.
All endpoints are integer bounds on continuous coordinates. Seek points
strictly outside the declared radius. Each successful leaf contradicts either the
separation or a row budget. This is an executable check, not a new axiom. -/
set_option autoImplicit false
namespace PackingReplay

def N : Int := 1200
structure Target where
  -- Keep the separation radius as a rational throughout projection.
  radius : Int
  divisor : Int
  transfer : Bool
  floor : Int
  cap : Int
  scale : Int
  weighted : Bool
  costs : Array Int

structure Span where
  lo : Int
  hi : Int
  deriving Inhabited, BEq

-- Interleave the two coordinates of each point.
abbrev Box := Array Span

def floorRoot (z : Int) : Except String Int := do
  let k : Int := z.toNat.sqrt
  unless k*k ≤ z && z < (k+1)*(k+1) do throw "invalid square root"
  return k

-- Smaller inverse of X=4Np(1-p), rounded down in units of 4Np.
def cost (N x : Int) : Except String Int := do
  unless 0 ≤ x && x ≤ N do throw "outside coordinate range"
  let z := 4*N*(N-x)
  let k ← floorRoot z
  return 2*N-k-(if k*k == z then 0 else 1)

def budget (target : Target) (box : Box) (axis : Nat) : Except String (Option Box) := do
  let N := target.scale
  let cap := target.cap
  let mut out := box
  let mut paid := #[]
  for i in [:7] do
    paid := paid.push target.costs[box[2*i+axis]!.lo.toNat]!
  let total := paid.foldl (· + ·) 0
  if total > cap then return none
  for i in [:7] do
    let m := cap - (total-paid[i]!)
    if m < 2*N then
      -- Below 1/2 the map is increasing. Round m(4N-m)/(4N) up.
      let maxX := (m*(4*N-m)+4*N-1)/(4*N)
      let k := 2*i+axis
      let v := box[k]!
      if maxX < v.lo then return none
      out := out.set! k ⟨v.lo, min v.hi maxX⟩
  return some out

def far (a b : Span) := max (a.hi-b.lo) (b.hi-a.lo)
def near (a b : Span) := max 0 (max (a.lo-b.hi) (b.lo-a.hi))

-- Subtract all five spectator costs and restore the two largest ones.
-- The resulting quartet allowance C is in units of 4N times scaled mass.
-- Smaller inverse branches preserve the old contrast and only increase
-- the contrast at the reduced allowance. Bound the quadratic on [l,u].
def localGap (t : Target) (box : Box) (a b axis : Nat) (gap : Int) : Int := Id.run do
  let mut rest := t.cap
  let mut top := 0
  let mut second := 0
  for k in [:7] do
    if k == a || k == b then continue
    let m := t.costs[box[2*k+axis]!.lo.toNat]!
    rest := rest - m
    second := max second (min m top)
    top := max m top
  let C := min (4*t.scale) (rest + top + second)
  let x := box[2*a+axis]!
  let y := box[2*b+axis]!
  let l := t.costs[(min x.lo y.lo).toNat]!
  if 2*l ≥ C then return 0
  let u := t.costs[(max x.hi y.hi).toNat]! + 1
  -- w is twice the maximizer of z(1-z/C) on the inverse interval.
  let w := min (2*u) C
  let den := 4*C
  let num := w*(2*C-w) - 4*l*(C-l)
  return min gap ((num+den-1)/den)

-- For positive shots write D = (a+b)/2 + i+j and alpha = S/(a+b+S),
-- where S is the largest spectator pair mass. The collision proof permits
-- a common correction w = (c/Dp + f/Dq)x/2 with zero spectator sums.
-- X = alpha_p (a-b), Y = alpha_q (a'-b'), C = alpha_p c, F = alpha_q f.
-- For each edge the bound then uses the two errors
--   X - C - F R,   Y - F - C/R,     R = alpha_p Dp/(alpha_q Dq).
-- This replay verifies the scalar inequalities on each closed box.
structure AxisData where
  weight : Span
  contrast : Span

def axisData (t : Target) (box : Box) (i j axis : Nat) : Option AxisData := do
  let x := box[2*i+axis]!
  let y := box[2*j+axis]!
  let mut least := t.cap
  let mut second := t.cap
  let mut top := 0
  let mut next := 0
  let mut rest := t.cap
  for k in [:7] do
    if k == i || k == j then continue
    let z := t.costs[box[2*k+axis]!.lo.toNat]!
    rest := rest-z
    second := min second (max z least)
    least := min least z
    next := max next (min z top)
    top := max top z
  -- The total lies in [cap-1,cap]. Exclude both larger inverse
  -- branches only when even their smallest feasible mass is too high.
  let lo := t.costs[x.lo.toNat]! + t.costs[y.lo.toNat]!
  let ux := t.costs[x.hi.toNat]! + 1
  let uy := t.costs[y.hi.toNat]! + 1
  let hi := if rest ≤ 2*t.scale || 4*t.scale - max ux uy > rest
            then min rest (ux+uy) else rest
  let H := min (4*t.scale) (rest+top+next)
  if hi < lo || H ≤ lo then return ← none
  -- For pair mass s, S ≥ 2(cap-1-s)/5 and D ≥ s/2+least+second.
  -- The quotient below has concave numerator and positive affine
  -- denominator, so testing both endpoints suffices for a lower bound.
  let bound := fun s =>
    (s+2*(least+second))*(t.cap-1-s)/(2*(t.cap-1)+3*s)
  let lowerWeight := min (bound lo) (bound hi)
  -- alpha D ≤ S(1-s/(2(s+S))) ≤ (H-lo)(1-lo/(2H)).
  let upperWeight := H-lo-(H-lo)*lo/(2*H)
  if lowerWeight ≤ 0 || lowerWeight > upperWeight then return ← none
  -- Since s ≤ 4N, the signed local and global contrasts agree in sign.
  let g := localGap t box i j axis (far x y)
  let signed : Span := ⟨-min g (max 0 (y.hi-x.lo)), min g (max 0 (x.hi-y.lo))⟩
  return ⟨⟨lowerWeight,upperWeight⟩,signed⟩

-- Set F=0 and test C=c/d. The squared error is convex in 1/R, so
-- only the two endpoints q.lo/p.hi and q.hi/p.lo need to pass.
-- The candidates are the minima of the two quadratics in C and the
-- point where their nonconstant terms agree. Their optimality is unused.
def shiftOne (t : Target) (x y : Int) (p q : Span) : Bool := Id.run do
  if x ≤ 0 then return false
  let passes := fun (c d : Int) =>
    let rem := (d*t.radius)^2 - ((x*d-c)*t.divisor)^2
    c > 0 && d > 0 && rem ≥ 0 &&
      ((y*d*p.lo-c*q.hi)*t.divisor)^2 ≤ rem*p.lo^2 &&
      ((y*d*p.hi-c*q.lo)*t.divisor)^2 ≤ rem*p.hi^2
  return passes (p.lo*(p.lo*x+q.hi*y)) (p.lo^2+q.hi^2) ||
    (y > 0 && (passes (2*p.lo*p.hi*y) (q.hi*p.hi+p.lo*q.lo) ||
                passes (p.hi*(p.hi*x+q.lo*y)) (p.hi^2+q.lo^2)))

def shiftPair (t : Target) (box : Box) (i j : Nat) : Bool := Id.run do
  let some a := axisData t box i j 0 | return false
  let some b := axisData t box i j 1 | return false
  -- Each of the four corners gets a single witness valid for all R.
  -- Interpolate both C and F with the same weights as X and Y. The sum
  -- of squares is jointly convex in these four variables at fixed R.
  for x in [a.contrast.lo,a.contrast.hi] do
    for y in [b.contrast.lo,b.contrast.hi] do
      if t.divisor^2*(x^2+y^2) ≤ t.radius^2 then continue
      if shiftOne t (max x (-x)) (if x < 0 then -y else y) a.weight b.weight then continue
      if shiftOne t (max y (-y)) (if y < 0 then -x else x) b.weight a.weight then continue
      return false
  return true

def shifted (t : Target) (box : Box) : Bool := Id.run do
  for i in [:7] do
    for j in [i+1:7] do
      let x := far box[2*i]! box[2*j]!
      let y := far box[2*i+1]! box[2*j+1]!
      if t.divisor^2*(x^2+y^2) < 2*t.radius^2 && shiftPair t box i j then return true
  return false

def lower (t : Target) (u : Int) : Int :=
  if t.weighted then min (t.floor-2*u) ((t.floor-u)/2) else t.floor-u

-- Enforce b-a ≥ gap on closed intervals.
def orient (box : Box) (i j : Nat) (gap : Int) : Box :=
  let a := box[i]!
  let b := box[j]!
  let out := box.set! i ⟨a.lo, min a.hi (b.hi-gap)⟩
  out.set! j ⟨max b.lo (a.lo+gap), b.hi⟩

-- A projection on this axis must exceed floor(sqrt(D-perpendicular²)).
def project (D divisor : Int) (box : Box) (i j : Nat) (perpendicular : Int) : Except String Box := do
  let z := D-(perpendicular*divisor)^2
  if z < 0 then return box
  let gap := (← floorRoot z) / divisor
  if box[i]!.hi-box[j]!.lo ≤ gap then return orient box i j gap
  if box[j]!.hi-box[i]!.lo ≤ gap then return orient box j i gap
  return box

def tighten (target : Target) (initial : Box) : Except String (Option (Box × Nat)) := do
  let D := target.radius^2
  let mul := target.divisor^2
  let N := target.scale
  unless initial.size == 14 && initial.all (fun s => 0 ≤ s.lo && s.lo ≤ s.hi && s.hi ≤ N) do
    throw "malformed box"
  let mut box := initial
  -- Every strict contraction decreases the sum of fourteen integer widths.
  for _ in [:(14*N+1).toNat] do
    let old := box
    let mut width : Int := 0
    let mut choice := 0
    for j in [:7] do
      for i in [:j] do
        let a := 2*i
        let b := 2*j
        for k in [0,1] do
          let p := box[a+k]!
          let q := box[b+k]!
          let loP := max p.lo (lower target q.hi)
          let loQ := max q.lo (lower target p.hi)
          if loP > p.hi || loQ > q.hi then return none
          box := box.set! (a+k) ⟨loP,p.hi⟩
          box := box.set! (b+k) ⟨loQ,q.hi⟩
        let mut x := far box[a]! box[b]!
        let mut y := far box[a+1]! box[b+1]!
        if target.weighted && mul*(x^2+y^2) < 2*D then
          x := localGap target box i j 0 x
          y := localGap target box i j 1 y
        if mul*(x^2+y^2) ≤ D then return none
        if mul*((near box[a]! box[b]!)^2 + (near box[a+1]! box[b+1]!)^2) > D then continue
        box ← project D target.divisor box (a+1) (b+1) x
        box ← project D target.divisor box a b y
        for k in [a,b,a+1,b+1] do
          let w := box[k]!.hi-box[k]!.lo
          if w < 0 then return none
          if w > width then
            width := w
            choice := k
    for axis in [:2] do
      let some next ← budget target box axis | return none
      box := next
    if box == old then
      if target.transfer && shifted target box then return none
      if width ≤ 1 then throw "unresolved terminal box"
      return some (box, choice)
  throw "contraction did not stabilize"

def cover (target : Target) (fuel : Nat) (initial : Box) : Except String Nat := do
  let some (box,k) ← tighten target initial | return 1
  match fuel with
  | 0 => throw "unresolved branch"
  | n+1 =>
    let s := box[k]!
    let mid := (s.lo+s.hi)/2
    unless s.lo < mid && mid < s.hi do throw "degenerate split"
    let left ← cover target n (box.set! k ⟨s.lo,mid⟩)
    let right ← cover target n (box.set! k ⟨mid,s.hi⟩)
    return 1+left+right

def verify (target : Target) : Except String (Nat × Nat) := do
  let N := target.scale
  let side := N/3
  unless target.divisor == 1 && !target.transfer && N > 0 && 3*side == N && 2*side^2 ≤ target.radius^2 &&
         target.radius > 0 && target.cap ≥ 4*N do
    throw "invalid single occupancy bound"
  let mut costs := #[]
  for i in [:(N+1).toNat] do costs := costs.push (← cost N i)
  let target := {target with costs}
  -- Any seven distinct occupied cells are specified by the two missing ones.
  let mut roots := 0
  let mut nodes := 0
  for j in [:9] do
    for i in [:j] do
      let mut box : Box := #[]
      for k in [:9] do
        if k == i || k == j then continue
        for pos in [k%3,k/3] do
          box := box.push ⟨pos*side,(pos+1)*side⟩
      roots := roots+1
      nodes := nodes + (← cover target 140 box)
  unless roots == 36 do throw "incomplete occupancy enumeration"
  return (roots,nodes)

-- Number the entries column by column and check every nested pair of
-- intervals. Row values use h_i/(h_i+h_j), before doubling for the cuts.
def ratio (mask i j : Nat) : Rat :=
  let a := min i j
  let b := max i j
  let u : Rat := if mask.testBit (b*(b-1)/2+a) then 1/2 else 0
  if i < j then u else 1-u

def ordered (mask : Nat) : Bool := Id.run do
  for i in [:5] do
    for j in [i+1:5] do
      for k in [i:j] do
        for l in [k+1:j+1] do
          if ratio mask i j > ratio mask k l then return false
  return true

def prefixCost (mask k : Nat) : Rat := Id.run do
  let mut trace : Rat := 0
  for i in [:k] do
    let mut s : Rat := 0
    let mut t : Rat := 0
    for j in [:5] do
      if i == j then continue
      let a := ratio mask i j
      s := s+a
      t := t+a^2
    trace := trace+(t-s^2/10)/2
  return trace/(2*((k:Rat)-1))

def nestedRank : Except String Rat := do
  let mut peak : Rat := 0
  let mut count := 0
  for mask in [:2^10] do
    if !ordered mask then continue
    count := count+1
    peak := max peak ((2*prefixCost mask 2 + 3*prefixCost mask 3)/5)
  unless count == 42 && peak == 9/32 do throw "wrong nested trace maximum"
  -- Coefficient of sigma^2 from the xy row. Since sigma <= 1/4,
  -- its cost is absorbed by 2 sigma times the peak bright contribution.
  let weight : Rat := (2*(5/2 : Rat) + 3*(5/4 : Rat))/5
  unless weight/4 ≤ 2*peak do throw "unabsorbed residual"
  return peak

def scaledTarget (rank : Rat) : Except String Target := do
  let g : Rat := 9/625
  let m : Rat := 2/75
  let h := 1-3*m/2
  let target : Target := ⟨576,1,false,129,5000,N,false,#[]⟩
  unless rank*m^2 < g^2 && h == 24/25 && m/h == 1/36 &&
         (target.cap:Rat)*h == 4*N &&
         (target.radius:Rat)*h == 32*N*g &&
         (target.floor:Rat) ≤ 4*N*(m/h)*(1-m/h) do
    throw "incorrect four-site budget, distance or coordinate floor"
  return target

def localTarget (rank : Rat) : Except String Target := do
  let t : Target := ⟨2688,1,false,1168,24000,5700,true,#[]⟩
  let g : Rat := 7/500
  let h : Rat := 19/20
  let r := (1-h)/h
  let n : Rat := t.scale
  -- Maximum of the projected dark row at corners of the five-cube.
  let mut peak : Rat := 0
  for mask in [:32] do
    let mut k : Rat := 0
    for j in [:5] do
      if mask.testBit j then k := k+1
    peak := max peak ((9*k-k*k)/10)
  let cross := (7/20 : Rat)*peak*(2/3)^2/4
  -- y=x+d. Compare coefficients with g²(x+2y)²/(1-h)².
  let c := (g/(1-h))^2
  unless peak == 2 && 2*rank+cross ≤ 9*c && 2*rank+cross ≤ 12*c && rank ≤ 4*c &&
         0 < r && r/2 ≤ 1-r && 2*r*(1-r) ≥ r*(1-r/2) &&
         (t.floor:Rat) ≤ 4*n*r*(1-r/2) &&
         (t.cap:Rat)*h == 4*n && (t.radius:Rat)*h == 32*n*g do
    throw "invalid weighted contrast parameters"
  return t

def verifyTransfer (rank : Rat) : Except String (Nat × Nat) := do
  let t : Target := ⟨39424,71,true,241,5048,N,true,#[]⟩
  let g : Rat := 11/800
  let h : Rat := 213/224
  let r := (1-h)/h
  let n : Rat := t.scale
  -- Reuse the projection proof by checking the homogeneous ratio g/(1-h).
  let base ← localTarget rank
  unless base.weighted && g/(1-h) == (7/500:Rat)/(1-19/20) &&
         0 < r && r/2 ≤ 1-r && 2*r*(1-r) ≥ r*(1-r/2) &&
         (t.floor:Rat) ≤ 4*n*r*(1-r/2) &&
         ((t.cap:Rat)-1)*h ≤ 4*n && 4*n ≤ (t.cap:Rat)*h &&
         t.divisor > 0 && t.radius > 0 &&
         (t.radius:Rat)*h == 32*n*g*t.divisor do
    throw "invalid transfer parameters"
  let dx := t.scale/3
  let dy := t.scale/4
  unless 3*dx == t.scale && 4*dy == t.scale &&
         t.divisor^2*(dx^2+dy^2) ≤ t.radius^2 do
    throw "invalid rectangular occupancy"
  let mut costs := #[]
  for i in [:(t.scale+1).toNat] do costs := costs.push (← cost t.scale i)
  let t := {t with costs}
  -- Both orientations are retained. Enumerate each seven-subset of
  -- twelve closed rectangles, including those touching the outer walls.
  let mut roots := 0
  let mut nodes := 0
  for mask in [:2^12] do
    let mut box : Box := #[]
    for k in [:12] do
      if !mask.testBit k then continue
      let x := (k/4)*dx
      let y := (k%4)*dy
      box := (box.push ⟨x,x+dx⟩).push ⟨y,y+dy⟩
    if box.size != 14 then continue
    roots := roots+1
    nodes := nodes + (← cover t 140 box)
  unless roots == 792 do throw "incomplete rectangular occupancy enumeration"
  return (roots,nodes)

end PackingReplay

def main : IO Unit := do
  let n := PackingReplay.N
  let basic : PackingReplay.Target := ⟨n/2,1,false,0,4*n,n,false,#[]⟩
  let ranked : PackingReplay.Target := ⟨12*n/25,1,false,n/12,4*n,n,false,#[]⟩
  let rank ← IO.ofExcept PackingReplay.nestedRank
  let scaled ← IO.ofExcept (PackingReplay.scaledTarget rank)
  let weighted ← IO.ofExcept (PackingReplay.localTarget rank)
  unless 2*basic.radius == n && 25*ranked.radius == 12*n && 12*ranked.floor == n &&
         (569/1280:Rat)*(11/500:Rat)^2 < (3/200:Rat)^2 && (4*11*489/500^2:Rat) > 1/12 do
    throw (IO.userError "invalid threshold or floor")
  IO.println s!"42 ordered cuts, joint rank cost {rank}."
  for target in [basic,ranked,scaled,weighted] do
    let (roots,nodes) ← IO.ofExcept (PackingReplay.verify target)
    IO.println s!"Radius {target.radius}, floor {target.floor}, mass {target.cap}: {roots} occupancies in {nodes} closed boxes."
  let (roots,nodes) ← IO.ofExcept (PackingReplay.verifyTransfer rank)
  IO.println s!"Transfer at gain 11/800, radius 39424/71: {roots} occupancies in {nodes} closed boxes."
