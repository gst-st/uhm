import ActicaOffspring
import InquiryDuality
set_option autoImplicit false

/-! Finite controls. Simulate births by expanding every responding
founder. No part of the expansion looks up a maximizing policy. -/
namespace UHM.OffspringSweep
open OperationalNetwork.Inquiry
open Brood.Contact InquirySource Offspring

def check (ok : Bool) (msg : String) : IO Unit :=
  unless ok do throw (IO.userError msg)

def responses : List (Bool × Bool) :=
  [false,true].flatMap fun x => [false,true].map fun y => (x,y)

def reproduce (a b c d : Nat) (visible : Bool) (parents : List (Bool × Bool)) :=
  parents.flatMap fun p =>
    let l := if p.1 then b else a
    let r := if (if visible then p.2 else p.1) then d else c
    List.replicate l p ++ List.replicate r p

def tables : IO Unit := do
  let mut wins := 0
  let mut ties := 0
  let mut losses := 0
  for a in [:5] do
    for b in [:5] do
      for c in [:5] do
        for d in [:5] do
          let old := reproduce a b c d false
          let new := reproduce a b c d true
          let x := old responses
          let y := new responses
          let m := (old x).length
          let n := (new y).length
          check (x.length == y.length && x.length == Two.coarse a b c d 1 &&
            y.length == Two.fine a b c d 1) "first generation"
          check (m == Two.coarse a b c d 2 && n == Two.fine a b c d 2) "second generation"
          check ((m < n) == decide (max (a+c) (b+d) < max a b + max c d)) "forecast"
          if m < n then wins := wins+1 else if m == n then ties := ties+1 else losses := losses+1
  IO.println s!"two contacts: ahead {wins}, equal {ties}, behind {losses}"

def actuator : IO Unit := do
  let mut born := 0
  let mut empty := 0
  for linked in [false,true] do
    for i in [:11] do
      for w in [:7] do
        for v in [:7] do
          for p in ([id,fun x => x+1,fun x => x%2] : List Response) do
            let expect := p (min w (if linked then i/2 else min 1 i)) == v
            match output linked p i (w,v) with
            | .bud b q =>
              check (expect && b == linked && (List.range 8).all (fun j => q j == p j)) "inheritance"
              born := born + 1
            | .idle =>
              check (!expect) "missed contact"
              empty := empty + 1
            | _ => throw (IO.userError "unresolved socket")
  for t in [:9] do
    for u in [:9] do
      let schedule := [(t,row 2),(u,row 2)]
      for b in [false,true] do
        let raw (i : Nat) := if b then min 3 (1+i/2) else if i == 0 then 1 else 2
        check (Lineage.size 1 (series b id schedule) == raw t * raw u) "generation timing"
  IO.println s!"Actica: born {born}, rejected {empty}, 162 schedule counts"

def delayed : IO Unit := do
  let xs := [6,6,6,5,5,5,1,1,1]
  let ys := [5,6,1,5,6,1,5,6,1]
  let mut old := List.replicate 9 1
  let mut new := List.replicate 9 1
  let mut first : Option Nat := none
  for n in [:17] do
    check (old.sum == Three.merged 5 n && new.sum == Three.split 5 n) "third command"
    if old.sum < new.sum && first.isNone then first := some n
    if 2 ≤ n && n < 16 then check (new.sum < old.sum) "temporary lead"
    old := List.zipWith (· * ·) old (List.zipWith (· + ·) xs [5,5,5,6,6,6,1,1,1])
    new := List.zipWith (· * ·) new (List.zipWith (· + ·) xs ys)
  check (first == some 16) "first crossing"
  IO.println "third command: first lead at generation 16"

#eval tables
#eval actuator
#eval delayed
end UHM.OffspringSweep
