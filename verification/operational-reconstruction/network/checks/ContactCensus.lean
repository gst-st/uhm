import OpenContact
import ContactDecision
set_option autoImplicit false

/-! Enumerate only off-diagonal observations, in increasing column order.
Every row is injective and lacks exactly one output. Complete each possible
row once, before testing the laws on all labelled tables. -/
namespace UHM.ContactCensus

def injections {α : Type} [BEq α] : Nat → List α → List (List α)
  | 0, _ => [[]]
  | k+1, xs => xs.flatMap fun x => (injections k (xs.erase x)).map (x :: ·)

abbrev Row := Array Nat

def complete {k : Nat} (xs : List (Fin (k+1))) (a : Fin (k+1))
    (observed : List (Fin (k+1))) : IO Row := do
  if h : observed.length = k then
    let r : OpenContact.Row a := fun ⟨b,ne⟩ =>
      if hb : b < a then observed[b.val]'(by omega) else observed[b.val-1]'(by omega)
    let some d := OpenContact.recover r xs
      | throw (IO.userError "missing diagonal")
    let full := xs.map (OpenContact.fill r d)
    unless full.eraseIdx a.val == observed do
      throw (IO.userError "changed off-diagonal output")
    return (full.map Fin.val).toArray
  else
    throw (IO.userError "incorrect number of observations")

/-- One integer per table. Above the six flags are the base-n digits of D. -/
def profile (xs : List Nat) (t : Array Row) : Nat :=
  let act := fun a x : Nat => t[a]![x]!
  let d := fun a => act a a
  let transport := xs.all fun a => xs.all fun b => xs.all fun x =>
    act (act a b) (act a x) == act a (act b x)
  let same := xs.all fun a => t[d a]! == t[a]!
  let equivariant := xs.all fun a => xs.all fun b => d (act a b) == act a (d b)
  let faithful := t.toList.eraseDups.length == t.size
  let diagonalTwice := xs.all fun a => d (d a) == a
  let rowsTwice := xs.all fun a => xs.all fun x => act a (act a x) == x
  let code := xs.foldl (fun k a => k*t.size + d a) 0
  64*code + 32*transport.toNat + 16*same.toNat + 8*equivariant.toNat +
    4*faithful.toNat + 2*diagonalTwice.toNat + rowsTwice.toNat

def emit (xs : List Nat) (last : List Row) : List (List Row) → Array Row → IO Unit
  | [], t => IO.println (String.intercalate " " (last.map fun r => toString (profile xs (t.push r))))
  | rows :: rest, t => do
    for r in rows do emit xs last rest (t.push r)

def census (k : Nat) : IO Unit := do
  let xs := List.finRange (k+1)
  let observations := injections k xs
  let choices := fun a => observations.mapM (complete xs a)
  emit (List.range (k+1)) (← choices (Fin.last k)) (← (xs.take k).mapM choices) #[]

open ContactTransport.Decision

/-- Check the actual latching controller against direct displacement,
including post-agreement rounds, both orientations and even periods. -/
def rings (k : Nat) : IO Unit := do
  let m := k+1
  let xs := List.finRange m
  let L := fun a x : Fin m => Fin.ofNat m (2*a.val + m - x.val)
  for a in xs do
    for b in xs do
      let mut common := none
      for n in List.range (2*m+1) do
        if common.isNone && (2*(2*n+1)*(m+b.val-a.val)) % m == 0 then
          common := some (xs.map fun x =>
            (2*b.val + m - x.val + 2*n*(m+b.val-a.val)) % m)
        let output := read L xs (run L xs a b n)
        unless output.map (fun f => xs.map fun x => (f x).val) == common do
          throw (IO.userError s!"bad latch on {m} marks at {a.val},{b.val},{n}")

end UHM.ContactCensus

def main : IO Unit := do
  for k in List.range 12 do UHM.ContactCensus.rings k
  for k in List.range 4 do UHM.ContactCensus.census k
