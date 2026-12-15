import RestoredProbe
import SignalAccess
set_option autoImplicit false

/-! Risk attaches to initial preparations, not to a prior probability.
For any set B on which no refusal is allowed, require correct prediction
and restoration on *every* outside input, including inputs outside B.
The lower bound even applies to non-restoring policies. -/
namespace UHM.RiskFrontier
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.InvariantLayer UHM.SafeLearning UHM.OrbitCount UHM.ExposureBound UHM.RestoredProbe

variable {X : Type} [DecidableEq X] {m : X → X → X} {l B : List X} {b x r : X}

def Robust (m : X → X → X) (l : List X) (plan : Plan X) :=
  ∀ x, x ∉ l → Accept m (indicator l) plan x ∧ finish m (indicator l) plan x = x ∧
    refusals m (indicator l) plan x ≤ 1

def build (c : Census X) (m : X → X → X) (l B : List X) (b : X) :=
  search c m l b (representative c m l B b) (probes c m l B)

theorem sub (c : Census X) (m : X → X → X) (l : List X) (w : List X) :
    select c m l w ⊆ w := by
  induction w with
  | nil => exact List.Subset.refl _
  | cons u w ih =>
    rw [select]
    split
    · exact fun {_} hx => List.mem_cons_of_mem _ (ih hx)
    exact List.cons_subset.mpr ⟨List.mem_cons_self,fun {_} hz => List.mem_cons_of_mem _ (ih hz)⟩

theorem missing (c : Census X) (m : X → X → X) {u : X} (inside : u ∈ probes c m l B) :
    u ∉ B ∧ u ∉ l :=
  of_decide_eq_true (List.mem_filter.mp (sub c m l _ inside)).2

variable (c : Census X) (law : Laws m) (st : Stage m l) (old : b ∈ l)
include c law st

/-- If no tested orbit contains x, all members of its orbit are in B.
This does not assume that x itself belongs to B. -/
theorem untested (ox : x ∉ l)
    (none : ∀ u ∈ probes c m l B, ¬ Orbit m l x u) : Full m l B x := by
  obtain ⟨d,h,a⟩ := derive c law
  have rel := equivalence c d h a st
  intro z hz
  apply Decidable.byContradiction
  intro out
  let w := c.states.filter fun u => decide (u ∉ B ∧ u ∉ l)
  have hz' : z ∈ w :=
    List.mem_filter.mpr ⟨c.all z,decide_eq_true ⟨out,sameSide c law st hz ox⟩⟩
  obtain ⟨u,hu,e⟩ := (selectSpec c d h a st w).2 z hz'
  exact none u hu (rel.trans hz (rel.symm e))

include old
theorem execute (one : AtMostOne m l B) (ox : x ∉ l) :
    Result m l (build c m l B b) x (if x ∈ probes c m l B then 1 else 0) := by
  obtain ⟨d,h,a⟩ := derive c law
  refine correct c law st old ox _ _ (fun _ hu => (missing c m hu).2)
    (selectSpec c d h a st _).1 ?_
  exact fun none => defaultOrbit c law st one b (untested c law st ox none)

theorem robust (one : AtMostOne m l B) :
    Robust m l (build c m l B b) ∧
      ∀ x ∈ B, x ∉ l → refusals m (indicator l) (build c m l B b) x = 0 := by
  constructor
  · intro x ox
    obtain ⟨acc,back,cost⟩ := execute c law st old one ox
    exact ⟨acc,back,by rw [cost]; split <;> decide⟩
  intro x hx ox
  have notTested : x ∉ probes c m l B := fun yes => (missing c m yes).1 hx
  exact (execute c law st old one ox).2.2.trans (ite_eq_right notTested)

omit old in
theorem criterion (old : ∃ b, b ∈ l) (outside : ∀ z ∈ B, z ∉ l) :
    (∃ plan, Robust m l plan ∧ ∀ x ∈ B, refusals m (indicator l) plan x = 0) ↔
      AtMostOne m l B := by
  constructor
  · rintro ⟨plan,ok,zero⟩
    exact necessary c law st plan outside
      (fun x hx => winsIff.mpr ⟨(ok x (outside x hx)).1,zero x hx⟩) old
  obtain ⟨u,hu⟩ := old
  intro one
  have ok := robust c law st hu one
  exact ⟨_,ok.1,fun x hx => ok.2 x hx (outside x hx)⟩

/-- An untrusted initial message can reduce exposure, but even an
incorrect message cannot invalidate the forecast or prevent return. -/
def fibre {Y : Type} [DecidableEq Y] (c : Census X) (l B : List X) (f : X → Y) (y : Y) :=
  c.states.filter fun z => decide (z ∉ l ∧ z ∈ B ∧ f z = y)

theorem message {Y : Type} [DecidableEq Y] (f : X → Y) (protectedInputs : List X) :
    (∃ choose : Y → Plan X, (∀ y, Robust m l (choose y)) ∧
      ∀ x ∈ protectedInputs, x ∉ l → refusals m (indicator l) (choose (f x)) x = 0) ↔
    ∀ y, AtMostOne m l (fibre c l protectedInputs f y) := by
  have mem (x y) : x ∈ fibre c l protectedInputs f y ↔ x ∉ l ∧ x ∈ protectedInputs ∧ f x = y := by
    simp [fibre,c.all]
  constructor
  · rintro ⟨choose,all,zero⟩ y
    apply (criterion c law st ⟨b,old⟩ (fun z hz => ((mem z y).mp hz).1)).mp
    refine ⟨choose y,all y,?_⟩
    intro z hz
    obtain ⟨out,inside,rfl⟩ := (mem z y).mp hz
    exact zero z inside out
  intro one
  exact ⟨fun y => build c m l (fibre c l protectedInputs f y) b,
    fun y => (robust c law st old (one y)).1,
    fun x hx ox => (robust c law st old (one (f x))).2 x ((mem x _).mpr ⟨ox,hx,rfl⟩) ox⟩

open Lean Elab Command in
run_cmd
  for decl in [``sub, ``missing, ``untested, ``execute, ``robust, ``criterion, ``message] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms sub
#print axioms missing
#print axioms untested
#print axioms execute
#print axioms robust
#print axioms criterion
#print axioms message
end UHM.RiskFrontier
