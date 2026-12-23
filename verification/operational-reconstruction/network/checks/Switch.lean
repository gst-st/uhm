import ActicaSwitchDetection
set_option autoImplicit false

/- The examiner alone sees the coordinates and the order label.
   The adaptive operation consumes the readings of the actual lab. -/
open UHM.Switch UHM.Switch.Double OperationalNetwork.WordResponse
open OperationalNetwork.Bell.Plane UHM.ActicaBell

def trial (a b c d : Int) : List Int :=
  let q := lab.read
  let x : List W := [((a,0),(0,0)),((0,b),(0,0)),((0,0),(c,0)),((0,0),(0,d))]
  let u := wire s₁ (wire s₂ x)
  let v := wire s₂ (wire s₁ x)
  let y : List V := [(a,0),(0,b)]
  [a,b,c,d,sq q x,observe q s₁ x,observe q s₂ x,observe q s₃ x,
    separation q u v,sq q (u ++ u),sq q (v ++ u),sq q (v ++ v),
    sq q (loop q u v u),sq q (loop q u v v),
    sq thin.read y,sq other y,observe counter.read mirror y,
    effect q (wire turn x) x,effect q (wire s₃ x) (wire s₂ x),
    effect q u x,effect q v x,
    if bit q u (q u) (q (u ++ u)) then 1 else 0,
    if bit q u (q v) (q (v ++ u)) then 1 else 0]

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let row ← input.getLine
    if row.isEmpty then break
    let some [a,b,c,d] := (row.trimAscii.toString.splitOn " ").mapM String.toInt?
      | throw (IO.userError "four signed inputs required")
    IO.println (String.intercalate " " ((trial a b c d).map toString))
