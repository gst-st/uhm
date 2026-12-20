import TripleBase

/-! Direct 28-dimensional test for unequal preparation counts.
Construct and verify a tangent basis before clearing denominators.
The Python test instead uses a bordered matrix on 35 unknown weights. -/
set_option autoImplicit false
open UHM.Triples
namespace CountReplay
abbrev Row := Fin 7 → Int
abbrev Vec := Fin 35 → Int
abbrev Table := Fin 21 → Int
def axes (n : Nat) := List.finRange n

def cyclic (i : Fin 7) (b : Fin 35) :=
  has b i && has b (i+1) && has b (i+2)

def basis : Except String (Array Vec) := do
  let free := (axes 35).filter fun b => !(axes 7).any (fun i => cyclic i b)
  unless free.length == 28 do throw "wrong tangent dimension"
  let mut out := #[]
  for b in free do
    let z : Vec := fun t =>
      if t == b then 1
      else total fun i =>
        if cyclic i t then
          (if has b (i+3) then (1:Int) else 0) + (if has b (i+6) then 1 else 0) - 1
        else 0
    for i in axes 7 do
      unless (total fun t => if has t i then z t else 0) == 0 do throw "unbalanced perturbation"
    for t in free do
      unless z t == (if b == t then 1 else 0) do throw "dependent perturbations"
    out := out.push z
  return out

structure Column where
  z : Vec
  a : Table
  b : Table

def column (p q : Row) (z : Vec) : Except String Column := do
  let mut scale : Nat := 1
  for r in [p,q] do
    for t in axes 35 do
      if z t != 0 then
        scale := Nat.lcm scale ((total r)*(mass r t)).natAbs
  if scale == 0 then throw "zero column scale"
  let v := fun t => (scale:Int)*z t
  let response := fun (r : Row) => do
    for t in axes 35 do
      unless v t % (total r * mass r t) == 0 do throw "inexact row scaling"
    return fun e => r (pair e).1 * r (pair e).2 *
      pairSum (fun t => v t / (total r * mass r t)) e
  return ⟨v, ← response p, ← response q⟩

def dot {n : Nat} (a b : Fin n → Int) : Int := total fun i => a i*b i

def above (cols : Array Column) (num den : Int) : Except String Bool := do
  let mut mat := cols.map fun u => cols.map fun v =>
    den^2 * (dot u.a v.a + dot u.b v.b) - 2*num^2*dot u.z v.z
  let mut prev : Int := 1
  for k in [:28] do
    let pivot := mat[k]![k]!
    if pivot ≤ 0 then return false
    for i in [k+1:28] do
      let mut row := mat[i]!
      for j in [k+1:i+1] do
        let num := pivot*row[j]! - row[k]!*mat[j]![k]!
        if num % prev != 0 then throw "inexact elimination"
        row := row.set! j (num/prev)
      mat := mat.set! i row
    prev := pivot
  return true

def check (x y : Vector Int 7) (low den : Int) : Except String (Int × Int) := do
  let p : Row := x.get
  let q : Row := y.get
  unless x.toList.all (· > 0) && y.toList.all (· > 0) && low > 0 && den > 0 do
    throw "invalid design"
  let cols ← (← basis).mapM (column p q)
  unless ← above cols low den do throw "lower endpoint failed"
  if ← above cols (low+1) den then throw "upper endpoint failed"
  return (total p,total q)

end CountReplay
open CountReplay
def main : IO Unit := do
  let old ← IO.ofExcept (check
    #v[1000647599,2417204597,5886384013,10548890786,11078161207,14188681920,52356214823]
    #v[10465338221,8104320709,6194736320,30545686995,19582989764,8908326857,13674786079]
    499436892314931930676186 (10^27))
  let fresh ← IO.ofExcept (check
    #v[770513363,1861283075,4532602228,8122800988,8530346995,10925493670,40315055153]
    #v[8058464279,6240446084,4770038033,23520628029,15079190002,6859542634,10529786315]
    499436892314931930773449196 (10^30))
  unless fresh.1 < old.1 && fresh.2 < old.2 && (499436892314931930676187:Int)*1000 < 499436892314931930773449196 do
    throw (IO.userError "no strict improvement")
  IO.println s!"Both exact intervals verified. Totals {old} and {fresh}."
