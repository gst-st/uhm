import ActicaRouting
set_option autoImplicit false
open UHM.Routing

/- No access to the expected tables or the decision about realizability.
Each row specifies a relation on three points and their class labels. -/
def actions (mask : Nat) (labels : List Nat) (xs : List Nat) : List Nat :=
  let P := fun x y : Nat => mask.testBit (3*x+y) = true
  let name := fun x : Nat => labels[x]?.getD 0
  let R : Setoid Nat := ⟨fun x y => name x = name y,fun _ => rfl,Eq.symm,Eq.trans⟩
  letI : DecidableRel P := fun x y => inferInstanceAs (Decidable (mask.testBit (3*x+y) = true))
  letI : DecidableRel R.r := fun x y => inferInstanceAs (Decidable (name x = name y))
  (List.range 3).flatMap fun a => (List.range 3).map fun x => select P R xs a x

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let row ← input.getLine
    if row.isEmpty then break
    let some [r,a,b,c] := (row.trimAscii.toString.splitOn " ").mapM String.toNat?
      | throw (IO.userError "expected relation mask and three labels")
    let one := actions r [a,b,c]
    IO.println (String.intercalate " " ((one [0,1,2] ++ one [2,1,0]).map toString))
