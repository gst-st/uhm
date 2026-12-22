import EncounterLatch
import EncounterGeneration
set_option autoImplicit false

/-! Run the contact-driven cell and compare its actual output to
independently advancing both orientations and reading every probe.
The oracle sees all probes. The device only sees its own socket. -/
open UHM UHM.JunctionAccess UHM.EncounterSocket UHM.EncounterLatch UHM.ContactTransport

def checkRing (k : Nat) : IO Nat := do
  let m := k+1
  let xs := List.finRange m
  let L := fun a x : Fin m => Fin.ofNat m (2*a.val + m - x.val)
  let mut trials := 0
  if ok : (xs.all fun a => xs.all fun x => L a (L a x) == x) = true then
    have invol : ∀ a x, L a (L a x) = x := fun a x => eq_of_beq
      (List.all_eq_true.mp (List.all_eq_true.mp ok a (List.mem_finRange a)) x (List.mem_finRange x))
    for a in xs do
      for b in xs do
        let p : Mirror (Fin m) := ⟨L a,L b,invol a,invol b⟩
        for x in xs do
          for offset in [1,2] do
            let y : Fin 4 × Fin 6 := (0,Fin.ofNat 6 offset)
            let mut state := (y,stage L p a b (seed x) 0)
            let mut ab := (a,b)
            let mut ba := (b,a)
            for t in List.range (12*(2*m+1)) do
              let openNow := t % 4 == 0 && (t+offset) % 6 == 0
              let equal := xs.all fun z => L ab.2 z == L ba.2 z
              let expected := if openNow && equal then some ab.2 else none
              unless report short long x state == expected do
                throw (IO.userError s!"socket mismatch m={m} a={a} b={b} x={x} phase={offset} t={t}")
              state := drive short long L p x state
              if openNow && !equal then
                ab := (ab.2,L ab.2 ab.1)
                ba := (ba.2,L ba.2 ba.1)
              trials := trials + 1
  else
    throw (IO.userError "invalid ring realization")
  return trials

/-- Stop at the first repeated state. A finite map can have transients. -/
def trace {α : Type} [BEq α] (next : α → α) (init : α) (fuel : Nat) :
    IO (List α × α) := do
  let mut prior := []
  let mut s := init
  for _ in List.range fuel do
    prior := s :: prior
    s := next s
    if prior.contains s then return (prior,s)
  throw (IO.userError "state space exhausted without repetition")

/-- Emit all return bits of the actual coupled motion. The independent
enumerator reconstructs the table, coverage and all successor states. -/
def generate (k : Nat) : IO Unit := do
  let m := k+1
  let xs := List.finRange m
  for code in List.range (m^(m*m)) do
    let L := fun z u : Fin m => Fin.ofNat m (code / m^(m*m-1-(z.val*m+u.val)))
    let test := fun v => xs.all fun z => L v (L v z) == z
    have valid (v : Fin m) (h : test v = true) : EncounterGeneration.Twice L v :=
      fun z => eq_of_beq (List.all_eq_true.mp h z (List.mem_finRange z))
    for a in xs do
      if ha : test a then
        for b in xs do
          if hb : test b then
            let spin := EncounterScan.turn (EncounterGeneration.frame L (valid a ha) (valid b hb))
            let (path,_) ← trace spin (false,a) (2*m)
            if (path.map Prod.snd).eraseDups.length == m then
              let mut bits := 0
              for z in xs do
                for v in [a,b] do
                  let next := EncounterScan.step spin Prod.snd (effect L (z,v))
                    (effect L (renew L (z,v)))
                  for x in xs do
                    let init := ((false,a),x)
                    let (_,r) ← trace next init (2*m*m)
                    bits := 2*bits + (r == init).toNat
              IO.println s!"{m} {code} {a} {b} {bits}"

def main : IO Unit := do
  for k in List.range 3 do generate k
  let mut trials := 0
  for k in List.range 9 do trials := trials + (← checkRing k)
  IO.eprintln s!"One-socket device against both ordered runs on rings 1..9, {trials} readings"
