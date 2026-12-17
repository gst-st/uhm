import FreeLayer
import InvariantLayer
set_option autoImplicit false

/-! How much state is needed to update a membership test? On a common
successful step, an encoder receives the command but not the source state.
Failure attempts are treated separately, with no success flag on input. -/
namespace UHM.SuccessfulMemory
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer UHM.DualNovelty
open UHM.InvariantLayer

variable {X K : Type} [DecidableEq X] {m : X → X → X} {l : List X}

/-- Congruence only on the common successful domain. No linearity,
binary coding or reversibility of the state update is assumed. -/
def Predicts (m : X → X → X) (f : X → K) :=
  ∀ u x y, u ≠ x → u ≠ y → f x = f y → f (m u x) = f (m u y)

structure Monitor (m : X → X → X) (l : List X) (K : Type) where
  encode : X → K
  update : X → K → K
  read : K → Bool
  predicts : ∀ u x, u ≠ x → update u (encode x) = encode (m u x)
  reports : ∀ x, read (encode x) = indicator l x

omit [DecidableEq X] in
theorem predictOfUpdate {f : X → K} (step : X → K → K)
    (ok : ∀ u x, u ≠ x → step u (f x) = f (m u x)) : Predicts m f := by
  intro u x y a b eq
  rw [← ok _ _ a,← ok _ _ b,eq]

variable (c : Census X) (law : Laws m) (st : Stage m l) {x y : X}

def code (c : Census X) (m : X → X → X) (l : List X) (x u : X) :=
  if u ∈ l then false else test c m l u x

def tick (c : Census X) (m : X → X → X) (l : List X) (p : X) (mem : X → Bool) :=
  fun u => code c m l p u ^^ mem u

include c law st

theorem codeIff (x y : X) : code c m l x = code c m l y ↔ Orbit m l x y := by
  obtain ⟨d,h,a⟩ := derive c law
  rw [(classify c d h a st x y).1]
  constructor
  · intro eq z out
    simpa [code,out] using congrFun eq z
  intro same
  funext z
  by_cases hz : z ∈ l
  · simp [code,hz]
  simp [code,hz,same z hz]

theorem update (p x : X) (moves : p ≠ x) :
    tick c m l p (code c m l x) = code c m l (m p x) := by
  obtain ⟨d,h,a⟩ := derive c law
  funext z
  by_cases old : z ∈ l
  · simp [tick,code,old]
  have lin := (testSpec c d h a st old).1 p x moves
  rw [raw c d h law.self] at lin
  simp [tick,code,old,lin]

theorem reads (x : X) : c.states.any (code c m l x) = indicator l x := by
  obtain ⟨d,h,a⟩ := derive c law
  rw [Bool.eq_iff_iff,List.any_eq_true,indicator,decide_eq_true_iff]
  constructor
  · rintro ⟨z,_,on⟩ hx
    by_cases old : z ∈ l
    · simp [code,old] at on
    simp [code,old,(testSpec c d h a st old).2.1 x hx] at on
  intro out
  exact ⟨x,c.all x,by simp [code,out,(testSpec c d h a st out).2.2]⟩

def machine (c : Census X) (law : Laws m) (st : Stage m l) : Monitor m l (X → Bool) where
  encode := code c m l
  update := tick c m l
  read := c.states.any
  predicts := update c law st
  reports := reads c law st

theorem outsideProduct (out : x ∉ l) (old : y ∈ l) : m x y ∉ l ∧ m x y ≠ x := by
  obtain ⟨d,h,a⟩ := derive c law
  have f := fresh c d h a st.closed out old
  rwa [raw c d h law.self] at f

/-- Two different external orbits are separated by one common successful
command, for ANY choice of an old target. -/
theorem distinguish (ox : x ∉ l) (apart : ¬ Orbit m l x y)
    {b : X} (old : b ∈ l) :
    let u := m x b
    u ≠ x ∧ u ≠ y ∧ m u x = b ∧ m u y ∉ l := by
  obtain ⟨d,h,a⟩ := derive c law
  let u := m x b
  have xy : x ≠ y := fun eq => apart ((classify c d h a st x y).2.mpr (.inl eq))
  have sep : m x y ∉ l := by
    intro hit
    apply apart
    apply (classify c d h a st x y).2.mpr
    rw [raw c d h law.self]
    exact .inr hit
  have left : m u x = b := (commute c law u x).trans (reflect c law x b)
  have ux := (outsideProduct c law st ox old).2
  have uy : u ≠ y := by
    intro eq
    apply sep
    rw [← eq,commute c law x u,left]
    exact old
  refine ⟨ux,uy,left,?_⟩
  intro hit
  have p := parallel c d h a ux uy xy
  rw [raw c d h law.self,left] at p
  have cl := (closedIff c d h).mp st.closed b _ old hit
  rw [raw c d h law.self,p] at cl
  exact sep cl

/-- Every exact monitor refines the constructed partition. -/
theorem minimal (seed : ∃ b, b ∈ l) (M : Monitor m l K)
    (same : M.encode x = M.encode y) : code c m l x = code c m l y := by
  obtain ⟨d,h,a⟩ := derive c law
  have seen {z w : X} (eq : M.encode z = M.encode w) : z ∈ l ↔ w ∈ l := by
    have i := (M.reports z).symm.trans ((congrArg M.read eq).trans (M.reports w))
    by_cases hz : z ∈ l <;> by_cases hw : w ∈ l <;> simp [indicator,hz,hw] at i ⊢
  rw [codeIff c law st]
  by_cases ox : x ∈ l
  · exact (classify c d h a st x y).2.mpr (.inr
      ((closedIff c d h).mp st.closed _ _ ox ((seen same).mp ox)))
  obtain ⟨b,old⟩ := seed
  have classifies := (classify c d h a st x y).2
  by_cases eq : x = y ∨ act c m x y ∈ l
  · exact classifies.mpr eq
  obtain ⟨ux,uy,left,right⟩ := distinguish c law st ox (mt classifies.mp eq) old
  have r := predictOfUpdate M.update M.predicts _ _ _ ux uy same
  rw [left] at r
  exact False.elim (right ((seen r).mp old))

omit st in
/-- If every attempt, including a refusal, must be predicted from the
same state and command alone, any nonconstant report needs full resolution. -/
theorem attempts {f : X → K} (updateAll : X → K → K)
    (ok : ∀ u z, updateAll u (f z) = f (m u z))
    (varies : ∃ z w, f z ≠ f w) (same : f x = f y) : x = y := by
  obtain ⟨d,h,a⟩ := derive c law
  by_cases eq : x = y
  · exact eq
  obtain ⟨z,w,diff⟩ := varies
  exact False.elim (diff (UniversalProbe.collapse c d h a (fun i j => f i = f j)
    (fun _ => rfl) (fun u i j e => by rw [← ok,← ok,e]) eq same z w))

open Lean Elab Command in
run_cmd
  for decl in [``predictOfUpdate, ``codeIff, ``update, ``reads, ``outsideProduct, ``distinguish, ``minimal, ``attempts] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms predictOfUpdate
#print axioms codeIff
#print axioms update
#print axioms reads
#print axioms outsideProduct
#print axioms distinguish
#print axioms minimal
#print axioms attempts
end UHM.SuccessfulMemory
