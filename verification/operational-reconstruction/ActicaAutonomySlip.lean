import ActicaReceiverFactors
import ActicaRendezvous
set_option autoImplicit false

namespace UHM.Autonomy
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open ReceiverFactors
variable {X I Y : Type} (S : System X Unit (Bool × I) Y) (o : X)

def pulses (n : Nat) := List.replicate n ()
def orbit (i : Bool) (n : Nat) := key S o i (pulses n)
def Returns (i : Bool) (n : Nat) := orbit S o i n = orbit S o i 0

/-- Loaded at different times, both groups are driven by the very
same command. They must return to their full predictive classes. -/
def Dock (d : Nat) := ∃ t, Returns S o false (d+t) ∧ Returns S o true t

theorem unary (p : List Unit) : p = pulses p.length := by
  induction p with
  | nil => rfl
  | cons a p ih => exact congrArg (a :: ·) ih

theorem cat (m n : Nat) : pulses (m+n) = pulses m ++ pulses n := by
  have k := (unary (pulses m ++ pulses n)).symm
  simpa only [pulses,List.length_append,List.length_replicate] using k

variable {i : Bool} {u v d e : Nat}
theorem shift (eq : orbit S o i u = orbit S o i v) (k : Nat) :
    orbit S o i (k+u) = orbit S o i (k+v) := by
  rw [Nat.add_comm k,Nat.add_comm k v]
  unfold orbit
  rw [cat,cat]
  exact stable S o eq _

theorem period (h : Returns S o i d) : Rendezvous.Period (orbit S o i) d :=
  fun n => shift S o h n

theorem again (h : Returns S o i d) (k : Nat) : Returns S o i (d*k) :=
  by simpa only [Returns,Nat.zero_add] using (period S o h).multiple k 0

theorem combine (h : Returns S o i d) (k : Returns S o i e) : Returns S o i (d+e) :=
  (period S o k d).trans h

theorem combineDock (h : Dock S o d) (k : Dock S o e) : Dock S o (d+e) := by
  obtain ⟨t,l,r⟩ := h
  obtain ⟨w,a,b⟩ := k
  exact ⟨t+w,by rw [Nat.add_add_add_comm]; exact combine S o l a,combine S o r b⟩

theorem repeatDock (h : Dock S o d) (k : Nat) : Dock S o (d*k) := by
  induction k with
  | zero => exact ⟨0,rfl,rfl⟩
  | succ k ih => rw [Nat.mul_succ]; exact combineDock S o ih h

/-- A positive feasible delay d+t supplies its own cancellation cycle.
No inverse command is made available to the agent. -/
theorem delayPeriod (h : Dock S o d) : Rendezvous.Period (Dock S o) d := by
  intro n
  apply propext
  refine ⟨?_,fun k => combineDock S o k h⟩
  obtain ⟨t,l,r⟩ := h
  intro k
  cases pos : d+t with
  | zero =>
    have hd : d = 0 := by omega
    rwa [hd,Nat.add_zero] at k
  | succ m =>
    obtain ⟨w,a,b⟩ := combineDock S o k (repeatDock S o (d:=d) ⟨t,l,r⟩ m)
    refine ⟨w,?_,b⟩
    have eq : n+d+d*m+w = (n+w)+(d+t)*d := by
      rw [pos,Nat.succ_mul,Nat.mul_comm m d]
      omega
    rw [eq,(show Returns S o false (n+w+(d+t)*d) = Returns S o false (n+w) from
      congrArg (· = orbit S o false 0) ((period S o l).multiple d (n+w)))] at a
    exact a

theorem consecutive (h : Dock S o d) (k : Dock S o (d+1)) : Dock S o 1 := by
  rw [Nat.add_comm,delayPeriod S o h 1] at k
  exact k

private theorem fromOrigin (i : Bool) {t : Nat}
    (x : orbit S o i t = orbit S o i 1)
    (y : Returns S o (!i) t) : Isolates S o i [()] (pulses t) := by
  intro p
  rw [unary p,← cat,show [()] = pulses 1 from rfl,← cat]
  exact ⟨shift S o x _,shift S o y _⟩

/-- Recovery after a single missed pulse constructs both isolating
programs. If t further ticks recover, t+1 and t*t implement them. -/
theorem separate (h : Dock S o 1) : Local S o := by
  obtain ⟨t,l,r⟩ := h
  rw [Nat.add_comm] at l
  intro i a
  cases i with
  | false =>
    refine ⟨pulses (t*t),fromOrigin S o false ?_ (again S o r t)⟩
    cases t with
    | zero => exact Eq.symm l
    | succ n =>
      rw [show (n+1)*(n+1) = 1+(n+1+1)*n by
        rw [Nat.mul_succ,Nat.succ_mul (n+1)]; omega]
      exact (period S o l).multiple n 1
  | true =>
    refine ⟨pulses (t+1),fromOrigin S o true ?_ l⟩
    rw [Nat.add_comm]
    exact period S o r 1

/-- Local control alone does not regenerate a transient left orbit. -/
theorem origin : Dock S o 1 ↔ Local S o ∧ ∃ k, 0 < k ∧ Returns S o false k := by
  constructor
  · intro h
    have fact := separate S o h
    obtain ⟨t,l,_⟩ := h
    exact ⟨fact,1+t,by omega,l⟩
  rintro ⟨locality,k,p,ret⟩
  cases k with
  | zero => contradiction
  | succ k =>
    obtain ⟨w,both⟩ := compile S o locality false (pulses k)
    have l : orbit S o false w.length = orbit S o false k := by
      unfold orbit
      rw [← unary w]
      exact (both []).1
    refine ⟨w.length,?_,?_⟩
    · exact (shift S o l 1).trans (by rw [Nat.add_comm]; exact ret)
    unfold Returns orbit
    rw [← unary w]
    exact (both []).2

theorem all : (∀ d, Dock S o d) ↔ Dock S o 1 :=
  ⟨fun h => h 1,fun h k => by simpa only [Nat.one_mul] using repeatDock S o h k⟩

end UHM.Autonomy
