import ActicaMotivePrediction
set_option autoImplicit false

/-! Two vertices. Each ordered pair independently admits an agreement,
an opposition, both or neither. The same four possibilities are allowed
for the two absolute signs at each vertex. Include contradictory inputs. -/
namespace MotiveAnchorChecks
open UHM.MotiveAnchor

def flags := [false,true]
theorem covered (i : Bool) : i ∈ flags := by cases i <;> decide

def matrix (m : Nat) : Graph Bool where
  edge i j b := m.testBit (4*i.toNat + 2*j.toNat + b.toNat) = true
  pin i b := m.testBit (8 + 2*i.toNat + b.toNat) = true

instance (m : Nat) (i j b : Bool) : Decidable ((matrix m).edge i j b) := by
  unfold matrix
  infer_instance

instance (m : Nat) (i b : Bool) : Decidable ((matrix m).pin i b) := by
  unfold matrix
  infer_instance

/-- Decode each set bit separately and test it on a concrete assignment.
This reference uses neither paths nor predictions. -/
def accepts (m s : Nat) : Bool :=
  (List.range 12).all fun k =>
    let sign := k%2 == 1
    !m.testBit k || (if k < 8 then
      (s.testBit (k/4) != s.testBit ((k/2)%2)) == sign
    else s.testBit ((k-8)/2) == sign)

/-- A shortest route never repeats the same vertex with the same
parity. Three breadth-first expansions cover all four possibilities. -/
def routes (edges : Nat) (start : Bool) : List (Bool × Bool) := Id.run do
  let mut seen := [(start,false)]
  for _ in [:3] do
    for (i,b) in seen do
      for k in [:8] do
        if !edges.testBit k then continue
        let l := k/4 == 1
        let r := (k/2)%2 == 1
        if i != l && i != r then continue
        let out := (if i == l then r else l,b != (k%2 == 1))
        if !seen.contains out then seen := out :: seen
  return seen

def census : IO Unit := do
  let mut total := 0
  let mut paths := 0
  let mut solved := 0
  let mut absolute := 0
  let mut free := 0
  let mut comparisons := 0
  let mut ambiguous := 0
  for edges in [:2^8] do
    for i in flags do
      let reached := routes edges i
      for j in flags do
        for b in flags do
          let found := @decide (Path (matrix edges) i j b)
            (finitePath (matrix edges) flags covered i j b)
          unless found == reached.contains (j,b) do
            throw <| IO.userError s!"path mismatch edges={edges} start={i} end={j} parity={b}"
          paths := paths + 1
    for pins in [:2^4] do
      let m := edges + 2^8*pins
      let G := matrix m
      let bad := @decide (Conflict G) (finiteConflict G flags covered)
      let candidates := (List.range 4).filter (accepts m)
      unless bad == candidates.isEmpty do
        throw <| IO.userError s!"conflict mismatch mask={m} conflict={bad} labels={candidates}"
      total := total + 1
      if bad then continue
      solved := solved + 1
      for i in flags do
        let mut known := false
        for b in flags do
          let forced := @decide (Predict G i b) (finitePredict G flags covered i b)
          unless forced == (candidates.all fun s => s.testBit i.toNat == b) do
            throw <| IO.userError s!"prediction mismatch mask={m} vertex={i} sign={b} labels={candidates}"
          if forced then known := true
        if known then absolute := absolute + 1 else free := free + 1
      -- The withheld pair is never used as an edge. Compare
      -- reachability or two pinned paths with all compatible assignments.
      let path (i j b : Bool) := @decide (Path G i j b) (finitePath G flags covered i j b)
      let anchored (i : Bool) := flags.any fun b =>
        @decide (Predict G i b) (finitePredict G flags covered i b)
      for i in flags do
        for j in flags do
          if flags.any (fun b => decide (G.edge i j b)) then continue
          let forced := flags.any (path i j) || (anchored i && anchored j)
          let answers := flags.filter fun d => candidates.any fun s =>
            (s.testBit i.toNat != s.testBit j.toNat) == d
          unless forced == (answers.length == 1) do
            throw <| IO.userError s!"withheld comparison {m} {i} {j} {answers}"
          if !forced then ambiguous := ambiguous + 1
          comparisons := comparisons + 1
  unless total == 2^12 && paths == 2^8*2*2*2 && absolute+free == 2*solved do
    throw <| IO.userError "incomplete comparison census"
  IO.println s!"{paths} path tests, {solved}/{total} consistent graphs, {absolute} fixed and {free} free vertices"
  IO.println s!"{comparisons} omitted comparisons including {ambiguous} with two possible answers"

end MotiveAnchorChecks

def main : IO Unit := MotiveAnchorChecks.census
