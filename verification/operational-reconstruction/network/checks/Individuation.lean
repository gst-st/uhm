import ActicaIndividuationBus
import ActicaIndividuationRepair
import ActicaIndividuationOrigin
import ActicaIndividuationLinear
import ActicaIndividuationDecision
import ActicaIndividuationRole
set_option autoImplicit false

/-! Exercise the actual shared signal at packet boundaries. Independently
advance the two phases one pulse at a time, including the inactive
one-phase cases. Test local control separately from cross influence. -/
namespace IndividuationChecks
open UHM.IndividuationBus

def recover (x : Nat) := if x == 0 then 0 else 1

def direct (m n a b : Nat) (start : Phases) : Phases := Id.run do
  let mut (x,y) := start
  for _ in [:max m n] do
    let ticks := (if x == 0 then 0 else a) + (if y == 0 then 0 else b)
    for _ in [:ticks] do
      x := if x+1 == m then 0 else x+1
      y := if y+1 == n then 0 else y+1
  return (x,y)

/-- With the other transmitter silent, test each target both by
enumerating packet sizes and by sending unit requests until arrival. -/
def classes (p : Pair) (side : Bool) : IO Nat := do
  let cell := if side then p.2 else p.1
  let k := cell.period
  let d := Nat.gcd k cell.gain
  let mut tested := 0
  for x in [:k] do
    let reached := (List.range k).map fun i =>
      if side then (packet p (0,x) 0 i).2 else (packet p (x,0) i 0).1
    for y in [:k] do
      let stop := request y
      let last := if side then (iterate (cycle p (fun _ => 0) stop) (0,x) k).2
        else (iterate (cycle p stop (fun _ => 0)) (x,0) k).1
      let possible := x%d == y%d
      unless reached.contains y == possible && (last == y) == possible do
        throw <| IO.userError s!"target side={side} period={k} gain={cell.gain} x={x} y={y}"
      tested := tested + 1
  return tested

/-- Changing the number of intact packets has no effect on the other
receiver after tuning. Adding or losing one elementary pulse is different. -/
def errors (m n : Nat) : IO Nat := do
  let p := tune m n
  unless p == (⟨m,n⟩,⟨n,m⟩) do throw <| IO.userError s!"tuning {m} {n}"
  let mut tested := 0
  for x in [:m] do
    for y in [:n] do
      let base := packet p (x,y) 1 1
      unless (packet p (x,y) 1 2).1 == base.1 && (packet p (x,y) 2 1).2 == base.2 do
        throw <| IO.userError s!"extra packet {m} {n} {x} {y}"
      for add in [false,true] do
        let badL := packet (⟨m,if add then n+1 else n-1⟩,p.2) (x,y) 1 1
        let badR := packet (p.1,⟨n,if add then m+1 else m-1⟩) (x,y) 1 1
        unless (badL.2 == base.2) == (n == 1) && (badR.1 == base.1) == (m == 1) do
          throw <| IO.userError s!"pulse error {m} {n} {x} {y} add={add}"
        tested := tested + 2
  return tested

