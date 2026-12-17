import RiskFrontier
import RestoredProbe
import ExposureBound
set_option autoImplicit false

/-! Minimize the total weight of starting positions that encounter a
refusal. Choose a least costly label in each exterior orbit. The most
expensive of these labels supplies the default orbit, so it is never
tested. Ties are broken by list order. -/
namespace UHM.WeightedExposure
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.InvariantLayer UHM.SafeLearning UHM.OrbitCount UHM.ExposureBound
open UHM.RestoredProbe UHM.RiskFrontier

variable {X : Type} {m : X → X → X} {l R : List X} {b : X}

/-- The default is used only on empty input in the construction below. -/
def pick (w : List X) (cost : X → Nat) (n : Nat) (default : X) :=
  (w.filter fun x => decide (cost x = n)).headD default

theorem picked (w : List X) (cost : X → Nat) (n : Nat) (default : X)
    (existsCost : n ∈ w.map cost) :
    pick w cost n default ∈ w ∧ cost (pick w cost n default) = n := by
  obtain ⟨x,hx,e⟩ := List.mem_map.mp existsCost
  let good := w.filter fun x => decide (cost x = n)
  have mem : x ∈ good := List.mem_filter.mpr ⟨hx,decide_eq_true e⟩
  have found : pick w cost n default ∈ good := by
    change good.headD default ∈ good
    cases eq : good with
    | nil => rw [eq] at mem; contradiction
    | cons => exact List.mem_cons_self
  exact ⟨(List.mem_filter.mp found).1,of_decide_eq_true (List.mem_filter.mp found).2⟩

private theorem sumPerm {A B : List Nat} (same : A.Perm B) : A.sum = B.sum := by
  induction same with
  | nil => rfl
  | cons _ _ ih => rw [List.sum_cons,List.sum_cons,ih]
  | swap => simp only [List.sum_cons]; omega
  | trans _ _ a b => exact a.trans b

variable [DecidableEq X]

/-- Move a chosen occurrence to the front by adjacent swaps. -/
theorem extract {w : List X} {x : X} (hx : x ∈ w) : w.Perm (x :: w.erase x) := by
  induction w with
  | nil => contradiction
  | cons y w ih =>
    by_cases e : y = x
    · subst y
      rw [List.erase_cons_head]
    rw [List.erase_cons_tail (mt eq_of_beq e)]
    exact ((ih ((List.mem_cons.mp hx).resolve_left (Ne.symm e))).cons y).trans (.swap ..)

private theorem reorder {u w : List X} (a : u.Nodup) (b : w.Nodup)
    (same : ∀ x, x ∈ u ↔ x ∈ w) : u.Perm w := by
  induction u generalizing w with
  | nil =>
    cases w with
    | nil => exact .nil
    | cons x w => exact False.elim (List.not_mem_nil ((same x).mpr List.mem_cons_self))
  | cons x u ih =>
    have perm := extract ((same x).mp List.mem_cons_self)
    obtain ⟨fresh,rest⟩ := List.nodup_cons.mp a
    obtain ⟨gone,tail⟩ := List.nodup_cons.mp (perm.nodup b)
    refine (List.Perm.cons x (ih rest tail ?_)).trans perm.symm
    intro y
    by_cases e : y = x
    · subst y
      exact iff_of_false fresh gone
    simpa only [List.mem_cons,e,false_or] using (same y).trans perm.mem_iff

def least (c : Census X) (m : X → X → X) (l : List X) (cost : X → Nat) (x : X) :=
  let w := block c m l x
  pick w cost ((w.map cost).min?.getD 0) x

def choose (c : Census X) (m : X → X → X) (l R : List X) (b : X) (cost : X → Nat) :=
  let w := (R.filter (indicator l)).map (least c m l cost)
  let r := pick w cost ((w.map cost).max?.getD 0) b
  search c m l b r (w.erase r)

