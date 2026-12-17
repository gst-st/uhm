import ActicaAssembly
set_option autoImplicit false

/-! Independent vertex actions check every contact word of length at
most four. Closed runs start with no circuit and use the source evaluator. -/
namespace UHM.AssemblySweep
open OperationalNetwork.Actica Wire SquareMotion SingleRun.Inquiry.Engine

def alpha := slots.flatMap fun i => [(i,false),(i,true)]

def words : Nat → List (List Letter)
  | 0 => [[]]
  | n+1 => (words n).flatMap fun t => alpha.map fun p => p :: t

/-- Track actual vertices, independently of the pair multiplication. -/
def moved (a b : Fin 4) (w : List Letter) (i : Site) : Bool :=
  (List.finRange 4).any fun v =>
    w.foldr (fun p x => if i == p.1 then x else (if p.2 then b else a) - x) v != v

def checkWords : IO Unit := do
  let mut total := 0
  let mut live := 0
  for a in List.finRange 4 do
    for b in List.finRange 4 do
      let mut isolated := []
      for n in [:5] do
        for w in words n do
          let support := slots.filter (moved a b w)
          let signals := pattern G (triangle G (true,a) (true,b)) w
          unless support == slots.filter (fun j => signals j != G.e) do
            throw (IO.userError "field disagrees with vertex motion")
          if a != b && n < 4 then
            unless support == slots.filter (moved 0 1 w) do
              throw (IO.userError "distinguishable too early")
          match support with
          | [j] =>
            if n < 4 then throw (IO.userError "premature selective link")
            isolated := j :: isolated
          | _ => pure ()
          total := total+1
      let possible := slots.all isolated.contains
      unless possible == (a-b != b-a) do throw (IO.userError "wrong order criterion")
      if possible then live := live+1
  IO.println s!"reflection pairs: {live}/16 support isolated delivery, {total} field comparisons"

def start (x : State) (seed : Nat) : Stage State (Fin 4) :=
  .grow (fun i => if i == 0 then x else if i == 1 then (true,3) else (false,2))
    (fun i => seed + i.val) 0

def trial (x : State) (seed : Nat) : IO Nat := do
  let u := laboratory skew 4
  let mut state := (0,some (start x seed))
  let mut reports := 0
  let mut delay := 0
  let mut boot := 0
  for k in [:u.widthTime+3+3*15] do
    let some now := state.2 | throw (IO.userError "lost source")
    let observation := (u.react G Prod.snd now).1
    let later := ActicaAssembly.fire u G Prod.snd state
    let some after := later.2 | throw (IO.userError "inactive after step")
    match now with
    | .grow z _ _ =>
      unless observation.isNone && z 0 == x && z 2 == (false,2) do
        throw (IO.userError "early signal or damage during discovery")
      match after with
      | .active d p =>
        boot := k+1
        unless (view p).subject == x && (view p).bank == (false,2) &&
            G.names.all (fun y => d.read y == y.2) do
          throw (IO.userError "initial calibration failed")
        for i in slots do
          let w := word u.letters 4 (p.book i)
          unless slots.filter (moved 0 1 w) == [i] do
            throw (IO.userError "spurious learned route")
      | .grow .. => pure ()
    | .active d p =>
      let .active _ p' := after | throw (IO.userError "lost acquired circuit")
      delay := delay + 1
      if delay > 15 then throw (IO.userError "report delayed")
      match observation with
      | none =>
        unless (view p).bank == (view p').bank do throw (IO.userError "torn bank")
      | some trace =>
        let candidates := G.names.filter fun y => SingleRun.answer G Prod.snd d.plan y == trace
        unless candidates == [x] && (view p').subject == x && (view p').bank == x do
          throw (IO.userError "incomplete identification or restoration")
        reports := reports+1
        delay := 0
    state := later
    if reports == 3 then break
  unless reports == 3 do throw (IO.userError "source did not recover")
  return boot

def day : IO Unit := do
  let mut bounds := []
  for x in G.names do
    let t ← trial x (137 * x.2.val + if x.1 then 2401 else 0)
    bounds := t :: bounds
  IO.println s!"cold starts, formation times {bounds.reverse}, three correct read-backs each"
  let u := laboratory parallelPair 4
  let mut state := (0,some (start (true,0) 0))
  for _ in [:u.widthTime] do
    state := ActicaAssembly.fire u G Prod.snd state
    let some (.grow z _ _) := state.2 | throw (IO.userError "false start in blocked source")
    unless z 0 == (true,0) && z 1 == (true,3) && z 2 == (false,2) do
      throw (IO.userError "blocked search damaged state")
  IO.println s!"no false start or damaged cell in {u.widthTime} blocked rounds"

#eval checkWords
#eval day
end UHM.AssemblySweep
