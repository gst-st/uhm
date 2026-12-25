import ActicaOwnGoalSynthesis
set_option autoImplicit false

namespace OwnGoalChecks
open UHM NecessityBirth IndividuationBus IndividuationLinear OwnGoal

/-- Advance the dial one division at a time, without modular subtraction. -/
def turn (a : Cell) (z : Nat) : Nat := Id.run do
  let mut u := z
  for _ in [:a.gain] do u := if u+1 == a.period then 0 else u+1
  return u

/-- Enumerate preparations before asking for the predicted preimage.
Probe a direct wire, underpayment, overpayment and occupied slots too. -/
def goal (x : Nat) (a : Cell) : IO Nat := do
  let mut hits := []
  for z in [:a.period] do
    let w := turn a z
    let raw : Option Slots := device.prodStep (initial x) (some w) (2 : Nat)
    let actual : Option Slots := issue x 2 none (pulse a z)
    let directOut : Option Slots := issue x 2 none z
    unless w == pulse a z && raw == actual && decide (ready a x z) == raw.isSome &&
        raw == (if w == x then some (filled x) else none) &&
        directOut == (if z == x then some (filled x) else none) do
      throw <| IO.userError s!"production x={x} period={a.period} gain={a.gain} phase={z}"
    if raw.isSome then
      hits := z::hits
      for r in [0,1,3] do
        unless (issue x r none w).isNone do throw <| IO.userError s!"payment {r} x={x}"
      for v in [x,x+1] do
        unless (issue x 2 (some v) w).isNone do throw <| IO.userError s!"overwrite {v} x={x}"
  let [z] := hits | throw <| IO.userError s!"nonunique preparation x={x} hits={hits}"
  unless z == back a x && (z == x) == (a.gain % a.period == 0) do
    throw <| IO.userError s!"inverse x={x} period={a.period} gain={a.gain} phase={z}"
  return z

/-- The first write is found by scanning forward from the inherited
phase. Count preparation moves only, excluding the writing pulse. -/
def first (x : Nat) (a : Cell) : IO Nat := do
  let mut z := x
  for k in [:a.period] do
    let w := turn a z
    if w == x then return k
    z := w
  throw <| IO.userError s!"no return x={x} period={a.period} gain={a.gain}"

/-- Compare all cumulative readiness windows for holding versus moving.
One period covers the orbit even when some phases are unreachable. -/
def sign (x : Nat) (a : Cell) (hold move : Nat) : IO Ordering := do
  let mut u := hold
  let mut v := move
  let mut stay := false
  let mut go := false
  let mut result := Ordering.eq
  for k in [:a.period] do
    stay := stay || decide (ready a x u)
    go := go || decide (ready a x v)
    if stay != go then
      let order := if go then Ordering.gt else Ordering.lt
      unless result == .eq || result == order do
        throw <| IO.userError s!"incomparable windows x={x} horizon={k}"
      result := order
    u := pulse a u
    v := pulse a v
  return result

def contrast (x : Nat) (p : Pair) (z : Phases) (expected : Ordering × Ordering) : IO Unit := do
  let w := packet p z 1 1
  let observed := (← sign x p.1 z.1 w.1, ← sign x p.2 z.2 w.2)
  unless observed == expected do
    throw <| IO.userError s!"pulse signs x={x} phases={z} observed={repr observed}"

/-- The world supplies the paid pair and its initial phases. The new
controller uses only the local device preview to request each packet. -/
def trial (d x : Nat) (p : Pair) : IO (Nat × Nat) := do
  let m := p.1.period
  let n := p.2.period
  let u ← goal x p.1
  let v ← goal x p.2
  let l ← first x p.1
  let r ← first x p.2
  let g := Nat.gcd m n
  let distinct := decide (1 < d)
  unless (u != v) == distinct && (u != x) == distinct && (v != x) == distinct &&
      u == x * back ⟨older d 1,younger d 1⟩ 1 && v == x * back ⟨younger d 1,older d 1⟩ 1 &&
      l+1 == m/g && r+1 == n/g && decide (l > r) == distinct do
    throw <| IO.userError s!"goals d={d} x={x} phases={(u,v)} times={(l,r)}"
  let opposite := if distinct then (Ordering.gt,Ordering.lt) else (.eq,.eq)
  contrast x p (v,v) opposite
  contrast x p (u,x) opposite.swap
  let mut z := (x,x)
  for k in [:max m n + 1] do
    let left := decide (ready p.1 x z.1)
    let right := decide (ready p.2 x z.2)
    unless left == decide (l ≤ k) && right == decide (r ≤ k) &&
        z == ((x+n*min k l)%m,(x+m*min k r)%n) do
      throw <| IO.userError s!"readiness d={d} x={x} step={k} phases={z}"
    if k == r then contrast x p z opposite
    z := packet p z (if left then 0 else 1) (if right then 0 else 1)
  return (l,r)

