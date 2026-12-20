import ActicaSourceCases
import ActicaSourceResponse
set_option autoImplicit false

/-! The trial uses the resource chosen from the signal alone. Its report
is computed from the result of actual production, including failure. -/
namespace UHM.Source
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open MathFoundations.Metatheory.DualActica13
open SelfTrace ActicaSupport

variable {M : AutRealObj} {C : SelfReproCert M} {x : State M} {m : Table} {n : Nat}

abbrev Device (C : SelfReproCert M) (x : State M) (m : Table) (n : Nat) :=
  Instrument m (sensor C x) (usable C x) n

/-- Testable extra condition. The resource that realizes the signal's
own next step must also permit the cross command on the same state. -/
def Cross (C : SelfReproCert M) (x : State M) (m : Table) :=
  ∀ i j r, usable C x j r →
    M.Admissible (history C x j).val (M.desc (history C x i).val) r ∧
    M.prod (history C x j).val (M.desc (history C x i).val) r =
      some (history C x (m i j)).val

def report (d : Device C x m n) (i j : Nat) : Option (Fin (n+1)) :=
  (M.prod (history C x j).val (M.desc (history C x i).val)
    (d.supply (d.read (sensor C x j)))).map (d.read ∘ M.obs)

theorem observed (trial : Cross C x m) (d : Device C x m n) (i j : Nat) :
    report d i j = some (d.read (sensor C x (m i j))) := by
  unfold report
  rw [(trial i j _ (d.works j)).2]
  rfl

/-- Compare candidate response laws on the same calibrated ray and port. -/
def Resolves (d : Device C x m n) :=
  ∀ g, Candidate 0 g → Forward g →
    (∀ i j, report d i j = some (d.read (sensor C x (g i j)))) → m = g

theorem resolves_iff (trial : Cross C x m) (d : Device C x m n) :
    Resolves d ↔ Identifies (d.read ∘ sensor C x) m := by
  constructor
  · intro res g u f agree
    apply res g u f
    exact fun i j => (observed trial d i j).trans (congrArg some (agree i j))
  intro id g u f eq
  exact id g u f (fun i j => Option.some.inj ((observed trial d i j).symm.trans (eq i j)))

theorem Link.selection [DecidableEq M.Obs] {S : Actica13Sig} {c : Nat → S.C.Obj}
    {place : State M → S.C.Obj} (h : Link S c C x m place) (ord : OrderedRay S c)
    {t : Nat} {q : Nat → Nat} (meter : Survey m t q) (miss : Miss S c)
    (retains : ∀ i j, Arrow S (S.act (c i) (c j)) (c j)) (trial : Cross C x m) (n : Nat) :
    (∃ d : Device C x m n, Resolves d) ↔ ∃ k, k ≤ n ∧
      Visible (sensor C x) k ∧ Serves (usable C x) k ∧ m k 0 < k := by
  have fw : Forward m := by
    intro i j
    have ok := retains i j
    rwa [h.closed,ord] at ok
  rw [← joint_iff (h.candidate ord meter miss) fw
    (fun i => C.witnessRes (history C x i).val) (provision C x)]
  exact exists_congr (fun d => resolves_iff trial d)

end UHM.Source

namespace UHM.SourceCases
open Source

theorem cross (a : Nat → Nat) : Cross (certificate a) (start a) (leastRule 0) :=
  fun i j r ok => ⟨ok.1,(production a i j r).mpr ((accepts a j r).mp ok)⟩

theorem calibrated (a : Nat → Nat) {t r : Nat} (wide : 1 < t) (phase : r < t) :
    ∃ sample : (machine a).Obs → Nat → Nat,
      ∀ i s, s < t → sample (sensor (certificate a) (start a) i) s = observe t r (i+s) := by
  have sync : Synchronous (leastRule 0) := by intro i;simp [leastRule]
  apply ((survey t r wide phase).access sync _).mpr
  exact ⟨fun p => FirstSource.depth p,fun i => by rw [reading];rfl⟩

theorem diagnose (a : Nat → Nat) (n : Nat) :
    (∃ d : Controller a n, Resolves d) ↔ 2 ≤ n ∧ ∀ i, n ≤ i → a i = a n := by
  rw [(link a).selection ordered (survey 2 0 (by decide) (by decide)) miss retains (cross a) n]
  constructor
  · rintro ⟨k,le,_,⟨r,w⟩,lt⟩
    have small : 1 < k := by simpa [leastRule] using lt
    refine ⟨by omega,fun i hi => ?_⟩
    have x := (accepts a i r).mp (w i (Nat.le_trans le hi))
    have y := (accepts a n r).mp (w n le)
    exact Nat.succ.inj (x.symm.trans y)
  rintro ⟨enough,fixed⟩
  refine ⟨n,Nat.le_refl _,?_,⟨a n+1,fun i hi => (accepts a i _).mpr (by rw [fixed i hi])⟩,?_⟩
  · intro i j eq
    rw [reading,reading] at eq
    rw [Int.ofNat_inj.mp (OperationalNetwork.Inquiry.Threshold.Point.cell.inj eq)]
  simpa [leastRule] using (show 1 < n by omega)

end UHM.SourceCases
