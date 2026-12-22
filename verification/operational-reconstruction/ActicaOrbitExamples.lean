import ActicaOrbit
set_option autoImplicit false

/-! Countermodels realized by the actual Actica table and Autogeny
update. The first loses a joint state. The second returns every state,
yet no actor is self-inverse. -/
namespace UHM.ActicaOrbitExamples
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.Autopoiema
open ActicaContactFormation ContactTransport OrbitSupport OrbitImage ActicaOrbit
open ActicaEncounter (add)

theorem bits :
    SatAll13Act (source add) ∧ SatA5_inj (source add) ∧ Active add ∧ Quiet add ∧
    Function.Injective add ∧ Nonempty (SelfReproCert (record add)) ∧ ¬ Repeats add := by
  have q : Quiet add := by
    intro s t
    funext x
    cases s <;> cases t <;> cases x <;> rfl
  have rev : Rows add := ActicaEncounter.flipRows
  refine ⟨(base add).1,(base add).2.1,?_,q,?_,
    ⟨reproduce add (quietClosed rev q) rev⟩,?_⟩
  · intro x y
    have e : add (x ^^ y) x = y := by cases x <;> cases y <;> rfl
    exact Eq.mp (congrArg (Walk add x) e) (.act (x ^^ y) .start)
  · intro x y eq
    have same := congrFun eq false
    simpa only [ActicaEncounter.add,Bool.xor_false] using same
  · intro ret
    have law := lawOfReturn [false,true] (by intro x; cases x <;> simp) ret
    exact ActicaEncounter.loss ⟨certify add law.consistency⟩

abbrev Four := Bool × Bool

def rotate (a x : Four) : Four :=
  let u := x.1 ^^ a.1
  let v := x.2 ^^ a.2
  (v ^^ a.1,(u ^^ v) ^^ a.2)

def all : List Four := [(false,false),(false,true),(true,false),(true,true)]

theorem cover (x : Four) : x ∈ all := by
  rcases x with ⟨_|_,_|_⟩ <;> simp [all]

theorem rotationLaw : Law rotate := by
  have third : ∀ a x : Four, rotate a (rotate a (rotate a x)) = x := by
    simp only [Prod.forall]
    decide
  have moves : ∀ a b x : Four, rotate (rotate a b) (rotate a x) = rotate a (rotate b x) := by
    simp only [Prod.forall]
    decide
  exact ⟨fun a y => ⟨_,third a y⟩,
    fun a => Function.LeftInverse.injective (g := rotate a ∘ rotate a) (third a),
    (overlap _).mpr moves⟩

theorem rotation :
    SatAll13Act (source rotate) ∧ SatA5_inj (source rotate) ∧ Active rotate ∧
    OrderEffect rotate ∧ Function.Injective rotate ∧
    Nonempty (SelfReproCert (record rotate)) ∧ Nonempty (SelfReproCert (plant rotate)) ∧
    Repeats rotate ∧ (∀ z, ¬ EncounterGeneration.Twice rotate z) ∧
    (∀ a b, ¬ Generates rotate a b) := by
  have never (z : Four) : ¬ EncounterGeneration.Twice rotate z := by
    intro twice
    have bad := twice (!z.1,z.2)
    rcases z with ⟨_|_,_|_⟩ <;> contradiction
  have act : Active rotate := by
    intro x y
    let s := (y.2 ^^ x.1 ^^ x.2, y.1 ^^ y.2 ^^ x.1)
    have eq : rotate s x = y := by
      unfold s
      rcases x with ⟨_|_,_|_⟩ <;> rcases y with ⟨_|_,_|_⟩ <;> rfl
    exact Eq.mp (congrArg (Walk rotate x) eq) (.act s .start)
  have ret := returns all cover rotationLaw
  refine ⟨(base rotate).1,(base rotate).2.1,act,?_,?_,
    (exactRecord all cover act).mpr (output ret),⟨certify _ rotationLaw.consistency⟩,ret,
    never,fun a _ ⟨e,_⟩ => never a e.twiceA⟩
  · refine ⟨(false,false),(true,false),fun eq => ?_⟩
    have bad := congrFun eq (false,false)
    contradiction
  · intro x y eq
    have same := congrFun eq (false,false)
    rcases x with ⟨_|_,_|_⟩ <;> rcases y with ⟨_|_,_|_⟩ <;> first | rfl | contradiction

end UHM.ActicaOrbitExamples