private theorem omitMax (w : List X) (cost : X → Nat) (b : X) :
    let r := pick w cost ((w.map cost).max?.getD 0) b
    ((w.erase r).map cost).sum = (w.map cost).sum - (w.map cost).max?.getD 0 := by
  intro r
  cases e : (w.map cost).max? with
  | none =>
    have empty := List.map_eq_nil_iff.mp (List.max?_eq_none_iff.mp e)
    rw [empty]
    rfl
  | some n =>
    letI : Std.MaxEqOr Nat := ⟨by intros; omega⟩
    have hr : r ∈ w ∧ cost r = n := by
      unfold r
      rw [e]
      exact picked w cost n b (List.max?_mem e)
    have total := sumPerm ((extract hr.1).map cost)
    rw [total,List.map_cons,List.sum_cons,hr.2]
    exact (Nat.add_sub_cancel_left _ _).symm

variable (c : Census X) (law : Laws m) (st : Stage m l)
include c law st

theorem leastSpec (cost : X → Nat) (x : X) :
    Orbit m l x (least c m l cost x) ∧
      cost (least c m l cost x) = ((block c m l x).map cost).min?.getD 0 := by
  obtain ⟨d,h,a⟩ := derive c law
  have spec := (blockSpec c d h a st x).2
  have mem := (spec x).mpr ((equivalence c d h a st).refl x)
  unfold least
  rw [← spec]
  apply picked
  cases e : ((block c m l x).map cost).min? with
  | none =>
    have empty := List.map_eq_nil_iff.mp (List.min?_eq_none_iff.mp e)
    rw [empty] at mem
    contradiction
  | some n =>
    letI : Std.MinEqOr Nat := ⟨by intros; omega⟩
    exact List.min?_mem e

/-- Replacing each exterior representative by its cheapest label
preserves separation and coverage. -/
theorem labels (reps : Representatives m l R) (cost : X → Nat) :
    let w := (R.filter (indicator l)).map (least c m l cost)
    (∀ z ∈ w, z ∉ l) ∧ w.Pairwise (fun x y => ¬ Orbit m l x y) ∧
      ∀ x, x ∉ l → ∃ z ∈ w, Orbit m l x z := by
  obtain ⟨d,h,a⟩ := derive c law
  have eqv := equivalence c d h a st
  have same (x) := (leastSpec c law st cost x).1
  refine ⟨?_,List.pairwise_map.mpr ((reps.apart.filter (indicator l)).imp ?_),?_⟩
  · intro z hz
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp hz
    exact sameSide c law st (same x) (of_decide_eq_true (List.mem_filter.mp hx).2)
  · intro x y diff e
    exact diff (eqv.trans (same x) (eqv.trans e (eqv.symm (same y))))
  intro x ox
  obtain ⟨z,hz,zx⟩ := reps.cover x
  have oz := sameSide c law st (eqv.symm zx) ox
  exact ⟨_,List.mem_map.mpr ⟨z,List.mem_filter.mpr ⟨hz,decide_eq_true oz⟩,rfl⟩,
    eqv.trans (eqv.symm zx) (same z)⟩

