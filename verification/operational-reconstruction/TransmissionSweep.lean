import ActicaInheritanceCases
set_option autoImplicit false

/-! Execute production, including zero delivery. Build both populations
from the returned cells and compare against the reduced transition. -/
namespace UHM.TransmissionSweep
open UHM.Source.Feedback Pool Transmission
open OperationalNetwork.Inquiry Threshold Point

def check (ok : Bool) (why : String) : IO Unit :=
  unless ok do throw (IO.userError why)

def product (r : Rule) (i j resource : Nat) : Option Point :=
  issue (Realization.cert r.law.signal) (Realization.initial r.law.signal)
    (fun _ => resource) i j

def hand (l : Linkage) (i x : Nat) : IO Nat := do
  match product l.rule x (stage i l.high) 1 with
  | some (cell k) =>
    check (k ≥ 0) "stage below ray"
    return k.toNat
  | _ => throw (IO.userError "failed return")

def physical (i : Nat) (xs : List Pair) (vs : List Visit) : IO (List Pair) := do
  let mut next := []
  for x in xs do
    for v in vs do
      for (a,j,l) in [(x.1,i,v.left),(x.2,i+1,v.right)] do
        let p := product v.partner a j 1
        let q := product v.partner j a 1
        check (p.isSome && q.isSome) "missing admissible contact"
        if p == some (cell (j+1)) && q == some (cell (a+1)) then
          next := ((← hand l i x.1),(← hand l i x.2)) :: next
  return next.reverse

def run : IO Unit := do
  let mut contacts := 0
  let mut samples := 0
  for s in [0:3] do
    let routes := [switcher s,crowded s,relay s (fun _ => lasting),relay s (fun _ => idle),
      relay s (fun t => cutoff (s+t+1)),⟨s,fun t => if t = 2 then [] else [reciprocal strictPartner]⟩,
      ⟨s,bypass.visits⟩]
    for e in routes do
      for seed in [fresh s,(s,s),(s+1,s+1)] do
        let mut xs := [seed]
        for t in [0:6] do
          contacts := contacts + 2*xs.length*(e.visits t).length
          xs ← physical (s+t) xs (e.visits t)
          check (xs == population e.visits s seed (t+1)) "lineage divergence"
          samples := samples+1
  for i in [0:16] do
    check ((product strictPartner i i 0).isNone) "false free production"
    check (product strictPartner i i 1 == some (cell (i+1))) "failed self renewal"
  IO.println s!"{contacts} address trials, {samples} whole populations, 32 resource controls"

#eval run
end UHM.TransmissionSweep
