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

def positive (data : Array (Array Int)) (n : Nat) : Except String Bool := do
  unless n > 0 && data.size == n && data.all (fun row => row.size == n) do
    throw "wrong Gram dimension"
  let mut mat := data
  let mut prev : Int := 1
  for k in [:n] do
    let pivot := mat[k]![k]!
    if pivot ≤ 0 then return false
    for i in [k+1:n] do
      let mut row := mat[i]!
      for j in [k+1:i+1] do
        let num := pivot*row[j]! - row[k]!*mat[j]![k]!
        if num % prev != 0 then throw "inexact elimination"
        row := row.set! j (num/prev)
      mat := mat.set! i row
    prev := pivot
  return true

def above (cols : Array Column) (num den : Int) : Except String Bool :=
  positive (cols.map fun u => cols.map fun v =>
    den^2 * (dot u.a v.a + dot u.b v.b) - 2*num^2*dot u.z v.z) 28

/- Dual test on all 14+14 coordinates of the two pair kernels.
Check dimension, independence and balance of the alternating transversals. -/
def pairBasis : Except String (Array Vec) := do
  let rows : Array Vec := Array.ofFn fun e t => if hits (e : Fin 21) t then 1 else 0
  unless ← positive (rows.map fun x => rows.map (dot x)) 21 do throw "dependent pair rows"
  let mut vs : Array Vec := #[]
  for t in axes 35 do
    let (i,j,k) := triple t
    if i.val ≥ 1 && j.val ≥ 3 && k.val ≥ 5 then
      let rest := (axes 7).filter fun u => !has t u
      let val (b : Fin 35) (u : Fin 7) : Int := if has b u then 1 else 0
      let v : Vec := fun b => (val b i - val b rest[0]!) *
        (val b j - val b rest[1]!) * (val b k - val b rest[2]!)
      unless (axes 21).all (fun e => pairSum v e == 0) do throw "nonzero pair sums"
      vs := vs.push v
  unless ← positive (vs.map fun x => vs.map (dot x)) 14 do throw "incomplete pair basis"
  return vs

structure Trial where
  z : Vec
  sign : Int
  left : Table
  middle : Table
  right : Table

def trial (p m q : Row) (v : Vec) (s : Int) : Except String Trial := do
  let mut d := 1
  for t in axes 35 do
    if v t != 0 then
      for r in [p,m,q] do
        d := Nat.lcm d (total r * mass r t).natAbs
  if d == 0 then throw "zero denominator"
  let z := fun t => (d : Int) * v t
  let image (r : Row) : Except String Table := do
    let mut out := #[]
    for t in axes 35 do
      let den := total r * mass r t
      unless den > 0 && z t % den == 0 do throw "inexact response"
      out := out.push (z t / den)
    let nums := out
    let table := Array.ofFn fun e => r (pair e).1 * r (pair e).2 *
      pairSum (fun t => nums[t.val]!) e
    return fun e => table[e.val]!
  return ⟨z, s, ← image p, ← image m, ← image q⟩

def residual (x y : Vector Int 7) : Except String Unit := do
  let p : Row := x.get
  let q : Row := y.get
  unless total p == 10^11 && total q == total p && x.all (· > 0) && y.all (· > 0) do
    throw "invalid control segment"
  let m : Row := fun i => 617921*p i + 382079*q i
  let vs ← pairBasis
  let mut cols : Array Trial := #[]
  for (r,s) in [(p,1),(q,-1)] do
    for v in vs do
      cols := cols.push (← trial p m q (fun t => mass r t * v t) s)
  let form (a : Int) := cols.map fun u => cols.map fun v =>
    let energy := 20251*dot u.left v.left + 1000000*dot u.middle v.middle +
      16534*dot u.right v.right
    u.sign*v.sign*10^20*energy - 1036785*a^2*dot u.z v.z
  unless ← positive (form 6813223) 28 do throw "dual separation failed"
  if ← positive (form 6813300) 28 then throw "inconsistent upper bound"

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
  IO.ofExcept (residual
    #v[1026555970,2479789908,6038791953,10822018521,11364992600,14556049703,53711801345]
    #v[10736302640,8314154595,6355127990,31336563897,20090024829,9138977754,14028848295])
  IO.println "Residual separator verified on both pair kernels."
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
