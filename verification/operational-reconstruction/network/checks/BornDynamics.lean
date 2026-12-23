import ActicaBornSource
set_option autoImplicit false
open UHM BornChannel BornSource
open FreeLaw (lift embed)
open OperationalNetwork.SevenReadout

/-- Read by refusal at the actual embedding, run the actual A-4
command, and measure the discrepancy on *every* prefix. -/
def inspectRun (a b : Nat) : IO Unit := do
  let T := a+b
  let act := (lift (pulse a b)).act
  let probe := (ActicaCountermodels.full (ActicaRealization.table (pulse a b))).read
  let mut y := embed 0
  let mut k := 0
  for j in [:T] do
    let label := probe (embed 1) y
    if label then k := k+1
    y := act (embed 0) y
    let some z := y.2 | throw (IO.userError "lost the control sector")
    unless y.1 == 0 && z < T && z + k*T == (j+1)*b do
      throw (IO.userError "phase or accounting error")
  unless y == embed 0 && k == b && T-k == a do
    throw (IO.userError "cycle does not restore the source")
  unless (a == 0 || !(probe (embed 1) y)) do
    throw (IO.userError "stroboscopic control failed")

def main : IO Unit := do
  let mut tested := 0
  for m in [:33] do
    for n in [:33] do
      let z : G := ⟨(m : Int)-16,(n : Int)-16⟩
      let p := plus z unit
      let q := minus z unit
      unless sq (turn z) == sq z && sq p + sq q == 2*(sq z + sq unit) do
        throw (IO.userError "calibration failed")
      unless diagonal 1 2 p + diagonal 1 2 q == 2*(diagonal 1 2 z + 1) do
        throw (IO.userError "anisotropic control should pass the mixer")
      tested := tested+1
  if diagonal 1 2 (turn unit) == diagonal 1 2 unit ||
      fourth (plus unit unit) + fourth (minus unit unit) == 4 then
    throw (IO.userError "calibration did not reject a negative control")
  let mut runs := 0
  for a in [:33] do
    for b in [:33] do
      if a+b > 0 then
        inspectRun a b
        runs := runs+1
  let v := plus unit unit
  for w in [sq,fourth] do
    inspectRun (w unit).toNat (w v).toNat
    IO.println s!"first-port count {w unit}/{w unit + w v}"
  IO.println s!"{tested} signed inputs, {runs} returning sources, rotation, gain and phase controls OK"