def bus : IO Unit := do
  let mut settings := 0
  let mut silent := 0
  let mut packets := 0
  let mut starts := 0
  let mut restored := 0
  let mut targets := 0
  let mut faults := 0
  let mut trivial := 0
  for m in [1:9] do
    for n in [1:9] do
      faults := faults + (← errors m n)
      for a in [1:n+2] do
        for b in [1:m+2] do
          let p : Pair := (⟨m,a⟩,⟨n,b⟩)
          let d := Nat.gcd m a
          let e := Nat.gcd n b
          let mut privateL := true
          let mut privateR := true
          let mut allL := true
          let mut allR := true
          targets := targets + (← classes p false) + (← classes p true)
          for x in [:m] do
            for y in [:n] do
              let z := (x,y)
              for i in [:3] do
                for j in [:3] do
                  let obs := packet p z i j
                  let l := obs.1 == (packet p z i 0).1
                  let r := obs.2 == (packet p z 0 j).2
                  unless obs == ((x+a*i+b*j)%m,(y+a*i+b*j)%n) &&
                      l == (b*j%m == 0) && r == (a*i%n == 0) do
                    throw <| IO.userError s!"packet {m} {n} {a} {b} {z} {i} {j}"
                  privateL := privateL && l
                  privateR := privateR && r
                  packets := packets + 1
              let time := max m n
              let l := (iterate (cycle p recover (fun _ => 0)) z time).1
              let r := (iterate (cycle p (fun _ => 0) recover) z time).2
              let both := iterate (cycle p recover recover) z time
              unless (l == 0) == (x%d == 0) && (r == 0) == (y%e == 0) &&
                  both == direct m n a b z do
                throw <| IO.userError s!"feedback {m} {n} {a} {b} {z} {both}"
              if b%m == 0 && both.1 != l || a%n == 0 && both.2 != r then
                throw <| IO.userError s!"peer interference {m} {n} {a} {b} {z}"
              allL := allL && l == 0
              allR := allR && r == 0
              starts := starts + 1
              if both == (0,0) then restored := restored + 1
          unless privateL == (b%m == 0) && privateR == (a%n == 0) &&
              allL == (d == 1) && allR == (e == 1) do
            throw <| IO.userError s!"joint criteria {m} {n} {a} {b}"
          if privateL && privateR then silent := silent + 1
          if m == 1 || n == 1 then trivial := trivial + 1
          settings := settings + 1
  IO.println s!"{settings} settings including {trivial} degenerate, {silent} cross-silent, {packets} packet pairs, {faults} unit errors"
  IO.println s!"{targets} local targets, {restored}/{starts} joint recoveries"

open UHM UHM.NecessityBirth UHM.IndividuationOrigin UHM.IndividuationLinear

def checkRefusal (d : Nat) (s : Slots) (r : Nat) : IO Unit := do
  for k in [1,2,5] do
    match IndividuationWorld.generate (act d) (.seed s r) k with
    | (0,some .refused) => pure ()
    | _ => throw <| IO.userError s!"refusal lost d={d} s={s} r={r} step={k}"

/-- Start with the description itself, without supplying a second
phase or any commands to the generator. The reference follows the
two local increments independently up to the prescribed horizon. -/
def seeded (d x m n : Nat) (p : Pair) : IO Bool := do
  let time := max m n
  let mut a := x
  let mut b := x
  let mut separated := false
  for k in [:time+1] do
    if k < 2*d+1 || k == time then
      let (0,some (.running t q z)) :=
          IndividuationWorld.generate (act d) (.seed (initial x) 2) (k+1)
        | throw <| IO.userError s!"missing running state d={d} x={x} packets={k}"
      unless t == filled x && q == p && z == (a,b) do
        throw <| IO.userError s!"wrong generated state d={d} x={x} packets={k} phases={z}"
      let l := request 0 z.1
      let r := request 0 z.2
      unless l == (if a == 0 then 0 else 1) && r == (if b == 0 then 0 else 1) do
        throw <| IO.userError s!"wrong local request d={d} x={x} packets={k}"
      if k < 2*d+1 && l != r then separated := true
      if k == time then
        unless separated == (d%3 != 1) do
          throw <| IO.userError s!"divergence window d={d} x={x}"
        unless (z.1 == 0) == (d%3 != 1) && (z.2 == 0) == (d%3 != 1) do
          throw <| IO.userError s!"seed recovery d={d} x={x} phases={z}"
        return z == (0,0)
    if a != 0 then a := (a+n)%m
    if b != 0 then b := (b+m)%n
  throw <| IO.userError "missing final generation"

