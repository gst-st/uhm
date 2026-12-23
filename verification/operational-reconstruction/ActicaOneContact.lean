import ActicaContactObservation
set_option autoImplicit false

/-! One comparison, one empty preparation and wiring. No pre-existing
addition, sign or second independent response is required. -/
namespace UHM.OneContact
open ContactAlgebra
variable {X : Type}

structure Test (z : X) (f : X → X → X) : Prop where
  right : ∀ x, f x z = x
  dark : ∀ x, f x x = z
  swap : ∀ a b c d, f (f a b) (f c d) = f (f a c) (f b d)

def inv (z : X) (f : X → X → X) (x : X) := f z x
def op (z : X) (f : X → X → X) (x y : X) := f x (inv z f y)

/-- Independence on the smallest nontrivial carrier. -/
theorem independent :
    let r := fun f : Bool → Bool → Bool => ∀ x, f x false = x
    let d := fun f : Bool → Bool → Bool => ∀ x, f x x = false
    let s := fun f : Bool → Bool → Bool => ∀ a b c e, f (f a b) (f c e) = f (f a c) (f b e)
    let u := fun _ _ : Bool => false
    let v := fun x _ : Bool => x
    let w := fun x y : Bool => x && !y
    (¬ r u ∧ d u ∧ s u) ∧ (r v ∧ ¬ d v ∧ s v) ∧ (r w ∧ d w ∧ ¬ s w) := by decide

namespace Test
variable {z : X} {f : X → X → X} (t : Test z f)
include t

theorem reverse (x : X) : inv z f (inv z f x) = x := by
  have h := t.swap x x z x
  rw [t.dark,t.right,t.right] at h
  exact h

theorem through (x y : X) : inv z f (f x y) = f (inv z f x) (inv z f y) := by
  have h := t.swap z z x y
  rw [t.dark] at h
  exact h

theorem rightOp (x : X) : op z f x z = x := by
  simp only [op,inv,t.dark,t.right]

theorem compare (a b c d : X) :
    f (op z f a c) (op z f b d) = op z f (f a b) (f c d) := by
  unfold op
  rw [t.swap,t.through]

theorem batch (a b c d : X) :
    op z f (op z f a c) (op z f b d) = op z f (op z f a b) (op z f c d) := by
  have move (x y) : inv z f (op z f x y) = op z f (inv z f x) (inv z f y) :=
    t.through x (inv z f y)
  change f _ (inv z f (op z f b d)) = _
  rw [move,t.compare]
  rfl

def contact : Contact X where
  z := z
  op := op z f
  h := op z f
  f := f
  left := t.reverse
  right := t.rightOp
  routeH := t.batch
  routeF := t.compare
  feedH := t.rightOp
  feedF := t.right
  backH := fun x => by rw [t.rightOp,t.right]
  backF := fun x => by rw [t.rightOp,t.right,t.dark]

end Test

/-- Every contact already has a complete presentation by its low
output alone. Recovering the other output uses two comparisons. -/
theorem converse (C : Contact X) : Test C.z C.f := by
  have move (x y) : C.f (C.inv x) (C.inv y) = C.inv (C.f x y) := by
    have e := C.routeF C.z x C.z (C.inv y)
    rw [C.left] at e
    rw [C.difference (C.inv x), C.difference x y]
    exact e.symm
  refine ⟨C.feedF,C.dark,fun a b c d => ?_⟩
  rw [C.difference a b,C.difference c d,C.routeF,move,← C.difference]

theorem recover (C : Contact X) (x y : X) :
    (converse C).contact.h x y = C.h x y ∧ (converse C).contact.op x y = C.op x y := by
  have id : op C.z C.f x y = C.op x y := by
    change C.f x (C.inv y) = _
    rw [C.difference,C.involution]
  exact ⟨id.trans (C.sum x y).symm,id⟩

open MathFoundations.Autogeny.ActionObservation
open ContactObservation Gate

structure Source (X O : Type) where
  z : X
  f : X → X → X
  read : O → X → Int

namespace Source
variable {O : Type} (A : Source X O)

/-- The only primitive command compares the register with a side
input, in either order. Available side inputs are explicit. -/
def primitive : System X (Bool × X) O Int :=
  ⟨fun c x => if c.1 then A.f x c.2 else A.f c.2 x,A.read⟩

def lab : Lab X O where
  empty := A.z
  apply k := match k with
    | low => A.f
    | combine | high => op A.z A.f
  read := A.read

/-- For a left register, the side input is preprocessed by a comparison.
For a right register both comparisons run on the register itself. -/
def expand (c : Cmd X) : List (Bool × X) :=
  match c with
  | (low,d,y) => [(d,y)]
  | (_,true,y) => [(true,A.f A.z y)]
  | (_,false,y) => [(false,A.z),(false,y)]

