import ActicaAccumulationRevision
import ActicaAccumulationSize
set_option autoImplicit false

/-! Access through a single physical return marker. A partial survey
can recognize a route. It cannot certify absence. -/
namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo ContactLearning
variable {X : Type} {L : X → X → X} {ps : Path X} {w : Path X}
  {p d : X × X} {t : X} {lamp : X → Bool} {n : Nat}

def lookup (L : X → X → X) (lamp : X → Bool) (t : X) (ps : Path X)
    (n : Nat) (p : X × X) :=
  (layer L lamp t ps n).find? fun w => echo L lamp t w [p]

theorem hit (bench : Bench L lamp t) (h : Flat L) (all : Visits L d t)
    (found : lookup L lamp t ps n p = some w) :
    Legal ps w ∧ play L w = effect L p := by
  unfold lookup at found
  have heard := List.find?_some found
  exact ⟨(actual (List.mem_of_find?_eq_some found)).1,
    (oneWitness h all w [p]).mp ((matchesPoint bench w [p]).mp heard)⟩

theorem lookupIff (bench : Bench L lamp t)
    (done : closed L lamp t ps (layer L lamp t ps n) = true) :
    (lookup L lamp t ps n p).isSome = true ↔ Accessible L t ps (effect L p t) := by
  rw [lookup,List.find?_isSome]
  simp only [matchesPoint bench]
  refine ⟨?_,(fixed bench).mp done _⟩
  rintro ⟨u,m,eq⟩
  exact ⟨u,(actual m).1,eq⟩

/-- No write on an inconclusive search. Only a closed miss consumes
a permanent slot. Temporary storage for the probe is separate. -/
def admitPair (L : X → X → X) (lamp : X → Bool) (t : X)
    (ps : Path X) (n : Nat) (p : X × X) : Option (Path X) :=
  if (lookup L lamp t ps n p).isSome then some ps
  else if closed L lamp t ps (layer L lamp t ps n) then some (p::ps)
  else none

theorem accepted {qs : Path X} (bench : Bench L lamp t)
    (h : Flat L) (all : Visits L d t)
    (ok : admitPair L lamp t ps n p = some qs) :
    Includes L ps qs ∧ (∃ w, Legal qs w ∧ play L w = effect L p) ∧
    (∀ k, History L t ps k → History L t qs (k + (qs.length - ps.length))) := by
  unfold admitPair at ok
  cases f : lookup L lamp t ps n p with
  | some u =>
    simp [f] at ok
    subst qs
    exact ⟨fun q m => ⟨q,m,rfl⟩,⟨u,hit bench h all f⟩,fun k r => by simpa using r⟩
  | none =>
    cases c : closed L lamp t ps (layer L lamp t ps n) with
    | false => simp [f,c] at ok
    | true =>
      simp [f,c] at ok
      subst qs
      have fresh : ¬ Accessible L t ps (effect L p t) := by
        rw [← lookupIff bench c,f]
        simp
      exact ⟨prior p ps,⟨[p],by simp [Legal],rfl⟩,fun k r => by simpa using History.grow r fresh⟩

theorem eventually (bench : Bench L lamp t) (xs : List X) (full : ∀ x, x ∈ xs)
    (ps : Path X) (p : X × X) :
    ∃ qs, admitPair L lamp t ps xs.length p = some qs := by
  have limit : Limit L t ps (xs.length+1) := fun ys nd _ => Nat.le.step
    (OperationalNetwork.ChangeSpectrum.Gap.subsetLength nd (fun {_} _ => full _))
  unfold admitPair
  rw [terminates bench limit]
  split <;> simp

/-- No rule or context name is supplied to retrieval. Only the
observed transition, the reference pair and the old bank are used. -/
theorem recognize [DecidableEq X] {a b : X} {H : X → X}
    (e : Encounter L a b) (g : OrbitSupport.Chain L a b) (span : e.frame.Spans a)
    (u : Preserves L L H) (bench : Bench L lamp t)
    (r s : X × X) (x : X) (j : Nat)
    (done : closed L lamp t ps (layer L lamp t ps n) = true) :
    let p := residual L r s (H x) (H (effect L (a,b) x)) j
    ((lookup L lamp t ps n p).isSome = true ↔ Knows L (a,b) r ps H) ∧
      (∀ v, lookup L lamp t ps n p = some v → Fits L (a,b) r v H) := by
  have h := flat e g.faithful span
  have all := visits e g.faithful span t
  constructor
  · rw [lookupIff bench done,(gain e g span u r s ps x j).2,unchanged h all]
  exact fun _ f => (identifies e g span u r s x j _).mpr (hit bench h all f).2

end UHM.Accumulation
