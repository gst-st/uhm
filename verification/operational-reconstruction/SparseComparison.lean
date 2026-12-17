import ComparisonAccess
set_option autoImplicit false

/-! An entire row of comparisons can be maintained in isolation on a
successful move. Each output reads at most two entries of that row.
The test on the command uses only the action law and the three names.
No preparation, decoder, census or choice of coordinates is an input. -/
namespace UHM.SparseComparison
open UHM.EndogenousActions UHM.GeneratedClosure UHM.FreeLayer
open UHM.OrderOrganization UHM.ComparisonAccess UHM.SuccessfulMemory

variable {X : Type} [DecidableEq X] {m : X → X → X} {p q u x : X}

def stepRow (m : X → X → X) (p u : X) (row : X → Bool) (q : X) : Bool :=
  if p = q then true
  else if agree m p q u then decide (row u = row (m u q))
  else row q

/-- The success flag is supplied by the environment. A refusal leaves
the row as it was. -/
def report (m : X → X → X) (p u : X) (moved : Bool) (row : X → Bool) (q : X) : Bool :=
  if moved then stepRow m p u row q else row q

variable (c : Census X) (law : Laws m) (diff : p ≠ q)
include c law diff

theorem onLine (x : X) :
    agree m p q x = false ↔ x = p ∨ x = q ∨ x = m p q := by
  rw [Bool.eq_false_iff,Ne,outsideIff c law diff,line c law diff]
  simp only [Decidable.not_not,List.mem_cons,List.not_mem_nil,or_false]

/-- The preimage of a disagreement is always an explicit triple. -/
theorem target (u x : X) : agree m p q (m u x) = false ↔
    x = m u p ∨ x = m u q ∨ x = m u (m p q) := by
  have back (a : X) : m u x = a ↔ x = m u a := by
    constructor
    · intro e
      rw [← e,reflect c law]
    intro e
    rw [e,reflect c law]
  rw [onLine c law diff,back,back,back]

theorem inside (old : agree m p q u = false) (x : X) :
    agree m p q (m u x) = agree m p q x := by
  obtain ⟨d,h,a⟩ := derive c law
  have cl := (closedIff c d h).mp (generated c d h a [p,q]).1.closed
  rw [raw c d h law.self] at cl
  have hu : u ∈ history c m [p,q] :=
    Decidable.byContradiction (fun out => Bool.false_ne_true
      (old.symm.trans ((outsideIff c law diff u).mpr out)))
  rw [Bool.eq_iff_iff,outsideIff c law diff,outsideIff c law diff]
  apply not_congr
  refine ⟨fun hx => ?_,cl u x hu⟩
  simpa only [reflect c law] using cl u _ hu hx

/-- Both queries are comparisons of distinct commands, at distinct
columns of the same row. The two lines intersect at p. -/
theorem queries (out : agree m p q u = true) (x : X) :
    p ≠ u ∧ p ≠ m u q ∧ u ≠ m u q ∧
    (agree m p u x = false ↔ x = p ∨ x = u ∨ x = m u p) ∧
    (agree m p (m u q) x = false ↔ x = p ∨ x = m u q ∨ x = m u (m p q)) := by
  obtain ⟨d,h,a⟩ := derive c law
  have gen := generated c d h a [p,q]
  have freshU := (outsideIff c law diff u).mp out
  have hp := gen.2.1 (show p ∈ [p,q] by simp)
  have hq := gen.2.1 (show q ∈ [p,q] by simp)
  have up : u ≠ p := fun e => freshU (e.symm ▸ hp)
  have uq : u ≠ q := fun e => freshU (e.symm ▸ hq)
  have third : u ≠ m p q := by
    rw [line c law diff] at freshU
    exact fun e => freshU (by simp [e])
  obtain ⟨newV,vu⟩ := outsideProduct c law gen.1 freshU hq
  have pv : p ≠ m u q := fun e => newV (e ▸ hp)
  have first := onLine c law (Ne.symm up) x
  have second := onLine c law pv x
  have swap := interchange c d h a (x := p) (y := q) uq
    (by rwa [raw c d h law.self]) diff
  rw [raw c d h law.self] at swap
  rw [commute c law p u] at first
  rw [swap] at second
  exact ⟨Ne.symm up,pv,Ne.symm vu,first,second⟩

/-- For an external command the symmetric difference of the two lines
consists of the target triple and u itself. The success guard excludes
precisely this extra point. -/
theorem outside (out : agree m p q u = true) (moved : u ≠ x) :
    agree m p q (m u x) = decide (agree m p u x = agree m p (m u q) x) := by
  obtain ⟨_,_,_,first,second⟩ := queries c law diff out x
  have eq : ∀ i j : Bool, i = j ↔ (i = false ↔ j = false) := by decide
  by_cases atP : x = p
  · obtain ⟨d,h,a⟩ := derive c law
    have gen := generated c d h a [p,q]
    have freshU := (outsideIff c law diff u).mp out
    have hx := gen.2.1 (show x ∈ [p,q] by simp [atP])
    have ok := (outsideIff c law diff _).mpr
      (outsideProduct c law gen.1 freshU hx).1
    rw [ok,(first.mpr (.inl atP)),(second.mpr (.inl atP))]
    rfl
  rw [eq,target c law diff,decide_eq_false_iff_not,eq,first,second]
  simp only [atP,Ne.symm moved,false_or]
  by_cases hit : x = m u p
  · have notThird : p ≠ m p q := fun e =>
      diff (law.faithful _ _ p ((law.self p).trans (e.trans (commute c law p q))))
    have apart {b : X} (ne : p ≠ b) : x ≠ m u b := by
      intro e
      have same := congrArg (m u) (hit.symm.trans e)
      rw [reflect c law,reflect c law] at same
      exact ne same
    simp only [apart diff,apart notThird]
    simp [hit]
  simp only [hit,false_or,false_iff,Decidable.not_not]

