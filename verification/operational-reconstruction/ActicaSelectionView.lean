import ActicaTransportLaw
import ActicaRuleMass
set_option autoImplicit false

/-! Which distinctions can survive when the resource certificate may be
changed at every step? The binary action on valid states is explicit.
It is not part of the definition of an AutRealObj. -/
namespace UHM.SelectionView
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open Uniform SelfTrace TransportLaw
variable {M : AutRealObj}

/-- A local alternative extends to a whole certificate by changing just
one input. Decidability is used only for this intervention. -/
theorem changeOne [DecidableEq M.S] (C : SelfReproCert M)
    {x y : State M} {r : M.R} (h : Realizes x y r) :
    ∃ B : SelfReproCert M, update B x = y ∧ B.witnessRes x.val = r ∧
      ∀ z, z ≠ x.val → B.witnessRes z = C.witnessRes z := by
  let w := fun z => if z = x.val then r else C.witnessRes z
  have atX : w x.val = r := ite_eq_left rfl
  have off (z) (e : z ≠ x.val) : w z = C.witnessRes z := ite_eq_right e
  let B : SelfReproCert M := {
    witnessRes := w
    admissible := by
      intro z v
      by_cases e : z = x.val
      · rw [e,atX]; exact h.1
      · rw [off z e]; exact C.admissible z v
    defined_next := by
      intro z v
      by_cases e : z = x.val
      · rw [e,atX]; exact ⟨y.val,h.2.1,y.property,h.2.2⟩
      · rw [off z e]; exact C.defined_next z v }
  refine ⟨B,?_,atX,off⟩
  have a := (executes B x).2.1
  change M.prod x.val (M.desc x.val) (w x.val) = _ at a
  rw [atX,h.2.1] at a
  exact Subtype.ext (Option.some.inj a.symm)

def Single (R : Setoid (State M)) :=
  ∀ x y u v, R.r x y → Possible x u → Possible y v → R.r u v

theorem certificates [DecidableEq M.S] (C : SelfReproCert M) (R : Setoid (State M)) :
    Single R ↔ ∀ (A B : SelfReproCert M) x y, R.r x y → R.r (update A x) (update B y) := by
  constructor
  · exact fun h A B x y e => h _ _ _ _ e (possible A x) (possible B y)
  · rintro h x y u v e ⟨_,a⟩ ⟨_,b⟩
    obtain ⟨A,rfl,_⟩ := changeOne C a
    obtain ⟨B,rfl,_⟩ := changeOne C b
    exact h A B x y e

variable (m : Op (State M)) (hide : Setoid (State M))

/-- Close exactly the identifications mandated by inaccessible inputs,
composition in both slots, and alternative resource choices. -/
inductive Forced : State M → State M → Prop
  | seed {x y} : hide.r x y → Forced x y
  | symm {x y} : Forced x y → Forced y x
  | trans {x y z} : Forced x y → Forced y z → Forced x z
  | app {a b x y} : Forced a b → Forced x y → Forced (m a x) (m b y)
  | next {x y u v} : Forced x y → Possible x u → Possible y v → Forced u v

def core : Setoid (State M) :=
  ⟨Forced m hide, fun x => .seed (hide.iseqv.refl x), Forced.symm, Forced.trans⟩

structure Law (R : Setoid (State M)) : Prop where
  initial : ∀ x y, hide.r x y → R.r x y
  act : ∀ a b x y, R.r a b → R.r x y → R.r (m a x) (m b y)
  next : Single R

theorem closed : Law m hide (core m hide) :=
  ⟨fun _ _ h => .seed h,fun _ _ _ _ h k => .app h k,fun _ _ _ _ h p q => .next h p q⟩

theorem least {R : Setoid (State M)} (h : Law m hide R) {x y}
    (e : Forced m hide x y) : R.r x y := by
  induction e with
  | seed p => exact h.initial _ _ p
  | symm _ p => exact R.iseqv.symm p
  | trans _ _ p q => exact R.iseqv.trans p q
  | app _ _ p q => exact h.act _ _ _ _ p q
  | next _ a b p => exact h.next _ _ _ _ p a b

theorem interval (keep : Setoid (State M)) :
    (∃ R, Law m hide R ∧ ∀ x y, R.r x y → keep.r x y) ↔
      ∀ x y, Forced m hide x y → keep.r x y := by
  constructor
  · rintro ⟨R,h,k⟩ x y f
    exact k _ _ (least _ _ h f)
  · exact fun h => ⟨_,closed m hide,h⟩

abbrev View := Quotient (core m hide)

def advance (C : SelfReproCert M) : View m hide → View m hide :=
  Quotient.lift (fun x => Quotient.mk _ (update C x)) fun x y e =>
    Quotient.sound ((closed m hide).next _ _ _ _ e (possible C x) (possible C y))

theorem canonical (C : SelfReproCert M) (f : View m hide → View m hide) :
    (∀ x y, Possible x y → f (Quotient.mk _ x) = Quotient.mk _ y) ↔
      f = advance m hide C := by
  constructor
  · intro h
    funext z
    exact Quotient.inductionOn z fun x => h x _ (possible C x)
  · rintro rfl x y p
    exact Quotient.sound ((closed m hide).next _ _ _ _ ((core m hide).iseqv.refl x)
      (possible C x) p)

inductive Path : Nat → State M → State M → Prop
  | here (x) : Path 0 x x
  | thenStep {n x y z} : Path n x y → Possible y z → Path (n+1) x z

theorem allTimes (C : SelfReproCert M) {n : Nat} {x y : State M} (p : Path n x y) :
    Nat.repeat (advance m hide C) n (Quotient.mk _ x) = Quotient.mk _ y := by
  induction p with
  | here => rfl
  | thenStep _ h ih =>
    exact (congrArg (advance m hide C) ih).trans
      ((canonical m hide C _).mpr rfl _ _ h)

/-- Agreement survives arbitrary programs and subsequent choices of
resources, independently for the two realizations. -/
theorem combined {I : Type} (t : FreeLaw.Tree I) {a b : I → State M}
    (eq : ∀ i, Forced m hide (a i) (b i)) {n x y}
    (p : Path n (FreeLaw.eval m a t) x) (q : Path n (FreeLaw.eval m b t) y)
    (C : SelfReproCert M) : Forced m hide x y := by
  have e : Forced m hide (FreeLaw.eval m a t) (FreeLaw.eval m b t) := by
    clear p q
    induction t with
    | var i => exact eq i
    | app _ _ l r => exact .app l r
  apply Quotient.exact (s := core m hide)
  rw [← allTimes m hide C p,← allTimes m hide C q]
  exact congrArg _ (Quotient.sound e : Quotient.mk (core m hide) _ = _)

end UHM.SelectionView
