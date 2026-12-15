import ReversibleResponse
set_option autoImplicit false

/-! Use the expanded polynomial on the forward side and the sum of
nonnegative terms from the sharpness proof on the reverse side. -/
namespace UHM.ReversalSweep
open OperationalNetwork.ReversibleResponse.Extension

def choices : List Int := [-1,0,1]
def actions : List Inputs :=
  choices.flatMap fun u => choices.flatMap fun v =>
    choices.map fun w i => if i.val = 0 then u else if i.val = 1 then v else w

def plus (x y : Inputs) : Inputs := fun i => x i + y i
def rev (x : Inputs) : Inputs := fun i => -x i
def forward (x : Inputs) :=
  let u := x 0
  let v := x 1
  let w := x 2
  7 * (u*u+v*v+w*w) - 3 * (u+v+w) + 6 * (u*v+u*w-v*w)

def check (x y z : Inputs) :=
  let predicted := forward (plus x y) + forward (plus x z) -
    2 * forward x - forward y - forward z - forward (plus y z)
  let heldOut := read (rev x) - read (plus (rev x) (plus y z))
  predicted == heldOut

def main : IO Unit := do
  let mut trials := 0
  for x in actions do
    for y in actions do
      for z in actions do
        unless check x y z do
          throw <| IO.userError s!"inverse mismatch: {List.ofFn x}, {List.ofFn y}, {List.ofFn z}"
        trials := trials + 1
  IO.println s!"{trials} signed lattice trials matched"

#eval main
end UHM.ReversalSweep
