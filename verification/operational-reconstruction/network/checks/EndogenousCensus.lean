import EndogenousCarrier
set_option autoImplicit false

/-! Exercise the actual reconstruction functions on every labelled
transition table and binary probe up to four states. -/
open UHM EndogenousFeedback
namespace EndogenousCensus

def table (n code : Nat) (i : Fin (n+1)) : Fin (n+1) :=
  ⟨(code / (n+1)^i.val) % (n+1), Nat.mod_lt _ (Nat.zero_lt_succ _)⟩

def census (n : Nat) : IO Unit := do
  let xs := List.finRange (n+1)
  let bound := xs.foldl (fun a b => a * (b.val+1)) 1
  for code in List.range ((n+1)^(n+1)) do
    let f := table n code
    for mask in List.range (2^(n+1)) do
      let h := fun i : Fin (n+1) => mask.testBit i.val
      let g := late xs f h
      let r := depth xs f g
      let p := OperationalNetwork.scan (fun j => EndogenousPhase.test xs f h (j+1)) (bound-1)
      let mut bits := 0
      for i in xs do
        let some v := EndogenousBit.correction xs f h r (middle f g r i)
          | throw (IO.userError "missing attained history")
        bits := 2*bits + v.toNat
      IO.println s!"{n+1} {code} {mask} {r+1} {p+1} {bits}"

end EndogenousCensus

def main : IO Unit := do
  for n in List.range 4 do EndogenousCensus.census n
