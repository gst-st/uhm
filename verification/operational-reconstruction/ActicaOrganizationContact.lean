import ActicaOrganizationLimit
import ActicaTourLamp
set_option autoImplicit false

namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {a c : X} {ps qs : Path X} {d q : X × X} {m : Nat}

theorem returns (b : Bench L lamp t) (h : Flat L) (all : ∀ x, Visits L d x)
    (clock : Period L d m) (q : X × X) : ∃ n, bell L lamp t q m = some n := by
  have cert := firstResult (fun i => lamp (run L q t i)) m
  unfold bell
  cases he : earliest (fun i => lamp (run L q t i)) m with
  | some n => exact ⟨_,rfl⟩
  | none =>
    rw [he] at cert
    have off := cert m clock.pos (Nat.le_refl _)
    rw [synchronize h (all t) clock q t,b.on] at off
    contradiction

theorem learn [DecidableEq X] (e : Encounter L a c) (g : OrbitSupport.Chain L a c)
    (span : e.frame.Spans a) (b : Bench L lamp t) (clock : Period L (a,c) m)
    {load : Load X} (r s : X × X)
    (ok : plan L lamp t (a,c) m ps load s = some (qs,q))
    (H : X → X) (u : Preserves L L H) (x : X) (k : Nat)
    (seen : (residual L r s (H x) (H (effect L (a,c) x)) 0,k) ∈ load) :
    Knows L (a,c) r qs H ∧
    ∀ z, answer L lamp t qs r (H z)
      (residual L r s (H x) (H (effect L (a,c) x)) 0,k) =
        some (H (twice L (a,c) z)) := by
  have timely := (selected e g span b clock s ok).1
  obtain ⟨w,l,_,same⟩ := timely _ seen
  have fit := (identifies e g span u r s x 0 w).mpr same
  refine ⟨⟨w,l,fit⟩,fun z => ?_⟩
  rw [served b (flat e g.faithful span) (visits e g.faithful span t) timely _ seen]
  simp only [← same]
  exact congrArg some (fit z 1).symm

def orbit (L : X → X → X) (lamp : X → Bool) (t : X) (d r q : X × X)
    (x y : X) (length : Nat) :=
  (List.range length).map fun i => (JointTour.observe L lamp d r q t x y i).1

theorem physical {n : Nat} (b : Bench L lamp t) (h : Flat L)
    (all : ∀ x, Visits L d x) (clock : Period L d m) (cq : Period L q n)
    {F : X → X} {r : X × X} (hs : Sends F (effect L d) (effect L r))
    (keep : Simulates L ps [q]) (back : Simulates L [q] ps) (x : X) :
    let ys := orbit L lamp t d r q x (F x) (m*n)
    ys.Nodup ∧ (∀ u v, (u,v) ∈ ys ↔ Joint L d r ps x (F x) u v) ∧
    JointTour.observe L lamp d r q t x (F x) (m*n) = ((x,F x),t) := by
  have wrap := synchronize h (all t) clock q
  obtain ⟨_,nd,full,_⟩ := JointTour.exactTour h all clock cq wrap hs keep back x
  dsimp only [orbit]
  simp only [JointTour.emitted b cq]
  exact ⟨nd,full,JointTour.repeats b h clock cq wrap hs x 0⟩

end UHM.Organization
