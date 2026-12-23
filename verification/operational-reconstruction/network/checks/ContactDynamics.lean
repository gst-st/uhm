import ActicaContactSymmetry
set_option autoImplicit false

open UHM UHM.FreeLaw UHM.ContactBalance UHM.ContactMeter UHM.ContactSource
open UHM.ResponseChoice MathFoundations.Autogeny.ActionObservation

/- Every input goes through evaluation of the represented Actica
operation. The channel counts are not passed to the reader. -/
def fireWords : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (fireWords n).flatMap (fun u => [false::u,true::u])

def readWord (s : Plan) (history : List Bool) (w : List Command) : IO Int := do
  let S := instrument 12 8
  let path := history.map Node.fire ++ w.map Node.pulse
  let some x := S.read () (run S path (embed (.preparing s)))
    | throw (IO.userError "legal word rejected")
  return x

def repeated (s : Plan) (u : List Bool) (w : List Command) : IO Int := do
  return (← readWord s u (w ++ w)) - 2*(← readWord s u w)

def compareRuns (b : Int) (grants : List Int) (expected : List Int) : IO Unit := do
  let s := ContactBalance.start b grants
  let mut values := []
  let mut offGrid := 0
  for u in fireWords grants.length do
    let mut mass : Int := 0
    for (g,i) in grants.zip u do
      mass := mass + if i then -g else g
    let prediction := 24*24+4*mass
    let mut hits := #[]
    for i in [false,true] do
      let a : Command := (axis i,(0,0))
      let ref := [a,((0,0),(-1,0))]
      let test := ref ++ [((0,0),(0,if i then 1 else -1))]
      hits := hits.push ((← repeated s u (test++test)) == (← repeated s u ref))
      for j in [false,true] do
        let z : Command := ((0,0),axis j)
        unless (← repeated s u [a]) == 12*24 && (← repeated s u [z]) == 12*24 &&
            (← repeated s u [a,z]) == (if i && j then 8 else 40)*24 do
          throw (IO.userError "baseline changed")
    let actual ← repeated s u cross
    let twin ← repeated s (u.map Bool.not) cross
    unless actual == prediction && actual + twin == 48*24 && actual % 24 == 0 do
      throw (IO.userError "terminal prediction or reflection")
    let outcome := actual / 24
    values := outcome :: values
    if (← readWord s u cross) % 24 != 0 then
      offGrid := offGrid + 1
      unless hits == #[false,false] && outcome != 24 do
        throw (IO.userError "missing counterexample")
    else
      unless hits == #[outcome == 22,outcome == 26] do
        throw (IO.userError "equality classifier disagrees")
  unless values.mergeSort == expected do throw (IO.userError "incomplete spectrum")
  IO.println s!"base {b}, grants {grants}, all paths {values.mergeSort}, off-grid {offGrid}"

def main : IO Unit := do
  compareRuns 8 [] [24]
  compareRuns 2 [12] [22,26]
  compareRuns 2 [6,6] [22,24,24,26]
  compareRuns 2 [3,3,6] [22,23,23,24,24,25,25,26]
  let S := instrument 12 8
  let startAt := embed (Node.preparing (ContactBalance.start 2 [6,6]))
  for events in [[Node.fire false,.fire true,.fire false],[.pulse ((0,0),(1,0)),.fire true]] do
    unless S.read () (run S events startAt) == none do
      throw (IO.userError "invalid phase accepted")
