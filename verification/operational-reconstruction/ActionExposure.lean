import SourceBoundary
import WeightedExposure
set_option autoImplicit false

/-! The ambient action table need not tell the observer which labels
it may use, or which attempted refusals are acceptable. The criteria
below compare different interfaces to the same Actica representatives. -/
namespace UHM.ActionExposure
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.OrderOrganization UHM.InformationLaws UHM.ActicaSelection UHM.InvariantLayer
open UHM.SafeLearning UHM.OrbitCount UHM.RiskFrontier UHM.SourceBoundary UHM.ExposureBound
open OperationalNetwork.Refusal (Count)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Metatheory.DualActica13

variable {X : Type} [DecidableEq X] {m : X → X → X} {l : List X} {p q z b : X}
    (c : Census X) (law : Laws m)

include c law in
/-- Exact unweighted optimum, including restoration. The lower bound
allows all private adaptive predictors, even those which need not return. -/
theorem sharp (st : Stage m l) (old : b ∈ l) (out : z ∉ l) :
    ∃ plan, Robust m l plan ∧
      c.states.length + 1 = (l.length + 1) * ((exposed c m l plan).length + 2) ∧
      ∀ other, (∀ x, x ∉ l → Accept m (indicator l) other x) →
        (exposed c m l plan).length ≤ (exposed c m l other).length := by
  obtain ⟨d,h,a⟩ := derive c law
  have rel := equivalence c d h a st
  let w := select c m l (c.states.filter (indicator l))
  obtain ⟨apart,all⟩ := selectSpec c d h a st (c.states.filter (indicator l))
  have far (u : X) (hu : u ∈ w) : u ∉ l :=
    of_decide_eq_true (List.mem_filter.mp (RiskFrontier.sub c m l _ hu)).2
  have cover (x) (ox : x ∉ l) : ∃ u ∈ w, Orbit m l x u := by
    obtain ⟨u,hu,e⟩ := all x (List.mem_filter.mpr ⟨c.all x,decide_eq_true ox⟩)
    exact ⟨u,hu,rel.symm e⟩
  have reps : Representatives m l (b :: w) := by
    constructor
    · refine List.pairwise_cons.mpr ⟨?_,apart⟩
      intro u hu eq
      exact sameSide c law st (rel.symm eq) (far u hu) old
    intro x
    by_cases inside : x ∈ l
    · exact ⟨b,List.mem_cons_self,((blockSpec c d h a st b).2 x).mp
        (by rwa [block,ite_eq_left old])⟩
    obtain ⟨u,hu,e⟩ := cover x inside
    exact ⟨u,List.mem_cons_of_mem _ hu,rel.symm e⟩
  obtain ⟨r,hr,_⟩ := cover z out
  obtain ⟨ok,perm⟩ := WeightedExposure.execute c law st old w r far apart cover
  have sizes := count c d h a st (fun e => List.not_mem_nil (e ▸ old)) reps
  have len := perm.length_eq
  have shorter := (WeightedExposure.extract hr).length_eq
  rw [List.length_cons] at shorter
  refine ⟨_,ok,?_,?_⟩
  · rw [← sizes,List.length_cons]
    exact congrArg ((l.length+1) * ·) (by omega)
  intro other acc
  have low := lower c law st ⟨b,old⟩ reps other acc
  rw [List.length_cons] at low
  omega

/-- The observer has an arbitrary extra list of named objects and all
terms generated from them. No numerical rank is supplied. -/
def scope (c : Census X) (m : X → X → X) (p q : X) (extra : List X) :=
  history c m (p :: q :: extra)

def Boundary (c : Census X) (m : X → X → X) (p q : X) :=
  let L := history c m [p,q]
  (∀ extra, let S := scope c m p q extra
    (∀ R, Completes m L S R ↔ Count X 7 ∨ ∀ x, x ∈ history c m (S ++ R)) ∧
    (Can m L S ↔ Count X 7 ∨ ∀ x, x ∈ S) ∧
    ((∃ t : ActionFormula.Request (LocalInterface.Names S),
      let f := fun x => LocalInterface.observe m S x t
      Transport m f ∧ SignalAccess.SufficientOnce m L f) ↔ Count X 7 ∨ ∀ x, x ∈ S)) ∧
  ∃ plan, Robust m L plan ∧
    c.states.length + 1 = 4 * ((exposed c m L plan).length + 2) ∧
    ∀ other, (∀ x, x ∉ L → Accept m (indicator L) other x) →
      (exposed c m L plan).length ≤ (exposed c m L other).length

