import ActicaSelectionView
import ActicaRecordRule
set_option autoImplicit false

/-! The same partial records serve both as a closed action sector and
as the valid states of a typed reproducing source. The purpose of the
instance is to compute the universal view, not to infer this resource
interface from the Actica axioms. -/
namespace UHM.RecordObserver
open RecordOrder RecordRule SelectionView TransportLaw
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema

abbrev Resource := {f : State → State // Preserves f}

abbrev source : AutRealObj where
  S := State
  P := State
  R := Resource
  O := Option Bool × Option Bool
  ev p _ := some p
  prod _ p r := some (r.val p)
  desc := id
  sem := key
  Valid _ := True
  Goal x := key x = key blank
  Admissible x p _ := p = x
  kappa _ _ _ := 1
  tau _ _ _ := 1
  Obs := State
  obs := id
  baseTier := .linAct
  grade n := 1 ≤ n
  grade_mono h hm := Nat.le_trans hm h

abbrev V := SelfTrace.State source
def valid (x : State) : V := ⟨x,trivial⟩
def act (a x : V) := valid (join a.val x.val)

def supply (r : Resource) : SelfReproCert source where
  witnessRes _ := r
  admissible _ _ := rfl
  defined_next x _ := ⟨_,rfl,trivial,r.property.labels x⟩

theorem output (r : Resource) (x : V) :
    SelfTrace.update (supply r) x = valid (r.val x.val) :=
  Subtype.ext (Option.some.inj (SelfTrace.executes (supply r) x).2.1.symm)

theorem rewind (r : Resource) (x : V) :
    SelfTrace.update (supply r) (SelfTrace.update (supply r) x) = x := by
  rw [output,output]
  apply Subtype.ext
  change r.val (r.val x.val) = x.val
  rw [reconstruction r.property,RecordRule.twice]

def same : Setoid V := ⟨fun a b => key a.val = key b.val,fun _ => rfl,Eq.symm,Eq.trans⟩

theorem orbit (x y : V) : Possible x y ↔ same.r x y := by
  constructor
  · rintro ⟨_,_,_,e⟩
    exact e.symm
  have turnTo (s t : Slot) (e : label s = label t) :
      turn (fun _ => bit s ^^ bit t) s = t := by
    rcases s with _|⟨i,a⟩ <;> rcases t with _|⟨j,b⟩ <;> try contradiction
    · rfl
    have ij : i = j := Option.some.inj e
    cases a <;> cases b <;> rw [ij] <;> rfl
  intro e
  let w : SelectionCost.Strategy :=
    (fun _ => bit x.val.1 ^^ bit y.val.1,fun _ => bit x.val.2 ^^ bit y.val.2)
  have f : change w x.val = y.val :=
    Prod.ext (turnTo _ _ (congrArg Prod.fst e)) (turnTo _ _ (congrArg Prod.snd e))
  exact ⟨⟨_,preserves w⟩,rfl,congrArg some f,Eq.symm e⟩

abbrev visible := SelfContext.sharp V

theorem robust : Law act visible same := by
  have w (s t : Slot) : label (write s t) = (label t).or (label s) := by
    cases t <;> rfl
  refine ⟨fun _ _ e => congrArg (fun a : V => key a.val) e,?_,?_⟩
  · intro a b x y ab xy
    have k (u v : V) : key (act u v).val =
        ((key v.val).1.or (key u.val).1,(key v.val).2.or (key u.val).2) :=
      Prod.ext (w _ _) (w _ _)
    change key a.val = key b.val at ab
    change key x.val = key y.val at xy
    change key (act a x).val = key (act b y).val
    rw [k,k,ab,xy]
  · intro x y u v e p q
    exact same.iseqv.trans (same.iseqv.symm ((orbit _ _).mp p))
      (same.iseqv.trans e ((orbit _ _).mp q))

theorem classification (x y : V) : Forced act visible x y ↔ key x.val = key y.val := by
  constructor
  · exact least _ _ robust
  · intro e
    exact .next (.seed (visible.iseqv.refl x))
      ((orbit x x).mpr rfl) ((orbit x y).mpr e)

theorem stationary (C : SelfReproCert source) : advance act visible C = id := by
  apply Eq.symm
  apply (canonical _ _ _ _).mp
  intro x y p
  exact Quotient.sound ((classification _ _).mpr ((orbit _ _).mp p))

/-- A concrete difference in contextual access disappears exactly at
the demand for a deterministic prediction robust to every resource. -/
theorem contrast (i j a b : Bool) :
    let x := done i j a b
    let y := done i j (!a) (!b)
    ¬ (SelfContext.indist W.act).r (point x) (point y) ∧
      Forced act visible (valid x) (valid y) :=
  ⟨(RecordOrder.limit (fun _ => ()) (fun _ => rfl) i j a b).1,
   (classification _ _).mpr rfl⟩

end UHM.RecordObserver
