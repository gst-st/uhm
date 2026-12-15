import Lean
import SevenAtlas
set_option autoImplicit false

namespace OperationalNetwork.ChangeSpectrum.Seven

def admissible (h : List Tag) : Bool :=
  h.contains 0 && h.all fun x => !edges.contains x && h.all fun y => h.contains (x ^^^ y)

abbrev Cell := (List Tag × (Nat × Nat)) × Bool
def cell (k : List Tag) : Cell := ((pattern k, summary k), admissible k)

private theorem join {k : List (List Tag)} {c : List Cell} {ks : List (List Tag)} {cs : List Cell}
    (first : k.map cell = c) (tail : ks.map cell = cs) :
    (k ++ ks).map cell = c ++ cs := by rw [List.map_append, first, tail]

private theorem start : ([] : List (List Tag)).map cell = [] := rfl

/- Reflection only proposes values. Both the enumeration and the result
of each row are equality goals rechecked by the kernel. Separating the
closed reductions bounds the live definitional equality cache. -/
open Lean Meta Elab Term in
elab "checkedRows" : term => do
  let mut proof := Lean.mkConst ``start
  for i in [:((kernels.length + 7) / 8)] do
    let k := ((kernels.reverse.drop (8*i)).take 8).reverse
    let lhs ← mkAppM ``List.map #[Lean.mkConst ``cell, toExpr k]
    let eq ← mkEq lhs (toExpr (k.map cell))
    let one ← mkAuxTheorem eq (← mkDecideProof eq)
    proof ← mkAppM ``join #[one, proof]
  return proof

open Lean in
elab "kernelData" : term => return toExpr kernels

open Lean in
elab "rowData" : term => return toExpr (kernels.map cell)

set_option maxRecDepth 4096
set_option maxHeartbeats 12000000

def family : List (List Tag) := kernelData
def checked : List Cell := rowData
theorem frozen : kernels = family := by decide +kernel
theorem certified : family.map cell = checked := checkedRows

#print axioms certified

end OperationalNetwork.ChangeSpectrum.Seven
