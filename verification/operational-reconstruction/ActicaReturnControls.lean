import ActicaBranchExamples
import ActicaContactScale
set_option autoImplicit false

/-! Repeated exposure to one fixed actor. The same contact and
reproduction conditions admit different least response periods. -/
namespace UHM.ActicaReturnControls
open MathFoundations.Metatheory.DualActica13 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Actica.Autonomy
open ActicaContactFormation ActicaOrbit ActicaOrbitExamples
open ContactTransport ContactTransport.Limits ContactScale OrbitImage

variable {X : Type}

/-- Compare the complete maps on probes after each exposure. -/
def First (L : X → X → X) (a b : X) (m : Nat) :=
  0 < m ∧ L (run (L a) m b) = L b ∧
    ∀ k, 0 < k → k < m → L (run (L a) k b) ≠ L b

structure Control [DecidableEq X] (L : X → X → X) (a b : X) : Prop where
  sat : SatAll13Act (source L)
  inj : SatA5_inj (source L)
  active : Active L
  order : OrderEffect L
  law : Law L
  faithful : Function.Injective L
  recordCert : Nonempty (SelfReproCert (record L))
  plantCert : Nonempty (SelfReproCert (plant L))
  origin : Origin L a b
  align : Align L
  ne : a ≠ b

theorem two {a b : Three} (ne : a ≠ b) : Control reflect a b ∧ First reflect a b 2 := by
  obtain ⟨sat,inj,mov,order,faith,recert,cert,_,_,_,_,_,gen⟩ := ActicaBranchExamples.two ne
  obtain ⟨origin,sync,_⟩ := recover faith gen
  refine ⟨⟨sat,inj,mov,order,positive,faith,recert,cert,origin,sync,ne⟩,
    by decide,congrArg reflect (twice a b),?_⟩
  intro k pos lt
  have : k = 1 := by omega
  subst k
  exact ActicaContactScale.firstChange positive origin order

/-- The three noncentral points lie on one orbit. The two initial
participants therefore generate every response. -/
private theorem rotationOrigin {a b : Four} (ne : a ≠ b) : Origin rotate a b := by
  have orbit : ∀ u v x : Four, u ≠ v →
      x = u ∨ x = v ∨ x = rotate u v ∨ x = rotate u (rotate u v) := by
    simp only [Prod.forall]
    decide
  intro x
  rcases orbit a b x ne with rfl|rfl|rfl|rfl
  · exact ⟨.leaf false,rfl⟩
  · exact ⟨.leaf true,rfl⟩
  · exact ⟨.join (.leaf false) (.leaf true),rfl⟩
  · exact ⟨.join (.leaf false) (.join (.leaf false) (.leaf true)),rfl⟩

theorem three {a b : Four} (ne : a ≠ b) : Control rotate a b ∧ First rotate a b 3 := by
  obtain ⟨sat,inj,mov,order,faith,recert,cert,_⟩ := rotation
  have origin := rotationOrigin ne
  have sync := alignOfCenter mov (rotationLaw.honest faith)
  have third : ∀ u v : Four, rotate u (rotate u (rotate u v)) = v := by
    simp only [Prod.forall]
    decide
  refine ⟨⟨sat,inj,mov,order,rotationLaw,faith,recert,cert,origin,sync,ne⟩,
    by decide,congrArg rotate (third a b),?_⟩
  have changed := ActicaContactScale.firstChange rotationLaw origin order
  intro k pos lt
  rcases (show k = 1 ∨ k = 2 by omega) with rfl|rfl
  · exact changed
  · intro eq
    have back : rotate a (rotate a b) = b := faith eq
    exact changed (congrArg rotate ((congrArg (rotate a) back).symm.trans (third a b)))

end UHM.ActicaReturnControls
