import ActicaContactAperture
set_option autoImplicit false

/-! Differential runner. The learner receives the retained pairs, never
the raw event stream during search. The examiner sends one finite law,
anchor and archive per line. Report every step and all fresh tests. -/
open UHM.ContactTrace.Panel.Echo UHM.ContactTrace

def bit (b : Bool) := if b then "1" else "0"

def replayCase (data : List Nat) : IO String := do
  let n::a::rows := data | throw (IO.userError "missing size or anchor")
  let cells := (rows.take (n*n)).toArray
  let events := rows.drop (n*n)
  unless a < n && cells.size == n*n && rows.all (· < n) do
    throw (IO.userError "invalid finite table")
  let L := fun x y => cells[x*n+y]!
  let lamp := fun z => z == a
  let base : List (Device Nat) := [⟨(a,a),(a,a),(a,a)⟩]
  let seen := events.map (capture L a (a,a))
  let pool := seen ++ seen.map Prod.swap
  let mut s : Memory Nat := initial
  let mut rowsOut := []
  for _ in [:n + seen.length * seen.length] do
    let showFresh := fun x =>
      let p := capture L a (a,a) x
      let r := UHM.ContactTrace.Panel.Echo.read L lamp a base s.questions p
      String.join (r.1.map (fun u => bit u.1 ++ bit u.2) ++ r.2.map bit)
    let codes := (List.range n).map showFresh
    rowsOut := (toString s.paths.length ++ ":" ++ String.intercalate "," codes) :: rowsOut
    if (ask L lamp a base s.questions seen s.paths).isNone && closed L lamp a pool s.paths then
      let gates := (List.range n).map fun x => bit (contained L lamp a s.paths (capture L a (a,a) x))
      return String.intercalate " " rowsOut.reverse ++ " " ++ String.join gates
    s := step L lamp a base seen s
  throw (IO.userError "learner exceeded proved round bound")

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let fields := line.trimAscii.toString.splitOn " "
    let some ns := fields.mapM String.toNat? | throw (IO.userError "invalid field")
    IO.println (← replayCase ns)
