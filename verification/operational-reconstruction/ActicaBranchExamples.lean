import ActicaOrbitExamples
set_option autoImplicit false

/-! The three-state reflections and four-state rotations both transport
every distinct seed pair to every edge of the complete graph. Their
local degrees separate the two outcomes of the generation test. -/
namespace UHM.ActicaBranchExamples
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.Autopoiema
open ActicaContactFormation ContactTransport OrbitSupport OrbitImage ActicaOrbit
open ActicaOrbitExamples ContactTransport.Limits

variable {X : Type} [DecidableEq X] {L : X → X → X} {a b : X}

/-- Acting at the centre of an edge keeps that end fixed. In these
tables at most two applications reach any other point. First fill
the star at the seed, then turn each of its edges around. -/
private theorem fullBond (law : Law L) (fixed : ∀ x, L x x = x)
    (cycle : ∀ x y z, x ≠ y → x ≠ z → z = y ∨ z = L x y ∨ z = L x (L x y))
    (ne : a ≠ b) (x y : X) : Bond L a b x y ↔ x ≠ y := by
  have turn {u v : X} (e : Bond L a b u v) : Bond L a b u (L u v) := by
    have h := e.move u
    rw [fixed] at h
    exact h
  have star {u v w : X} (e : Bond L a b u v) (d : u ≠ w) : Bond L a b u w := by
    rcases cycle u v w (apart law ne e) d with rfl|rfl|rfl
    · exact e
    · exact turn e
    · exact turn (turn e)
  refine ⟨apart law ne,fun xy => ?_⟩
  by_cases ax : a = x
  · subst x
    exact star .seed xy
  · exact star (.flip (star .seed ax)) xy

private theorem connected {R : X → X → Prop} (edges : ∀ x y, R x y ↔ x ≠ y) :
    Connected R := by
  intro x y
  by_cases h : x = y
  · subst y
    exact .start
  · exact .add .start ((edges x y).mpr h)

theorem rotationBond {a b : Four} (ne : a ≠ b) (x y : Four) :
    Bond rotate a b x y ↔ x ≠ y := by
  apply fullBond rotationLaw _ _ ne
  · simp only [Prod.forall]
    decide
  · simp only [Prod.forall]
    decide

theorem three {a b : Four} (ne : a ≠ b) :
    SatAll13Act (source rotate) ∧ SatA5_inj (source rotate) ∧ Active rotate ∧
    OrderEffect rotate ∧ Function.Injective rotate ∧
    Nonempty (SelfReproCert (record rotate)) ∧ Nonempty (SelfReproCert (plant rotate)) ∧
    Repeats rotate ∧ Connected (Bond rotate a b) ∧ ¬ Thin (Bond rotate a b) ∧
    (∀ x, ∃ y z w, y ≠ z ∧ y ≠ w ∧ z ≠ w ∧
      ∀ t, Bond rotate a b x t ↔ t = y ∨ t = z ∨ t = w) ∧
    (∀ z, ¬ EncounterGeneration.Twice rotate z) ∧ ¬ Generates rotate a b := by
  obtain ⟨sat,inj,mov,clash,faith,recert,cert,ret,never,fail⟩ := rotation
  have conn := connected (rotationBond ne)
  refine ⟨sat,inj,mov,clash,faith,recert,cert,ret,conn,?_,?_,never,fail a b⟩
  · exact fun thin => fail a b ((fixedPair all cover rotationLaw faith ne).mpr ⟨conn,thin⟩)
  · intro x
    refine ⟨(!x.1,x.2),(x.1,!x.2),(!x.1,!x.2),?_⟩
    simp only [rotationBond ne,Prod.forall]
    rcases x with ⟨_|_,_|_⟩ <;> decide

open Three

theorem reflectionBond {a b : Three} (ne : a ≠ b) (x y : Three) :
    Bond reflect a b x y ↔ x ≠ y := by
  apply fullBond positive _ _ ne
  · intro u
    cases u <;> rfl
  · intro u v w
    cases u <;> cases v <;> cases w <;> decide

theorem two {a b : Three} (ne : a ≠ b) :
    SatAll13Act (source reflect) ∧ SatA5_inj (source reflect) ∧ Active reflect ∧
    OrderEffect reflect ∧ Function.Injective reflect ∧
    Nonempty (SelfReproCert (record reflect)) ∧ Nonempty (SelfReproCert (plant reflect)) ∧
    Repeats reflect ∧ Connected (Bond reflect a b) ∧ Thin (Bond reflect a b) ∧
    (∀ x, ∃ y z, y ≠ z ∧ ∀ t, Bond reflect a b x t ↔ t = y ∨ t = z) ∧
    (∀ z, EncounterGeneration.Twice reflect z) ∧ Generates reflect a b := by
  have full : ∀ t : Three, t ∈ [red,blue,amber] := by intro t; cases t <;> simp
  have faith : Function.Injective reflect := by
    intro x y eq
    have e := congrFun eq red
    cases x <;> cases y <;> first | rfl | contradiction
  have conn := connected (reflectionBond ne)
  have neighbors (x : Three) : ∃ y z, y ≠ z ∧ ∀ t, Bond reflect a b x t ↔ t = y ∨ t = z := by
    simp only [reflectionBond ne]
    cases x
    · exact ⟨blue,amber,by decide,by intro t; cases t <;> decide⟩
    · exact ⟨red,amber,by decide,by intro t; cases t <;> decide⟩
    · exact ⟨red,blue,by decide,by intro t; cases t <;> decide⟩
  have thin : Thin (Bond reflect a b) := by
    intro x y z w p q r
    obtain ⟨u,v,_,edges⟩ := neighbors x
    rcases (edges y).mp p with rfl|rfl <;>
      rcases (edges z).mp q with rfl|rfl <;>
      rcases (edges w).mp r with rfl|rfl <;> simp
  have gen := (fixedPair _ full positive faith ne).mpr ⟨conn,thin⟩
  obtain ⟨mov,clash,recert,_,_⟩ := (entrance _ full ne).mpr ⟨faith,gen⟩
  exact ⟨(base _).1,(base _).2.1,mov,clash,faith,recert,⟨certify _ positive.consistency⟩,
    returns _ full positive,conn,thin,neighbors,twice,gen⟩

end UHM.ActicaBranchExamples
