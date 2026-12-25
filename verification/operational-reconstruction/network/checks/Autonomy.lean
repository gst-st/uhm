import ActicaAutonomyDock
import ActicaAutonomyRace
import ActicaAutonomySource
import ActicaAutonomyMod
set_option autoImplicit false

/-! Compare the executable searches with direct enumeration of times
and of command words. Then run the paid line on short event histories. -/
namespace AutonomyChecks
open UHM
open MathFoundations.Autogeny.ActionObservation

def windows : IO Unit := do
  let mut trials := 0
  let mut met := 0
  let mut full := 0
  let mut delayed := 0
  let mut adjacent := 0
  for m in [1:9] do
    for n in [1:9] do
      let r := Nat.lcm m n
      let g := Nat.gcd m n
      for d in [:2*m+2] do
        for h in [:r+3] do
          let actual := Autonomy.contact (AutonomyClock.clock m n) 0 (fun _ => ()) d h
          let seen := Autonomy.stamp (AutonomyClock.clock m n) 0 (fun _ => ()) d h
          let direct := (List.range h).find? fun t => (d+t)%m == 0 && t%n == 0
          unless seen == direct && actual == direct.isSome do
            throw <| IO.userError s!"clock mismatch m={m} n={n} lag={d} window={h}"
          trials := trials + 1
          if actual then met := met + 1
          if h < r then
            if h > 0 && !actual && d%g == 0 then delayed := delayed + 1
          else
            unless actual == (d%g == 0) do
              throw <| IO.userError s!"full period mismatch m={m} n={n} lag={d} window={h}"
            full := full + 1
            let next := Autonomy.contact (AutonomyClock.clock m n) 0 (fun _ => ()) (d+1) h
            unless (actual && next) == (g == 1) do
              throw <| IO.userError s!"adjacent lags m={m} n={n} lag={d} window={h}"
            if actual && next then adjacent := adjacent + 1
  unless trials == 14504 && met == 8072 && delayed == 4087 && full == 2112 && adjacent == 1362 do
    throw <| IO.userError "unexpected clock census"
  IO.println s!"Clocks 1..8, {met}/{trials} contacts, {delayed} feasible lags missed in positive short windows, {full} full-window gcd checks, {adjacent} adjacent successes"

def words {A : Type} (alphabet : List A) : Nat → List (List A)
  | 0 => [[]]
  | n+1 =>
    let tails := words alphabet n
    [] :: alphabet.flatMap fun a => tails.map (a :: ·)

open AutonomyEncounter ReceiverBirth FreeLaw

/-- The reference starts from the production result, executes every
word on the original instrument and reads both ports directly. -/
def encounters : IO Unit := do
  let commands : List Cmd := [(false,false),(false,true),(true,false),(true,true)]
  let scripts := words commands 5
  let mut runs := 0
  let mut trials := 0
  let mut opened := 0
  let mut oneStep := 0
  let mut twoStep := 0
  for n in [:7] do
    let src := NecessityBirth.initial n
    let some out := NecessityBirth.device.prodStep src (NecessityBirth.device.desc src) (2 : Nat)
      | throw <| IO.userError s!"initial copy failed at {n}"
    for c in [false,true] do
      let S := instrument c
      unless born c n == embed out do
        throw <| IO.userError s!"wrong starting pair c={c} n={n}"
      let answers := scripts.map fun w =>
        let z := run S w (embed out)
        (w.length,(S.read (false,0) z,S.read (true,0) z))
      runs := runs + answers.length
      for u in [:8] do
        for v in [:8] do
          let target : Reply := (some ((n+u)%2 == 1),some ((n+v)%2 == 1))
          unless request c n u v == target do
            throw <| IO.userError s!"reference ages c={c} n={n} u={u} v={v}"
          for d in [:6] do
            let feasible := answers.any fun a => a.1 ≤ d && a.2 == target
            let (w,reported) := attempt S (embed out) target d
            let z := run S w (embed out)
            let actual := opens c n u v d
            unless w.length ≤ d && reported == (S.read (false,0) z,S.read (true,0) z) &&
                actual == (reported == target) && actual == feasible do
              throw <| IO.userError s!"strategy c={c} n={n} u={u} v={v} d={d} word={w}"
            let parity := if d == 0 then u%2 == 0 && v%2 == 0
              else if c then u%2 == v%2 else d ≥ 2 || u%2 == 0 || v%2 == 0
            unless feasible == parity &&
                AutonomyRace.birth n d (u,v) c == (if feasible then some c else none) do
              throw <| IO.userError s!"outcome c={c} n={n} u={u} v={v} d={d}"
            trials := trials + 1
            if actual then
              opened := opened + 1
              if w.length == 1 then oneStep := oneStep + 1
              if w.length == 2 then twoStep := twoStep + 1
  unless runs == 19110 && trials == 5376 && opened == 3472 && oneStep == 1680 && twoStep == 448 do
    throw <| IO.userError "unexpected encounter census"
  IO.println s!"{runs} command runs through length 5, {opened}/{trials} openings, {oneStep} with one command, {twoStep} with two"

