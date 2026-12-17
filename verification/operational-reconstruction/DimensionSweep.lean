import DimensionMeter
import ResponseOrigin
set_option autoImplicit false

/-! Hold the command set fixed. Sweep two signed steps from a small
integer grid. The meter sees scalar readings of length ≤2. Check the
exponent by the raw determinant and the number of reachable endpoints,
neither of which is visible to the meter. -/
namespace UHM.DimensionSweep
open OperationalNetwork DimensionMeter

abbrev Point := Int × Int
abbrev Cmd := Bool × Bool

def commands : List Cmd := [(false,false),(false,true),(true,false),(true,true)]

def advance (u v : Point) (w : List Cmd) :=
  w.foldl (fun (x,y) (axis,dir) =>
    let (a,b) := if axis then u else v
    if dir then (x+a,y+b) else (x-a,y-b)) ((0,0) : Point)

def probe (u v : Point) (w : List Cmd) :=
  if w.length > 2 then panic! "read beyond calibration table"
  else
    let (x,y) := advance u v w
    x*x + y*y + 3*x - y

def positions (u v : Point) : Nat → List Point
  | 0 => [(0,0)]
  | n+1 =>
    let old := positions u v n
    let moves := commands.map (fun a => advance u v [a])
    (old ++ old.flatMap (fun p => moves.map (fun q => (p.1+q.1,p.2+q.2)))).eraseDups

def check : IO Unit := do
  let offsets : List Int := [-2,-1,0,1,2]
  let grid := offsets.flatMap fun x => offsets.map fun y => (x,y)
  let mut points := 0
  let mut lines := 0
  let mut planes := 0
  for u in grid do
    for v in grid do
      let d := measure (probe u v) commands
      let perm := measure (probe u v) (commands.reverse ++ commands)
      let det := u.1*v.2-u.2*v.1
      let expected := if u == (0,0) && v == (0,0) then 0 else if det == 0 then 1 else 2
      unless d == expected && perm == d do
        throw <| IO.userError s!"bad dimension at {u}, {v}: {d}, {perm}"
      let endpoints := (positions u v 4).length
      if d == 0 then points := points + 1
      if d == 1 then lines := lines + 1
      if d == 2 then planes := planes + 1
      -- At radius four there is one vertex for a point. A nonzero
      -- collinear pair has at least nine and at most seventeen distinct
      -- positions here (primitive scalar steps are at most two).
      -- In a plane the shells contain 4,8,12 and 16 new positions.
      unless (d == 0 && endpoints == 1) || (d == 1 && 9 ≤ endpoints && endpoints ≤ 17) ||
          (d == 2 && endpoints == 41) do
        throw <| IO.userError s!"bad endpoint count at {u}, {v}: {endpoints}"
  IO.println s!"short-table dimension and four-step endpoint controls: point={points}, line={lines}, plane={planes}"

open OperationalNetwork.ResponseOrigin Control

def checkBreak : IO Unit := do
  for n in [2:65] do
    let bad := channel shift (kink n) 0
    let predicted := measure bad [false,true]
    let first := List.replicate n true
    unless predicted == 1 && bad first == channel shift square 0 first &&
        bad (true::first) != channel shift square 0 (true::first) do
      throw <| IO.userError s!"unexpected breakpoint at {n}"
  IO.println "63 delayed departures agree with the short-table reading and fail at the next positive step"

#eval check
#eval checkBreak
end UHM.DimensionSweep
