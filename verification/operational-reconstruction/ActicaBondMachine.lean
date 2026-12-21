import ActicaBondWork
set_option autoImplicit false

/-! End-to-end link from raw site occupations to the self-returning
source. The two residual patches and the polarity of each address
cell belong to the state, even though the readout ignores them. -/
namespace UHM.BondMachine

open BondCell BondCapture BondPress
open CarrierContact (idle digit)
open ReturnBridge

def carry : List Patch → Option (List Patch)
  | [] => none
  | p :: ps =>
    if mode p = idle then some (swapA p :: ps)
    else if mode p = digit false then some (swapB p :: ps)
    else if mode p = digit true then (carry ps).map (swapB p :: ·)
    else none

theorem carry_projects (ps : List Patch) :
    (carry ps).map (List.map mode) = CarrierBank.advance (ps.map mode) := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    rw [carry,List.map_cons,CarrierBank.advance]
    split
    · rfl
    split
    · rfl
    split
    · rw [← ih]
      cases carry ps <;> rfl
    rfl

theorem invariant {ps qs : List Patch} (h : carry ps = some qs) :
    qs.map inventory = ps.map inventory := by
  induction ps generalizing qs with
  | nil => cases h
  | cons p ps ih =>
    rw [carry] at h
    split at h
    · cases h; simp [inventory]
    split at h
    · cases h; simp [inventory]
    split at h
    · cases e : carry ps with
      | none => rw [e] at h; cases h
      | some rest =>
        rw [e] at h
        cases h
        rw [List.map_cons,List.map_cons,ih e]
        simp [inventory]
    cases h

def cycle (ps : List Patch) : Nat → Option (List Patch)
  | 0 => some ps
  | n+1 => (cycle ps n).bind carry

theorem simulate (ps : List Patch) (init : ∀ p ∈ ps, mode p = idle) (n : Nat) :
    (cycle ps n).map (List.map mode) = CarrierBank.run ps.length n := by
  induction n with
  | zero =>
    have eq : ps.map mode = List.replicate ps.length idle := by
      apply List.eq_replicate_iff.mpr
      refine ⟨List.length_map _,?_⟩
      intro a mem
      obtain ⟨p,hp,rfl⟩ := List.mem_map.mp mem
      exact init p hp
    simp [cycle,CarrierBank.run,eq]
  | succ n ih =>
    rw [cycle,CarrierBank.run,← ih]
    cases cycle ps n with
    | none => rfl
    | some xs => exact carry_projects xs

def output (p : Patch) (ps : List Patch) (n : Nat) :=
  ((cycle ps n).map (List.map mode)).map
    (CarrierBank.read BondCapture.turn revertTurn (mode p))

theorem observe (p : Patch) (ps : List Patch) (init : ∀ x ∈ ps, mode x = idle) (n : Nat) :
    output p ps n = if n+1 < 2^(ps.length+1)
      then some (mode (ReturnQueue.q forward backward p n)) else none := by
  rw [output,simulate ps init,CarrierBank.simulation,projection]

def port (x : Triple Patch) := (execute press x).1
def residual (x : Triple Patch) := (execute press x).2

/-- A spent block remains available for reversal once its address
cell has returned to the idle position with its polarity retained. -/
theorem refund (x : Triple Patch) (h : Fresh x) (p : Patch)
    (blank : mode p = idle) (same : p.1 = (port x).1) :
    execute press.reverse (p,residual x) = x := by
  have restored : p = port x := BondCell.ext same (blank.trans (release x h).symm)
  rw [restored]
  exact undo press x

def Equilibrated (e : Nat → Int) (p : Patch) :=
  charge p = 2 ∧ BondWork.Stable e p

theorem prepare (e : Nat → Int) (sign : 0 < BondWork.gap e) (p : Patch)
    (h : Equilibrated e p) : Paired p :=
  (BondWork.positive e _ h.1 sign).mp h.2

/-- No time tags, no predesignated idle patch in the input block. -/
theorem from_bonds (e : Nat → Int) (sign : 0 < BondWork.gap e)
    (xs : List (Triple Patch))
    (init : ∀ x ∈ xs, Equilibrated e x.1 ∧ Equilibrated e x.2.1 ∧ Equilibrated e x.2.2)
    (p : Patch) (h : charge p = 2) :
    Continues BondCapture.turn revertTurn (mode p) ready ∧
    ∀ n, output p (xs.map port) n = if n+1 < 2^(xs.length+1)
      then some (mode (ReturnQueue.q forward backward p n)) else none := by
  refine ⟨branch p h,fun n => ?_⟩
  have all (t : Patch) (mem : t ∈ xs.map port) : mode t = idle := by
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp mem
    obtain ⟨a,b,c⟩ := init x hx
    exact release x ⟨prepare e sign _ a,prepare e sign _ b,prepare e sign _ c⟩
  rw [observe p _ all,List.length_map]

/-- The alternative route exports a phase per unrestricted patch. -/
theorem from_arrivals (p : Patch) (xs : List Patch) (full : ∀ x ∈ xs, charge x = 2)
    (n : Nat) :
    output p (xs.map arrival) n = if n+1 < 2^(xs.length+1)
      then some (mode (ReturnQueue.q forward backward p n)) else none := by
  have all (t : Patch) (mem : t ∈ xs.map arrival) : mode t = idle := by
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp mem
    exact (entered _ (full x hx)).2.1
  rw [observe p _ all,List.length_map]

end UHM.BondMachine
