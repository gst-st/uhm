import ActicaRegister
set_option autoImplicit false

/-! Independent finite controls. Use raw two-sided translation tables,
not the short-test reduction, to check the compiler and its obstruction. -/
namespace UHM.InquirySweep
open OperationalNetwork.Actica OperationalNetwork.Actica.SingleRun
open OperationalNetwork.Actica.SingleRun.Inquiry

def direct {A B : Type} [DecidableEq B] (G : Arena A) (f : A → B) (x y : A) :=
  G.names.all fun a => G.names.all fun b =>
    decide (f (G.mul a (G.mul x b)) = f (G.mul a (G.mul y b)))

def check {A B : Type} [DecidableEq B] (G : Arena A) (f : A → B)
    (p : Plan A B (List B)) : Bool :=
  let runs := G.names.map fun x => (x,answer G f p x,endState G f p x)
  runs.all fun (x,u,z) => direct G f z x && runs.all fun (y,v,_) =>
    decide (u = v) == direct G f x y

def controls : IO Unit := do
  let G := SquareMotion.G
  let xs := G.names
  let mut count := 0
  for mask in [:2^xs.length] do
    let r := fun x : SquareMotion.State => mask.testBit (x.2.val + if x.1 then 4 else 0)
    let law := xs.all fun x => xs.all fun y =>
      xs.any (fun a => r (G.mul a x) != r (G.mul a y)) ||
        !(direct G r (G.mul x x) (G.mul y y)) || direct G r x y
    unless law == (obstructionAt G r).isNone do
      throw (IO.userError s!"reversal mismatch at {mask}")
    if law then
      unless check G r (cycle G r) do throw (IO.userError s!"unrestored report at {mask}")
      count := count + 1
  IO.println s!"square: {count}/{2^xs.length} binary sensors passed scan-square and full return"
  let r := fun x : SquareMotion.State => x.2
  unless (obstructionAt G r).isSome && (synthesize G r 1).isNone do
    throw (IO.userError "expected a false negative for scan-square and insufficient depth one")
  let some p := synthesize G r 2 | throw (IO.userError "missing adaptive protocol")
  unless check G r p do throw (IO.userError "bad adaptive report or return")
  IO.println "square image: adaptive identification in two moves plus repair"

open SignTrap in
def traps : IO Unit := do
  let readings := (G.names.map read).eraseDups
  unless readings.length == 12 do throw (IO.userError "missing fibres")
  for b in readings do
    let fibre := G.names.filter fun x => read x == b
    unless fibre.length == 9 do throw (IO.userError "bad fibre")
    for a in G.names do
      let moved := fibre.map (G.mul a)
      unless moved.eraseDups.length == 9 && (moved.map read).eraseDups.length == 1 do
        throw (IO.userError "translation split or collapsed a fibre")
    let points := (fibre.map square).eraseDups
    let outcomes := (points.map read).eraseDups
    let expected := if b.1 == neutral then (9,1) else (3,3)
    unless (points.length,outcomes.length) == expected do
      throw (IO.userError "unexpected square image")
  unless G.names.all (fun x => G.names.all fun y => x == y || !direct G read x y) do
    throw (IO.userError "indistinguishable by fresh translation tests")
  IO.println "sign action: 108 singletons with fresh trials, 12 fibres of nine, square images 9/1 or 3/3"

#eval controls
#eval traps
end UHM.InquirySweep
