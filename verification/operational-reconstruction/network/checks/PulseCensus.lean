import PulseMechanism
set_option autoImplicit false

/-! Compute the two maximal private moduli on every strongly connected
labelled table through three states. Check every choice of basepoint. -/
open UHM.PulseOrigin UHM.PulseCounter

namespace PulseCensus
def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [] :: (words n).flatMap fun w => [false::w,true::w]

def table (n code : Nat) (i : Fin (n+1)) : Fin (n+1) :=
  ⟨(code / (n+1)^i.val) % (n+1), Nat.mod_lt _ (Nat.zero_lt_succ _)⟩

def census (n : Nat) : IO Unit := do
  let xs := List.finRange (n+1)
  for j in List.range ((n+1)^(n+1)) do
    for k in List.range ((n+1)^(n+1)) do
      let P := fun i : Bool => if i then table n k else table n j
      let path := fun x y => ((words n).find? fun w => run P x w == y).getD []
      for s in xs do
        let go := path s
        let back := fun x => path x s
        if h : go s = [] ∧ (∀ x, run P s (go x) = x) ∧ (∀ x, run P x (back x) = s) then
          let r : Routes P s := ⟨go,back,h.1,h.2.1,h.2.2⟩
          let labels := [false,true]
          let d := fun i => modulus r i xs labels
          let q := joint r xs labels
          let code := xs.foldl (fun a x => (a*d false + q x false)*d true + q x true) 0
          IO.println s!"{n+1} {j} {k} {s.val} {d false} {d true} {code}"

end PulseCensus

def main : IO Unit := do
  for n in List.range 3 do PulseCensus.census n
