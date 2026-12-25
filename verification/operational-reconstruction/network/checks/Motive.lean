import ActicaMotiveBridge
set_option autoImplicit false

namespace MotiveChecks
open UHM.MotiveFork UHM.Motive UHM.NecessityBirth
open MathFoundations.Autogeny.ActionObservation (System divisionSystem)
open MathFoundations.Autogeny.ActionObservation renaming run → simulate

abbrev Bits := Bool × Bool
def bits := [false,true]
def states := bits.flatMap fun a => bits.map fun b => (a,b)
def words := [[]] ++ bits.map (fun a => [a]) ++ states.map (fun p => [p.1,p.2])
def bit (n : Nat) (x : Bits) := n.testBit (2*x.1.toNat+x.2.toNat)
def maps := (List.range 16).flatMap fun l =>
  (List.range 16).map fun r => fun x => (bit l x,bit r x)

/-- After two actions the register is independent of the initial state.
The empty word and one action already expose the two original bits. -/
example (x y : Bits) (a b : Bool) (w : List Bool) :
    simulate shift (a::b::w) x = simulate shift (a::b::w) y := rfl

def readings (x : Bits) := words.map (profile shift x ())

def separates {C : Type} [BEq C] (f : Bits → C) :=
  states.all fun x => states.all fun y => f x != f y || readings x == readings y

def stable {C : Type} [BEq C] (f : Bits → C) :=
  states.all fun x => states.all fun y => f x != f y ||
    bits.all fun a => f (shift.step a x) == f (shift.step a y)

/-- All four source profiles occur. Try each possible assignment of
these profiles to surviving codes, including unused code points. -/
def codecs : IO Unit := do
  let rows := List.range 16
  unless (rows.map fun i => states.map (bit i)).eraseDups.length == 2^states.length &&
      (maps.map fun f => states.map f).eraseDups.length == states.length^states.length do
    throw <| IO.userError "incomplete coding tables"
  for x in states do
    let trace := words.map fun w => (x.1::x.2::w)[w.length]?
    unless simulate shift [x.1,x.2] (false,false) == x &&
        (readings x).map some == trace &&
        readings (mask (mask x)) == readings x do
      throw <| IO.userError s!"shift profile {x}"
  unless separates mask && !separates (fun x => (mask x).1) &&
      !separates (fun x => (mask x).2) do throw <| IO.userError "masked joint decoder"
  let mut privateOK := 0
  let mut updates := 0
  for i in rows do
    let f := bit i
    let decoder := states.any fun u => states.any fun v =>
      states.all fun x => readings (if f x then u else v) == readings x
    let step := rows.any fun j => states.all fun x =>
      bits.all fun a => bit j (a,f x) == f (shift.step a x)
    unless decoder == separates f && step == stable f do
      throw <| IO.userError s!"single code {i}"
    if decoder then privateOK := privateOK + 1
    if step then updates := updates + 1
  let mut jointOK := 0
  let mut carries := 0
  let mut transport := 0
  for f in maps do
    let decoder := maps.any fun d => states.all fun x => readings (d (f x)) == readings x
    -- A free choice of local update table for each action.
    let step := bits.all fun a => maps.any fun g =>
      states.all fun x => g (f x) == f (shift.step a x)
    -- Now keep the same physical shift on the encoded register.
    let fixed := states.all fun x => bits.all fun a => shift.step a (f x) == f (shift.step a x)
    let online := maps.any fun d => states.all fun x => words.all fun w =>
      d (simulate shift w (f x)) == simulate shift w x
    unless decoder == separates f && step == stable f && online == (decoder && fixed) &&
        fixed == (states.all fun x => f x == x) do
      throw <| IO.userError s!"paired code {states.map f}"
    if decoder then jointOK := jointOK + 1
    if step then carries := carries + 1
    if fixed then transport := transport + 1
  for b in bits do
    let trace := fun (S : System Bool Unit Unit Bool) x =>
      (List.range 3).map fun k => profile S x () (List.replicate k ())
    unless trace silent b == trace silent (!b) && trace frozen b != trace frozen (!b) &&
        trace toggle b != trace frozen b do throw <| IO.userError "hidden or frozen state"
  IO.println s!"{privateOK}/{rows.length} single and {jointOK}/{maps.length} joint decoders"
  IO.println s!"{updates} single and {carries} paired codes support updates, shift-preserving codes {transport}"

