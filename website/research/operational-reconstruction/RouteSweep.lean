import ActicaRouteMemory
set_option autoImplicit false

/-! Independent enumeration from the original menus. No expected
correlation is fed into a counter. All scores use integer numerators. -/
namespace UHM.RouteSweep
open OperationalNetwork Bell Plane ActicaBell WordResponse

def requireEq (test : Bool) (message : String) : IO Unit :=
  unless test do throw (IO.userError message)

def raw {A : Type} (menu : List A → Nat) (x y u v : List A) : Counts :=
  ⟨menu (x ++ y),menu (x ++ v),menu (u ++ y),menu (u ++ v),
    Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _,Int.natCast_nonneg _⟩

def dial (m n : Nat) :=
  raw Dial.capacity (List.replicate m true) (List.replicate n true)
      (List.replicate m false) (List.replicate n false)

def checkDial : IO Unit := do
  let mut fair := 0
  let mut top := 0
  let mut bottom := 0
  for s in [:4096] do
    let c : Box := fun i j => dial (if i then s/8%8 else s%8)
      (if j then s/512 else s/64%8)
    let d := (c false false).size
    if d > 0 && (c false true).size == d && (c true false).size == d && (c true true).size == d then
      fair := fair + 1
      if score c == 4*d then top := top + 1
      if score c == -4*d then bottom := bottom + 1
  requireEq (top > 0 && bottom > 0) "dial peaks"
  let u := together Dial.capacity [true] [true] [false] []
  let v := apart Dial.capacity [true] [true] [false] []
  requireEq (u == 1 && v == 4) "dial route"
  IO.println s!"dial combinations=4096 fair={fair} positive={top} negative={bottom} transfer={u}/{v}"

def marks (x y : V) := raw Marks.capacity [x] [y] [(-x.1,-x.2)] [(-y.1,-y.2)]

def checkMarks : IO Unit := do
  for n in [:3] do
    let t := Triangle.series n
    let c := fun i j => marks (t.a i) (t.b j)
    for i in [false,true] do
      for j in [false,true] do
        let d := c i j
        requireEq (d.size == t.D && d.cross == (t.table i j).cross) "pair inventory"
        requireEq ((marks (t.a i) (t.a i)).size == d.size) "balanced"
    requireEq (8*t.D*t.D - score c*score c == 256*t.t*t.t) "deficit"
    IO.println s!"marks t={t.t} CHSH={score c}/{t.D}"
  let x : V := (1,0)
  requireEq ((marks x (2,0)).size == 20 && (marks x x).size == 8) "unequal powers"
  let mut casesChecked := 0
  let mut varied := 0
  let mut saturated := 0
  let opts : List V := [(0,0),(1,0),(0,1),(1,-1),(2,1),(-1,2)]
  for x in opts do
    for y in opts do
      for z in opts do
        for t in opts do
          let c : Box := fun i j => marks (if i then y else x) (if j then t else z)
          let d := Port.denominator c
          if d > 0 then
            let w := Port.weights c
            let k := Port.numerator c w
            requireEq (k*k ≤ 8*d*d) "separate totals"
            casesChecked := casesChecked + 1
            if (c false false).size != (c true false).size ||
               (c false false).size != (c false true).size then varied := varied + 1
            let u := together Marks.capacity [x] [y] [(-y.1,-y.2)] [z,t]
            let v := apart Marks.capacity [x] [y] [(-y.1,-y.2)] [z,t]
            requireEq (u == v) "joint transfer"
            if (c false false).cross == (c false false).size then saturated := saturated + 1
  IO.println s!"nonempty tables={casesChecked} varying totals={varied} first pair perfect positive={saturated}"

def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (words n).flatMap fun w => [false :: w,true :: w]

def checkDebit : IO Unit := do
  let q := volume Debit.capacity
  let c : Box := fun i j => raw Debit.capacity (Ledger.a i).up (Ledger.b j).up
      (Ledger.a i).down (Ledger.b j).down
  let mut count := 0
  for i in [false,true] do
    for j in [false,true] do
      let d := c i j
      requireEq (d.size == 8 && d.left == 4 && d.right == 4) "debit marginals"
      for n in [:7] do
        for w in words n do
          let v := w.flatMap ((Ledger.row i).menu j)
          requireEq (sq q v * bin.gain == bin.repeatPair d w w) "debit replay"
          count := count + 1
  let x := Ledger.a false
  let p := Ledger.prep
  let a := together Debit.capacity p x.up x.down []
  let b := apart Debit.capacity p x.up x.down []
  requireEq (score c == 32 && a == 5 && b == 2) "debit third action"
  IO.println s!"debit CHSH={score c}/8 replayed={count} transfer={a}/{b}"

#eval checkDial
#eval checkMarks
#eval checkDebit
end UHM.RouteSweep
