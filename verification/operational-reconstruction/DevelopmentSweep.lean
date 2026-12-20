import ActicaReturnCases
set_option autoImplicit false

namespace UHM.DevelopmentSweep
open OperationalNetwork.Inquiry CarrierLoop Threshold Point
open Powered ReturnPort

def check (ok : Bool) (why : String) : IO Unit :=
  unless ok do throw (IO.userError why)

def sweep : IO Unit := do
  let mut calls := 0
  let mut issued := 0
  let mut visited := 0
  for z in rows do
    for q in [false,true] do
      let s : Body := (z,q)
      let mut body := s
      let mut payments := 0
      for _ in [0:4] do
        let out := contact body
        check (stock out == stock body && contact out == body) "broken physical return"
        payments := payments + (out.2 ^^ body.2).toNat
        body := cycle body
      check (body == s && payments == quota s) "wrong period or contact count"
      check ((payments > 0) == (2 ≤ available s && available s ≤ 4)) "missed row"
      visited := visited + 1
      for k in [-1,0,1,2] do
        for j in [-2,0,3] do
          let mut p := (cell j,s)
          for t in [0:4] do
            for _ in [0:4] do
              let turned := (contact p.2).2 ^^ p.2.2
              let result := actual k p.1 turned.toNat
              check (result.isSome == turned) "false receipt"
              if turned then issued := issued + 1
              calls := calls + 1
              let next := tick (actual k) p
              check (next.1 == result.getD p.1) "lost result or skipped refusal"
              p := next
            let gain := if k > 0 then (t+1)*payments else 0
            check (p == (cell (j+gain),s) && p == history (actual k) (cell j,s) (t+1))
              "source and carrier diverged"
  check (visited == 64 && calls == 12288) "incomplete sweep"
  IO.println s!"{visited} bodies, {calls} calls, {issued} issues, {calls-issued} refusals"

#eval sweep
end UHM.DevelopmentSweep
