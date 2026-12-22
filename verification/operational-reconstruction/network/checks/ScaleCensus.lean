import ScaleWitness
set_option autoImplicit false

/-! Feed the verified decision procedure every ordered pair of maps on
a labelled carrier. Digit i of a base-n table gives the image of i. -/
open UHM.ScaleTail
namespace ScaleCensus

def table (n code : Nat) (i : Fin (n+1)) : Fin (n+1) :=
  ⟨(code / (n+1)^i.val) % (n+1), Nat.mod_lt _ (Nat.zero_lt_succ _)⟩

def menu : Menu Bool := ⟨[false,true],by decide⟩

def census (n : Nat) : IO Unit := do
  let rows := List.range ((n+1)^(n+1))
  for i in rows do
    for j in rows do
      let action := fun b : Bool => table n (if b then j else i)
      let verdict := menu.verdict action (List.finRange (n+1))
      IO.println s!"{n+1} {i} {j} {verdict}"

end ScaleCensus

def main : IO Unit := do
  ScaleCensus.census 1
  ScaleCensus.census 2
