import SafeLearning
set_option autoImplicit false

/-! A probe returns only the reading at the resulting position. The
refusal count is for evaluation and is never passed to the plan. -/
namespace UHM.ExposureBound
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.OrderOrganization UHM.InvariantLayer UHM.SafeLearning UHM.OrbitCount

variable {X : Type} {m : X → X → X} {l B R E : List X} {f : X → Bool} {x : X}

def Accept (m : X → X → X) (f : X → Bool) : Plan X → X → Prop
  | .ready ans, x => ∀ u, u ≠ x → ans u = f (m u x)
  | .probe u next, x => Accept m f (next (f (m u x))) (m u x)

variable [DecidableEq X]

def refusals (m : X → X → X) (f : X → Bool) : Plan X → X → Nat
  | .ready _, _ => 0
  | .probe u next, x =>
    (if u = x then 1 else 0) + refusals m f (next (f (m u x))) (m u x)

def exposed (c : Census X) (m : X → X → X) (l : List X) (plan : Plan X) :=
  (c.states.filter (indicator l)).filter fun x => decide (refusals m (indicator l) plan x ≠ 0)

theorem winsIff {plan : Plan X} :
    Wins m f plan x ↔ Accept m f plan x ∧ refusals m f plan x = 0 := by
  induction plan generalizing x with
  | ready => simp only [Wins,Accept,refusals,and_true]
  | probe u next ih =>
    rw [Wins,Accept,refusals,ih]
    by_cases e : u = x
    · simp [e]
    simp [e]

theorem memExposed (c : Census X) (plan : Plan X) :
    x ∈ exposed c m l plan ↔ x ∉ l ∧ refusals m (indicator l) plan x ≠ 0 := by
  simp only [exposed,List.mem_filter,c.all,true_and,indicator,decide_eq_true_iff]

variable (c : Census X) (law : Laws m) (st : Stage m l)
include c law st

/-- Discard only the initial preparations that encounter a refusal
along their actual path through the tree. -/
theorem retained (old : ∃ b, b ∈ l) (outside : ∀ z ∈ B, z ∉ l) (plan : Plan X)
    (ok : ∀ z ∈ B, Accept m (indicator l) plan z) :
    AtMostOne m l (B.filter fun z => decide (refusals m (indicator l) plan z = 0)) := by
  apply necessary c law st plan _ _ old
  · exact fun z hz => outside z (List.mem_filter.mp hz).1
  intro z hz
  obtain ⟨inB,zero⟩ := List.mem_filter.mp hz
  exact winsIff.mpr ⟨ok z inB,of_decide_eq_true zero⟩

/-- Exact criterion on an arbitrary protected subset. This statement
alone puts no correctness condition on the remaining preparations. -/
theorem protectedIff (old : ∃ b, b ∈ l) (outside : ∀ z ∈ B, z ∉ l) :
    (∃ plan, ∀ z ∈ B, Accept m (indicator l) plan z ∧
      refusals m (indicator l) plan z = 0) ↔ AtMostOne m l B := by
  simp only [← winsIff]
  exact criterion c law st outside old

omit c law st [DecidableEq X] in
/-- Filtering out at most one represented orbit loses at most one charge. -/
private theorem omitOne (keep : X → Bool) (fee : X → Nat) (cap : Nat)
    (apart : R.Pairwise (fun x y => ¬ Orbit m l x y))
    (small : ∀ x ∈ R, ¬ keep x → fee x ≤ cap)
    (same : ∀ x ∈ R, ¬ keep x → ∀ y ∈ R, ¬ keep y → Orbit m l x y) :
    (R.map fee).sum ≤ ((R.filter keep).map fee).sum + cap := by
  induction R with
  | nil => exact Nat.zero_le _
  | cons x R ih =>
    obtain ⟨first,rest⟩ := List.pairwise_cons.mp apart
    by_cases yes : keep x
    · have bound := ih rest (fun z hz => small z (List.mem_cons_of_mem x hz))
        (fun y hy no z hz => same y (List.mem_cons_of_mem x hy) no z (List.mem_cons_of_mem x hz))
      rw [List.filter_cons_of_pos yes,List.map_cons,List.map_cons,List.sum_cons,List.sum_cons]
      omega
    have stay : R.filter keep = R := by
      apply List.filter_eq_self.mpr
      intro y hy
      exact Decidable.byContradiction fun no => first y hy
        (same x List.mem_cons_self yes y (List.mem_cons_of_mem x hy) no)
    have := small x List.mem_cons_self yes
    rw [List.filter_cons_of_neg yes,stay,List.map_cons,List.sum_cons]
    omega

