import ActicaMedium
import InquiryDiscovery
import InquiryBus
set_option autoImplicit false

/-! Independent finite controls. The execution path uses source evaluation.
No word for exchanging the two recovered ports is supplied to the planner. -/
namespace UHM.MediumSweep
open OperationalNetwork.Inquiry
open UHM.InquirySource.Medium
open Cuts CarrierLoop

def ensure (ok : Bool) (what : String) : IO Unit :=
  unless ok do throw (IO.userError what)

inductive Key where
  | u | v | f | g
  deriving DecidableEq, Repr
open Key
abbrev Pair := Bool × Bool
def square : Key → Pair → Pair
  | u,(x,y) => (!x,y)
  | v,(x,y) => (x,!y)
  | f,(x,y) => (x ^^ y,y)
  | g,(x,y) => (x,x ^^ y)

def observe (a : Key) (z : Pair) : Pair :=
  (enact square square (.inl a) z).getRight (by cases a <;> rfl)

def sample : Alphabet.Table Pair Key where
  points := [(false,false),(true,false),(false,true),(true,true)]
  commands := [f,u,g,v]
  step := observe
  allPoints := by rintro ⟨x,y⟩; cases x <;> cases y <;> decide
  allCommands := by intro c; cases c <;> decide

def search : IO Unit := do
  ensure (sample.executors == [f,g]) "fixed-point test"
  if h : sample.connected? = true then
    for base in sample.points do
      let s := sample.survey base h
      let [i,j] := s.ports.eraseDups | throw (IO.userError "wrong number of cuts")
      let swap := Routes.permute [(i,j)]
      -- Gauged at opposite bits, a pure swap would have to move 00.
      if base.1 == base.2 then
        let some w := Access.plan s (Discovery.execute sample) sample.executors.attach swap
          | throw (IO.userError "exchange missing")
        ensure (w.length == 3) "shortest exchange"
        for z in sample.points do
          ensure (run (Discovery.execute sample) w z == z.swap) "incorrect exchange"
        ensure (Access.plan s (fun (_ : Unit) => observe f) [()] swap).isNone "one shear cannot exchange"
      else
        ensure (!(Access.check s swap (Access.target s swap) Prod.swap)) "missing sign in exchange"
  else throw (IO.userError "disconnected probes")
  ensure (!(Survey.connected? (fun (_ : Unit) (x : Bool) => x) [false,true] [()])) "false connection"
  IO.println "4 bases, 2 recovered cuts, shortest exchange 3, broken controls rejected"

inductive Letter where
  | hit | shift | cross
  deriving DecidableEq
open Letter
def op : Letter → Row → Row
  | hit,(a,b,c,d,e) =>
    let (j,k,w,t) := Product.step (a,c,d,e)
    (j,b,k,w,t)
  | shift,(a,b,c,d,e) => (c,b,d,e,a)
  | cross,(a,b,c,d,e) => (a,c,d,b,e)

def send (w : List Letter) (z : Row) : IO Row := do
  match replay op op w z with
  | .inr out => return out
  | .inl _ => throw (IO.userError "lost workpiece")

def machine : IO Unit := do
  let mut wins := 0
  let mut entries := 0
  for z in rows do
    let mut q := z
    let mut seen := false
    for n in [:4] do
      let initial := q
      let mut phases := []
      for _ in [:3] do
        phases := q :: phases
        let after ← send [hit,shift,cross] q
        ensure (mass after == mass z && after == step q) "contact or routing"
        q := after
      for r in [false,true] do
        let success := phases.contains (twin r) && phases.contains (emptyLeft r) &&
          phases.contains (emptyRight r)
        if success then
          seen := true
          if n == 0 then entries := entries + 1
          ensure (initial == q) "cycle"
      q ← send [shift] q
    ensure (seen == (mass z == 2 || mass z == 3)) "wrong admission"
    if seen then
      ensure (q == z) "loss after four rounds"
      wins := wins + 1
  ensure (wins == 20 && entries == 6) "incorrect coverage"
  IO.println "32 rows via source, 6 live initially, 20 see twins and both blanks, 20 restored"

