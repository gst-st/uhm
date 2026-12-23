import ActicaAccumulationPace
set_option autoImplicit false

namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X}

def acquire (L : X → X → X) (lamp : X → Bool) (t : X) (ps : Path X)
    (depth : Nat) (r spare : X × X) (y z : X) (delay : Nat) :=
  admitPair L lamp t ps depth (residual L r spare y z delay)

/-- The scanner produces the two settings. The reference record
comes from the first context. Each additional context offers only
a transition on the same question drive. The named functions F
and H specify the experiments and are not learner parameters. -/
theorem source [DecidableEq X] {a b t : X} {F H : X → X} {lamp : X → Bool}
    (xs : List X) (full : ∀ x, x ∈ xs) (ne : a ≠ b)
    (obs : ActicaOrbit.Observable L a b) (probe : X)
    (first : Preserves L L F) (next : Preserves L L H)
    (bench : Bench L lamp t) (ps : Path X) {k : Nat} (history : History L t ps k)
    (base spare : X × X) (x : X) (age delay : Nat) :
    let c := SelfExperiment.setting L (probe,a,b) 1
    let d := (a,c)
    let r := store L base (F a) (F c) age
    let request := fun n => acquire L lamp t ps n r spare (H x) (H (effect L d x)) delay
    Flat L ∧ (∀ u, Visits L d u) ∧ Sends F (effect L d) (effect L r) ∧
    (∃ qs, request xs.length = some qs) ∧
    ∀ n qs, request n = some qs →
      Includes L ps qs ∧ History L t qs (k + (qs.length - ps.length)) ∧
      3^(k + (qs.length - ps.length)) ≤ xs.length ∧
      Knows L d r qs F ∧ Knows L d r qs H ∧
      (∀ G, Knows L d r ps G → Knows L d r qs G) ∧
      (advance L qs.length qs).map (effect L) = qs.map (effect L) := by
  let c := SelfExperiment.setting L (probe,a,b) 1
  let r := store L base (F a) (F c) age
  obtain ⟨g,e,span⟩ := generated xs full ne obs probe
  have h := flat e g.faithful span
  have all := visits e g.faithful span
  have link : Sends F (effect L (a,c)) (effect L r) := by
    rw [show effect L r = effect L (F a,F c) from kept g.law _ _ _ _]
    exact first.pair _ _
  refine ⟨h,all,link,eventually bench xs full ps _,?_⟩
  intro n qs ok
  obtain ⟨keep,⟨w,m,eq⟩,progress⟩ := accepted bench h (all t) ok
  have chain := progress k history
  refine ⟨keep,chain,capacity g.law h (odd e g.faithful span) chain xs full,
    old link qs,⟨w,m,(identifies e g span next r spare x delay _).mpr eq⟩,
    fun _ => retention keep.simulates,?_⟩
  exact lap g.law h qs

end UHM.Accumulation