def lines : IO Unit := do
  let events : List AutonomyRace.Event := [(0,2),(1,0),(2,3),(3,1)]
  let histories := words events 4
  let mut trials := 0
  let mut placed := 0
  let mut offered := 0
  for c in [false,true] do
    for r in [:5] do
      unless AutonomyRace.copy c r == (if r == 2 then some c else none) do
        throw <| IO.userError s!"paid copy c={c} amount={r}"
    for n in [0,5] do
      for d in [1,2,4] do
        for es in histories do
          let report := AutonomyLine.run (AutonomyRace.birth n d) [c] es
          let mut parents := 1
          let mut offers := 0
          for (u,v) in es do
            offers := offers + parents
            let required := u%2 + v%2
            if (if c then required != 1 else decide (required ≤ d)) then
              parents := parents * 2
          unless report.living.length == parents && report.living.all (· == c) &&
              report.offered == offers && report.placed + 1 == parents do
            throw <| IO.userError s!"line c={c} n={n} d={d} ages={es}"
          trials := trials + 1
          placed := placed + report.placed
          offered := offered + report.offered
  unless histories.length == 341 && trials == 4092 && placed == 29564 && offered == 38488 do
    throw <| IO.userError "unexpected lineage census"
  IO.println s!"{histories.length} event histories, {trials} line runs, {placed}/{offered} offers produced a child"

/-- The two even censuses alone cannot detect reversing the plans.
Also check the intervening switch states and the ordered newborns
against an independent search for simultaneous zero residues. -/
def mixed : IO Unit := do
  let mut windows := 0
  let mut counts := 0
  let mut second := 0
  let mut fourth := 0
  for m in [3:7] do
    let types := (List.range (2*m-3)).map (·+2)
    for h in [1:m*m+2] do
      let a := AutonomySource.quick (m-1) h
      let b := AutonomySource.single (m-1) h
      let ready := fun (d x : Nat) =>
        (List.range h).any fun t => (d+t)%x == 0 && t%(2*m-x) == 0
      unless AutonomyBirth.lag a == m && AutonomyBirth.lag b == m+1 &&
          a.window == h && b.window == h &&
          types.any (fun x => ready m x != ready (m+1) x) do
        throw <| IO.userError s!"indistinguishable or incorrect plans m={m} window={h}"
      let mut expected := types
      for k in [1:5] do
        let (level,state) := AutonomySource.turns
          (AutonomyBirth.spawn (fun x => AutonomyClock.clock x (2*m-x)) 0 AutonomyClock.sensor)
          a b types k
        let some (switch,living) := state
          | throw <| IO.userError s!"missing population m={m} window={h} step={k}"
        unless level == 0 && switch == (k%2 == 1) && living.all types.contains do
          throw <| IO.userError s!"wrong switch, level or type m={m} window={h} step={k}"
        expected := expected ++ expected.filter (ready (m+(k-1)%2))
        unless living == expected do
          throw <| IO.userError s!"wrong birth order or population m={m} window={h} step={k}"
        if k%2 != 0 then continue
        let mut total := 0
        for x in types do
          let perPair := (1+(ready m x).toNat) * (1+(ready (m+1) x).toNat)
          let wanted := perPair ^ (k/2)
          unless AutonomySource.number x living == wanted &&
              (living.filter (· == x)).length == wanted do
            throw <| IO.userError s!"wrong cohort m={m} window={h} step={k} type={x}"
          total := total + wanted
          counts := counts + 1
        unless living.length == total do
          throw <| IO.userError s!"wrong total m={m} window={h} step={k}"
        if k == 2 then second := second + living.length else fourth := fourth + living.length
      windows := windows + 1
  unless windows == 90 && counts == 1260 && second == 1299 && fourth == 3111 do
    throw <| IO.userError "unexpected mixed population census"
  IO.println s!"{windows} mixed starts and windows, {counts} cohort checks, {second} living after two turns, {fourth} after four"

end AutonomyChecks

def main : IO Unit := do
  AutonomyChecks.windows
  AutonomyChecks.encounters
  AutonomyChecks.lines
  AutonomyChecks.mixed
