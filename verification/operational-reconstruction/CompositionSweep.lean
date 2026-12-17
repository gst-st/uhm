import ActionMeter
import ObserverCalibration
import InteractionBound
set_option autoImplicit false

/-! Independent finite controls. The prediction table is physically
restricted to words of length at most two. Longer readings are computed
only on the scoring side. -/
namespace UHM.CompositionSweep
open OperationalNetwork OperationalNetwork.WordResponse

section Support
open InferredLocality ActionLocality

def inventory : Sweep Bool Unit Bool where
  probes := [false,true]
  commands := [()]
  values := [false,true]
  base := false
  allProbes := by intro i;cases i <;> decide
  allCommands := by intro a; cases a;decide
  allValues := by intro i;cases i <;> decide

-- Two bits represented by a number. Reconstruct from writes, then
-- compare with the result of flipping just one bit in the raw input.
def put (i v : Bool) (x : Nat) :=
  if i then 2 * v.toNat + x % 2 else 2 * (x/2) + v.toNat

def gate (code : Nat) (_ : Unit) (x : Nat) := (code / (4^x)) % 4

def bit (x : Nat) (i : Bool) := x.testBit i.toNat

def checkGates : IO Unit := do
  let mut tested := 0
  for code in List.range 256 do
    for seed in List.range 4 do
      for i in inventory.probes do
        let row := graph inventory put seed (gate code) i
        for j in inventory.probes do
          let actual := (List.range 4).any fun x =>
            bit (gate code () x) j != bit (gate code () (x ^^^ 2^i.toNat)) j
          unless row.contains j == actual do
            throw <| IO.userError s!"support mismatch: {code} {seed} {i} {j}"
          tested := tested+1
  IO.println s!"{tested} support tests across all 256 two-bit maps"

end Support

abbrev Act := Int × Int
def alphabet : List Act := [(1,0),(-1,0),(0,1),(0,-1)]

def words : Nat → List (List Act)
  | 0 => [[]]
  | n+1 => (words n).flatMap fun w => alphabet.map (· :: w)

-- Three related detectors. Two differ by a change of units and linear
-- drift. The third reverses only the second coordinate.
def raw (k : Int) (flip : Bool) (w : List Act) : Int :=
  let x := (w.map Prod.fst).sum
  let v := (w.map Prod.snd).sum
  let y := if flip then -v else v
  let a := 2*x-y
  let b := x+y
  k*(a*a+b*b) + (4-k)*x + (1+k)*y

-- Read only the calibration rows. All generated commands are in the
-- alphabet. A missing row is a failed experiment.
def samples := (words 0 ++ words 1 ++ words 2).map (fun w => (w, raw 1 false w))
def trained (w : List Act) :=
  match samples.lookup w with
  | some r => r
  | none => panic! "probe outside the calibration table"

def checkMeter : IO Unit := do
  let mut held := 0
  let mut different := 0
  for length in [3,4,5,6] do
    for w in words length do
      unless predict trained w == raw 1 false w do
        throw <| IO.userError s!"forecast mismatch at {w}"
      let h := w.take (length/2)
      let t := w.drop (length/2)
      let d := separation (raw 1 false) h t
      unless separation (raw 3 false) h t == 3*d do
        throw <| IO.userError s!"calibration mismatch at {w}"
      if separation (raw 1 true) h t != d then different := different + 1
      held := held + 1
  unless alphabet.all (fun a => sq (raw 1 false) [a] == sq (raw 1 true) [a]) && different > 0 do
    throw <| IO.userError "bad single-probe control"
  IO.println s!"{held} held-out words, {different} separations changed by the reflection"

def checkUnits : IO Unit := do
  let mut tested := 0
  for x in List.range 10 do
    for y in List.range 80 do
      let result := ObserverCalibration.Controls.run ⟨x+1,by omega⟩ ⟨y+1,by omega⟩
      let closed := y+1 == 6*(x+1)
      let metric := y+1 ≤ 8 && y+1 ≥ 4
      let expected : ObserverCalibration.Verdict :=
        if !closed then .conflict else if metric then .accepted else .brokenTriangle
      unless result = expected do throw <| IO.userError s!"calibration mismatch: {x+1}, {y+1}"
      tested := tested+1
  IO.println s!"{tested} three-observer calibrations"

-- An independent three-axis meter. The predicted mass and load use
-- only readings. The oracle counts coincidences of axes directly.
def energy (w : List (Fin 3 × Bool)) : Int :=
  ([0,1,2] : List (Fin 3)).map (fun i =>
    let z : Int := (w.map fun (j,b) => if i = j then (if b then 1 else -1) else 0).sum
    z*z) |>.sum

def probes : Nat → List (List (Fin 3 × Bool))
  | 0 => [[]]
  | n+1 => (probes n).flatMap fun w => ([0,1,2] : List (Fin 3)).flatMap fun j =>
      [(j,true)::w,(j,false)::w]

def checkSpread : IO Unit := do
  let x : List (Fin 3 × Bool) := [(0,true),(1,true),(2,false)]
  let mut total := 0
  let mut sharp := 0
  for w in probes 3 ++ probes 4 do
    let ys := w.map (fun a => [a])
    let d : Int := (w.map fun a => (w.countP fun b => a.1 == b.1 : Nat)).sum
    let m := mass energy x ys
    let e := load energy ys
    unless m == 2 * (w.length : Int) && e == 2*d && m*m ≤ 6*e do
      throw <| IO.userError s!"bad interaction estimate at {w}"
    let tight := m*m == 6*e
    unless tight == ((w.map Prod.fst).eraseDups.length == w.length) do
      throw <| IO.userError s!"bad equality test at {w}"
    if tight then sharp := sharp+1
    total := total+1
  IO.println s!"{total} signed probe families, {sharp} saturate the bound"

#eval checkSpread
#eval checkGates
#eval checkMeter
#eval checkUnits
end UHM.CompositionSweep
