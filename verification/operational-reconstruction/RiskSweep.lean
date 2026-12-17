import ActionExposure
set_option autoImplicit false

/-! Runtime cross-checks on the same fifteen-position table as PrivateSweep.
The evaluator uses only the observed transition table. No success flag is
passed to the controller. The pricing tests also check exact return. -/
namespace RiskSweep
open UHM UHM.EndogenousExamples UHM.OrderOrganization UHM.SafeLearning
open UHM.GeneratedClosure

abbrev X := Point 4
def c := census 4
def xs := c.states
def read := agree (@step 4) 0 1
def l := history c step [0,1]
def outside := xs.filter read
def reps := OrbitCount.select c step l xs

def follow : Plan X → X → X × Nat × (X → Bool)
  | .ready ans, x => (x,0,ans)
  | .probe u next, x =>
    let y := step u x
    let (z,n,ans) := follow (next (read y)) y
    (z,n + (if y == x then 1 else 0),ans)

def verify (plan : Plan X) (x : X) : IO Nat := do
  let (y,n,ans) := follow plan x
  if x != y || n > 1 || n != ExposureBound.refusals step read plan x then
    throw <| IO.userError "return or exposure mismatch"
  for u in xs do
    let z := step u x
    if z != x && ans u != read z then throw <| IO.userError "forecast mismatch"
  return n

/-- Compute the least information accessible to arbitrary nested terms
by closing pairs of evaluations on two preparations. A divergent equality
becomes possible exactly when the relation is not a partial bijection. -/
def indistinguishable (s : List X) (x y : X) : Bool := Id.run do
  let mut pairs := ((x,y) :: s.map fun i => (i,i)).eraseDups
  for _ in [:xs.length+1] do
    let old := pairs
    for (a,b) in old do
      for (i,j) in old do
        let u := step a i
        let v := step b j
        if pairs.any (fun (w,t) => (u == w) != (v == t)) then return false
        if !pairs.contains (u,v) then pairs := (u,v) :: pairs
    if pairs.length == old.length then return true
  return false

def subsets (w : List X) : List (List X) := w.foldl
  (fun w x => w ++ w.map (x :: ·)) [[]]

def stages := ((subsets outside).map (l ++ ·)).filter fun s =>
  s.all fun i => s.all fun j => s.contains (step i j)

def visibility : IO Unit := do
  let mut checks := 0
  for s in stages do
    for x in xs do
      for y in xs do
        if indistinguishable s x y != (x == y || (!s.contains x && !s.contains y)) then
          throw <| IO.userError "passive closure mismatch"
        checks := checks + 1
  IO.println s!"{stages.length} closed name sets, {checks} pairs of preparations"

/-- One forecast per command must fit every successful continuation. -/
def readyNow (b : List X) : Bool :=
  xs.all fun u =>
    let outcomes := (b.filter (· != u)).map fun x => read (step u x)
    outcomes.all id || outcomes.all (!·)

def mask (domain b : List X) : Nat :=
  b.foldl (fun v x => v ||| (1 <<< domain.idxOf x)) 0

/-- Rows are beliefs in the one unresolved class outside S. Bit i of
each row asks whether a finite policy works when refusals tick on Rᵢ.
If the command is in the belief it requires that tick. All successors
outside S stay together, including an unchanged input. Every other
observation identifies a single state and admits an immediate forecast. -/
def clockGame (domain : List X) (rows : Array (List X)) : IO (Array Nat) := do
  if rows.size != 2 ^ domain.length then throw <| IO.userError "incomplete belief space"
  for i in [:rows.size] do
    if mask domain rows[i]! != i then throw <| IO.userError "incorrect subset index"
  let all : Nat := (1 <<< rows.size) - 1
  let clocks := rows.zipIdx
  let ticks := xs.map fun u => (u, clocks.foldl (fun a (r,i) =>
    if r.contains u then a ||| (1 <<< i) else a) 0)
  let choices := rows.map fun b => ticks.map fun (u,tick) =>
    (if b.contains u then tick else all, mask domain ((b.map (step u)).filter domain.contains))
  let mut won := rows.map fun b => if readyNow b then all else 0
  -- Each R separately can gain at most rows.size beliefs.
  for _ in [:rows.size+1] do
    let next := choices.mapIdx fun i moves =>
      moves.foldl (fun w (allow,j) => w ||| (allow &&& won[j]!)) won[i]!
    if next == won then return won
    won := next
  throw <| IO.userError "clock game did not stabilize"

def prices (possible : List (List X)) : IO Unit := do
  let mut runs := 0
  for k in [:16] do
    let weight := fun x : X => if k == 0 then 1 else ((x.val+1)*k + k*k) % 17
    let plan := WeightedExposure.choose c step l reps 0 weight
    let mut price := 0
    for x in outside do
      let n ← verify plan x
      price := price + n * weight x
      runs := runs + 1
    let all := possible.map fun charges => (charges.map weight).sum
    if all.min? != some price then throw <| IO.userError s!"price profile {k}"
    if k == 0 then IO.println s!"{price} exposed starts under uniform cost"
  let mut faults := 0
  for hint in [true,false] do
    let bit := fun x : X => (x.val + 1).testBit 0
    let good := outside.filter fun x => bit x == hint
    let plan := RiskFrontier.build c step l good 0
    for x in outside do
      let n ← verify plan x
      if bit x == hint && n != 0 then throw <| IO.userError "honest reading exposed"
      faults := faults + n
  IO.println s!"{possible.length} admissible exposure sets, {runs} priced runs, {faults} refusals with inverted bits"

def clocks : IO Unit := do
  unless outside == xs.filter (!l.contains ·) && readyNow l do
    throw <| IO.userError "invalid terminal domain"
  let mut checked := 0
  let mut solved := 0
  for s in stages do
    let domain := outside.filter (!s.contains ·)
    let rows := (subsets domain).toArray
    let won ← clockGame domain rows
    let initial := won[mask domain domain]!
    for (r,i) in rows.zipIdx do
      let ok := initial.testBit i
      let generated := history c step (s ++ r)
      if ok != xs.all generated.contains then
        throw <| IO.userError s!"clock mismatch S={s}, R={r}"
      checked := checked + 1
      if ok then solved := solved + 1
    -- At S = L even the entire negative branch is ready. With R empty,
    -- the winning beliefs are exactly the starts protectable from refusal.
    if s == l then
      let possible := rows.toList.filterMap fun b =>
        if won[mask domain b]!.testBit 0 then some (outside.filter (!b.contains ·)) else none
      prices possible
  IO.println s!"event clock: {solved}/{checked} winning name and refusal sets"

#eval visibility
#eval clocks
end RiskSweep