omit c law st [DecidableEq X] in
/-- Distinct orbits charge distinct occurrences, even if E has repeats. -/
private theorem packing (eqv : Equivalence (Orbit m l)) (fee cost : X → Nat)
    (apart : R.Pairwise (fun x y => ¬ Orbit m l x y))
    (hit : ∀ x ∈ R, ∃ y ∈ E, Orbit m l x y ∧ fee x ≤ cost y) :
    (R.map fee).sum ≤ (E.map cost).sum := by
  induction R generalizing E with
  | nil => exact Nat.zero_le _
  | cons x R ih =>
    obtain ⟨first,rest⟩ := List.pairwise_cons.mp apart
    obtain ⟨y,hy,xy,le⟩ := hit x List.mem_cons_self
    obtain ⟨a,b,rfl⟩ := List.append_of_mem hy
    have bound : (R.map fee).sum ≤ ((a ++ b).map cost).sum := by
      apply ih rest
      intro z hz
      obtain ⟨w,hw,zw,h⟩ := hit z (List.mem_cons_of_mem x hz)
      have diff : w ≠ y := by
        intro e
        subst w
        exact first z hz (eqv.trans xy (eqv.symm zw))
      refine ⟨w,?_,zw,h⟩
      simpa only [List.mem_append,List.mem_cons,diff,false_or] using hw
    simp only [List.map_cons,List.map_append,List.sum_append,List.sum_cons] at bound ⊢
    omega

/-- Give each exterior orbit a fee no larger than the cost of any
exception in that orbit. All fees together, less at most the largest,
are a lower bound on the total exception cost. One may use the minimum
preparation weight in each orbit, including zero for absent support. -/
theorem weighted (old : ∃ b, b ∈ l) (reps : Representatives m l R)
    (plan : Plan X) (ok : ∀ x, x ∉ l → x ∉ E → Wins m (indicator l) plan x)
    (fee cost : X → Nat) (cap : Nat)
    (small : ∀ x ∈ R, x ∉ l → fee x ≤ cap)
    (floor : ∀ x ∈ R, x ∉ l → ∀ y ∈ E, Orbit m l x y → fee x ≤ cost y) :
    ((R.filter (indicator l)).map fee).sum ≤ (E.map cost).sum + cap := by
  obtain ⟨d,h,a⟩ := derive c law
  let B := c.states.filter fun x => decide (x ∉ l ∧ x ∉ E)
  have mem (x) : x ∈ B ↔ x ∉ l ∧ x ∉ E := by simp [B,c.all]
  have one : AtMostOne m l B := necessary c law st plan
    (fun z hz => ((mem z).mp hz).1) (fun z hz => ((mem z).mp hz).elim (ok z)) old
  let hit (x : X) := E.any fun y => decide (y ∈ block c m l x)
  have meets (x) : hit x ↔ ∃ y ∈ E, Orbit m l x y := by
    simp only [hit,List.any_eq_true,decide_eq_true_iff,(blockSpec c d h a st x).2]
  let S := R.filter (indicator l)
  have outside (x) (hx : x ∈ S) : x ∉ l := of_decide_eq_true (List.mem_filter.mp hx).2
  have full (x) (hx : x ∈ S) (none : ¬ hit x) : Full m l B x := by
    intro y hy
    exact (mem y).mpr ⟨sameSide c law st hy (outside x hx),
      fun e => none ((meets x).mpr ⟨y,e,hy⟩)⟩
  have apart := reps.apart.filter (indicator l)
  refine Nat.le_trans (omitOne hit fee cap apart
    (fun x hx _ => small x (List.mem_filter.mp hx).1 (outside x hx))
    (fun x hx no y hy none => one x y (full x hx no) (full y hy none))) ?_
  apply Nat.add_le_add_right
  apply packing (equivalence c d h a st) fee cost (apart.filter hit)
  intro x hx
  obtain ⟨hs,yes⟩ := List.mem_filter.mp hx
  obtain ⟨y,hy,xy⟩ := (meets x).mp yes
  exact ⟨y,hy,xy,floor x (List.mem_filter.mp hs).1 (outside x hs) y hy xy⟩