omit diff in
theorem correct (p q u x : X) (moved : u ≠ x) :
    stepRow m p u (board m x p) q = board m (m u x) p q := by
  by_cases ne : p = q
  · simp [stepRow,ne,board,agree]
  rw [stepRow,ite_eq_right ne]
  cases e : agree m p q u with
  | true => exact (outside c law ne e moved).symm
  | false => exact (inside c law ne e x).symm

omit diff in
theorem guarded (p q u x : X) :
    report m p u (decide (m u x ≠ x)) (board m x p) q = board m (m u x) p q := by
  by_cases e : u = x
  · simp [report,e,law.self]
  rw [report,decide_eq_true (InformationLaws.selfSuccess law.faithful law.self e)]
  exact correct c law p q u x e

/-- Applying the successful-move formula to a refused external command
would always give a spurious disagreement. -/
theorem refusal (out : agree m p q u = true) :
    stepRow m p u (board m u p) q = false ∧ board m (m u u) p q = true := by
  obtain ⟨pu,_,uv,first,second⟩ := queries c law diff out u
  have last : u ≠ m u (m p q) := by
    intro e
    have bad := (target c law diff u u).mpr (.inr (.inr e))
    rw [law.self,out] at bad
    contradiction
  have left := first.mpr (.inr (.inl rfl))
  have right : agree m p (m u q) u ≠ false := fun e =>
    (second.mp e).elim (Ne.symm pu) (fun h => h.elim uv last)
  simp [stepRow,diff,out,board,left,Ne.symm right,law.self]

variable {z : X} (same : agree m p q z = true)
include same

/-- The row knows whether the preparation is p. Every other preparation
x shares its entire row with the distinct preparation m p x. -/
theorem rowIff (x y : X) : board m x p = board m y p ↔ x = y ∨ m x y = p := by
  constructor
  · intro e
    have atP : p = x ↔ p = y := by
      rw [← address c law diff same x p,← address c law diff same y p]
      unfold row
      rw [e]
    by_cases px : p = x
    · exact .inl (px.symm.trans (atP.mp px))
    have hit := (onLine c law px x).mpr (.inr (.inl rfl))
    have read : agree m p x y = false := (congrFun e x).symm.trans hit
    rcases (onLine c law px y).mp read with py | xy | last
    · exact False.elim (px (atP.mpr py.symm))
    · exact .inl xy.symm
    exact .inr (by rw [last,commute c law p x,reflect c law])
  rintro (rfl | h)
  · rfl
  have shift : m p x = y := by rw [← h,commute c law _ x,reflect c law]
  rw [← shift]
  funext b
  by_cases pb : p = b
  · simp [board,agree,pb]
  exact (inside c law pb ((onLine c law pb p).mpr (.inl rfl)) x).symm

/-- The reachable rows are exactly the orbits for a single anchor. -/
theorem rowCount :
    ∃ R : List X, 2 * R.length = c.states.length + 1 ∧
      (∀ y, ∃ x ∈ R, board m x p = board m y p) ∧ (R.map fun x => board m x p).Nodup := by
  obtain ⟨d,h,a⟩ := derive c law
  have st : Stage m [p] := next c d h a (generated c d h a []).1 p
  have eq (x y : X) : board m x p = board m y p ↔ DualNovelty.Orbit m [p] x y := by
    rw [rowIff c law diff same,(DualNovelty.classify c d h a st x y).2,
      raw c d h law.self,List.mem_singleton]
  obtain ⟨R,reps⟩ := OrbitCount.existsRepresentatives c d h a st
  refine ⟨R,OrbitCount.count c d h a st (by simp) reps,?_,?_⟩
  · intro y
    obtain ⟨x,hx,path⟩ := reps.cover y
    exact ⟨x,hx,(eq x y).mpr path⟩
  apply List.pairwise_map.mpr
  exact reps.apart.imp (fun {x y} separate e => separate ((eq x y).mp e))

open Lean Elab Command in
run_cmd
  for decl in [``onLine, ``target, ``inside, ``queries, ``outside, ``correct, ``guarded,
      ``refusal, ``rowIff, ``rowCount] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms onLine
#print axioms target
#print axioms inside
#print axioms queries
#print axioms outside
#print axioms correct
#print axioms guarded
#print axioms refusal
#print axioms rowIff
#print axioms rowCount
end UHM.SparseComparison
