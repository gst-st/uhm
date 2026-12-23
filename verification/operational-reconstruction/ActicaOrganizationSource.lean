import ActicaOrganizationContact
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a b t : X}

/-- Finite witnesses occur only in the proof. The register receives
returns or silence. Neither the group order nor an organizer's loss
function nor future traffic is supplied to it. -/
theorem source [DecidableEq X] (xs : List X) (full : ∀ x, x ∈ xs)
    (ne : a ≠ b) (obs : ActicaOrbit.Observable L a b) (bench : Bench L lamp t)
    (s : X × X) {F : X → X} (u : Preserves L L F) :
    let c := SelfExperiment.setting L (t,a,b) 1
    let d := (a,c)
    let r := store L (a,b) (F a) (F c) 2
    ∃ m, Period L d m ∧
      (∀ es : List (Option (X × X)), 0 < es.length → es.length ≤ m →
        (lamp (es.foldl (tick L d r s) (empty t)).probe = true ↔ es.length = m)) ∧
      ∀ (ps : Path X) (es : List (Option (X × X))), es.length = m →
        let reg := es.foldl (tick L d r s) (empty t)
        let line := unionLine ps reg.demands
        ∃ qs q n, close L lamp t d s ps reg = some (qs,q) ∧
          bell L lamp t q m = some n ∧ Period L q n ∧
          Fit L t line reg.demands qs ∧
          q ∈ (t,t)::qs ∧ Simulates L line [q] ∧
          (∀ rs, Fit L t line reg.demands rs → qs.length ≤ rs.length) ∧
          (∀ H, Knows L d r ps H → Knows L d r qs H) ∧
          (∀ H, Knows L d r line H ↔ Knows L d r qs H) ∧
          (∀ x, let ys := orbit L lamp t d r q x (F x) (m*n)
            ys.Nodup ∧ (∀ y z, (y,z) ∈ ys ↔ Joint L d r line x (F x) y z) ∧
            JointTour.observe L lamp d r q t x (F x) (m*n) = ((x,F x),t)) ∧
          (∀ k, ReadyForAny L t q qs k → n ≤ room qs.length k) := by
  let c := SelfExperiment.setting L (t,a,b) 1
  let d := (a,c)
  let r := store L (a,b) (F a) (F c) 2
  obtain ⟨g,e,span⟩ := generated xs full ne obs t
  have h := flat e g.faithful span
  have all := visits e g.faithful span
  have send : Sends F (effect L d) (effect L r) := by
    rw [show effect L r = effect L (F a,F c) from kept g.law _ _ _ _]
    exact u.pair _ _
  obtain ⟨_,m,hit⟩ := audible bench (odd e g.faithful span) d
  have clock := measure bench h all hit
  refine ⟨m,clock,boundary bench clock r s,?_⟩
  intro ps es len
  dsimp only
  rw [state,len]
  obtain ⟨qs,q,ok⟩ := existsPlan e g span bench clock ps s (positiveWindow r s es)
  obtain ⟨fast,keptOld,pilotPath,member,sound,resident,small⟩ :=
    selected e g span bench clock s ok
  obtain ⟨n,heard⟩ := returns bench h all clock q
  have cq := measure bench h all heard
  have fwd := Organization.through pilotPath member
  have rev := Organization.through member sound
  refine ⟨qs,q,n,?_,heard,cq,⟨sound,fast,q,resident,pilotPath⟩,resident,pilotPath,
    small,fun _ => retention keptOld,
    fun _ => ⟨retention fwd,retention sound⟩,physical bench h all clock cq send pilotPath rev,
    fun _ => limit h g.law cq⟩
  change close L lamp t d s ps ⟨run L d t m,m,windows L r s es⟩ = _
  rw [clock.back]
  simpa only [close,bench.on,ite_true] using ok

end UHM.Organization
