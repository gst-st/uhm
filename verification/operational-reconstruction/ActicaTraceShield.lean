import ActicaTraceDelay
import ActicaRenewalLift
set_option autoImplicit false

/-! The certified update, the actual production morphism and executable
resource-bearing experiments. A morphism need only translate successful
runs. Failures are not silently treated as physical observations. -/
namespace UHM.TraceShield
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open MathFoundations.Autogeny.ActionObservation SelfTrace TraceDelay
variable {M : AutRealObj} (C : SelfReproCert M)

abbrev Input (M : AutRealObj) := M.P × M.R

inductive Paid (M : AutRealObj) : State M → List (Input M) → State M → Prop where
  | nil (x : State M) : Paid M x [] x
  | cons {x y z : State M} {p : M.P} {r : M.R} {w : List (Input M)} :
      M.Admissible x.val p r → M.prod x.val p r = some y.val →
      Paid M y w z → Paid M x ((p,r)::w) z

theorem deterministic {x y z : State M} {w : List (Input M)}
    (a : Paid M x w y) (b : Paid M x w z) : y = z := by
  induction a generalizing z with
  | nil => cases b; rfl
  | @cons x m y p r w _ first _ ih =>
    cases b with
    | @cons _ n _ _ _ _ _ second rest =>
      have e : m = n := Subtype.ext (Option.some.inj (first.symm.trans second))
      subst n
      exact ih rest

structure Lift where
  morph : AutRealHom1 M M
  actual : ∀ x : State M, morph.fS x.val = (update C x).val

namespace Lift
variable {C} (H : Lift C)

def send (i : Input M) : Input M := (H.morph.fP i.1,H.morph.fR i.2)

theorem transport {x y : State M} {w : List (Input M)} (paid : Paid M x w y) :
    Paid M (update C x) (w.map H.send) (update C y) := by
  induction paid with
  | nil => exact .nil _
  | @cons x m y p r w ok first _ ih =>
    have adm := H.morph.presAdm _ _ _ ok
    have prod := H.morph.commProd _ _ _ _ first
    rw [H.actual x] at adm
    rw [H.actual x,H.actual m] at prod
    exact .cons adm prod ih

/-- If one common experiment changes the preserved organization
differently, the descendants support a new common witness. -/
def Apart (x y : State M) :=
  ∃ w u v, Paid M x w u ∧ Paid M y w v ∧ org u ≠ org v

include H in
theorem survives {x y : State M} (h : Apart x y) :
    Apart (update C x) (update C y) := by
  obtain ⟨w,u,v,a,b,diff⟩ := h
  exact ⟨_,_,_,H.transport a,H.transport b,fun e =>
    diff (((executes C u).2.2.symm.trans e).trans (executes C v).2.2)⟩

theorem ne {x y : State M} (h : Apart x y) : x ≠ y := by
  rintro rfl
  obtain ⟨_,_,_,a,b,diff⟩ := h
  exact diff (congrArg _ (deterministic a b))

include H in
theorem persistent {x y : State M} (h : Apart x y) (n : Nat) :
    Apart (OperationalNetwork.Bell.orbit (update C) n x)
      (OperationalNetwork.Bell.orbit (update C) n y) := by
  induction n with
  | zero => exact h
  | succ n ih => exact H.survives ih

include H in
theorem injective (sep : ∀ x y : State M, ¬ Apart x y → x = y) :
    Function.Injective (update C) :=
  fun {x y} e => sep x y (fun diff => ne (H.survives diff) e)

end Lift

/-- One declared instrument consists of a program, its input supply and
an actual, total implementation on the valid sector. -/
structure Bank (M : AutRealObj) (I : Type) where
  cmd : I → Input M
  act : I → State M → State M
  paid : ∀ i x, Paid M x [cmd i] (act i x)

namespace Bank
variable {I : Type} (B : Bank M I)

def system : System (State M) (Option I) Unit M.O where
  step
    | none => update C
    | some i => B.act i
  read _ := org

theorem protectedRead : Protects (B.system C) none := fun _ x => (executes C x).2.2

theorem reflect (H : Lift C) (closed : ∀ i, ∃ j, B.cmd j = H.send (B.cmd i)) :
    Reflects (B.system C) none := by
  apply TraceDelay.next _ _ (B.protectedRead C)
  rintro (_|i)
  · exact ⟨[none],fun _ => equivalent_refl _ _⟩
  obtain ⟨j,e⟩ := closed i
  refine ⟨[some j],fun x => ?_⟩
  have a := B.paid j (update C x)
  rw [e] at a
  have same := deterministic a (H.transport (B.paid i x))
  change Equivalent _ (B.act j (update C x)) (update C (B.act i x))
  rw [same]
  exact equivalent_refl _ _

end Bank

namespace Control
open ActicaEffectSource ActicaCarrier ActicaEffectPair
/-- Swap the two bits on a paid pulse. Production retains the first
bit, clears the second and advances depth. -/
def erase : Cell (Bool × Bool) Bool where
  table := ⟨(false,false),fun a x => if a.1 then (x.2,x.1) else x,fun _ => rfl⟩
  move p := (p.1,false)
  org := Prod.fst
  keeps _ := rfl

def pulse := ((0,false,true,false) : Nat × Bool × Bool × Bool)

def left := erase.seed (false,false)
def right := erase.seed (false,true)

theorem paidContrast : Lift.Apart left right := by
  refine ⟨[(pulse,1)],erase.fire pulse left,erase.fire pulse right,
    .cons (Nat.zero_lt_succ _) (erase.paid pulse left).1 (.nil _),
    .cons (Nat.zero_lt_succ _) (erase.paid pulse right).1 (.nil _),?_⟩
  exact Bool.false_ne_true

theorem lost : update erase.cert left = update erase.cert right := by
  apply Subtype.ext
  rw [erase.advance,erase.advance]
  rfl

theorem noLift : ¬ Nonempty (Lift erase.cert) := by
  rintro ⟨H⟩
  exact Lift.ne (H.survives paidContrast) lost

/-- Even a zero-drift lift allows an extra display bit to be erased.
This bit cannot be distinguished by any common paid organization test. -/
def blank := device (plain 1) (fun _ => 0)
def blankLift : Lift blank.cert := by
  have h : ActicaRenewalLift.Lawful (plain 1) (fun _ => 0) :=
    ⟨fun _ _ => rfl,fun _ _ => rfl⟩
  exact ⟨h.hom,ActicaRenewalLift.actual _ _⟩

theorem extraDisplay :
    ∃ x y : blank.Point, blank.view x ≠ blank.view y ∧
      update blank.cert x = update blank.cert y ∧ ¬ Lift.Apart x y := by
  have same : update blank.cert (blank.seed (0,false)) = update blank.cert (blank.seed (1,false)) := by
    apply Subtype.ext
    rw [blank.advance,blank.advance]
    rfl
  exact ⟨_,_,by decide,same,fun a => Lift.ne (blankLift.survives a) same⟩

end Control
end UHM.TraceShield
