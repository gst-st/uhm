import AdmissionBoundary
set_option autoImplicit false

/-! A request can use many auxiliary actions and return a single expression.
Only the returned action becomes available. If other values are exposed, give
each its own output rule. All satisfying valuations count as possible. -/
namespace UHM.ProtocolClosure
open UHM.FreeLayer UHM.LayerEmbedding UHM.EndogenousActions
open UHM.ActionFormula UHM.ActionTuples UHM.AdmissionThreshold UHM.AdmissionBoundary

structure Rule (X : Type) where
  n : Nat
  guard : Formula X (Slots n)
  output : Expr X (Slots n)

variable {X Y : Type} {m : X → X → X} {q : Y → Y → Y} {e : X → Y}
    (c : Census X) (P : Rule X → Prop)

def escape (r : Rule X) : Formula X (Slots r.n) :=
  .both r.guard (movesAll r.output c.states)

variable [DecidableEq Y]

inductive Reach (q : Y → Y → Y) (e : X → Y) : Y → Prop
  | start (x : X) : Reach q e (e x)
  | answer (r : Rule X) (lic : P r) (v : Slots r.n → Y) (yes : check q e v r.guard = true) :
      Reach q e (run q e v r.output)
  | apply {x y} : Reach q e x → Reach q e y → Reach q e (q x y)

theorem leaves (law : Laws q) (r : Rule X) (v : Slots r.n → Y) :
    check q e v (escape c r) = true ↔
      check q e v r.guard = true ∧ ¬ ∃ x, e x = run q e v r.output := by
  rw [escape,check,Bool.and_eq_true,tests]
  apply and_congr_right
  intro _
  constructor
  · rintro h ⟨x,eq⟩
    exact h x (c.all x) (by rw [← eq,law.self])
  · intro out x _ same
    exact out ⟨x,law.faithful _ _ (e x) ((law.self _).trans same.symm)⟩

variable [DecidableEq X]

/-- A finite composition has an outside result only if an enabled rule
already has an outside output. The least ambient size for each such step
is computed on the original table. -/
theorem firstExit (d : Census Y) (law : Laws q) (inc : Embeds m q e) :
    (∃ y, Reach P q e y ∧ ¬ ∃ x, e x = y) ↔
      ∃ r, P r ∧ ∃ k, need c m (escape c r) = some k ∧
        capacity c.states.length k ≤ d.states.length := by
  constructor
  · rintro ⟨y,h,out⟩
    induction h with
    | start x => exact False.elim (out ⟨x,rfl⟩)
    | answer r lic v yes =>
      exact ⟨r,lic,(atSize c d law inc _).mp ⟨v,(leaves c law r v).mpr ⟨yes,out⟩⟩⟩
    | @apply a b _ _ left right =>
      by_cases ha : a ∈ c.states.map e
      · obtain ⟨x,_,hx⟩ := List.mem_map.mp ha
        apply right
        rintro ⟨z,hz⟩
        exact out ⟨m x z,by rw [inc.op,hx,hz]⟩
      · apply left
        rintro ⟨x,hx⟩
        exact ha (List.mem_map.mpr ⟨x,c.all x,hx⟩)
  · rintro ⟨r,lic,h⟩
    obtain ⟨v,yes⟩ := (atSize c d law inc _).mpr h
    obtain ⟨guard,out⟩ := (leaves c law r v).mp yes
    exact ⟨_,.answer r lic v guard,out⟩

theorem permanent (base : Laws m) :
    (∀ r, P r → need c m (escape c r) = none) ↔
      ∀ (Z : Type) [DecidableEq Z] (_ : Census Z) (p : Z → Z → Z) (j : X → Z),
        Laws p → Embeds m p j → ∀ y, Reach P p j y → ∃ x, j x = y := by
  constructor
  · intro block Z dec t p j law inc y reach
    by_cases known : y ∈ c.states.map j
    · obtain ⟨x,_,eq⟩ := List.mem_map.mp known
      exact ⟨x,eq⟩
    have out : ¬ ∃ x, j x = y := by
      rintro ⟨x,eq⟩
      exact known (List.mem_map.mpr ⟨x,c.all x,eq⟩)
    obtain ⟨r,lic,_,hit,_⟩ := (firstExit c P t law inc).mp ⟨y,reach,out⟩
    rw [block r lic] at hit
    contradiction
  · intro keep r lic
    apply (never c base _).mpr
    rintro _ ⟨Z,dec,t,p,j,law,inc,_,v,yes⟩
    letI := dec
    obtain ⟨guard,out⟩ := (leaves c law r v).mp yes
    exact out (keep Z t p j law inc _ (.answer r lic v guard))

open Lean Elab Command in
run_cmd
  for decl in [``leaves, ``firstExit, ``permanent] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms leaves
#print axioms firstExit
#print axioms permanent
end UHM.ProtocolClosure
