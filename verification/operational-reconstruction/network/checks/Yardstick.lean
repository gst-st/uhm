import ActicaYardstickOutcome
set_option autoImplicit false

namespace YardstickChecks
open UHM.Yardstick UHM.NecessityBirth UHM.IndividuationBus UHM.OwnGoal

/-- Each member turns the dial one division at a time. No period
formula, aggregate gain or inverse is used by the reference. -/
def turn (m e : Nat) (line : List Nat) (z : Nat) : Nat := Id.run do
  let mut u := z
  for _ in line do
    for _ in [:e] do u := if u+1 == m then 0 else u+1
  return u

def first (m e x : Nat) (line : List Nat) (z : Nat) : Option (Nat × Nat) := Id.run do
  let mut u := z
  for k in [:m] do
    let w := turn m e line u
    if w == x then return some (k,u)
    u := w
  return none

def appliedState (m e : Nat) (enc : Bool → Bool) (link : Bool) (s : State Bool)
    (t : Nat) : IO (State Bool) := do
  let (0,some out) := execute m (fun _ => e) enc link s t
    | throw <| IO.userError s!"lost embedding m={m} emit={e} step={t}"
  return out

def invalid (m e x : Nat) (enc : Bool → Bool) (link : Bool) : IO Nat := do
  let cases := [(0,none),(1,none),(3,none),(2,some x),(2,some (x+1))]
  for (r,slot) in cases do
    let s := State.seed x r slot
    unless (witness enc (opening x r slot)).isNone &&
        (← appliedState m e enc link s 1) == .stopped &&
        (← appliedState m e enc link s 3) == .stopped do
      throw <| IO.userError s!"invalid opening x={x} stock={r} slot={slot}"
  unless action m (fun _ => e) enc link (.seed (x+1) 2 none) (.seed x 2 none) == .stopped do
    throw <| IO.userError s!"foreign description x={x}"
  return cases.length+1

/-- Reverse just the returning symbols after a real opening. A valid
write is ignored. A failed write cannot furnish a child even when
the false symbol is recognized or the two symbols have collapsed. -/
def crossed (m e x : Nat) (enc : Bool → Bool) (link : Bool) (line : List Nat)
    (token : Bool) (goal : Nat) : IO Nat := do
  let wrong := fun b => enc (!b)
  let test := fun z => State.scan x line token z
  unless (← appliedState m e wrong link (test goal) 1) == test x do
    throw <| IO.userError s!"reversed write x={x} phase={goal}"
  if m == 1 then return 1
  let bad := if goal == 0 then 1 else 0
  unless turn m e line bad != x &&
      (← appliedState m e wrong link (test bad) 1) == .stopped &&
      (← appliedState m e (fun _ => token) link (test bad) 1) == .stopped do
    throw <| IO.userError s!"spurious carrier x={x} phase={bad}"
  return 3

/-- Check the full lifted run at every write, and the concrete step
at each intervening failure. The reference keeps the phase before
the writing pulse. A failed reuse restarts at the survivor. -/
def history (m e x : Nat) (enc : Bool → Bool) (link : Bool) :
    IO (List Nat × Nat × Nat) := do
  let seed := State.seed x 2 none
  let emit := fun _ : Nat => e
  let mut s ← appliedState m e enc link seed 1
  let .scan _ _ token _ := s | throw <| IO.userError s!"no opening x={x}"
  let mut line := [x,x]
  unless token == enc true && s == .scan x line token x &&
      witness enc (opening x 2 none) == some token do
    throw <| IO.userError s!"opening receipt x={x}"
  let mut marks := []
  let mut time := 1
  let mut controls := 0
  for cycle in [:5] do
    if link && cycle > 0 then line := x::line
    let some (lag,goal) := first m e x line x
      | throw <| IO.userError s!"no return m={m} emit={e} line={line}"
    let mut reused := false
    if let old::_ := marks then
      s := step m emit enc link s
      time := time+1
      reused := turn m e line old == x
      let expected := if reused then State.held x line token old x else .scan x line token x
      unless s == expected && reused == (old == goal) &&
          (old != goal) == (link && turn m e [x] 0 != 0) do
        throw <| IO.userError s!"reuse m={m} emit={e} x={x} old={old} round={cycle}"
    if !reused then
      let mut z := x
      for k in [:lag+1] do
        let w := turn m e line z
        let raw : Option Slots := device.prodStep (initial x) (some w) (2 : Nat)
        let actual : Option Slots := attempt (cell m emit line) x z
        unless s == .scan x line token z && actual == raw &&
            raw == (if k == lag then some (filled x) else none) do
          throw <| IO.userError s!"scan m={m} x={x} line={line} phase={z} step={k}"
        s := step m emit enc link s
        time := time+1
        z := w
    unless s == .held x line token goal x && (← appliedState m e enc link seed time) == s &&
        UHM.Yardstick.time m x emit link cycle == time do
      throw <| IO.userError s!"record m={m} emit={e} x={x} link={link} round={cycle}"
    if cycle == 0 then controls := ← crossed m e x enc link line token goal
    marks := goal::marks
  return (marks.reverse,time-1,controls)