include c law in
theorem boundary (diff : p ≠ q) (same : agree m p q z = true) : Boundary c m p q := by
  obtain ⟨d,h,a⟩ := derive c law
  have g := generated c d h a [p,q]
  have hp := g.2.1 (show p ∈ [p,q] by simp)
  have hq := g.2.1 (show q ∈ [p,q] by simp)
  have out := (outsideIff c law diff _).mp same
  have len : (history c m [p,q]).length = 3 := by rw [line c law diff]; rfl
  constructor
  · intro extra
    let S := scope c m p q extra
    have gg := generated c d h a (p :: q :: extra)
    have st : Stage m S := gg.1
    have sub : history c m [p,q] ⊆ S := by
      intro x hx
      exact g.2.2 (· ∈ S) st.closed (fun i hi => gg.2.1 (by
        simp only [List.mem_cons,List.not_mem_nil,or_false] at hi
        simp [List.mem_cons]; exact hi.imp_right Or.inl)) x hx
    have pulse := clock c law st sub g.1 ⟨p,hp⟩ out
    have one := frontier c law st sub g.1 ⟨p,hp⟩ out
    have two := signal c law st sub g.1 out hp hq diff
    rw [len] at pulse one two
    refine ⟨pulse,one,Iff.trans ?_ two⟩
    constructor
    · rintro ⟨t,e,good⟩
      exact ⟨_,(definable c law st _).mpr ⟨t,fun _ => rfl⟩,e,good⟩
    rintro ⟨f,seen,e,good⟩
    obtain ⟨t,eq⟩ := (definable c law st _).mp seen
    have sameF : (fun x => LocalInterface.observe m S x t) = f := funext eq
    exact ⟨t,by rw [sameF]; exact e,by rw [sameF]; exact good⟩
  obtain ⟨plan,ok,price,best⟩ := sharp c law g.1 hp out
  rw [len] at price
  exact ⟨plan,ok,price,best⟩

include c in
theorem source {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X) (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ u, Equivalent (contexts S r) (S.act (B.rep u) (B.rep u)) (B.rep u))
    (enough : Sufficient B.op) (diff : p ≠ q) (same : ¬ Disagree B p q z) :
    Boundary c B.op p q := by
  have frame := FreeLayer.extract B sat reflects cal enough diff same
  have read : agree B.op p q z = true :=
    decide_eq_true (Decidable.byContradiction (mt (orderTest B p q z).mpr same))
  exact boundary c frame diff read

open UHM.EndogenousExamples
open OperationalNetwork.ChangeSpectrum

/-- A single Actica model. One further name, no matter which, fails
under the mixed access contract. With free command choice and reversible
attempts the exact optimum is two exposed starts out of twelve. -/
theorem fifteen (p q : Point 4) (diff : p ≠ q) :
    let C := census 4
    let L := history C step [p,q]
    SatAll13Act (ActicaCountermodels.source (ActicaRealization.table (@step 4))) ∧
    (∀ a : Point 4, ¬ Can step L (scope C step p q [a])) ∧
    (∃ f, Transport step f ∧ SignalAccess.SufficientOnce step L f) ∧
    ∃ plan, Robust step L plan ∧ (exposed C step L plan).length = 2 ∧
      ∀ other, (∀ x, x ∉ L → Accept step (indicator L) other x) →
        2 ≤ (exposed C step L other).length := by
  intro C L
  have wide := SelectionControls.wider (show 4 ≤ 4 by decide) diff
  have frame := SelectionControls.laws (show 2 ≤ 4 by decide) diff
  obtain ⟨z,hz⟩ := wide.2.2.2 p q diff
  obtain ⟨access,plan,ok,n,best⟩ := boundary C frame diff hz
  have size : C.states.length = 15 := List.length_finRange
  rw [size] at n
  have len : (exposed C step L plan).length = 2 := by unfold L; omega
  refine ⟨wide.1,?_,?_,plan,ok,len,?_⟩
  · intro a can
    rcases (access [a]).2.1.mp can with small | all
    · exact (by decide : (2:Nat)^4 - 1 ≠ 7) ((EndogenousExamples.size 4 7).mp small)
    have card := Gap.subsetLength C.once (show C.states ⊆ scope C step p q [a] from
      fun {_} _ => all _)
    have formed : scope C step p q [a] = advance C step L a := GeneratedClosure.append C [p,q] a
    rw [size,formed,GeneratedClosure.length] at card
    have three : L.length = 3 := by unfold L; rw [line C frame diff]; rfl
    split at card <;> omega
  · obtain ⟨d,h,active⟩ := derive C frame
    have g := generated C d h active [p,q]
    have hp := g.2.1 (show p ∈ [p,q] by simp)
    have hq := g.2.1 (show q ∈ [p,q] by simp)
    obtain ⟨f,t,e⟩ := frame.bits p q diff
    exact ⟨f,t,(SignalAccess.transportIff C frame g.1
      ((outsideIff C frame diff z).mp hz) hp hq diff t).mpr (.inr ⟨p,hp,q,hq,e⟩)⟩
  exact fun other conditions => Nat.le_trans (Nat.le_of_eq len.symm) (best other conditions)

open Lean Elab Command in
run_cmd
  for decl in [``sharp, ``boundary, ``source, ``fifteen] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms sharp
#print axioms boundary
#print axioms source
#print axioms fifteen
end UHM.ActionExposure
