import ActicaAutonomySlip
import ActicaAutonomyClock
set_option autoImplicit false

namespace UHM.Autonomy
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open ReceiverFactors
variable {X I Y : Type} (S : System X Unit (Bool × I) Y) (o : X)

/-- A single sensor per group can suffice. This is a calibration
condition at the origin, not an assumption that it reads every state. -/
def Detects (j : Bool → I) := ∀ i k,
  S.read (i,j i) (run S (pulses k) o) = S.read (i,j i) o ↔ Returns S o i k

def Loop (r : Nat) := 0 < r ∧ Returns S o false r ∧ Returns S o true r

/-- Length of a finite search window. Test first, then advance
both exposed ends by the same actual action. -/
def seek [DecidableEq Y] (j : Bool → I) : Nat → X → X → Option Nat
  | 0, _, _ => none
  | h+1, x, y =>
    if S.read (false,j false) x = S.read (false,j false) o ∧
       S.read (true,j true) y = S.read (true,j true) o then some 0
    else (seek j h (S.step () x) (S.step () y)).map Nat.succ

def stamp [DecidableEq Y] (j : Bool → I) (d h : Nat) :=
  seek S o j h (run S (pulses d) o) o

def contact [DecidableEq Y] (j : Bool → I) (d h : Nat) := (stamp S o j d h).isSome

variable [DecidableEq Y] {j : Bool → I} {r h : Nat}

omit [DecidableEq Y] in
private theorem step (k : Nat) :
    S.step () (run S (pulses k) o) = run S (pulses (k+1)) o := by
  rw [cat,append]; rfl

theorem search (det : Detects S o j) (h u v : Nat) :
    (seek S o j h (run S (pulses u) o) (run S (pulses v) o)).isSome = true ↔
      ∃ t < h, Returns S o false (u+t) ∧ Returns S o true (v+t) := by
  induction h generalizing u v with
  | zero => exact iff_of_false Bool.false_ne_true fun ⟨_,z,_⟩ => Nat.not_lt_zero _ z
  | succ h ih =>
    rw [seek]
    split
    · rename_i ok
      exact iff_of_true rfl ⟨0,Nat.succ_pos _,(det _ _).mp ok.1,(det _ _).mp ok.2⟩
    rename_i bad
    rw [step,step,Option.isSome_map,ih]
    constructor
    · rintro ⟨t,b,l,k⟩
      exact ⟨t+1,Nat.succ_lt_succ b,by rwa [← Nat.add_assoc,Nat.add_right_comm],
        by rwa [← Nat.add_assoc,Nat.add_right_comm]⟩
    rintro ⟨_|t,b,l,k⟩
    · exact False.elim (bad ⟨(det _ _).mpr l,(det _ _).mpr k⟩)
    exact ⟨t,Nat.lt_of_succ_lt_succ b,by rwa [Nat.add_right_comm,Nat.add_assoc],
      by rwa [Nat.add_right_comm,Nat.add_assoc]⟩

private theorem record (det : Detects S o j) (h u v t : Nat)
    (eq : seek S o j h (run S (pulses u) o) (run S (pulses v) o) = some t) :
    t < h ∧ Returns S o false (u+t) ∧ Returns S o true (v+t) := by
  induction h generalizing u v t with
  | zero => contradiction
  | succ h ih =>
    rw [seek] at eq
    split at eq
    · rename_i ok
      cases Option.some.inj eq
      exact ⟨Nat.succ_pos _,(det _ _).mp ok.1,(det _ _).mp ok.2⟩
    rw [step,step] at eq
    obtain ⟨w,seen,rfl⟩ := Option.map_eq_some_iff.mp eq
    obtain ⟨lt,l,r⟩ := ih _ _ _ seen
    rw [Nat.succ_eq_add_one]
    exact ⟨Nat.succ_lt_succ lt,by rwa [← Nat.add_assoc,Nat.add_right_comm],
      by rwa [← Nat.add_assoc,Nat.add_right_comm]⟩

theorem observed (det : Detects S o j) (d h : Nat) (ok : contact S o j d h = true) :
    ∃ t < h, stamp S o j d h = some t ∧ Returns S o false (d+t) ∧ Returns S o true t := by
  obtain ⟨t,seen⟩ := Option.isSome_iff_exists.mp ok
  obtain ⟨lt,l,r⟩ := record S o det h d 0 t seen
  exact ⟨t,lt,seen,l,by rwa [Nat.zero_add] at r⟩

theorem timed (det : Detects S o j) (d h : Nat) : contact S o j d h = true ↔
    ∃ t < h, Returns S o false (d+t) ∧ Returns S o true t := by
  have eq := search S o det h d 0
  simp only [Nat.zero_add] at eq
  exact eq

theorem within (det : Detects S o j) (loop : Loop S o r) (time : r ≤ h) (d : Nat) :
    contact S o j d h = true ↔ Dock S o d := by
  rw [timed S o det]
  refine ⟨fun ⟨t,_,a,b⟩ => ⟨t,a,b⟩,?_⟩
  rintro ⟨t,l,k⟩
  have p : Rendezvous.Period (fun u => orbit S o false (d+u)) r :=
    fun u => by dsimp only; rw [← Nat.add_assoc]; exact period S o loop.2.1 _
  exact ⟨t % r,Nat.lt_of_lt_of_le (Nat.mod_lt _ loop.1) time,
    (p.reduce t).trans l,((period S o loop.2.2).reduce t).trans k⟩

/-- Testing two adjacent loading times is complete for unrestricted
endpoint control. The necessity direction does not need a full window. -/
theorem adjacent (det : Detects S o j) (loop : Loop S o r) (time : r ≤ h) (d : Nat) :
    (contact S o j d h = true ∧ contact S o j (d+1) h = true) ↔ Local S o := by
  rw [within S o det loop time,within S o det loop time]
  refine ⟨fun ⟨l,k⟩ => separate S o (consecutive S o l k),fun ctrl => ?_⟩
  have any := (all S o).mpr ((origin S o).mpr ⟨ctrl,r,loop.1,loop.2.1⟩)
  exact ⟨any d,any (d+1)⟩

end UHM.Autonomy
