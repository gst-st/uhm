import ActicaResponseChoice
set_option autoImplicit false
open UHM.RecordOrder UHM.RecordRule UHM.RecordTrial UHM.SelectionCost UHM.ResponseChoice
open OperationalNetwork.WordResponse

/- Run the actual Autogeny updates on the complete sector. Do not read
the strategy functions or the fitted covariance to recover the answers. -/
def bits := [false,true]
def slots : List Slot := none :: bits.flatMap fun i => bits.map fun a => some (i,a)
def states : List State := slots.flatMap fun a => slots.map fun b => (a,b)

def broken (c : Trial) := states.any fun x => states.any fun y =>
  play c (join x y) != join (play c x) (play c y)

def checkPanel (u v : Nat) : IO Unit := do
  let trials := (tickets v).map clean ++ extra (u-3*v)
  unless trials.length == 2*(u+v) && trials.countP broken == 2*(u-3*v) do
    throw (IO.userError "exception count or panel size")
  for c in trials do
    for x in states do
      let y := play c x
      unless play c y == x && key y == key x do
        throw (IO.userError "involution or setting")
  for i in bits do
    for j in bits do
      for a in bits do
        for b in bits do
          let n := trials.countP fun c => play c (done i j false false) == done i j a b
          unless n == (if (a ^^ b) == (i && j) then u else v) do
            throw (IO.userError "raw records disagree")

def main : IO Unit := do
  unless states.eraseDups.length == 25 do throw (IO.userError "state coverage")
  let laws := (List.range 16).map fun mask =>
    clean (fun i => mask.testBit i.toNat,fun j => mask.testBit (2+j.toNat))
  unless (laws.map fun c => states.map (play c)).eraseDups.length == 16 &&
      !laws.any broken do throw (IO.userError "action coverage")
  for x in states do
    for y in states do
      unless (laws.any fun c => play c x == y) == (key x == key y) do
        throw (IO.userError "orbit mismatch")
  for v in [1,2,3] do
    for diff in [0,1,2,3,4] do checkPanel (3*v+diff) v
  -- Three counters fixed before testing. Compare all two-party
  -- repeated readings before asking the new one-party question.
  let mut overlaps := #[]
  for h in [-1,0,1] do
    let probe := row 6 4 h
    for i in bits do
      let r := probe i
      for j in bits do
        unless sq r.q r.a == 12 && sq r.q (r.b j) == 12 &&
            sq r.q (r.a ++ r.b j) == (if i && j then 8 else 40) do
          throw (IO.userError "calibration")
    overlaps := overlaps.push (probe false).overlap
  unless overlaps == #[22,24,26] do throw (IO.userError "same-side overlap")
  IO.println s!"625 orbit tests, 16 maps, 15 full panels, mixed readings {overlaps}"