/-- At most the old orbit and one exterior orbit can avoid E. -/
theorem exceptions (old : ∃ b, b ∈ l) (reps : Representatives m l R) (plan : Plan X)
    (ok : ∀ x, x ∉ l → x ∉ E → Wins m (indicator l) plan x) :
    R.length ≤ E.length + 2 := by
  obtain ⟨d,h,a⟩ := derive c law
  have inner (x y : X) (hx : ¬ indicator l x) (hy : ¬ indicator l y) : Orbit m l x y := by
    simp only [indicator,decide_eq_true_iff,Decidable.not_not] at hx hy
    exact ((blockSpec c d h a st x).2 y).mp (by rwa [block,ite_eq_left hx])
  have first := omitOne (indicator l) (fun _ => 1) 1 reps.apart
    (fun _ _ _ => Nat.le_refl _) (fun x _ hx y _ hy => inner x y hx hy)
  have rest := weighted c law st old reps plan ok (fun _ => 1) (fun _ => 1) 1
    (fun _ _ _ => Nat.le_refl _) (fun _ _ _ _ _ _ => Nat.le_refl _)
  simp only [List.map_const',List.sum_replicate_nat,Nat.mul_one] at first rest
  omega

omit law st in
theorem unexposed (plan : Plan X) (ok : ∀ x, x ∉ l → Accept m (indicator l) plan x)
    (x : X) (ox : x ∉ l) (safe : x ∉ exposed c m l plan) :
    Wins m (indicator l) plan x :=
  winsIff.mpr ⟨ok x ox,Decidable.byContradiction fun ne =>
    safe ((memExposed c plan).mpr ⟨ox,ne⟩)⟩

/-- Each starting position contributes once, even after repeated refusals. -/
theorem lower (old : ∃ b, b ∈ l) (reps : Representatives m l R) (plan : Plan X)
    (ok : ∀ x, x ∉ l → Accept m (indicator l) plan x) :
    R.length ≤ (exposed c m l plan).length + 2 :=
  exceptions c law st old reps plan (unexposed c plan ok)

/-- Sum the minimum weights in the exterior orbits and omit the
largest one. The empty list contributes zero. For an arbitrary list
of preparations, take cost x to be the multiplicity of x. -/
theorem weightedLower (old : ∃ b, b ∈ l) (reps : Representatives m l R) (plan : Plan X)
    (ok : ∀ x, x ∉ l → Accept m (indicator l) plan x) (cost : X → Nat) :
    let fee (x : X) := ((block c m l x).map cost).min?.getD 0
    let fees := (R.filter (indicator l)).map fee
    fees.sum - fees.max?.getD 0 ≤ ((exposed c m l plan).map cost).sum := by
  intro fee fees
  obtain ⟨d,h,a⟩ := derive c law
  apply Nat.sub_le_iff_le_add.mpr
  apply weighted c law st old reps plan (unexposed c plan ok) fee cost
  · intro x hx ox
    have mem : fee x ∈ fees := List.mem_map.mpr
      ⟨x,List.mem_filter.mpr ⟨hx,decide_eq_true ox⟩,rfl⟩
    change fee x ≤ fees.max?.getD 0
    cases e : fees.max? with
    | none => rw [List.max?_eq_none_iff.mp e] at mem; contradiction
    | some n => exact (List.max?_le_iff e).mp (Nat.le_refl n) _ mem
  intro x _ _ y _ same
  have mem : cost y ∈ (block c m l x).map cost :=
    List.mem_map.mpr ⟨y,((blockSpec c d h a st x).2 y).mpr same,rfl⟩
  unfold fee
  cases e : ((block c m l x).map cost).min? with
  | none => rw [List.min?_eq_none_iff.mp e] at mem; contradiction
  | some n => exact (List.le_min?_iff e).mp (Nat.le_refl n) _ mem

omit st in
/-- For a comparison of distinct labels the old orbit has size three,
and every exterior orbit has size four. -/
theorem comparisonLower {p q : X} (diff : p ≠ q) (plan : Plan X)
    (ok : ∀ x, agree m p q x = true → Accept m (agree m p q) plan x) :
    c.states.length + 1 ≤ 4 * ((exposed c m (history c m [p,q]) plan).length + 2) := by
  obtain ⟨d,h,a⟩ := derive c law
  have g := generated c d h a [p,q]
  have hp : p ∈ history c m [p,q] := g.2.1 (by simp)
  obtain ⟨R,reps⟩ := existsRepresentatives c d h a g.1
  rw [comparison c law diff] at ok
  have bound := lower c law g.1 ⟨p,hp⟩ reps plan (fun x ox => ok x (decide_eq_true ox))
  have size := count c d h a g.1 (fun e => List.not_mem_nil (e ▸ hp)) reps
  rw [line c law diff] at size
  rw [← size]
  exact Nat.mul_le_mul_left 4 bound

open Lean Elab Command in
run_cmd
  for decl in [``Accept, ``refusals, ``exposed, ``winsIff, ``memExposed, ``retained,
      ``protectedIff, ``omitOne, ``packing, ``weighted, ``exceptions, ``unexposed, ``lower,
      ``weightedLower, ``comparisonLower] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms winsIff
#print axioms memExposed
#print axioms retained
#print axioms protectedIff
#print axioms omitOne
#print axioms packing
#print axioms weighted
#print axioms exceptions
#print axioms unexposed
#print axioms lower
#print axioms weightedLower
#print axioms comparisonLower
end UHM.ExposureBound