def grid : IO Unit := do
  let mut runs := 0
  let mut refused := 0
  let mut crossedCodes := 0
  let mut writes := 0
  let mut trials := 0
  let mut changes := 0
  for m in [1:9] do
    for x in [:m] do
      for e in [:m+2] do
        for link in [false,true] do
          let mut reference := none
          for enc in [id,Bool.not] do
            refused := refused + (← invalid m e x enc link)
            let (marks,count,faults) ← history m e x enc link
            if let some previous := reference then
              unless previous == (marks,count) do throw <| IO.userError "consistent recoding"
            reference := some (marks,count)
            for (u,v) in marks.zip marks.tail do
              if u != v then changes := changes+1
            crossedCodes := crossedCodes+faults
            runs := runs+1
            trials := trials+count
            writes := writes+marks.length
  IO.println s!"{runs} runs, {trials} working attempts, {writes} recorded phases, {changes} changed"
  IO.println s!"{refused} rejected openings, {crossedCodes} reversed or collapsed code checks"

/-- Probe a fixed receiver on a fresh preparation for each deadline.
The phase scan and actual writing port must agree even on missed orbits. -/
def deadlines (s : State Bool) : IO (List (Option Nat)) := do
  let .held _ line _ _ _ := s | throw <| IO.userError "missing learned marker"
  let mut times := []
  for z in [:8] do
    let ref := first 8 1 1 line z
    let mut least := none
    for k in [:9] do
      let out := service 8 (fun _ => 1) z k (0,some s)
      let ok := ref.any fun p => decide (p.1 ≤ k)
      unless out == some ok do
        throw <| IO.userError s!"deadline line={line} phase={z} step={k}"
      if out == some true && least.isNone then
        least := some k
    times := least::times
  return times.reverse

def reversal : IO Unit := do
  let seed := State.seed 1 2 none
  let atTime := appliedState 8 1 id true seed
  let some (k,_) := first 8 1 1 [1,1] 1 | throw <| IO.userError "missing initial write"
  let previous ← atTime (k+2)
  let .held _ old _ _ _ := previous | throw <| IO.userError "missing old receiver"
  let waiting ← atTime (k+3)
  let .scan _ fresh _ _ := waiting | throw <| IO.userError "missing new receiver"
  unless (service 8 (fun _ => 1) 5 1 (0,some waiting)).isNone do
    throw <| IO.userError "untrained state gave a verdict"
  let some (steps,_) := first 8 1 1 fresh 1 | throw <| IO.userError "new port blocked"
  let u ← deadlines previous
  let v ← deadlines (← atTime (k+3+steps+1))
  unless old.length == 2 && fresh.length == 3 && u[5]? == some (some 1) &&
      u[3]? == some (some 2) && v[5]? == some (some 3) && v[3]? == some (some 1) &&
      u[7]? == some (some 0) && v[7]? == some (some 5) do
    throw <| IO.userError s!"missing strict reversal {u} {v}"
  let gained := (List.range 8).filter fun z => u[z]?.join.isNone && v[z]?.join.isSome
  unless gained == [0,2,4,6] do throw <| IO.userError s!"newly reachable {gained}"
  IO.println s!"first deadlines for phases 0 through 7, two carriers {u}, three carriers {v}"

/-- Force reuse of each other marker in the real service path.
Compare the whole ordering, including unreachable phases, with its
return predicted from one participant's independently counted steps. -/
def transfer : IO Unit := do
  let mut requests := 0
  let mut stale := 0
  let mut invisible := 0
  let mut comparisons := 0
  for m in [1:9] do
    for e in [:m+2] do
      let emit := fun _ : Nat => e
      for x in [:m] do
        let some (spanMinusOne,_) := first m e x [x] x | throw <| IO.userError "no home"
        let mut base := []
        for i in [:m+1] do
          let raw := execute m emit id true (.seed x 2 none) (time m x emit true i)
          let (0,some (.held _ line token mark y)) := raw | throw <| IO.userError "no record"
          unless line.length == i+2 do throw <| IO.userError "missing attachment"
          let mut minima := []
          for z in [:m] do
            let ref := first m e x line z
            let mut earliest := m
            for n in [:m+1] do
              let observed := service m emit z n raw
              unless observed == some (ref.any fun p => decide (p.1 ≤ n)) do
                throw <| IO.userError s!"reuse m={m} e={e} x={x} i={i} z={z} n={n}"
              if observed == some true then earliest := min earliest n
              requests := requests+1
            minima := earliest :: minima
            if z == mark then continue
            let test := State.held x line token z y
            let hit := service m emit mark 1 (0,some test)
            unless hit == some (turn m e line mark == mark) do
              throw <| IO.userError "wrong transplant diagnosis"
            if hit == some true then invisible := invisible+1 else stale := stale+1
          let order := minima.flatMap fun a => minima.map fun b => decide (a ≤ b)
          if i == 0 then base := order
          unless (order == base) == (i % (spanMinusOne+1) == 0) do
            throw <| IO.userError s!"order did not recur as predicted {m} {x} {e} {i}"
          comparisons := comparisons + 1
  IO.println s!"{requests} requests, {comparisons} order comparisons, {stale} exposed and {invisible} inert transplants"

end YardstickChecks

def main : IO Unit := do
  YardstickChecks.grid
  YardstickChecks.reversal
  YardstickChecks.transfer