/-- Charge against the initial stock and enumerate exposed slots
after actual production. Do not use the reduced pass predicate here. -/
def available (e : Event) (copy : Bool) (s : Option Slots) : Option Nat := do
  let t ← s
  let due := e.load + (if copy then 2 else 0)
  guard (due ≤ e.spare+2)
  let left := if e.here then t.1.toList else []
  let right := if e.there then t.2.toList else []
  (left ++ right).head?

def contacts : IO Unit := do
  let mut receipts := 0
  let mut refusals := 0
  let mut trials := 0
  let mut replies := 0
  let mut outcomes : List Bits := []
  for x in [1:9] do
    for word in [:9] do
      for s in [initial x,filled x,(none,none)] do
        for r in [:4] do
          let raw : Option Slots := device.prodStep s (some word) r
          let ok := s == initial x && r == 2 && word == x
          unless raw == (if ok then some (filled x) else none) do
            throw <| IO.userError s!"production x={x} word={word} state={s} stock={r}"
          receipts := receipts+1
          if raw.isNone then refusals := refusals+1
      let raw : Option Slots := device.prodStep (initial x) (some word) (2 : Nat)
      unless produceAt x word true == raw && produceAt x word false == some (initial x) do
        throw <| IO.userError s!"contact production x={x} word={word}"
      for spare in [:5] do
        for load in [:8] do
          for (here,there) in states do
            let e : Event := ⟨here,there,spare,load⟩
            for a in bits do
              let ref := available e a (if a then raw else some (initial x))
              let got := relay e a x word
              unless got == ref && got.isSome == (pass e a && (!a || word == x)) do
                throw <| IO.userError s!"relay {repr e} copy={a} x={x} word={word}"
              let mut seen := []
              for k in [:5] do
                let out := answer divisionSystem got (List.replicate k ()) ()
                unless out == ref.map (fun v => (v/2^k)%2) do
                  throw <| IO.userError s!"response x={x} k={k} copy={a} word={word}"
                seen := out::seen
                replies := replies+1
              unless decide (1 < seen.eraseDups.length) == ref.isSome do
                throw <| IO.userError s!"lost response contrast {repr e} x={x}"
              trials := trials+1
            if word == x then
              let copy := (relay e true x word).isSome
              let keep := (relay e false x word).isSome
              let up := @decide (gain e) (by unfold gain; infer_instance)
              let down := @decide (loss e) (by unfold loss; infer_instance)
              unless up == (copy && !keep) && down == (keep && !copy) do
                throw <| IO.userError s!"sign {repr e} x={x}"
              outcomes := (copy,keep)::outcomes
        if word == x then
          for (copy,keep) in states do
            let e := probe spare copy keep
            unless (relay e true x x).isSome == copy && (relay e false x x).isSome == keep do
              throw <| IO.userError s!"probe {repr e}"
  unless states.all (fun p => outcomes.contains p) do throw <| IO.userError "missing outcome"
  IO.println s!"{receipts} production trials including {refusals} refusals, {trials} contacts, {replies} future probes"
  IO.println s!"outcomes (copy,keep) {states.map fun p => (p,outcomes.count p)}"

/-- Run the paid opening and every real contact. The reference uses
only the two raw receipt columns, in (copy,keep) order. -/
def finish (x : Nat) (es : List Event) (extra := 0) : IO Slots := do
  let (0,some (.live s [])) := run (.start x 2 es) (es.length+1+extra)
    | throw <| IO.userError s!"unfinished exposure {repr es}"
  return s

def selection : IO Unit := do
  let mut row : List (List Bits) := [[]]
  let mut total := 0
  let mut decisiveCount := 0
  for n in [:6] do
    unless row.length == states.length^n do throw <| IO.userError s!"missing histories {n}"
    let x := n+1
    for raw in row do
      let es := raw.map fun p => probe n p.1 p.2
      let copy := raw.all Prod.fst
      let keep := raw.all Prod.snd
      let expected : Slots := (if keep then some x else none,if copy then some x else none)
      let winner := if copy == keep then none else some copy
      for trial in [es,es.reverse] do
        unless (← finish x trial) == expected && retained x trial == winner do
          throw <| IO.userError s!"wrong survivors {repr trial}"
      unless (← finish x es 2) == expected do throw <| IO.userError "continued exposure after stop"
      let (0,some .refused) := run (.start x (if n%2 == 0 then 1 else 3) es) (n+1)
        | throw <| IO.userError "unpaid opening survived"
      total := total+1
      if let some b := winner then
        let opposite := probe (n+1) (!b) b
        let extended := es ++ [opposite]
        let newPair ← finish x [opposite]
        unless (← finish x extended) == (none,none) && (retained x extended).isNone &&
            tag newPair == some (!b) && retained x [opposite] == some (!b) do
          throw <| IO.userError s!"reversal {repr es}"
        decisiveCount := decisiveCount+1
    if n < 5 then row := row.flatMap fun tail => states.map (· :: tail)
  IO.println s!"{total} histories and their reversals, {decisiveCount} opposite-contact renewals"

