import ActicaBranchClass
import ActicaBornChannel
set_option autoImplicit false

/-! A detector earns its raw responses on every step. Exactly one port
emits an equal-sized packet. Even its size is not supplied by a Born
normalization. Returning registers force the packet size and the counts. -/
namespace UHM.BornTransfer
open OperationalNetwork.SevenReadout
open MathFoundations.Autogeny ActionFrequency
open BornChannel

variable {L X : Type} [DecidableEq L]

structure Recorder (X L : Type) where
  step : X → X
  report : X → L
  packet : Int

variable (s : Recorder X L) (x : X) (r : L → Int)

def bit (i : L) (y : X) := decide (s.report y = i)
def count (n : Nat) (i : L) : Int := hits s.step (bit s i) x n
def edge (i : L) (y z : X) (d : Int) :=
  z = s.step y ∧ d = (if s.report y = i then s.packet else 0) - r i

open ActionTransfer (Walk Bounded Potential)

/-- No store on the input. Each port has only a meter for the net
exchange on returning experiments, including arbitrary repetitions. -/
def Repeatable := ∀ i, Bounded (edge s r i) x

theorem path (n : Nat) (i : L) :
    Walk (edge s r i) x (Nat.repeat s.step n x) (count s x n i * s.packet - n * r i) := by
  induction n generalizing x with
  | zero =>
    simp only [count,hits,Int.natCast_zero,Int.zero_mul,Int.sub_zero,Nat.repeat.eq_1]
    exact .refl _
  | succ n ih =>
    have t := Walk.cons (R := edge s r i) (x := x) (y := s.step x)
      (d := (if s.report x = i then s.packet else 0) - r i) ⟨rfl,rfl⟩ (ih (s.step x))
    rw [advance s.step x n] at t
    rw [Nat.repeat.eq_2]
    have f : count s x (n+1) i * s.packet - ((n+1 : Nat) : Int) * r i =
        ((if s.report x = i then s.packet else 0) - r i) +
        (count s (s.step x) n i * s.packet - n * r i) := by
      by_cases e : s.report x = i <;> simp [count,hits,bit,e,Int.add_mul] <;> omega
    rw [f]
    exact t

theorem window (h : Repeatable s x r) (i : L) (routes : ActionTransfer.Routes (edge s r i) x) :
    ∃ V : X → Int, Potential (edge s r i) V ∧
      ∀ n : Nat, V (Nat.repeat s.step n x) + count s x n i * s.packet = V x + n * r i := by
  obtain ⟨V,law⟩ := (ActionTransfer.exactTransfer _ _ routes).mp (h i)
  refine ⟨V,law,fun n => ?_⟩
  have := ActionTransfer.accountPath _ law (path s x r n i)
  omega

def Ports (ls : List L) := ∀ i : L, total ls (fun j => if i = j then 1 else 0) = 1

theorem partition (ls : List L) (ports : Ports ls) (n : Nat) :
    total ls (count s x n) = n := by
  induction n generalizing x with
  | zero =>
    have f : total ls (fun _ => 0) = 0 := by
      clear ports
      induction ls with
      | nil => rfl
      | cons i t ih => exact (Int.zero_add _).trans ih
    exact f
  | succ n ih =>
    have splitCount (i : L) : count s x (n+1) i =
        (if s.report x = i then 1 else 0) + count s (s.step x) n i := by
      by_cases e : s.report x = i <;> simp [count,hits,bit,e]
    rw [funext splitCount,sumAdd,ports,ih,Int.natCast_succ,Int.add_comm]

/-- Equal packets and exclusivity make normalization a conclusion. -/
theorem closed (ls : List L) (ports : Ports ls) (h : Repeatable s x r)
    {n : Nat} (pos : 0 < n) (back : Nat.repeat s.step n x = x) :
    s.packet = total ls r ∧ ∀ i, count s x n i * total ls r = n * r i := by
  have f (i : L) : count s x n i * s.packet = (n : Int) * r i := by
    have e := path s x r n i
    rw [back] at e
    exact Int.sub_eq_zero.mp ((ActionTransfer.repeatCriterion _ _).mp (h i) _ e)
  have e := congrArg (total ls) (funext f)
  rw [sumScaleRight,partition s x ls ports,sumScale] at e
  have a := Int.eq_of_mul_eq_mul_left (by omega) e
  exact ⟨a,fun i => by rw [← a]; exact f i⟩

/-- Conversely, on a returning drive, such a readout admits a
canonical least reserve, calculated separately at *every phase*.
The drive is unmodified. The existence does not identify a physical store. -/
theorem reconstruct (i : L) (a b : Nat) {p : Nat} (cost : 0 < a+b)
    (pos : 0 < p) (cycle : Nat.repeat s.step p x = x) :
    Limit s.step (bit s i) x b (a+b) ↔
    ∃ V, BranchFlux.Transfer s.step (bit s i) V a b x ∧
      ∀ W, BranchFlux.Transfer s.step (bit s i) W a b x → ∀ k : Nat,
        V (Nat.repeat s.step k x) ≤ W (Nat.repeat s.step k x) := by
  constructor
  · intro l
    exact ⟨_,(ActionTransfer.criterion _ _ _ _ _ cost pos cycle).mp l,
      fun _ h k => ActionTransfer.minimal _ _ _ _ _ h k p⟩
  · rintro ⟨V,h,_⟩
    have sum := ActionTransfer.balance _ _ _ _ _ h 0 p
    simp only [Nat.zero_add,Nat.repeat.eq_1,cycle] at sum
    have net := Nat.add_left_cancel sum
    exact (ActionTransfer.criterion _ _ _ _ _ cost pos cycle).mpr
      (ActionTransfer.realize _ _ _ _ _ pos cycle net)

end UHM.BornTransfer
