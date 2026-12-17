import SuccessfulMemory
import OrbitCount
set_option autoImplicit false

/-! An anchored instrument has no external names for the other positions.
A renaming fixing the anchors must leave its displayed value unchanged.
Permuting the internal memory codes is a weaker requirement. -/
namespace UHM.InternalSignal
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer UHM.DualNovelty
open UHM.InvariantLayer UHM.SymmetryAction UHM.SuccessfulMemory
open OperationalNetwork.ChangeSpectrum OperationalNetwork.Refusal

variable {X K : Type} {m : X → X → X} {l : List X} {f : X → K}

def FixedValues (m : X → X → X) (l : List X) (f : X → K) :=
  ∀ g, Renaming m g → Fixes l g → ∀ x, f (g x) = f x

def Instrument (m : X → X → X) (l : List X) (f : X → K) :=
  FixedValues m l f ∧ Predicts m f ∧ ∃ x y, f x ≠ f y

variable [DecidableEq X] (c : Census X) (law : Laws m) (st : Stage m l)
    {x y : X}

omit [DecidableEq X] in
theorem membership {g : X → X} (rg : Renaming m g) (fg : Fixes l g) (x : X) :
    g x ∈ l ↔ x ∈ l := by
  constructor
  · intro hit
    have eq := rg.injective _ _ (fg _ hit)
    rwa [← eq]
  · intro hit
    rwa [fg x hit]

theorem fixedIndicator : FixedValues m l (indicator l) := by
  intro g rg fg z
  simp [indicator,membership rg fg]

include c law st
theorem outside (fixed : FixedValues m l f) (a : x ∉ l) (b : y ∉ l) : f x = f y := by
  obtain ⟨d,h,live⟩ := derive c law
  obtain ⟨g,rg,fg,eq⟩ := transit c d h live st a b
  rw [raw c d h law.self] at rg
  exact (fixed _ rg fg x).symm.trans (congrArg f eq)

/-- Reuse the very same command in reverse. No injectivity of the
instrument's transition function is postulated. -/
theorem inside (fixed : FixedValues m l f) (keep : Predicts m f) {z : X}
    (out : z ∉ l) (a : x ∈ l) (b : y ∈ l) : f x = f y := by
  obtain ⟨hx,nx⟩ := outsideProduct c law st out a
  obtain ⟨hy,ny⟩ := outsideProduct c law st out b
  have eq := keep z _ _ (Ne.symm nx) (Ne.symm ny) (outside c law st fixed hx hy)
  rwa [reflect c law,reflect c law] at eq

/-- With any outsider present the whole observable partition is forced.
Its codomain can be arbitrary, with no given bound on the number of labels. -/
theorem partition (inst : Instrument m l f) {z : X} (out : z ∉ l) (a b : X) :
    f a = f b ↔ indicator l a = indicator l b := by
  obtain ⟨fx,keep,u,v,ne⟩ := inst
  have old := fun {i j : X} (p : i ∈ l) (q : j ∈ l) => inside c law st fx keep out p q
  have new := fun {i j : X} (p : i ∉ l) (q : j ∉ l) => outside c law st fx p q
  have sep {i j : X} (p : i ∈ l) (q : j ∉ l) : f i ≠ f j := by
    intro eq
    have same (w : X) : f w = f j := by
      by_cases h : w ∈ l
      · exact (old h p).trans eq
      exact new h q
    exact ne ((same u).trans (same v).symm)
  by_cases ha : a ∈ l
  · by_cases hb : b ∈ l
    · simp [indicator,ha,hb,old ha hb]
    simp [indicator,ha,hb,sep ha hb]
  by_cases hb : b ∈ l
  · simp [indicator,ha,hb,Ne.symm (sep hb ha)]
  simp [indicator,ha,hb,new ha hb]

