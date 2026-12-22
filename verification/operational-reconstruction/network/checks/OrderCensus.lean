import OrderDynamics
set_option autoImplicit false

/-! Enumerate every stationary selector on labelled states. A sensor
restricts which selectors are constant on its fibres. The independent
checker computes the target partition and tests all binary sensors. -/
open UHM.OrderFeedback OperationalNetwork.Bell
namespace OrderCensus

def table (n code : Nat) (i : Fin (n+1)) : Fin (n+1) :=
  ⟨(code / (n+1)^i.val) % (n+1), Nat.mod_lt _ (Nat.zero_lt_succ _)⟩

def census (n : Nat) (permutationsOnly : Bool) : IO Unit := do
  let xs := List.finRange (n+1)
  let tables := (List.range ((n+1)^(n+1))).filter fun a =>
    !permutationsOnly || (xs.map (table n a)).eraseDups.length == n+1
  for i in tables do
    for j in tables do
      let act := order (table n i) (table n j)
      for mask in List.range (2^(n+1)) do
        let choose := fun x : Fin (n+1) => mask.testBit x.val
        let out := orbit (loop act id choose) n
        let code := xs.foldl (fun r x => r * (n+1) + (out x).val) 0
        IO.println s!"{n+1} {i} {j} {mask} {code}"

end OrderCensus

def main : IO Unit := do
  OrderCensus.census 1 false
  OrderCensus.census 2 false
  OrderCensus.census 3 true
