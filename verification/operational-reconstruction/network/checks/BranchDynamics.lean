import ActicaBranchClass
set_option autoImplicit false

open UHM UHM.BranchDriver UHM.BranchExecution UHM.BranchCounts
open UHM.BranchSampling UHM.BranchFlux UHM.ContactMeter

/-- A physical scale already exhibited by the calibration theorem. -/
def unitDevice : Scale := ⟨12,8,2,6,24,by decide,rfl,examples.2.2⟩

/-- Query the physical channel, independently classify the two grants
by direct comparison, and check both sampling schedules. -/
def checkRun (s : Stock) (h k : Nat) : IO Unit := do
  let mut x := s
  let mut count := #[0,0,0,0]
  let mut credit0 := credit s
  for _ in [:h+h] do
    let some i := pick x | throw (IO.userError "missing first event")
    let some j := pick (advance k x) | throw (IO.userError "missing second event")
    let some y := mixed unitDevice k x | throw (IO.userError "no response")
    let some (m,t) := terminal 2 6 k x | throw (IO.userError "unfinished chamber")
    let predicted := 24*24 + 4*(t.left-t.right)
    unless y == predicted && y == 24*outcome i j && t.pending.isEmpty do
      throw (IO.userError "response disagrees with the preparation")
    unless advance (h+h-(k+k)+1) m == tick x && stride h k 0 x == x do
      throw (IO.userError "sampling phase drift")
    unless pick (advance h x) == some (!i) && mixed unitDevice k (mirror x) == some (48*24-y) do
      throw (IO.userError "reflection failure")
    let idx := (if i then 2 else 0) + if j then 1 else 0
    count := count.set! idx (count[idx]!+1)
    let next := tick x
    unless mass next == mass s && width next == h && credit next + (if i then 2 else 0) == credit0 + 1 do
      throw (IO.userError "transfer failure")
    credit0 := credit next
    x := next
  unless x == s && count == #[h-k,k,k,h-k] do throw (IO.userError "law failed")

def main : IO Unit := do
  let mut trials := 0
  let mut events := 0
  let mut ties := 0
  for l in [:6] do
    for r in [:6] do
      for z in [:5] do
        let s : Stock := ⟨l,r,z⟩
        if l == r then
          unless (pick s).isNone && tick s == s && (mixed unitDevice 1 s).isNone do
            throw (IO.userError "symmetry was broken by a default")
          ties := ties+1
        else
          let h := max l r - min l r + z
          for k in [:h+1] do
            checkRun s h k
            trials := trials+1
            events := events+h+h
  IO.println s!"{trials} active preparations and delays, {events} recorded trials, {ties} ties without a default"
  for h in [2,3,4] do
    let s : Stock := ⟨h,0,0⟩
    let mut series := #[]
    for i in [:h+h] do
      let some y := mixed unitDevice 1 (advance i s) | throw (IO.userError "missing trial")
      series := series.push (y/24)
    IO.println s!"width {h}, lag 1, measured {series}"
