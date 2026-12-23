import ActicaContactSpectrum
set_option autoImplicit false

/-! The actual action on prefixes, including its exact loss criterion
and the ambiguity of an integer-only observation of repeated readings. -/
namespace UHM.ContactSource
open MathFoundations.Autogeny ActionObservation ActionReflection ActionDynamics
open FreeLaw ContactMeter ContactBalance ResponseChoice OperationalNetwork WordResponse

variable (m k : Int)

theorem atPreparation (s : Plan) :
    Invariant (instrument m k) (embed (.preparing s)) reflect ↔ s.left = s.right := by
  constructor
  · intro h
    apply (symmetry m k s).mp
    rintro ⟨⟩ w
    have p := h () (w.map Node.pulse)
    rw [show (w.map Node.pulse).map reflect = (w.map turn).map Node.pulse by
        rw [List.map_map,List.map_map];rfl, actualProbe,actualProbe] at p
    exact Option.some.inj p
  · intro h
    rw [show s = start s.left s.pending by cases s; simp_all only [start]]
    exact initialSymmetry _ _ _ _

/-- A path witnessing the imbalance is also an experiment on the full
system. The new internal state need not be read as a label. -/
theorem afterPath {b xs s} (p : Path step (start b xs) s) :
    ∃ u : List Node,
      let I := instrument m k
      let x := embed (Node.preparing (start b xs))
      run I u x = embed (.preparing s) ∧
      (Equivalent I (run I (u.map reflect) x) (run I u x) ↔ s.left = s.right) ∧
      (∀ v, I.read () (run I (u ++ v.map Node.pulse) x) = some (raw m k s v)) := by
  obtain ⟨w,h⟩ := firePath m k p
  refine ⟨w.map Node.fire,h,?_,?_⟩
  · dsimp only
    rw [← survives _ _ _ involutive (initialSymmetry m k b xs),h,atPreparation]
  · intro v
    dsimp only
    rw [ActionReflection.append,h,actualProbe]

/-- The fixed initial organization and all local transitions are
exchange compatible. A singleton deterministic scheduler cannot resolve
even the first nonzero grant without breaking that property. -/
theorem noFixedWinner {b g : Int} {xs : List Int} (hg : 0 < g)
    (D : Plan → Plan) (move : ∀ x, D (ContactBalance.flip x) = ContactBalance.flip (D x)) :
    ¬ step (start b (g::xs)) (D (start b (g::xs))) := by
  rintro ⟨_,i,h⟩
  have fixed : D (start b (g::xs)) = ContactBalance.flip (D (start b (g::xs))) :=
    move (start b (g::xs))
  rw [h] at fixed
  have diff := congrArg Plan.left fixed
  cases i <;> simp only [start,grant,ContactBalance.flip,Bool.false_eq_true,↓reduceIte] at diff <;> omega

/-- Refinement generates a new branch while all three calibrations
survive. The REPEATED response is integral in the old unit, but the
raw mixed response is not. -/
theorem halfStep :
    ∃ t, Finish step (start 2 [3,3,6]) t ∧ Measured 12 8 24 t ∧
      sq (raw 12 8 t) cross = 24*25 ∧ ¬ (24 : Int) ∣ raw 12 8 t cross := by
  have d : RouteGrid.Routes [3,3,6] 6 := .left 3 (.right 3 (.left 6 .nil))
  obtain ⟨t,h,e⟩ := (exactRange 2 _ _).mpr d
  have cal := refined.1 _ h
  refine ⟨t,h,cal,by rw [heldOut cal,e];decide,?_⟩
  rw [formula (calibration.mp cal),e,show (pos cross).2.1*(pos cross).2.2 = 1 by decide,
    show q 6 4 0 cross = 12 by decide]
  decide

end UHM.ContactSource
