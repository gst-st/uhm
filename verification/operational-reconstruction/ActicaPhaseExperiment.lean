import ActicaOneContact
import ActicaPhaseEcho
import ActicaBornSource
set_option autoImplicit false

/-! From future tests of a lab through the two wirings to counts.
A witness shows that calibration can actually be met at this interface. -/
namespace UHM.PhaseExperiment
open ContactObservation PhaseFrame PhaseWord BornChannel BornSource
open OperationalNetwork.SevenReadout (G sq total)
open MathFoundations.Autogeny.ActionObservation

theorem prediction {X O : Type} (L : Lab X O) (t : Tested L)
    (p : X) (r : Signal L × Signal L → Int)
    (h : Calibrated (contact L t) (prepare L p) r)
    (z : Bool → G)
    (positive : let w := reading (contact L t) (prepare L p) r
                0 < w (z false) + w (z true)) (i : Bool) :
    let w := reading (contact L t) (prepare L p) r
    let u := (w (z false)).toNat
    let v := (w (z true)).toNat
    BornTransfer.count (drum u v) 0 (u+v) i * (sq (z false) + sq (z true)) =
      ((u+v : Nat) : Int) * sq (z i) :=
  BornSource.prediction _ (tests _ _ _ h) z positive i

open BornTransfer

/-- Any number of output labels, no fixed switching policy.
The energy ledger and the event recorder are separate instruments. -/
theorem registered {X O L Y : Type} [DecidableEq L]
    (A : OneContact.Source X O) (t : A.Tested) (p : X)
    (r : Signal A.lab × Signal A.lab → Int)
    (h : PhaseEcho.Protocol (A.contact t) (prepare A.lab p) r)
    (s : Recorder Y L) (y : Y) (ls : List L) (ports : Ports ls)
    (z : L → G)
    (run : Repeatable s y (fun i => reading (A.contact t) (prepare A.lab p) r (z i)))
    {n : Nat} (pos : 0 < n) (back : Nat.repeat s.step n y = y) (i : L) :
    count s y n i * total ls (fun j => sq (z j)) = n * sq (z i) :=
  BornReadout.pure s y ls _ (tests _ _ _ ((PhaseEcho.complete _ _ _).mp h))
    z ports run pos back i

def source : OneContact.Source Int Unit where
  z := 0
  f := Int.sub
  read _ := id

theorem law : source.Tested := by
  have eq (x y : Int) (e : x = y) : Equivalent source.primitive x y :=
    e ▸ equivalent_refl _ x
  constructor
  · intro x; exact eq _ _ (Int.sub_zero x)
  · intro x; exact eq _ _ (Int.sub_self x)
  · intro a b c d; exact eq (a-b-(c-d)) (a-c-(b-d)) (by omega)

theorem valid : Tested source.lab := source.criterion.mp law

def value : Signal source.lab → Int := Quotient.lift id (by
  intro x y h
  exact h _ (.seed ()))

def sample (q : Signal source.lab × Signal source.lab) :=
  value q.1 * value q.1 + value q.2 * value q.2

theorem repeats (x : Int) :
    multiples (source.contact law) (prepare source.lab 1) x = prepare source.lab x := by
  have f (n : Nat) : copies (source.contact law) (prepare source.lab 1) n =
      prepare source.lab (n : Int) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change (source.contact law).op _ (copies _ _ n) = _
      rw [ih]
      change prepare source.lab (1-(0-(n : Int))) = _
      congr 1
      omega
  cases x with
  | ofNat n => exact f n
  | negSucc n =>
    rw [multiples,f]
    change prepare source.lab (0-((n+1 : Nat) : Int)) = _
    congr 1

theorem possible : Calibrated (source.contact law) (prepare source.lab 1) sample := by
  apply (exactTest _ _ _).mpr
  refine ⟨1,by decide,fun z => ?_⟩
  rw [reading,send,repeats,repeats,Int.one_mul]
  rfl

theorem realized : PhaseEcho.Protocol (source.contact law) (prepare source.lab 1) sample :=
  (PhaseEcho.complete _ _ _).mpr possible

end UHM.PhaseExperiment
