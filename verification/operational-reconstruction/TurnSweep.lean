import TurnModel
import CommonTurn
set_option autoImplicit false

/-! Separate the five scalar probes from an independent comparison
of distances on previously unused words. All matrices and complements
are strictly diagonally dominant with positive diagonal. -/
namespace UHM.TurnSweep
open OperationalNetwork.TurnModel
open OperationalNetwork.WordResponse (effect sq)
open OperationalNetwork.TurnSelection (pool)

def readout (a b c d e f : Int) (w : Word) :=
  let (x,y,z) := pos w
  a*x*x + b*y*y + c*z*z + 2*(d*x*y + e*x*z + f*y*z)

def probes (p : Word → Int) : List Int :=
  let z := T ex ey
  [effect p z ex, effect p z ey, effect p (T z ex) ex,
    effect p (T (z ++ ey) ex) (z ++ ey), effect p (T (z ++ ex) ey) (z ++ ex)]

/-- These are genuine executions of long words on a disjoint set of endpoints. -/
def holdout : List Word :=
  ([-3,3] : List Int).flatMap fun i => ([-4,4] : List Int).flatMap fun j =>
    ([-5,5] : List Int).flatMap fun k => [program (i,j,k),program (j,k,i),program (k,i,j)]

def check : IO Unit := do
  let mut passed := 0
  let mut rejected := 0
  let mut lost : List Nat := []
  for a in [3,4] do
    for b in [3,4] do
      for c in [3,4] do
        for d in [-1,0,1] do
          for e in [-1,0,1] do
            for f in [-1,0,1] do
              let p := readout a b c d e f
              let r := readout (7-a) (7-b) (7-c) (-d) (-e) (-f)
              let observed := probes p
              let ok := observed.all (· == 0)
              let fresh := holdout.all fun w => sq p w * sq r ex == sq r w * sq p ex
              unless (probes (pool p r)).all (· == 0) && (holdout.all fun w =>
                  pool p r w == 7 * q w) && ok == fresh &&
                  ok == (a == b && b == c && d == 0 && e == 0 && f == 0) do
                throw <| IO.userError s!"probe disagreement {a},{b},{c},{d},{e},{f}: {observed}"
              if ok then passed := passed + 1
              else
                rejected := rejected + 1
                for j in [:observed.length] do
                  if (observed.eraseIdx j).all (· == 0) then lost := j :: lost
  unless (List.range 5).all (fun i => lost.contains i) do
    throw <| IO.userError "missing deletion witness"
  IO.println s!"five probes vs {holdout.length} further endpoints per pair: {passed} shared, {rejected} different"
  IO.println s!"false agreements after omitting one probe: {(List.range 5).map (fun i => lost.count i)}"

#eval check
end UHM.TurnSweep