theorem necessity (inst : Instrument m l f) (seed : ∃ a, a ∈ l) (out : x ∉ l) :
    Count X (2 * l.length + 1) := by
  obtain ⟨d,h,live⟩ := derive c law
  apply (sizeIff c d h live st out).mp
  rintro ⟨y,diff,oy,xy⟩
  have apart : ¬ Orbit m l x y := by
    intro hit
    exact xy (((classify c d h live st x y).2.mp hit).resolve_left (Ne.symm diff))
  obtain ⟨a,ha⟩ := seed
  obtain ⟨ux,uy,left,right⟩ := distinguish c law st out apart ha
  have eq := inst.2.1 _ _ _ ux uy (outside c law st inst.1 out oy)
  rw [left] at eq
  have obs := (partition c law st inst out _ _).mp eq
  simp [indicator,ha,right] at obs

theorem sufficient (seed : ∃ a, a ∈ l) (out : x ∉ l) (count : Count X (2 * l.length + 1)) :
    Instrument m l (indicator l) := by
  obtain ⟨d,h,live⟩ := derive c law
  have bitlaw := (bit c d h live st out).mpr count
  obtain ⟨a,old⟩ := seed
  refine ⟨fixedIndicator,?_,a,x,by simp [indicator,old,out]⟩
  intro u i j p q eq
  have r := bitlaw u i p
  have s := bitlaw u j q
  rw [raw c d h law.self] at r s
  rw [r,s,eq]

theorem criterion (seed : ∃ a, a ∈ l) (out : x ∉ l) :
    (∃ (K : Type) (f : X → K), Instrument m l f) ↔ Count X (2 * l.length + 1) :=
  ⟨fun ⟨_,_,inst⟩ => necessity c law st inst seed out,
    fun ct => ⟨Bool,_,sufficient c law st seed out ct⟩⟩

/-- In contrast to literal invariance of values, the minimal memory's
equivalence relation is invariant at EVERY size. -/
theorem covariant {g : X → X} (rg : Renaming m g) (fg : Fixes l g) (a b : X) :
    code c m l (g a) = code c m l (g b) ↔ code c m l a = code c m l b := by
  obtain ⟨d,h,live⟩ := derive c law
  rw [codeIff c law st,codeIff c law st,(classify c d h live st _ _).2,
    (classify c d h live st a b).2,raw c d h law.self,← rg.law,membership rg fg]
  exact or_congr ⟨rg.injective _ _,congrArg g⟩ Iff.rfl

/-- Exact size of a covering list of distinct reachable codes and
a matching lower bound for every correct predictor. -/
theorem optimum (seed : ∃ a, a ∈ l) :
    ∃ R : List X, (l.length + 1) * R.length = c.states.length + 1 ∧
      (∀ x, ∃ z ∈ R, code c m l z = code c m l x) ∧
      ∀ (K : Type) (M : Monitor m l K), (R.map M.encode).Nodup := by
  obtain ⟨d,h,live⟩ := derive c law
  obtain ⟨R,reps⟩ := OrbitCount.existsRepresentatives c d h live st
  obtain ⟨a,old⟩ := seed
  have ne : l ≠ [] := by intro eq; rw [eq] at old; contradiction
  refine ⟨R,OrbitCount.count c d h live st ne reps,?_,?_⟩
  · intro x
    obtain ⟨z,hz,path⟩ := reps.cover x
    exact ⟨z,hz,(codeIff c law st _ _).mpr path⟩
  intro K M
  apply List.pairwise_map.mpr
  exact reps.apart.imp (fun {i j} sep eq =>
    sep ((codeIff c law st i j).mp (minimal c law st ⟨a,old⟩ M eq)))

open Lean Elab Command in
run_cmd
  for decl in [``membership, ``fixedIndicator, ``outside, ``inside, ``partition, ``necessity, ``sufficient, ``criterion, ``covariant, ``optimum] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms membership
#print axioms fixedIndicator
#print axioms outside
#print axioms inside
#print axioms partition
#print axioms necessity
#print axioms sufficient
#print axioms criterion
#print axioms covariant
#print axioms optimum
end UHM.InternalSignal
