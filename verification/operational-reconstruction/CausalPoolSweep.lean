import ActicaCausalControls
set_option autoImplicit false

/-! Executable refinement check. Use raw production for both the controller
and the environment, then compare to the compressed population law. -/
namespace UHM.CausalPoolSweep
open UHM.Source.Feedback
open UHM.Source.Feedback.Pool
open OperationalNetwork.Inquiry.Threshold Point

def check (ok : Bool) (why : String) : IO Unit :=
  unless ok do throw (IO.userError why)

def raw (r : Rule) (s : Nat) (b p : Bool) (t : Nat) : IO Nat := do
  let v : Option Point := bench (Realization.cert r.law.signal)
    (Realization.initial r.law.signal) (stage s p) (stage s b) t
  match v with
  | some (cell i) =>
    check (i ≥ 0) "outside ray"
    return i.toNat
  | _ => throw (IO.userError "missing controller production")

def product (q : Rule) (i j : Nat) : Option Point :=
  callAt (Realization.cert q.law.signal) (Realization.initial q.law.signal) i j

def contact (q : Rule) (i j : Nat) :=
  product q i j == some (cell (j+1)) && product q j i == some (cell (i+1))

def run : IO Unit := do
  let rules := [idle,lasting,cutoff 1,cutoff 3,strictPartner,⟨pulse,pulseMotion.toLocal⟩]
  let mut probes := 0
  let mut comparisons := 0
  for s in [0:3] do
    let mut counts := rules.map fun r => (r,1,1)
    for t in [0:6] do
      let mut next := []
      let predicted := evolve rules s (t+1)
      for (r,a,b) in counts do
        let mut children := #[]
        for orientation in [false,true] do
          let mut perParent := 0
          for p in [false,true] do
            let i ← raw r s orientation p t
            check (i == offer r s orientation p t) "signal mismatch"
            let j := stage s p + t
            for (q,l,h) in counts do
              let ok := contact q i j
              check (ok == (slot q i j == 1)) "reciprocal match"
              if ok then perParent := perParent+l+h
              probes := probes+1
          let offspring := (if orientation then b else a) * perParent
          check (offspring == predicted.read r orientation) "lineage count"
          comparisons := comparisons+1
          children := children.push offspring
        next := (r,children[0]!,children[1]!) :: next
      counts := next.reverse
  IO.println s!"{probes} reciprocal contacts, {comparisons} inherited counts"
  for t in [0:6] do
    let xs := [lasting,idle]
    IO.println s!"t={t} persistent={census xs 0 lasting t} erased={census xs 0 idle t}"

#eval run
end UHM.CausalPoolSweep
