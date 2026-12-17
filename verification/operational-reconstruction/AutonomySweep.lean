import ActicaOrigin
import ActicaAlarm
import ActicaRoutes
set_option autoImplicit false

/-! Independent finite controls. The exhaustive reference check uses
pair trajectories, and intervention is replayed with raw bit histories. -/
namespace UHM.AutonomySweep
open OperationalNetwork.Actica
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine

abbrev X := Fin 3

def direct (T : X → X) (r u : X → Bool) : Bool := Id.run do
  for x in List.finRange 3 do
    for y in List.finRange 3 do
      let mut a := x
      let mut b := y
      for _ in [:9] do
        if r a != r b then break
        a := T a
        b := T b
      if r a == r b && u a != u b then
        -- A previous unequal pair terminated the loop immediately.
        return false
  return true

def windows : IO Unit := do
  let bit := fun (mask : Nat) (x : X) => mask.testBit x.val
  let mut count := 0
  for a in List.finRange 3 do
    for b in List.finRange 3 do
      for c in List.finRange 3 do
        let T := fun x : X => if x == 0 then a else if x == 1 then b else c
        for i in [:8] do
          for j in [:8] do
            let ans := Recall.check (List.finRange 3) T (bit i) (bit j)
            unless ans == direct T (bit i) (bit j) do
              throw (IO.userError "history cutoff differs from pair graph")
            if ans then count := count + 1
  IO.println s!"three-state sources: {count}/1728 recoverable signals, zero mismatches"

def controllers : IO Unit := do
  for b in [false,true] do
    let D := Policy.Misfire.device b
    unless !Policy.check D 0 && Policy.check D 1 do
      throw (IO.userError "incorrect nominal history width")
    let q := Policy.synthesize D 1 false
    unless q.isSome == b do throw (IO.userError "closed-loop diagnostic failed")
    let some p := q | continue
    for i in List.finRange 3 do
      for lastBit in [true,false] do
        let mut x := i
        let mut prior := lastBit
        for k in [:12] do
          let obs := D.f x
          let y := D.act (p [prior,obs]) x
          if k >= 5 && y != D.T x then throw (IO.userError "policy failed to recover")
          prior := obs
          x := y
  IO.println "same nominal tests, opposite intervention verdicts"

open Policy Policy.Misfire

/-- Exercise the switch with a corrupt initial pointer, bit and allowance.
Rebuild the allowed triples from target transitions, independently of alarm. -/
def selection : IO Unit := do
  let D := device false
  let triples := D.states.flatMap fun x =>
    (D.menu.filter fun a => D.act a x == D.T x).map fun a => (a,D.f x,D.f (D.T x))
  let mut checked := 0
  for competitor in [false,true] do
    let policy := tryBit competitor
    let turn := Pulse.step (forward augmented policy)
      (mismatchAt augmented policy (alarm augmented)) Bool.not 2
    let mut trapped := false
    for p in [false,true] do
      for q in [false,true] do
        for x in D.states do
          for c in [:4] do
            let mut z := (p,c,q,x)
            let mut failed := false
            -- At most 2 pointers × 4 allowances × 2 bits × 3 states.
            for i in [:96] do
              let (u,b,m,v) := z
              let a := if u then m else competitor
              let w := D.act a v
              let pulse := !triples.contains (a,D.f v,D.f w)
              let nextBit := if D.f v then false else !m
              let expected := if pulse && b == 0 then (!u,2,nextBit,w)
                else (u,if pulse then b-1 else b,nextBit,w)
              z := turn z
              unless z == expected do throw (IO.userError "switch violates sensor history")
              if i >= 48 then
                if w != D.T v then failed := true
            if failed then trapped := true
            checked := checked + 1
    unless trapped == !competitor do throw (IO.userError "wrong silent cycle verdict")
  IO.println s!"alarm selection: {checked} starts, only the constant-zero rival can hide"

def field : IO Unit := do
  let G := SquareMotion.G
  let r := fun x : SquareMotion.State => x.2
  let some D := compile G r 2 | throw (IO.userError "failed to compile square")
  let lim := limit D 3
  let addresses := pointers D
  let reports := G.names.map fun x => (SingleRun.answer D.G D.read D.plan x,x)
  unless (reports.map Prod.fst).eraseDups.length == G.names.length do
    throw (IO.userError "an initial distinction was lost")
  let mut checked := 0
  for phase in addresses do
    -- Vary the raw state at every residual address. Include the full
    -- Cartesian product of starting payloads on the first pass.
    let starts := if checked == 0 then
        G.names.flatMap fun x => G.names.flatMap fun w => G.names.map (fun b => (x,w,b))
      else G.names.map (fun x => (x,G.mul x x,G.mul (true,1) x))
    for (x,w,b) in starts do
      let mut s := Cell.mk phase x w b
      let mut count := 0
      let mut ref := x
      let mut since := 0
      for _ in [:3*lim] do
        since := since + 1
        let signal := output D s
        let prior := s.bank
        s := tick D s
        if since > lim then throw (IO.userError "lost clock")
        match signal with
        | none =>
          if s.bank != prior then throw (IO.userError "torn record")
        | some log =>
          if count == 0 then ref := s.subject
          else if s.subject != ref || s.bank != ref || reports.lookup log != some ref then
            throw (IO.userError "corrupted publication after first boundary")
          count := count + 1
          since := 0
      unless count >= 3 do throw (IO.userError "incomplete cycles")
      checked := checked + 1
  -- Drive the actual evaluation action. Compare with an unthrottled
  -- reference stream, including withheld publications on missed steps.
  let gate := ActicaBoard.Routes.pair D
  let fire := ActicaBoard.Routes.fire D Bool.not gate
  for p in [false,true] do
    for x in G.names do
      let cell := root D x x x
      let site : ActicaBoard.Routes.Site (P := Bool) D :=
        (p,⟨cell,show Legal D (.clean D.wipe) from List.suffix_refl _⟩)
      let mut state := (0,some site)
      let mut refState := cell
      let mut gap := 0
      let mut deliveries := 0
      for _ in [:6*lim] do
        let some cur := state.2 | throw (IO.userError "active route became idle")
        let val := cur.2.val
        unless val.subject == refState.subject && val.bank == refState.bank &&
            val.work == refState.work do throw (IO.userError "delivery changed contents")
        let routed := ActicaBoard.Routes.emit D gate cur
        let inspect := match refState.phase with | .inspect _ => true | _ => false
        if cur.1 == inspect then
          unless routed == output D refState do throw (IO.userError "wrong routed report")
          refState := tick D refState
          gap := 0
          deliveries := deliveries + 1
        else
          unless gap == 0 && routed.isNone do throw (IO.userError "bad stalled step")
          gap := gap + 1
        state := fire state
      unless deliveries >= 3*lim do throw (IO.userError "starved coupling")
  IO.println s!"square: {addresses.length} pointer entries, {checked} starts, wipe {D.wipe.length}, bound {lim}"

#eval windows
#eval controllers
#eval selection
#eval field
end UHM.AutonomySweep
