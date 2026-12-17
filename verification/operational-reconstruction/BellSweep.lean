import ActicaReadback
set_option autoImplicit false

/-! Independent finite controls. Use the actual evaluator, mix commands
of a pair during replay and execute the residual words literally.
The checks compare integers without rounding. -/
namespace UHM.BellSweep
open OperationalNetwork Bell Plane ActicaBell

def demand (test : Bool) (msg : String) : IO Unit :=
  unless test do throw (IO.userError msg)

def train (m : Int) (x : V) :=
  List.replicate m.natAbs (if m < 0 then (-x.1,-x.2) else x)

def verify (k : Nat) : IO Unit := do
  let t := Triangle.series k
  let left : List V := [(3,-1),(-8,2)]
  let right : List V := [(7,5)]
  let prep := fun i : Bool => if i then right else left
  let C := t.table
  let D := t.D
  let T := score C
  demand (8*D*D - T*T == 256*t.t*t.t) "deficit"
  for i in [false,true] do
    let row : Row V := ⟨counter.read,[t.a i],fun j => [t.b j]⟩
    for j in [false,true] do
      let c := C i j
      demand (c.size == D && 2*c.left == D && 2*c.right == D) "marginal"
      for w in [[],[false],[true],[false,true],[true,false,true],[false,true,true,false]] do
        let r := twice counter.read (prep i) (w.flatMap (row.menu j))
        demand (r*bin.gain == bin.repeatPair c w w) "pair replay"
  let pair := [t.b false,t.b true]
  let b := counter.read pair - counter.read [t.b false] - counter.read [t.b true]
  demand (T*T + 2*b*b ≤ 8*D*D && twice counter.read left pair == 2*D+2*b)
    "shared mixed response"
  let mut residuals := 0
  for m in [-7,0,7] do
    for n in [-5,0,5] do
      let u := train m (t.a false) ++ train (-n) (t.b false) ++ train (-n) (t.b true)
      let v := train m (t.a true) ++ train (-n) (t.b false) ++ train n (t.b true)
      let x := twice counter.read left u
      let y := twice counter.read right v
      demand (0 ≤ x && 0 ≤ y && x + y == 2*m*m*D + 4*n*n*D - 2*m*n*T) "residual"
      residuals := residuals + 1
  IO.println s!"t={t.t} CHSH={T}/{D} pair replays=24 residuals={residuals}"

def check : IO Unit := do
  for i in [:9] do verify i
  for i in [false,true] do
    for j in [false,true] do
      for w in [[false],[true],[false,true],[true,false,true]] do
        let row := Switch.row i
        demand (twice row.q [] (w.flatMap (row.menu j))*bin.gain ==
          bin.repeatPair (Counter.pr i j) w w) "switch replay"
  let l := Switch.row false
  let r := Switch.row true
  demand (rightTest l [false] == rightTest r [false] &&
          rightTest l [true] == rightTest r [true] &&
          rightTest l [false,true] != rightTest r [false,true]) "right-only distinction"
  for v in [[],[((2,-8),(-3,1))],[((0,1),(2,-7)),((-2,0),(4,8))]] do
    demand (l.q (l.b false ++ v) == l.q (l.b true ++ v) &&
      r.q (r.b false ++ r.b true ++ v) == r.q v) "private future"
  IO.println s!"PR CHSH={score Counter.pr}/8 two-button readings={l.overlap},{r.overlap}"

#eval check
end UHM.BellSweep