/-- Test both the opportunity and its actual owner. Unspent stock
stays in the pool. Every allocation is tried on a fresh pair. -/
def allocation (x : Nat) (p : Pair) (z : Phases) : IO Unit := do
  let w := packet p z 1 1
  for stock in [:7] do
    let mut both := false
    let mut left := false
    let mut right := false
    for a in [:stock+1] do
      for b in [:stock-a+1] do
        let u := (issue x a none w.1).isSome
        let v := (issue x b none w.2).isSome
        left := left || (u && !v)
        right := right || (v && !u)
        both := both || (u && v)
        if stock == 3 && a+b == stock then
          unless (u,v) == (a == 2,b == 2) do throw <| IO.userError "share switch"
    unless left == decide (2 ≤ stock) && right == left && both == decide (4 ≤ stock) do
      throw <| IO.userError s!"stock {stock} at {z}"
  -- Hold the channel fixed. Sampling the right word before the pulse
  -- changes only that side's acceptance set.
  unless (issue x 2 none w.1).isSome && (issue x 2 none z.2).isSome == (z.2 == x) do
    throw <| IO.userError "local wiring"

/-- Follow the source one step at a time. Compare with the independent
first-return scan and with self-application from the raw seed. Then
try every possible move count until a common decision works. -/
def replay (d x : Nat) (p : Pair) (l r : Nat) : IO Nat := do
  let seed := IndividuationWorld.State.seed (initial x) 2
  let op := interactWithPort (act d)
  for bad in [0,1,3] do
    let (0,some .refused) := unfoldSource (act d) (.seed (initial x) bad) 3
      | throw <| IO.userError s!"unpaid birth d={d} x={x} supply={bad}"
  let mut state := op seed seed
  for t in [:max l r + 2] do
    let .running s q z := state | throw <| IO.userError "source lost a live pair"
    let a := (x+p.1.gain * min t l) % p.1.period
    let b := (x+p.2.gain * min t r) % p.2.period
    unless s == filled x && p == q && z == (a,b) &&
        signal p.1 x a == (if t < l then 1 else 0) &&
        signal p.2 x b == (if t < r then 1 else 0) do
      throw <| IO.userError s!"source d={d} x={x} t={t}"
    let words : Option Slots × Option Slots := release p x x z
    unless words == ((if l ≤ t then some (filled x) else none),
                     (if r ≤ t then some (filled x) else none)) do
      throw <| IO.userError s!"production after local decisions d={d} x={x} t={t}"
    if t == max l r then allocation x p z
    if t == l || t == r || t == max l r + 1 then
      let (0,some (.running h u y)) := unfoldSource (act d) seed (t+1)
        | throw <| IO.userError "self application"
      unless h == s && u == p && y == z do throw <| IO.userError "embedded orbit"
    state := op state state
  let mut w := (x,x)
  let mut count := 0
  for _ in [:p.1.period * p.2.period] do
    count := count+1
    let hit := decide (success p x w)
    w := togetherStep p w
    unless hit == (w == (x,x)) do throw <| IO.userError "joint word"
    if hit then
      unless count == (l+1)*(r+1) && (count > max l r + 1) == decide (d > 1) do
        throw <| IO.userError s!"common preparation d={d} x={x} t={count}"
      return count
  throw <| IO.userError "no common return"

def check : IO Unit := do
  let mut phases := 0
  let mut pairs := 0
  let mut split := 0
  let mut steps := 0
  let mut common := 0
  for d in [1:13] do
    for x in [1:6] do
      let (0,some (.running t p z)) :=
          IndividuationWorld.generate (act d) (.seed (initial x) 2) 1
        | throw <| IO.userError s!"allocation d={d} x={x}"
      let m := (d*d+d+1)*x
      let n := (2*d+1)*x
      unless t == filled x && z == (x,x) && p == (⟨m,n⟩,⟨n,m⟩) do
        throw <| IO.userError s!"initial state d={d} x={x}"
      let (l,r) ← trial d x p
      common := common + (← replay d x p l r)
      if l != r then split := split + 1
      pairs := pairs + 1
      phases := phases + m + n
      steps := steps + max m n + 1
  IO.println s!"{pairs} paid pairs, {phases} pulsed and direct phases, {steps} packet boundaries"
  IO.println s!"{split} distinct arrival times, {3*split} opposite and {3*(pairs-split)} neutral comparisons"
  IO.println s!"{pairs} complete source runs, {common} common pulse counts checked"
  IO.println s!"{7*pairs} shared stocks with all allocations, {pairs} unilateral port changes"

end OwnGoalChecks

def main : IO Unit := OwnGoalChecks.check
