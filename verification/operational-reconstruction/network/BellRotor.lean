import BellCycles
import BellFlux
set_option autoImplicit false

/-! A rotor has private state as well as a visible report. Each local
wrap supplies one use of every exit at the current report. The remaining
uses are carried forward as debt. When the full state returns, these
debts cancel and the observed edge counts give a stationary flow. -/
namespace OperationalNetwork.Bell.Rotor
open Flux
variable {X S : Type} [DecidableEq X]

def hit (x y : X) : Nat := if x = y then 1 else 0

structure Device (r : Register X) (S : Type) where
  step : S → S
  report : S → X
  wrap : S → Bool
  debt : S → X → X → Nat
  localLaw : ∀ s x y,
    hit (report s) x * hit (report (step s)) y + debt (step s) x y =
      debt s x y + (hit (report s) x * (wrap s).toNat) * r.edge x y

variable {r : Register X} (d : Device r S) (s : S)

/-- Accumulate departures starting at s, excluding the terminal state. -/
def count (f : S → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => count f n + f (orbit d.step n s)

def visits (n : Nat) (x : X) := count d s (fun t => hit (d.report t) x) n
def wraps (n : Nat) (x : X) :=
  count d s (fun t => hit (d.report t) x * (d.wrap t).toNat) n
def traffic (n : Nat) (x y : X) :=
  count d s (fun t => hit (d.report t) x * hit (d.report (d.step t)) y) n

/-- Open executions keep both boundary terms. -/
theorem account (n : Nat) (x y : X) :
    traffic d s n x y + d.debt (orbit d.step n s) x y =
      d.debt s x y + wraps d s n x * r.edge x y := by
  induction n with
  | zero => simp [traffic,count,orbit,wraps]
  | succ n ih =>
    have pay := d.localLaw (orbit d.step n s) x y
    unfold traffic wraps at ih ⊢
    rw [count,count,orbit,Nat.add_mul]
    omega

variable {d s} {n : Nat}

theorem closedTraffic (closed : orbit d.step n s = s) (x y : X) :
    traffic d s n x y = wraps d s n x * r.edge x y := by
  have e := account d s n x y
  rw [closed] at e
  omega

omit [DecidableEq X] in
private theorem add (l : List X) (f g : X → Nat) :
    (l.map (fun x => f x + g x)).sum = (l.map f).sum + (l.map g).sum := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    simp only [List.map_cons,List.sum_cons,ih]
    omega

omit [DecidableEq X] in
private theorem factor (l : List X) (f : X → Nat) (k : Nat) :
    (l.map (fun x => k * f x)).sum = k * (l.map f).sum := by
  induction k with
  | zero => simp [List.map_const',List.sum_replicate_nat]
  | succ _ ih => simp only [Nat.succ_mul,add,ih]

private theorem one (x : X) (l : List X) (once : l.Nodup) (mem : x ∈ l) :
    (l.map (hit x)).sum = 1 := by
  induction l with
  | nil => exact False.elim (List.not_mem_nil mem)
  | cons y l ih =>
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp once
    rw [List.map_cons,List.sum_cons]
    by_cases eq : x = y
    · subst y
      have zero : l.map (hit x) = l.map (fun _ => 0) := by
        apply List.map_congr_left
        intro z hz
        exact ite_eq_right (fun same : x = z => fresh (same.symm ▸ hz))
      simp [zero,List.map_const',List.sum_replicate_nat,hit]
    rw [ih tail ((List.mem_cons.mp mem).resolve_left eq)]
    simp [hit,eq]

variable (d s)

private theorem marginal (f : S → X → Nat) (g : S → Nat)
    (single : ∀ t, (r.reports.map (f t)).sum = g t) (n : Nat) :
    (r.reports.map (fun x => count d s (fun t => f t x) n)).sum = count d s g n := by
  induction n with
  | zero => simp [count,List.map_const',List.sum_replicate_nat]
  | succ n ih => simp only [count,add,ih,single]

theorem departures (n : Nat) (x : X) :
    (r.reports.map (traffic d s n x)).sum = visits d s n x := by
  apply marginal d s (fun t y => hit (d.report t) x * hit (d.report (d.step t)) y)
  intro t
  rw [factor,one _ _ r.once (r.covers _),Nat.mul_one]

theorem arrivals (n : Nat) (y : X) :
    (r.reports.map (fun x => traffic d s n x y)).sum + hit (d.report s) y =
      visits d s n y + hit (d.report (orbit d.step n s)) y := by
  have total := marginal d s (fun t x => hit (d.report t) x * hit (d.report (d.step t)) y)
    (fun t => hit (d.report (d.step t)) y) (by
      intro t
      simp only [Nat.mul_comm _ (hit (d.report (d.step t)) y)]
      rw [factor,one _ _ r.once (r.covers _),Nat.mul_one]) n
  unfold traffic visits
  rw [total]
  clear total
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [count,count,orbit]
    omega

variable {d s}

/-- The outgoing traffic at x is its number of complete wraps
times the number of exits listed there. -/
theorem reportCount (closed : orbit d.step n s = s) (x : X) :
    visits d s n x = wraps d s n x * degree r x := by
  rw [← departures]
  have e : traffic d s n x = fun y => wraps d s n x * r.edge x y :=
    funext (closedTraffic closed x)
  rw [e,factor]
  rfl

theorem stationary (closed : orbit d.step n s = s) : Stationary r (wraps d s n) := by
  intro y
  have e := arrivals d s n y
  rw [closed,reportCount closed] at e
  simp only [closedTraffic closed] at e
  exact Nat.add_right_cancel e

theorem observed (closed : orbit d.step n s = s) : Visits r (visits d s n) :=
  ⟨1,by decide,wraps d s n,stationary closed,fun x => by
    rw [Nat.one_mul,reportCount closed]⟩

theorem ratio (closed : orbit d.step n s = s) (paths : Communicates r)
    (bal : Balanced r) (x y : X) :
    visits d s n x * degree r y = visits d s n y * degree r x :=
  (visitLaw paths bal _).mp (observed closed) x y

private theorem first (d : Device r S) (s : S) (k : Nat) :
    0 < visits d s (k+1) (d.report s) := by
  induction k with
  | zero => simp [visits,count,orbit,hit]
  | succ k ih =>
    unfold visits at ih ⊢
    rw [count]
    exact Nat.lt_of_lt_of_le ih (Nat.le_add_right _ _)

/-- A nonempty closed run visits every communicating report, even when
the register is unbalanced. -/
theorem covered (closed : orbit d.step (n+1) s = s) (paths : Communicates r) (x : X) :
    0 < wraps d s (n+1) x ∧ 0 < visits d s (n+1) x := by
  have start := first d s n
  rw [reportCount closed] at start
  have live := positive paths (stationary closed) (Nat.pos_of_mul_pos_right start) x
  rw [reportCount closed]
  exact ⟨live,Nat.mul_pos live (r.exits x)⟩

/-- Exclude the empty run, for which every report has zero visits. -/
theorem equalIffRegular (closed : orbit d.step (n+1) s = s) (paths : Communicates r)
    (bal : Balanced r) :
    (∀ x y, visits d s (n+1) x = visits d s (n+1) y) ↔ Regular r := by
  constructor
  · intro same x y
    have e := ratio closed paths bal x y
    rw [same y x] at e
    exact Nat.eq_of_mul_eq_mul_left (covered closed paths x).2 e.symm
  intro reg x y
  have e := ratio closed paths bal x y
  rw [reg y x] at e
  exact Nat.eq_of_mul_eq_mul_right (r.exits x) e

theorem equalIffBalanced (closed : orbit d.step (n+1) s = s) (paths : Communicates r)
    (reg : Regular r) :
    (∀ x y, visits d s (n+1) x = visits d s (n+1) y) ↔ Balanced r := by
  constructor
  · intro same
    have flow := (regularVisits reg _).mp (observed closed)
    have flat : visits d s (n+1) = fun _ => visits d s (n+1) (d.report s) :=
      funext (fun x => same x _)
    rw [flat] at flow
    exact (uniformIff r (first d s n)).mp flow
  exact fun bal => (equalIffRegular closed paths bal).mpr reg

/-- The state records the last end visited and whether we are at the
centre. The centre alternates exits. Its right exit is still owed after
the departure to the left end and until the departure to the right. -/
def shuttle : Device line (Bool × Bool) where
  report := fun s => if s.2 then none else some s.1
  step := fun s => if s.2 then (!s.1,false) else (s.1,true)
  wrap := fun s => !s.2 || s.1
  debt := fun s x y => if !s.1 && x.isNone && y == some true then 1 else 0
  localLaw := by
    simp only [Prod.forall,Option.forall]
    decide

theorem shuttleRun :
    let start := (false,false)
    let m := visits shuttle start 4
    orbit shuttle.step 4 start = start ∧
    m (some false) = 1 ∧ m none = 2 ∧ m (some true) = 1 ∧ Visits line m := by
  exact ⟨rfl,rfl,rfl,rfl,observed (d := shuttle) (n := 4) rfl⟩

#print axioms account
#print axioms closedTraffic
#print axioms departures
#print axioms arrivals
#print axioms reportCount
#print axioms stationary
#print axioms observed
#print axioms ratio
#print axioms covered
#print axioms equalIffRegular
#print axioms equalIffBalanced
#print axioms shuttleRun
end OperationalNetwork.Bell.Rotor