/-- Only the initial description and the payment reach the production
step. Check the periods independently from the expanded coefficients,
then pass the resulting pair unchanged to the packet mechanism. -/
def origin : IO Unit := do
  let mut attempts := 0
  let mut accepted := 0
  let mut distinct := 0
  let mut restored := 0
  let mut inherited := 0
  let mut signals := 0
  for d in [1:11] do
    for x in [1:5] do
      let op := act d
      let src := initial x
      for r in [:4] do
        let invalid : List Slots :=
          [(none,none),(none,some x),filled x,(some x,some (x+1))]
        for s in invalid do
          unless (mature op s r).isNone do
            throw <| IO.userError s!"invalid preparation accepted d={d} s={s} r={r}"
          checkRefusal d s r
          attempts := attempts + 1
        let wrong : Option Slots := device.prodStep src (some (x+1)) r
        unless wrong.isNone do throw <| IO.userError s!"wrong description {x} {r}"
        let result := mature op src r
        attempts := attempts + 1
        unless result.isSome == (r == 2) do
          throw <| IO.userError s!"payment d={d} x={x} r={r}"
        let some p := result | do
          checkRefusal d src r
          continue
        accepted := accepted + 1
        let prod : Option Slots := device.prodStep src (device.desc src) r
        let some t := prod
          | throw <| IO.userError s!"missing production {x} {r}"
        let m := (d*d+d+1)*x
        let n := (2*d+1)*x
        unless t == filled x && record op src t == (some ((d+1)*x),some x) &&
            exchange op (record op src.swap t.swap) == some p.swap &&
            p == (⟨m,n⟩,⟨n,m⟩) && (p.1.period != p.2.period) == decide (d > 1) do
          throw <| IO.userError s!"traces or tuning d={d} x={x}"
        if p.1.period != p.2.period then distinct := distinct + 1
        let some erased := exchange op (filled x)
          | throw <| IO.userError "missing memory erasure control"
        unless erased.1 == erased.2 && erased.1.period == (d+1)*x &&
            IndividuationRole.senior p.1 == decide (1 < d) && !IndividuationRole.senior p.2 do
          throw <| IO.userError s!"role comparison d={d} x={x}"
        let detuned := ({p.1 with gain := p.1.gain+1},p.2)
        unless (packet p (0,0) 1 0).2 == 0 && (packet detuned (0,0) 1 0).2 == 1 do
          throw <| IO.userError s!"lost mistuning contrast d={d} x={x}"
        let common := if d%3 == 1 then 3*x else x
        unless Nat.gcd p.1.period p.2.period == common &&
            divisor p.1 == common && divisor p.2 == common do
          throw <| IO.userError s!"residue classes d={d} x={x}"
        for z in [(0,0),(1,1),(m-1,n-1)] do
          for i in [:4] do
            for j in [:4] do
              let out := packet p z i j
              unless out == ((z.1+n*i)%m,(z.2+m*j)%n) &&
                  out == (response p.1 z.1 i,response p.2 z.2 j) do
                throw <| IO.userError s!"mature packet d={d} x={x} z={z} i={i} j={j}"
              signals := signals + 1
        let final := iterate (cycle p (request 0) (request 0)) (1,1) (max m n)
        let canRepair := x == 1 && d%3 != 1
        unless (final.1 == 0) == canRepair && (final.2 == 0) == canRepair &&
            final.1%common == 1%common && final.2%common == 1%common do
          throw <| IO.userError s!"mature recovery d={d} x={x} final={final}"
        if final == (0,0) then restored := restored + 1
        if ← seeded d x m n p then inherited := inherited + 1
  IO.println s!"{accepted}/{attempts} preparations matured, {distinct} distinct pairs, {signals} packets, {restored} recoveries from (1,1)"
  IO.println s!"{inherited}/{accepted} generated pairs recovered from (x,x), {attempts-accepted} refusals checked after 1, 2 and 5 self-applications"

open UHM.IndividuationTree
abbrev Expr := FreeLaw.Tree Unit
abbrev Turn := Context × Expr × Expr × Expr

