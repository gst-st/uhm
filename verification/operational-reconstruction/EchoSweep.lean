import FiniteEcho
set_option autoImplicit false

/-! Hold out the complete opposite order and every input port. The
prediction reads only three scalar entries. The actual contrast is
assembled in the original alphabet and driven on independent signals. -/
namespace UHM.EchoSweep
open OperationalNetwork.EchoSource
open OperationalNetwork.EchoGroup
open OperationalNetwork.OperatorModel (I)
open OperationalNetwork.WordResponse (effect)
def reference (x : List A) := observe menu.drive (ones I) 0 x

/-- Predict from support alone. No double pass or opposite order
is used to pick the input, the pair or its destinations. -/
def destinations (a : A) (i : I) : List I :=
  ports.filter (fun j => menu.run a (pulse i) j != 0)

def fork (a b : A) (i : I) : Bool :=
  (destinations a i).any fun j =>
    (destinations b i).any fun k => j != i && k != i && k != j

def check : IO Unit := do
  let mut forks := 0
  let mut live := 0
  let mut quiet := 0
  let mut checks := 0
  let mut reversed := 0
  for a in labels do
    for b in labels do
      let predicted := determinant reference a b
      let z := menu.wiring.turn [a] [b]
      let inv := menu.wiring.turn [b] [a]
      let mirror := menu.wiring.turn [back a] [back b]
      let negative := effect reference mirror (z.map back)
      unless predicted ≥ 0 && negative == -2*predicted do
        throw <| IO.userError "incorrect handedness"
      if predicted > 0 then live := live + 1
      else quiet := quiet + 1
      if negative < 0 then reversed := reversed + 1
      for i in ports do
        unless fork a b i == decide (predicted > 0) do
          throw <| IO.userError "routing disagrees with pair measurement"
        if fork a b i then
          forks := forks + 1
          let ab := menu.link a b
          let ba := menu.link b a
          let rest := ports.filter fun j =>
            j != i && !(destinations a i).contains j && !(destinations b i).contains j
          unless rest.length == 1 && destinations ab i == rest && destinations ba i == rest &&
              rest.all (fun j => menu.run ab (pulse i) j == -menu.run ba (pulse i) j) do
            throw <| IO.userError "wrong cascade destination or sign"
          unless reference [a] == 4 && reference [b] == 4 && reference [a,b] == 8 &&
              reference z == 64 do
            throw <| IO.userError "routing failed to predict double-pass readings"
        for n in [-3,0,1,2,5] do
          let v := fun j : I => if j = i then n else (j.val : Int) - 2
          unless observe menu.drive v i z == n*predicted do
            throw <| IO.userError "wrong double-pass response"
          for k in ports do
            let p := menu.drive [a] (menu.drive [b] v) k
            let r := menu.drive [b] (menu.drive [a] v) k
            unless menu.drive z v k == p-r && menu.drive inv v k == r-p do
              throw <| IO.userError "compiled word disagrees with raw cascade"
            checks := checks + 1
  IO.println s!"Routing tests: {forks} forks for {ports.length * labels.length^2} input/pair combinations"
  IO.println s!"Order tests: {live} live, {quiet} quiet, {reversed} signed reversals, {checks} port comparisons"

#eval check
end UHM.EchoSweep