/-- Scan preparatory phases without feedback. Advance by single
divisions until the actual production port first accepts a word. -/
def scan (period gain x z n : Nat) : Option Nat := Id.run do
  let mut u := z
  for k in [:n+1] do
    for _ in [:gain] do u := if u+1 == period then 0 else u+1
    let result : Option Slots := device.prodStep (initial x) (some u) (2 : Nat)
    if result == some (filled x) then return some k
  return none

def motors : IO Unit := do
  let mut trials := 0
  let mut missed := 0
  let mut held := 0
  for m in [1:7] do
    for g in [:m+2] do
      for x in [:m] do
        for z in [:m] do
          for n in [:m+2] do
            let first := scan m g x z n
            for (copy,keep) in states do
              let e := probe m copy keep
              for swap in bits do
                for cmd in bits do
                  let writing := if swap then !cmd else cmd
                  let ok := if writing then copy && first.isSome else keep
                  let got := drive ⟨m,g⟩ x z n e swap cmd
                  unless got == (if ok then some x else none) do
                    throw <| IO.userError s!"drive m={m} g={g} x={x} z={z} n={n} e={repr e} swap={swap} cmd={cmd}"
                  if writing && copy then
                    match first with
                    | none => missed := missed+1
                    | some k => if k < n then held := held+1
                  trials := trials+1
  IO.println s!"{trials} motor trials, {missed} missed preparations and {held} held until deadline"

/-- Exhaust the Boolean trace initializers, delay transitions and
emitters. The emitter only sees the delayed bit and connector setting. -/
def access : IO Unit := do
  let mut successes := 0
  let mut settings := 0
  let table (p : Bits) (b : Bool) := if b then p.2 else p.1
  for seed in states do
    for tick in states do
      let mut records : List Bits := []
      for b in bits do
        let es := [probe 0 b (!b)]
        if h : (retained 1 es).isSome then
          for delay in [:4] do
            let p : Episode := ⟨1,es,delay,h⟩
            unless sign p == b do throw <| IO.userError "wrong retained action"
            records := (traceAt (table seed) (table tick) p,b)::records
        else throw <| IO.userError "no decisive episode"
      let clear := records.all fun p => records.all fun q => p.1 != q.1 || p.2 == q.2
      let works := (List.range 16).any fun i => records.all fun (c,b) => bits.all fun swap =>
        drive ⟨3,1⟩ 1 2 2 (probe 2 b (!b)) swap (bit i (c,swap)) == some 1
      unless works == clear do throw <| IO.userError s!"trace seed={seed} tick={tick}"
      if works then successes := successes+1
      settings := settings+1
  IO.println s!"{successes}/{settings} Boolean trace schemes transferred under hidden delays"

def interventions : IO Unit := do
  let mut count := 0
  for b in bits do
    let es := [probe 1 b (!b)]
    if h : (retained 1 es).isSome then
      let p : Episode := ⟨1,es,2,h⟩
      for (report,motor) in states do
        for swap in bits do
          for change in bits do
            let (r,cmd) := ports report motor p (b != change) swap
            let got := drive ⟨3,1⟩ 1 2 2 (probe 3 b (!b)) swap cmd
            unless (r != b) == (report && change) && (cmd != swap) == (b != (motor && change)) &&
                got == (if motor && change then none else some 1) do
              throw <| IO.userError s!"transplant {b} {report} {motor} {swap} {change}"
            count := count+1
    else throw <| IO.userError "missing test trace"
  IO.println s!"{count} natural and transplanted traces across four causal wirings"

end MotiveChecks

def main : IO Unit := do
  MotiveChecks.codecs
  MotiveChecks.contacts
  MotiveChecks.selection
  MotiveChecks.motors
  MotiveChecks.access
  MotiveChecks.interventions