open Descent Circuit

def blanks : IO Unit := do
  let mut cleared := 0
  let mut ready := 0
  let mut released := 0
  let xs := addresses 1 2
  for n in [:256] do
    let p : Turnover.Panel 1 2 := fun i => n.testBit (2*i.2.1.val + i.2.2.toNat)
    let q : Turnover.Panel 1 2 := fun i => n.testBit (4 + 2*i.2.1.val + i.2.2.toNat)
    let r := n.testBit 2
    let mut panel := Rack.ready r p q
    let mut found := false
    let mut occupied := false
    let mut first := 0
    for k in [:12] do
      let clear := fun (rail : Rack.Rails (Address 1 2)) => xs.all fun i => rail i == (r,!r)
      let blank := clear panel.source || clear panel.target
      if k == 0 then occupied := !blank
      let atPhase := fun t => (List.finRange 2).all fun j =>
        Turnover.clears t (Turnover.site p q 0 j)
      ensure (blank == (atPhase (k%6) || atPhase ((k+5)%6))) "wrong common vacancy"
      if blank then found := true
      panel := Turnover.strike (layout 1 2) xs panel
      let same := xs.all fun i => panel.source i == Rack.coded r p i &&
        panel.target i == Rack.coded r q i
      if same && first == 0 then first := k+1
    if found then
      cleared := cleared + 1
      if occupied then released := released + 1
    ensure (first > 0 && 12 % first == 0) "period"
    if first == 12 then ready := ready + 1
  let n := 2
  ensure (cleared + 4*3^n + 3*2^n == 6*4^n + 2 && released + 4*3^n + 3*2^n == 4*4^n + 3)
    "vacancy census against physical scans"
  IO.println s!"256 double links, {cleared} with a common vacancy, {released} new, {ready} of least period 12"

def shared : IO Unit := do
  let xs := List.finRange 3
  for n in [:128] do
    let p := fun i : Fin 3 => n.testBit i.val
    let q := fun i : Fin 3 => n.testBit (3+i.val)
    let r := n.testBit 6
    let out := Bus.scan (Bus.loaded r p q) xs.reverse
    ensure (out.ref == r && xs.all (fun i => out.left i == Rack.coded r (fun j => p j ^^ q j) i &&
      out.right i == Rack.coded r p i)) "shared reference"
  IO.println "128 paired banks with a single shared reference"

abbrev Raw := Fin 5 ⊕ Letter

def actions : Raw → Row → Row
  | .inl i,(a,b,c,d,e) =>
    (a ^^ (i == 0), b ^^ (i == 1), c ^^ (i == 2), d ^^ (i == 3), e ^^ (i == 4))
  | .inr l,z => op l z

def measured : Alphabet.Table Row Raw where
  points := rows
  allPoints := covers
  commands := ((List.finRange 5).map Sum.inl) ++ [Sum.inr shift,Sum.inr hit,Sum.inr cross]
  allCommands := by
    rintro (i|l)
    · exact List.mem_append_left _ (List.mem_map.mpr ⟨i,List.mem_finRange _,rfl⟩)
    cases l <;> decide
  step := fun a x => (enact actions actions (.inr a) x).getRight (by rfl)

def discover : IO Unit := do
  let origin : Row := (false,false,false,false,false)
  if h : measured.connected? = true then
    let some (_,tick,turn) := Discovery.fromTable measured origin h
        | throw (IO.userError "no carrier found in raw table")
    let toRaw := fun w : List {a // a ∈ measured.executors} => w.map Subtype.val
    for z in rows do
      ensure (replay actions actions (toRaw tick) z == Sum.inr (step z)) "wrong recovered contact"
      ensure (replay actions actions (toRaw turn) z == Sum.inr (rotate z)) "wrong recovered rotation"
    IO.println s!"8 raw actions, 32 preparations, recovered words of lengths {tick.length}, {turn.length}"
  else throw (IO.userError "missing five-site geometry")

#eval search
#eval blanks
#eval shared
#eval machine
#eval discover
end UHM.MediumSweep
