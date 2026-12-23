import ActicaExperimentInstrument
import ActicaOrbit
import ActicaContactTrace
set_option autoImplicit false

/-! Link the actual adjacent reactions to the Actica and Autogeny
realization. The reconfiguration never reads the derived coordinate. -/
namespace UHM.SelfExperiment
open MathFoundations.Autogeny.Autopoiema
open ContactTransport ActicaContactFormation OrbitSupport ContactTrace
variable {X : Type} {L : X → X → X}

def edge (cert : SelfReproCert (plant L)) (p : X × X) :=
  (SelfTrace.update cert ⟨p,trivial⟩).val

def actual (cert : SelfReproCert (plant L)) (p : Three X) : Three X :=
  let first := edge cert (p.1,p.2.1)
  let far := edge cert (edge cert (first.2,p.2.2))
  let near := edge cert (first.1,far.1)
  (near.1,near.2,far.2)

theorem forcedSweep (cert : SelfReproCert (plant L)) : actual cert = sweep L := by
  funext p
  have turn : edge cert = renew L := funext fun q => forced L cert ⟨q,trivial⟩
  unfold actual
  rw [turn]
  rfl

/-- The same setting can be kept by the original paid two-contact
imprint through arbitrary delays. An actual read needs a witness t. -/
theorem kept {p : Three X} {m : Nat} (s : Scan L p m)
    (cert : SelfReproCert (plant L)) (n : Nat) (spare : X × X) (u t : X) (delay : Nat) :
    effect L (wait L (imprint L spare (setting L p n) u) delay) t = t ↔
      u = setting L p n := by
  rw [(formed ((ActicaContactFormation.criterion L).mp ⟨cert⟩) spare (setting L p n) u delay).2]
  exact s.exactAt n u t

variable [DecidableEq X] {a b : X}

theorem chainQuiet (g : Chain L a b) (x r : X) : Quiet L x r ↔ x = r := by
  exact ⟨fun e => g.onlyCenter (g.faithful e),by rintro rfl; exact g.law.stable x⟩

theorem localTest (g : Chain L a b) (r x z : X) :
    Gain L (r,x,z) ↔ x = r ∧ z ≠ r := by
  rw [SelfExperiment.criterion g.law]
  unfold Trigger
  rw [chainQuiet g,chainQuiet g]
  constructor
  · rintro ⟨rfl,ne⟩
    exact ⟨rfl,fun e => ne (e ▸ (g.center x).symm)⟩
  rintro ⟨rfl,ne⟩
  exact ⟨rfl,fun e => ne (g.onlyCenter e.symm)⟩

/-- A change of the observer must affect the next operation. Compare
the true return with the intervention holding just the old actor fixed. -/
theorem freeze (g : Chain L a b) (r x z : X) (change : Gain L (r,x,z)) :
    let q := sweep L (r,x,z)
    L (left L q).2.1 ≠ L (L x q.1) := by
  let s := L z (L x r)
  have changed : ¬ Quiet L s x := ((exchange g.law r x z).mp change).2.1
  exact (intervention g.law s x).mpr
    ((localTest g s s x).mpr ⟨rfl,fun e => changed ((chainQuiet g s x).mpr e.symm)⟩)

/-- Entry through observable conditions. No reflection table, faithful
bit, period or independent choice of the two output operations is input. -/
theorem born (xs : List X) (full : ∀ t, t ∈ xs) (ne : a ≠ b)
    (obs : ActicaOrbit.Observable L a b) :
    Nonempty (SelfReproCert (plant L)) ∧ Gain L (a,a,b) ∧
    (∀ r x z, Gain L (r,x,z) ↔ x = r ∧ z ≠ r) ∧
    ∃ m : Nat, 0 < m ∧ m % 2 = 1 ∧ ∀ r, Scan L (r,a,b) m := by
  obtain ⟨faith,e,span⟩ := (ActicaOrbit.entrance xs full ne).mp obs
  have g : Chain L a b := ⟨e.toLaw,faith,ne,obs.2.2.2.1,obs.2.2.2.2⟩
  obtain ⟨m,pos,odd,all,per,act,ha,hb⟩ := normal e faith span
  have h : Chart L m (point e) := ⟨pos,per,act⟩
  refine ⟨⟨certify _ e.consistency⟩,(localTest g a a b).mpr ⟨rfl,Ne.symm ne⟩,
    localTest g,m,pos,odd,?_⟩
  intro r
  obtain ⟨i,rfl⟩ := all r
  have ready := h.scan odd all i (↑((m+1)/2)) (by omega)
  rw [ha,hb] at ready
  exact ready

/-- No synchronized initial pair is needed. At the first contact of one
of the sampled sweeps the *actual* pair is silent. By the return it
has become active. Holding its former action fixed makes a difference. -/
theorem spontaneous (g : Chain L a b) {m : Nat} (r : X)
    (s : Scan L (r,a,b) m) :
    ∃ n, n < m ∧
      let p := sample L (r,a,b) n
      let q := sweep L p
      Gain L p ∧ L (left L q).2.1 ≠ L (L p.2.1 q.1) := by
  have sep (j : Nat) :
      let t := Nat.repeat (sweep L) j (r,a,b)
      t.2.1 ≠ t.2.2 := by
    induction j with
    | zero => exact g.distinct
    | succ j ih =>
      rw [Nat.repeat]
      exact fun eq => ih (g.law.cancel _ eq)
  obtain ⟨n,lt,hit⟩ := s.covers r
  let p := sample L (r,a,b) n
  have same : p.2.1 = p.1 := hit.trans (s.reset n).symm
  have new : Gain L p := (localTest g p.1 p.2.1 p.2.2).mpr
    ⟨same,fun e => sep (2*n) (same.trans e.symm)⟩
  exact ⟨n,lt,new,freeze g p.1 p.2.1 p.2.2 new⟩

end UHM.SelfExperiment