/-- Exposure is evaluated in census order. The search can use any
order on the remaining tests. -/
theorem execute (old : b ∈ l) (w : List X) (r : X)
    (outside : ∀ z ∈ w, z ∉ l) (apart : w.Pairwise (fun x y => ¬ Orbit m l x y))
    (cover : ∀ x, x ∉ l → ∃ z ∈ w, Orbit m l x z) :
    let plan := search c m l b r (w.erase r)
    Robust m l plan ∧ (exposed c m l plan).Perm (w.erase r) := by
  intro plan
  have far (z) (hz : z ∈ w.erase r) := outside z (List.mem_of_mem_erase hz)
  have run (x) (ox : x ∉ l) : Result m l plan x (if x ∈ w.erase r then 1 else 0) := by
    apply correct c law st old ox _ _ far (apart.erase r)
    intro none
    obtain ⟨z,hz,e⟩ := cover x ox
    by_cases h : z = r
    · rwa [← h]
    apply False.elim
    apply none z _ e
    by_cases hr : r ∈ w
    · exact (List.mem_cons.mp ((extract hr).mem_iff.mp hz)).resolve_left h
    rwa [List.erase_of_not_mem hr]
  constructor
  · intro x ox
    obtain ⟨acc,back,n⟩ := run x ox
    exact ⟨acc,back,by rw [n]; split <;> decide⟩
  have same (x) : x ∈ exposed c m l plan ↔ x ∈ w.erase r := by
    rw [memExposed]
    by_cases ox : x ∈ l
    · exact iff_of_false (fun h => h.1 ox) (fun h => far x h ox)
    rw [(run x ox).2.2]
    by_cases hx : x ∈ w.erase r <;> simp [ox,hx]
  have once : (exposed c m l plan).Nodup := (c.once.filter _).filter _
  have unique : (w.erase r).Nodup := (apart.erase r).imp (by
    intro x y diff e
    exact diff ((orbit c law st x y).mpr (.inl e)))
  exact reorder once unique same

/-- A single computable plan restores every exterior preparation,
refuses at most once, and attains the sum of orbit minima less the
largest minimum. This includes an empty exterior and tied weights. -/
theorem optimal (old : b ∈ l) (reps : Representatives m l R) (cost : X → Nat) :
    let fee (x : X) := ((block c m l x).map cost).min?.getD 0
    let fees := (R.filter (indicator l)).map fee
    let plan := choose c m l R b cost
    Robust m l plan ∧ ((exposed c m l plan).map cost).sum = fees.sum - fees.max?.getD 0 := by
  intro fee fees plan
  let w := (R.filter (indicator l)).map (least c m l cost)
  let r := pick w cost ((w.map cost).max?.getD 0) b
  obtain ⟨far,apart,cover⟩ := labels c law st reps cost
  obtain ⟨ok,perm⟩ := execute c law st old w r far apart cover
  have prices : w.map cost = fees := by
    unfold w
    rw [List.map_map]
    exact List.map_congr_left fun x _ => (leastSpec c law st cost x).2
  refine ⟨ok,(sumPerm (perm.map cost)).trans ?_⟩
  exact (omitMax w cost b).trans (by rw [prices])

/-- No finite adaptive plan correct on all exterior inputs can improve
on the cost, even if it is allowed to disturb the preparation. -/
theorem attained (old : ∃ b, b ∈ l) (reps : Representatives m l R) (cost : X → Nat) :
    let fee (x : X) := ((block c m l x).map cost).min?.getD 0
    let fees := (R.filter (indicator l)).map fee
    ∃ plan, Robust m l plan ∧
      ((exposed c m l plan).map cost).sum = fees.sum - fees.max?.getD 0 ∧
      ∀ other, (∀ x, x ∉ l → Accept m (indicator l) other x) →
        ((exposed c m l plan).map cost).sum ≤ ((exposed c m l other).map cost).sum := by
  obtain ⟨b,hb⟩ := old
  obtain ⟨ok,eq⟩ := optimal c law st hb reps cost
  refine ⟨_,ok,eq,fun other acc => ?_⟩
  rw [eq]
  exact weightedLower c law st ⟨b,hb⟩ reps other acc cost

open Lean Elab Command in
run_cmd
  for decl in [``pick, ``picked, ``sumPerm, ``extract, ``reorder, ``least, ``choose, ``omitMax, ``leastSpec,
      ``labels, ``execute, ``optimal, ``attained] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms picked
#print axioms sumPerm
#print axioms extract
#print axioms reorder
#print axioms omitMax
#print axioms leastSpec
#print axioms labels
#print axioms execute
#print axioms optimal
#print axioms attained
end UHM.WeightedExposure
