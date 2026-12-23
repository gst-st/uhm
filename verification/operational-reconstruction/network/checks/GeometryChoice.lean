import ActicaGeometrySelection
set_option autoImplicit false
open UHM.ResponseChoice UHM.GeometrySymmetry
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.WordResponse

/- Read the prepared states via the actual Actica application. Each
comparator returns one bit. The decoder receives no row parameter. -/
def hits (L : Lab Command) (i : Bool) : Bool :=
  let z := [((0,0),(-1,0))]
  let u := if i then L.b true else L.undo
  let ref := L.a i ++ z
  let test := ref ++ u
  let S := system L
  let startAt (cmd : Command) (x : (source Command).C.Obj) :=
    (source Command).act (UHM.FreeLaw.embed [cmd]) x
  let read (w : List Command) := S.read () (w.foldl (fun x a => startAt a x) (start Command))
  read (test ++ test) == read ref

def forecast : Bool → Bool → Option Int
  | true, true => none
  | true, false => some 22
  | false, false => some 24
  | false, true => some 26

def main : IO Unit := do
  let mut outcomes := #[]
  for h in [-1,0,1] do
    let L := counter h
    let guess := forecast (hits L false) (hits L true)
    let S := system L
    let actual := S.read () (run S [.base,.last false] (start Command))
    unless guess == some actual do throw (IO.userError "held-out response")
    outcomes := outcomes.push actual
  unless outcomes == #[22,24,26] && forecast true true == none do
    throw (IO.userError "incomplete or inconsistent geometry")
  IO.println s!"two equality bits, held-out readings {outcomes}, conflict rejected"
