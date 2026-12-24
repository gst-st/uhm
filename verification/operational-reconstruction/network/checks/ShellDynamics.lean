import ActicaFrameWitness
import ActicaHiddenHistory
set_option autoImplicit false
open MathFoundations.Autogeny.ActionObservation
open UHM PersistentFrame

def roster : Roster (Fin 3) Unit Unit :=
  ⟨List.finRange 3,[()],[()],List.mem_finRange,fun _ => List.mem_cons_self,
    fun _ => List.mem_cons_self⟩

/-- Independent eventual signatures for three states and one command.
By tick three all states have reached a cycle. Six consecutive readings
cover a common multiple of every possible period. -/
def auditFrame : IO Unit := do
  let mut cases := 0
  let mut live := 0
  for table in [:27] do
    for mask in [:8] do
      let s : System (Fin 3) Unit Unit Bool :=
        ⟨fun _ i => ⟨(table / 3^i.val)%3, Nat.mod_lt _ (by decide)⟩,
         fun _ i => decide ((mask / 2^i.val)%2 = 1)⟩
      let p := prepare s roster
      let sig := fun i => (List.range 6).map fun t =>
        s.read () (Nat.repeat (s.step ()) (t+3) i)
      let mut residual := false
      for x in roster.states do
        for y in roster.states do
          let a := run s p x
          let b := run s p y
          let agree := sig x == sig y
          if !agree then residual := true
          unless equal s roster a b == agree do throw (IO.userError "wrong persistent classes")
          unless equal s roster (s.step () a) (s.step () b) == agree do
            throw (IO.userError "collision after preparation")
      cases := cases+1
      if residual then live := live+1
  IO.println s!"three-state sources and lamps: {cases}, nontrivial residuals: {live}"

/-- The same lamp and adjacent exchanges with and without a command
identifying just one pair. It is never a constant map. -/
def auditControl : IO Unit := do
  let all := List.finRange 3
  let l : Roster (Fin 3) (Fin 3) Unit :=
    ⟨all,all,[()],List.mem_finRange,List.mem_finRange,fun _ => List.mem_cons_self⟩
  for erase in [false,true] do
    let step := fun (c x : Fin 3) =>
      if c == 0 then FibreCost.exchange 0 1 x
      else if c == 1 then FibreCost.exchange 1 2 x
      else if erase && x == 1 then 0 else x
    let s : System (Fin 3) (Fin 3) Unit Bool := ⟨step,fun _ x => x == 0⟩
    let p := prepare s l
    let size := ((all.map (run s p)).eraseDups).length
    unless size == (if erase then 1 else 3) do throw (IO.userError "incorrect controlled rank")
    IO.println s!"one merging command: {erase}, remaining labels: {size}, word: {p}"

/-- An unobserved tape and a destructive overwrite coincide at every
probe, even though the first entry on the tape restores the input. -/
def auditHidden : IO Unit := do
  let s := ActicaRealization.localSystem FrameWitness.overwrite
  let t := HiddenHistory.tape s
  let mut cases := 0
  for n in [1:9] do
    for w in [:2^n] do
      let p := (List.range n).map fun i => decide ((w / 2^i)%2 = 1)
      for x in [false,true] do
        let y := run s p x
        let z := run t p (x,[])
        unless z.2.length == n && z.2.getLast? == some x && y == run s p (!x) do
          throw (IO.userError "missing hidden history or spurious visible record")
        for a in [false,true] do
          unless s.read a y == t.read a z do throw (IO.userError "tape affected a visible answer")
        cases := cases+1
  IO.println s!"visible overwrite and injective history: {cases} matching inputs and words"

/-- Enumerate the raw binary words independently of Pascal recursion. -/
def auditBath : IO Unit := do
  let mut cases := 0
  for n in [:13] do
    let mut bins := Array.replicate (n+2) 0
    for w in [:2^n] do
      let mut r := 0
      for i in [:n] do r := r + (w / 2^i)%2
      bins := bins.set! r (bins[r]! + 1)
    for r in [:n+1] do
      unless bins[r]! == CellBath.g n r && bins[r+1]! == CellBath.g n (r+1) do
        throw (IO.userError "level size mismatch")
      unless decide (2*bins[r]! ≤ bins[r+1]!) == decide (3*r+2 ≤ n) do
        throw (IO.userError "incorrect single-step threshold")
      cases := cases+1
  IO.println s!"levels: {cases}, independent binary configurations: {2^13-1}"

/-- Use only adjacent exchanges on a line. The two banks are disjoint
because the work store differs. Fix one program, evaluate it on every
input, then decode by reversing the same sequence of exchanges. -/
def transfer (n : Nat) : IO Unit := do
  let inputs := 2*(CellBath.states n 2).length
  let outputs := (CellBath.states n 3).length
  if inputs > outputs then
    IO.println s!"{n} active cells: {inputs} inputs, {outputs} outputs, impossible"
    return
  let mut w := #[]
  for i in [:inputs] do
    w := w.push i
    for j in [i+1:i+inputs] do w := w.push j
    for j in [1:inputs] do w := w.push (i+inputs-1-j)
  let step := fun (a x : Nat) => FibreCost.exchange a (a+1) x
  for i in [:inputs] do
    let y := ShellControl.run step w.toList i
    unless y == inputs+i && y < inputs+outputs &&
        ShellControl.run step w.toList.reverse y == i do
      throw (IO.userError "transfer or decoding failed")
  IO.println s!"{n} active cells: {inputs} inputs, {outputs} outputs, {w.size} adjacent exchanges"

def main : IO Unit := do
  auditFrame
  auditControl
  auditHidden
  auditBath
  transfer 8
  transfer 7
  let swap := FibreCost.exchange (false,true) (true,true)
  unless swap (ShellProgram.edge 0) == ShellProgram.diagonal 0 &&
      swap (ShellProgram.edge 1) == ShellProgram.diagonal 1 do
    throw (IO.userError "failed square exchange")
  for t in [:4] do
    let f := ShellControl.run ShellProgram.turn (List.replicate t ())
    let a := f (ShellProgram.edge 0)
    let b := f (ShellProgram.edge 1)
    if ShellProgram.parity a == ShellProgram.parity b then
      throw (IO.userError "an edge became a diagonal")
  IO.println "square: four rotations rejected, adjacent exchange accepted"
