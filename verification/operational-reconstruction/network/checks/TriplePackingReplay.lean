import Std

/-! Independent finite replay for seven points (4Np(1-p),4Nq(1-q)).
All endpoints are integer bounds on continuous coordinates. Seek points
strictly outside the declared radius. Each successful leaf contradicts either the
separation or a unit row sum. This is an executable check, not a new axiom. -/
set_option autoImplicit false
namespace PackingReplay

def N : Int := 1200
structure Target where
  radius : Int
  floor : Int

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
def cost (x : Int) : Except String Int := do
  unless 0 ≤ x && x ≤ N do throw "outside coordinate range"
  let z := 4*N*(N-x)
  let k ← floorRoot z
  return 2*N-k-(if k*k == z then 0 else 1)

def budget (box : Box) (axis : Nat) : Except String (Option Box) := do
  let mut out := box
  let mut paid := #[]
  for i in [:7] do
    paid := paid.push (← cost box[2*i+axis]!.lo)
  let total := paid.foldl (· + ·) 0
  if total > 4*N then return none
  for i in [:7] do
    let m := 4*N - (total-paid[i]!)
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

-- Enforce b-a ≥ gap on closed intervals.
def orient (box : Box) (i j : Nat) (gap : Int) : Box :=
  let a := box[i]!
  let b := box[j]!
  let out := box.set! i ⟨a.lo, min a.hi (b.hi-gap)⟩
  out.set! j ⟨max b.lo (a.lo+gap), b.hi⟩

-- A projection on this axis must exceed floor(sqrt(D-perpendicular²)).
def project (D : Int) (box : Box) (i j : Nat) (perpendicular : Int) : Except String Box := do
  let z := D-perpendicular^2
  if z < 0 then return box
  let gap ← floorRoot z
  if box[i]!.hi-box[j]!.lo ≤ gap then return orient box i j gap
  if box[j]!.hi-box[i]!.lo ≤ gap then return orient box j i gap
  return box

def tighten (target : Target) (initial : Box) : Except String (Option (Box × Nat)) := do
  let D := target.radius^2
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
          if p.hi + q.hi < target.floor then return none
          box := box.set! (a+k) ⟨max p.lo (target.floor - q.hi), p.hi⟩
          box := box.set! (b+k) ⟨max q.lo (target.floor - p.hi), q.hi⟩
        let x := far box[a]! box[b]!
        let y := far box[a+1]! box[b+1]!
        if x^2+y^2 ≤ D then return none
        if (near box[a]! box[b]!)^2 + (near box[a+1]! box[b+1]!)^2 > D then continue
        box ← project D box (a+1) (b+1) x
        box ← project D box a b y
        for k in [a,b,a+1,b+1] do
          let w := box[k]!.hi-box[k]!.lo
          if w < 0 then return none
          if w > width then
            width := w
            choice := k
    for axis in [:2] do
      let some next ← budget box axis | return none
      box := next
    if box == old then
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
  let side := N/3
  unless N > 0 && 3*side == N && 2*side^2 ≤ target.radius^2 do
    throw "invalid single occupancy bound"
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

end PackingReplay

def main : IO Unit := do
  let n := PackingReplay.N
  let basic : PackingReplay.Target := ⟨n/2,0⟩
  let ranked : PackingReplay.Target := ⟨12*n/25,n/12⟩
  unless 2*basic.radius == n && 25*ranked.radius == 12*n && 12*ranked.floor == n &&
         (569/1280:Rat)*(11/500:Rat)^2 < (3/200:Rat)^2 && (4*11*489/500^2:Rat) > 1/12 do
    throw (IO.userError "invalid threshold or floor")
  for target in [basic,ranked] do
    let (roots,nodes) ← IO.ofExcept (PackingReplay.verify target)
    IO.println s!"Radius {target.radius}, floor {target.floor}: {roots} occupancies in {nodes} closed boxes."
