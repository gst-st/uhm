import ActicaInductionSource
set_option autoImplicit false

/-! One measured discrepancy is a reusable operation. Its double-step
law holds for every obsolete drive, even one that was never accurate. -/
namespace UHM.ContactLearning
open ContactTransport OrbitSupport SelfExperiment
variable {X : Type} {L : X → X → X} {a b : X}

/-- The factor two is forced by sending the same anchor through a
stored pair and using the two endpoints as a new pair. -/
theorem doubling (e : Encounter L a b) (faith : Function.Injective L)
    (span : e.frame.Spans a) (p : X × X) (x t : X) :
    effect L (x,effect L p x) t = effect L p (effect L p t) := by
  obtain ⟨u,v⟩ := p
  obtain ⟨i,rfl⟩ := covers e (e.honest faith a) span u
  obtain ⟨j,rfl⟩ := covers e (e.honest faith a) span v
  obtain ⟨k,rfl⟩ := covers e (e.honest faith a) span x
  obtain ⟨m,rfl⟩ := covers e (e.honest faith a) span t
  simp only [effect,Function.comp_apply,reflectPoint e (e.honest faith a)]
  exact congrArg (point e) (by omega)

def residual (L : X → X → X) (q s : X × X) (y z : X) (j : Nat) :=
  store L s (effect L q y) z j

def corrected (L : X → X → X) (q err : X × X) (t : X) :=
  effect L err (effect L q (effect L q t))

variable [DecidableEq X]
theorem correction (e : Encounter L a b) (g : Chain L a b)
    (span : e.frame.Spans a) (q s : X × X) (y z : X) (j : Nat) :
    corrected L q (residual L q s y z j) = effect L (y,z) := by
  funext t
  unfold corrected residual
  rw [kept g.law,← doubling e g.faithful span q y t]
  change L z (L (effect L q y) (L (effect L q y) (L y t))) = L z (L y t)
  rw [g.twice]

/-- One physical no-motion test, on any witness, is exact for all
future starts in a new contact-preserving environment H. -/
theorem useful {H : X → X} (e : Encounter L a b) (g : Chain L a b)
    (span : e.frame.Spans a) (u : Preserves L L H) (q s : X × X) (x t : X) (j : Nat) :
    effect L (residual L q s (H x) (H (effect L (a,b) x)) j) t = t ↔
      ∀ w n, H (run L (a,b) w n) = run L q (H w) n := by
  obtain ⟨m,pos,odd,all,per,act,_⟩ := normal e g.faithful span
  have h : Chart L m (point e) := ⟨pos,per,act⟩
  unfold residual
  rw [kept g.law,h.one odd all,rebase e g.faithful span u]

/-- A second line can be made by just two writes. The direct
re-recording and the delayed error acting on the old line agree on
every input, including unexposed ones. -/
theorem rewrite (e : Encounter L a b) (g : Chain L a b)
    (span : e.frame.Spans a) (q s p : X × X) (y z : X) (j i : Nat) :
    corrected L q (residual L q s y z j) = effect L (store L p y z i) :=
  (correction e g span q s y z j).trans (kept g.law p y z i).symm

end UHM.ContactLearning