/-- Build all full binary trees by splitting the leaf budget once
at each root. The only available leaf is the same seed. -/
def shapes (bound : Nat) : Array (List Expr) := Id.run do
  let mut rows : Array (List Expr) := #[[],[.var ()]]
  for k in [2:bound+1] do
    let mut row := []
    for i in [1:k] do
      for l in rows[i]! do
        for r in rows[k-i]! do row := FreeLaw.Tree.app l r :: row
    rows := rows.push row
  return rows

def brackets : Expr → String
  | .var _ => "x"
  | .app a b => "(" ++ brackets a ++ brackets b ++ ")"

def turns : Expr → List Turn
  | .var _ => []
  | .app a b =>
    let root := match a with
      | .var _ => []
      | .app u v => [(Context.hole,u,v,b)]
    root ++ ((turns a).map fun (c,u,v,w) => (Context.left c b,u,v,w)) ++
      ((turns b).map fun (c,u,v,w) => (Context.right a c,u,v,w))

/-- Thresholding can hide a change until the surrounding context is
restored. Enumerate turns below the root as well as at the root. -/
def trees : IO Unit := do
  let rows := shapes 7
  let mut tested := 0
  let mut edges := 0
  let mut budgets := 0
  let mut revealed := 0
  for k in [1:rows.size] do
    let row := rows[k]!
    let keys := row.map brackets
    unless !row.isEmpty && keys.eraseDups.length == row.length &&
        row.all (fun t => size t == k) do
      throw <| IO.userError s!"tree shapes at {k} leaves"
    let instructions := row.flatMap turns
    -- Each tree has k-2 internal edges when k ≥ 2. Mirroring the
    -- entire row exchanges left and right edges, hence the factor two.
    unless 2*instructions.length == (k-2)*row.length do
      throw <| IO.userError s!"missing rotations at {k} leaves"
    for t in row do
      for (c,a,b,q) in turns t do
        let l := brackets (before c a b q)
        let r := brackets (after c a b q)
        unless l == brackets t && l != r && keys.contains r do
          throw <| IO.userError s!"reassociation {l} to {r} at {k} leaves"
    for d in [1:11] do
      for x in [1:5] do
        let evaluate := val (act d) x
        let values := row.map evaluate
        let some reference := values.head? | throw <| IO.userError "missing tree"
        let different := values.any (· != reference)
        unless different == (k ≥ 3 && d != 1) do
          throw <| IO.userError s!"first distinction d={d} x={x} leaves={k}"
        for t in row do
          unless val (FreeLaw.lift (act d)).act (FreeLaw.embed x) t == FreeLaw.embed (evaluate t) do
            throw <| IO.userError s!"embedded evaluation d={d} x={x} tree={brackets t}"
          tested := tested + 1
        let mut moves : List (Nat × Nat) := []
        for (c,a,b,q) in instructions do
          let l := evaluate (before c a b q)
          let r := evaluate (after c a b q)
          -- The upper observed endpoint is itself a separating threshold.
          let cut := max l r
          if l != r && evaluate (before .hole a b q) < cut &&
              evaluate (after .hole a b q) < cut then
            revealed := revealed + 1
          moves := (l,r)::moves
          edges := edges + 1
        -- On a finite set every nonconstant threshold has the same
        -- outputs as one whose cutoff is an observed value.
        let cuts := values.eraseDups.map fun cutoff => fun z : Nat => if z < cutoff then 0 else 1
        for read in [id,(· % 2),(· % 3)] ++ cuts do
          let whole := values.any fun y => read y != read reference
          let single := moves.any fun (a,b) => read a != read b
          unless whole == single do
            throw <| IO.userError s!"global versus single reassociation d={d} x={x} leaves={k}"
          budgets := budgets + 1
  IO.println s!"{tested} embedded trees, {edges} single turns, {budgets} mass and readout tests, {revealed} threshold changes exposed by context"

end IndividuationChecks

def main : IO Unit := do
  IndividuationChecks.bus
  IndividuationChecks.origin
  IndividuationChecks.trees