theorem compile (x : X) (w : List (Cmd X)) :
    run A.primitive (w.flatMap A.expand) x = run (device A.lab) w x := by
  induction w generalizing x with
  | nil => rfl
  | cons c w ih =>
    obtain ⟨k,d,y⟩ := c
    cases k <;> cases d <;> exact ih _

theorem direct (x : X) (w : List (Bool × X)) :
    run (device A.lab) (w.map (fun c => (low,c))) x = run A.primitive w x := by
  induction w generalizing x with
  | nil => rfl
  | cons _ _ ih => exact ih _

/-- The compiled gates introduce no new distinction between raw
states, even before imposing the three experimental tests. -/
theorem sameFutures (x y : X) :
    Equivalent (device A.lab) x y ↔ Equivalent A.primitive x y := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  constructor
  · intro h o w
    have r := h o (w.map (fun c => (low,c)))
    rw [A.direct,A.direct] at r
    exact r
  · intro h o w
    have r := h o (w.flatMap A.expand)
    rw [A.compile,A.compile] at r
    exact r

/-- In the thirteen-condition realization only low commands are
used. All other instructions compile into such commands. -/
def actual : System (Nat × Option (Cmd X × X)) (Bool × X) O Int :=
  ⟨fun c => (physical A.lab).step (low,c),(physical A.lab).read⟩

theorem realize : FreeLaw.Joint (FreeLaw.lift (transition A.lab)) ∧
    ∀ x w, run A.actual w (put A.lab x) = put A.lab (run A.primitive w x) := by
  refine ⟨(action A.lab).1,fun x w => ?_⟩
  induction w generalizing x with
  | nil => rfl
  | cons c w ih =>
    rw [run,run]
    change run A.actual w ((physical A.lab).step (low,c) (put A.lab x)) = _
    rw [(action A.lab).2]
    exact ih _

theorem exact (x y : X) :
    Equivalent A.actual (put A.lab x) (put A.lab y) ↔ Equivalent A.primitive x y := by
  rw [equivalent_iff_all_words,equivalent_iff_all_words]
  simp only [A.realize.2]
  rfl

structure Tested : Prop where
  right : ∀ x, Equivalent A.primitive (A.f x A.z) x
  dark : ∀ x, Equivalent A.primitive (A.f x x) A.z
  swap : ∀ a b c d, Equivalent A.primitive
    (A.f (A.f a b) (A.f c d)) (A.f (A.f a c) (A.f b d))

theorem descend :
    A.Tested ↔ Test (prepare A.lab A.z) (port A.lab low) := by
  have lift (x y : X) : prepare A.lab x = prepare A.lab y ↔ Equivalent A.primitive x y :=
    Iff.trans ⟨Quotient.exact,Quotient.sound⟩ (A.sameFutures x y)
  constructor
  · intro h
    exact ⟨fun x => Quotient.inductionOn x fun u => (lift _ _).mpr (h.right u),
      fun x => Quotient.inductionOn x fun u => (lift _ _).mpr (h.dark u),
      fun a b c d => Quotient.inductionOn₂ a b fun u v =>
        Quotient.inductionOn₂ c d fun x y => (lift _ _).mpr (h.swap u v x y)⟩
  · intro h
    let p := prepare A.lab
    exact ⟨fun x => (lift _ _).mp (h.right (p x)),fun x => (lift _ _).mp (h.dark (p x)),
      fun a b c d => (lift _ _).mp (h.swap (p a) (p b) (p c) (p d))⟩

def contact (t : A.Tested) : Contact (Signal A.lab) := (A.descend.mp t).contact

/-- The three comparison tests are exactly the observable
two-output contract for these compiled circuits. -/
theorem criterion : A.Tested ↔ ContactObservation.Tested A.lab := by
  constructor
  · intro t
    let C := A.contact t
    let p := prepare A.lab
    refine ⟨fun x => Quotient.exact (C.left (p x)),fun x => Quotient.exact (C.right (p x)),
      ?_,fun x => ⟨Quotient.exact (C.feedH (p x)),Quotient.exact (C.feedF (p x))⟩,
      fun x => ⟨Quotient.exact (C.backH (p x)),Quotient.exact (C.backF (p x))⟩⟩
    rintro _ (rfl|rfl) a b c d
    · exact Quotient.exact (C.routeH (p a) (p b) (p c) (p d))
    · exact Quotient.exact (C.routeF (p a) (p b) (p c) (p d))
  · intro t
    exact A.descend.mpr (converse (ContactObservation.contact A.lab t))

end Source

end UHM.OneContact
