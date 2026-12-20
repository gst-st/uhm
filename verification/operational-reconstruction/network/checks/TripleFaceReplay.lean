import TripleBase

/-! Independent finite check of the separately affine trace obstruction.
No input, floating point, or externally supplied orbit partition. -/
set_option autoImplicit false
open UHM.Triples
namespace FaceReplay

abbrev Coord := Nat × Nat × Nat
abbrev Matrix := Array (Array Int)

def bit (i : Nat) := 1 <<< i
def mask (b : Fin 35) := total fun i => if has b i then bit i.val else 0
def masks : Array Nat := ((List.finRange 35).map mask).toArray
def card (b : Nat) : Nat := (List.range 7).countP fun i => b &&& bit i != 0

def exchange (k : Nat) (x : Coord) : Coord :=
  let swap := fun i => if i == k then k+1 else if i == k+1 then k else i
  let b := x.2.2
  let c := bit k ||| bit (k+1)
  (swap x.1,swap x.2.1,if b &&& c == 0 || b &&& c == c then b else b ^^^ c)

/-- Enumerate each orbit by the adjacent transpositions of its blocks. -/
def partition (moves : List Nat) : IO (Array (Array Coord)) := do
  let mut seen : Std.HashSet Coord := {}
  let mut out := #[]
  for i in [:7] do
    for j in [:7] do
      for b in masks do
        let x := (i,j,b)
        if seen.contains x then continue
        let mut orbit := #[x]
        seen := seen.insert x
        for _ in [:24] do
          let old := orbit.size
          for y in orbit do
            for k in moves do
              let t := exchange k y
              if !seen.contains t then
                orbit := orbit.push t
                seen := seen.insert t
          if old == orbit.size then break
        for y in orbit do
          for k in moves do
            unless orbit.contains (exchange k y) do throw (IO.userError "orbit not closed")
        out := out.push orbit
  unless seen.size == 1715 do throw (IO.userError "incomplete orbit cover")
  return out

/-- A five-set contributes one product for every shared active edge. -/
def gram : Matrix := Id.run do
  let mut result := Array.replicate (7*128) (Array.replicate (7*128) (0:Int))
  let counts := (Array.range 128).map card
  for b in masks do
    for c in masks do
      for s in [:128] do
        if counts[s]! != 5 then continue
        let n := counts[b &&& c &&& s]!
        if n < 2 then continue
        let w : Int := (n*(n-1)/2)*(6/counts[b &&& s]!)*(6/counts[c &&& s]!)
        for i in [:7] do
          if bit i &&& s == 0 then continue
          let r := 128*i+b
          let mut row := result[r]!
          result := result.set! r #[]
          for k in [:7] do
            if bit k &&& s == 0 then continue
            row := row.modify (128*k+c) (· + w)
          result := result.set! r row
  return result

def entry (x y : Coord) : Int :=
  let (i,j,b) := x
  let (k,l,c) := y
  let h : Int := if i == k then 15 else 10
  let g : Int := if j == l then 15 else 10
  let z : Int := if i == k && j == l then card (b &&& c) else 0
  let w := gram[128*i+b]![128*k+c]!*g + gram[128*j+b]![128*l+c]!*h
  let m := if b == c then h*g else 0
  1000000*(100*(w + 1000000*z) - 18*m)

def eliminate (matrix : Matrix) : IO Unit := do
  let mut a := matrix
  let n := a.size
  for i in [:n] do
    for j in [:i] do
      unless a[i]![j]! == a[j]![i]! do throw (IO.userError "asymmetry")
  let mut least := a[0]![0]!
  for k in [:n] do
    let v := a[k]!
    let p := v[k]!
    unless p > 0 do throw (IO.userError s!"nonpositive pivot at {k}")
    least := min least p
    let m : Int := ↑(n-k-1)
    for i in [k+1:n] do
      let mut row := a[i]!
      a := a.set! i #[]
      for j in [i:n] do
        let u := row[j]! - v[i]!*v[j]! / p
        row := row.set! j (if i == j then u-m else u)
      a := a.set! i row
  IO.println s!"{n} positive pivots, minimum {least}"

def check (moves : List Nat) : IO Unit := do
  let groups ← partition moves
  eliminate (groups.map fun u => groups.map fun v =>
    (u.size : Int) * v.foldl (fun sum y => sum + entry u[0]! y) 0)

/-- Direct evaluation at the midpoints of uniform prefixes. D only
clears fractions. Verify every division, including the fixed shot. -/
def ordered : IO Unit := do
  let d : Int := 11179629901440
  unless d % 21 == 0 do throw (IO.userError "uniform denominator")
  let mut g := Array.replicate 245 (Array.replicate 245 (0:Int))
  for i in [:7] do
    for j in [i:7] do
      let q := fun k : Fin 7 =>
        (if k.val ≤ i then j+1 else 0) + (if k.val ≤ j then i+1 else 0)
      let size := total q
      unless size == 2*(i+1)*(j+1) do throw (IO.userError "prefix mass")
      let mut cols := #[]
      for b in List.finRange 35 do
        let mut col := #[]
        for e in List.finRange 21 do
          let num := d * q (pair e).1 * q (pair e).2
          let den : Int := ↑(size * mass q b)
          if hits e b && num != 0 then
            unless den > 0 && num % den == 0 do throw (IO.userError "midpoint denominator")
            col := col.push (num / den)
          else
            col := col.push 0
        cols := cols.push col
      for b in [:35] do
        for c in [:35] do
          let n := card (masks[b]! &&& masks[c]!)
          let mut value : Int := (d/21)^2 * ↑(n*(n-1)/2)
          for e in [:21] do
            value := value + cols[b]![e]!*cols[c]![e]!
          let v := 1250^2*value - (if b == c then 2*d^2 else 0)
          for s in [i,j] do
            for t in [i,j] do
              g := g.modify (35*s+b) fun row => row.modify (35*t+c) (· + v)
          if i == j then
            g := g.modify (35*i+b) fun row =>
              row.modify (35*i+c) (· + (1250*d)^2 * (n:Int))
  eliminate g

end FaceReplay

def main : IO Unit := do
  FaceReplay.check [0,2,3]
  FaceReplay.check [0,1,2]
  FaceReplay.ordered
