import ActicaContactAlgebra
import ActicaFreeLaw
set_option autoImplicit false

/-! A port can be tested in either argument by the same device later.
All calibration equations compare complete experimental futures. The
microscopic state need not have a unit, inverse or commutative operation. -/
namespace UHM.ContactObservation
open MathFoundations.Autogeny.ActionObservation
open ContactAlgebra FreeLaw
inductive Gate where
  | combine | high | low

structure Lab (X O : Type) where
  empty : X
  apply : Gate → X → X → X
  read : O → X → Int

abbrev Cmd (X : Type) := Gate × Bool × X
variable {X O : Type} (L : Lab X O)

def device : System X (Cmd X) O Int where
  step c x := if c.2.1 then L.apply c.1 x c.2.2 else L.apply c.1 c.2.2 x
  read := L.read

/-- Every test is an actual A-4 action, including arbitrary further
applications. Only commands of this experiment are requested here. -/
def transition (a x : Cmd X × X) := (x.1,(device L).step a.1 x.2)
def put (x : X) := embed ((Gate.combine,false,L.empty),x)
def control (a : Cmd X) := embed (a,L.empty)
def listen (o : O) (x : Nat × Option (Cmd X × X)) :=
  match x.2 with
  | some p => L.read o p.2
  | none => 0

def physical : System (Nat × Option (Cmd X × X)) (Cmd X) O Int :=
  ⟨fun c => (lift (transition L)).act (control L c),listen L⟩

theorem action : Joint (lift (transition L)) ∧
    ∀ (c : Cmd X) (x : X), (physical L).step c (put L x) = put L ((device L).step c x) :=
  ⟨liftJoint _,fun _ _ => rfl⟩

theorem future (x : X) (w : List (Cmd X)) :
    run (physical L) w (put L x) = put L (run (device L) w x) := by
  induction w generalizing x with
  | nil => rfl
  | cons c w ih => rw [run,run,(action L).2,ih]

theorem exactFuture (x y : X) :
    Equivalent (physical L) (put L x) (put L y) ↔ Equivalent (device L) x y := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [future]
  rfl

def same : Setoid X where
  r := Equivalent (device L)
  iseqv := ⟨equivalent_refl _,equivalent_symm _,equivalent_trans _⟩

abbrev Signal := Quotient (same L)

def prepare (x : X) : Signal L := Quotient.mk _ x

def port (k : Gate) : Signal L → Signal L → Signal L :=
  fun a b => Quotient.liftOn₂ a b (fun x y => prepare L (L.apply k x y)) (by
    intro x y u v a b
    apply Quotient.sound
    exact equivalent_trans (device L)
      (equivalent_step _ a (k,true,y)) (equivalent_step _ b (k,false,u)))

open Gate
/-- Combining two independent batches and routing them commute as
experimental operations. Only one occupied input is calibrated. -/
structure Tested : Prop where
  left : ∀ x, Equivalent (device L) (L.apply combine L.empty x) x
  right : ∀ x, Equivalent (device L) (L.apply combine x L.empty) x
  batch : ∀ k, k = high ∨ k = low → ∀ a b c d, Equivalent (device L)
    (L.apply k (L.apply combine a c) (L.apply combine b d))
    (L.apply combine (L.apply k a b) (L.apply k c d))
  feed : ∀ x, Equivalent (device L) (L.apply high x L.empty) x ∧
    Equivalent (device L) (L.apply low x L.empty) x
  back : ∀ x, let u := L.apply high x L.empty
              let v := L.apply low x L.empty
              Equivalent (device L) (L.apply high u v) (L.apply combine x x) ∧
              Equivalent (device L) (L.apply low u v) L.empty

def contact (t : Tested L) : Contact (Signal L) where
  z := prepare L L.empty
  op := port L combine
  h := port L high
  f := port L low
  left := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.left u)
  right := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.right u)
  routeH := fun a b c d => Quotient.inductionOn₂ a b fun x y =>
    Quotient.inductionOn₂ c d fun u v => Quotient.sound (t.batch _ (.inl rfl) x y u v)
  routeF := fun a b c d => Quotient.inductionOn₂ a b fun x y =>
    Quotient.inductionOn₂ c d fun u v => Quotient.sound (t.batch _ (.inr rfl) x y u v)
  feedH := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.feed u).1
  feedF := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.feed u).2
  backH := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.back u).1
  backF := fun x => Quotient.inductionOn x fun u => Quotient.sound (t.back u).2

/-- The claim concerns all continuations, even when hidden raw states
differ after routing. -/
theorem forced (t : Tested L) (x y : X) :
    Equivalent (physical L) (put L (L.apply high x y)) (put L (L.apply combine x y)) ∧
    Equivalent (physical L) (put L (L.apply low x y))
      (put L (L.apply combine x (L.apply low L.empty y))) := by
  rw [exactFuture,exactFuture]
  exact ⟨Quotient.exact ((contact L t).sum (prepare L x) (prepare L y)),
    Quotient.exact ((contact L t).difference (prepare L x) (prepare L y))⟩

end UHM.ContactObservation
